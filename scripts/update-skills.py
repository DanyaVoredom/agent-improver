#!/usr/bin/env python3
import argparse
import fcntl
import json
import os
import shutil
import subprocess
import sys
import tarfile
import tempfile
from pathlib import Path


CONFIG_DIR = Path(__file__).resolve().parent.parent
SKILLS_DIR = CONFIG_DIR / "skills"
MANIFEST = Path(__file__).resolve().with_name("skills-sources.json")
STATE_DIR = (
    Path(os.environ.get("XDG_STATE_HOME", str(Path.home() / ".local" / "state")))
    / "opencode"
)
STATE_FILE = STATE_DIR / "skills-upstream.json"
LOCK_FILE = STATE_DIR / "skills-update.lock"
IGNORED_PARTS = {"__pycache__"}


def run(cmd, cwd=None, timeout=180, check=True):
    env = dict(os.environ, GIT_TERMINAL_PROMPT="0")
    result = subprocess.run(
        cmd,
        cwd=cwd,
        env=env,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        timeout=timeout,
    )
    if check and result.returncode != 0:
        raise RuntimeError(
            f"{' '.join(cmd)} failed ({result.returncode}): {result.stderr.decode(errors='replace').strip()}"
        )
    return result


def remote_head(url):
    out = run(["git", "ls-remote", url, "HEAD"], timeout=60).stdout.decode()
    line = out.strip().splitlines()[0] if out.strip() else ""
    commit = line.split()[0] if line else ""
    if not commit:
        raise RuntimeError(f"empty ls-remote output for {url}")
    return commit


def existing_paths(repo_dir, commit, paths):
    result = []
    for path in paths:
        probe = run(
            ["git", "cat-file", "-e", f"{commit}:{path}"],
            cwd=repo_dir,
            timeout=30,
            check=False,
        )
        if probe.returncode == 0:
            result.append(path)
    return result


def extract(repo_dir, commit, paths, dest):
    paths = existing_paths(repo_dir, commit, paths)
    dest.mkdir(parents=True, exist_ok=True)
    if not paths:
        return
    proc = subprocess.Popen(
        ["git", "archive", commit, "--", *paths],
        cwd=repo_dir,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        env=dict(os.environ, GIT_TERMINAL_PROMPT="0"),
    )
    with tarfile.open(fileobj=proc.stdout, mode="r|*") as archive:
        archive.extractall(dest, filter="data")
    stderr = proc.stderr.read().decode(errors="replace")
    if proc.wait() != 0:
        raise RuntimeError(f"git archive {commit} failed: {stderr.strip()}")


def collect(root):
    files = {}
    if not root.exists():
        return files
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = [name for name in dirnames if name not in IGNORED_PARTS]
        for name in filenames:
            path = Path(dirpath) / name
            rel = path.relative_to(root).as_posix()
            files[rel] = (path.read_bytes(), path.stat().st_mode & 0o777)
    return files


def write_file(target, data, mode):
    target.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp_name = tempfile.mkstemp(prefix=f".{target.name}.", dir=target.parent)
    try:
        with os.fdopen(fd, "wb") as handle:
            handle.write(data)
        os.chmod(tmp_name, mode)
        os.replace(tmp_name, target)
    finally:
        if os.path.exists(tmp_name):
            os.unlink(tmp_name)


def remove_empty_parents(path, stop):
    parent = path.parent
    while parent != stop and parent.is_dir():
        try:
            parent.rmdir()
        except OSError:
            break
        parent = parent.parent


def merge_file(installed_path, old_bytes, new_bytes, installed_bytes, tmp_dir):
    if b"\0" in old_bytes or b"\0" in new_bytes or b"\0" in installed_bytes:
        return None
    base = tmp_dir / "old"
    current = tmp_dir / "current"
    incoming = tmp_dir / "new"
    for path, data in (
        (base, old_bytes),
        (current, installed_bytes),
        (incoming, new_bytes),
    ):
        path.write_bytes(data)
    result = run(
        ["git", "merge-file", "-p", str(current), str(base), str(incoming)],
        timeout=60,
        check=False,
    )
    if result.returncode != 0:
        return None
    return result.stdout


def process_skill(name, old_root, new_root, installed_root, tmp_dir, dry_run):
    old_files = collect(old_root)
    new_files = collect(new_root)
    installed_files = collect(installed_root)
    actions = []
    conflicts = []

    for rel in sorted(set(old_files) | set(new_files) | set(installed_files)):
        old_entry = old_files.get(rel)
        new_entry = new_files.get(rel)
        installed_entry = installed_files.get(rel)
        old_bytes = old_entry[0] if old_entry else None
        new_bytes = new_entry[0] if new_entry else None
        installed_bytes = installed_entry[0] if installed_entry else None
        target = installed_root / rel

        if old_bytes == new_bytes:
            continue

        if new_bytes is None:
            if installed_bytes is None:
                continue
            if installed_bytes == old_bytes:
                actions.append(("delete", target))
                if not dry_run:
                    target.unlink()
                    remove_empty_parents(target, installed_root)
            else:
                conflicts.append(f"{name}:{rel} deleted upstream and modified locally")
            continue

        if installed_bytes is None:
            if old_bytes is None:
                actions.append(("add", target))
                if not dry_run:
                    write_file(target, new_bytes, new_entry[1])
            else:
                conflicts.append(f"{name}:{rel} modified upstream and deleted locally")
            continue

        if installed_bytes == old_bytes:
            actions.append(("update", target))
            if not dry_run:
                write_file(target, new_bytes, new_entry[1])
            continue

        if installed_bytes == new_bytes:
            continue

        if old_bytes is None:
            conflicts.append(f"{name}:{rel} added both upstream and locally")
            continue

        merged = merge_file(target, old_bytes, new_bytes, installed_bytes, tmp_dir)
        if merged is None:
            conflicts.append(f"{name}:{rel} modified both upstream and locally")
            continue
        actions.append(("merge", target))
        if not dry_run:
            write_file(target, merged, installed_entry[1])

    return actions, conflicts


def load_state(manifest):
    state = {}
    if STATE_FILE.exists():
        try:
            state = json.loads(STATE_FILE.read_text())
        except (OSError, json.JSONDecodeError):
            state = {}
    repos = {}
    for repo, info in manifest["repos"].items():
        entry = state.get("repos", {}).get(repo, {})
        repos[repo] = entry.get("commit") or info["initial_commit"]
    return repos


def save_state(repos):
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    tmp = STATE_FILE.with_name(STATE_FILE.name + ".tmp")
    tmp.write_text(
        json.dumps(
            {"repos": {repo: {"commit": commit} for repo, commit in repos.items()}},
            indent=2,
        )
        + "\n"
    )
    os.replace(tmp, STATE_FILE)


def update_repo(repo, info, old_commit, new_commit, tmp_root, dry_run):
    repo_dir = tmp_root / "repo"
    repo_dir.mkdir()
    run(["git", "init", "-q"], cwd=repo_dir)
    run(["git", "remote", "add", "origin", info["url"]], cwd=repo_dir)
    for commit in (old_commit, new_commit):
        run(["git", "fetch", "-q", "--depth", "1", "origin", commit], cwd=repo_dir)

    old_dest = tmp_root / "old"
    new_dest = tmp_root / "new"
    paths = list(info["skills"].values())
    extract(repo_dir, old_commit, paths, old_dest)
    extract(repo_dir, new_commit, paths, new_dest)

    all_actions = []
    all_conflicts = []
    for skill, upstream_path in info["skills"].items():
        skill_tmp = tmp_root / "merge" / skill
        skill_tmp.mkdir(parents=True, exist_ok=True)
        actions, conflicts = process_skill(
            skill,
            old_dest / upstream_path,
            new_dest / upstream_path,
            SKILLS_DIR / skill,
            skill_tmp,
            dry_run,
        )
        all_actions.extend(actions)
        all_conflicts.extend(conflicts)
    return all_actions, all_conflicts


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    STATE_DIR.mkdir(parents=True, exist_ok=True)
    with open(LOCK_FILE, "w") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            print("skills update already running")
            return 0

        manifest = json.loads(MANIFEST.read_text())
        repos = load_state(manifest)
        total_actions = []
        total_conflicts = []
        failed = False

        for repo, info in manifest["repos"].items():
            old_commit = repos[repo]
            try:
                new_commit = remote_head(info["url"])
            except Exception as error:
                print(f"FAIL {repo}: {error}")
                failed = True
                continue
            if new_commit == old_commit:
                print(f"OK {repo}: up to date {old_commit[:12]}")
                continue
            with tempfile.TemporaryDirectory(
                prefix="opencode-skills-", dir=tmp_root()
            ) as tmp:
                try:
                    actions, conflicts = update_repo(
                        repo, info, old_commit, new_commit, Path(tmp), args.dry_run
                    )
                except Exception as error:
                    print(f"FAIL {repo}: {error}")
                    failed = True
                    continue
            print(f"UPDATE {repo}: {old_commit[:12]} -> {new_commit[:12]}")
            for kind, path in actions:
                print(f"  {kind} {path.relative_to(SKILLS_DIR)}")
            for conflict in conflicts:
                print(f"  CONFLICT {conflict}")
            total_actions.extend(actions)
            total_conflicts.extend(conflicts)
            if conflicts:
                failed = True
            if not args.dry_run and not conflicts:
                repos[repo] = new_commit

        if not args.dry_run:
            save_state(repos)
        print(
            f"DONE actions={len(total_actions)} conflicts={len(total_conflicts)}"
            + (" dry-run" if args.dry_run else "")
        )
        return 1 if failed else 0


def tmp_root():
    base = Path("/tmp/opencode")
    base.mkdir(parents=True, exist_ok=True)
    return str(base)


if __name__ == "__main__":
    sys.exit(main())
