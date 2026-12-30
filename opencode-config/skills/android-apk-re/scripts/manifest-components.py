#!/usr/bin/env python3
"""Parse aapt2 dump xmltree output and print Android components as TSV."""

import re
import sys

COMPONENT_TAGS = {"activity", "activity-alias", "service", "receiver", "provider"}
E_RE = re.compile(r"^(\s*)E: (\S+)")
A_RE = re.compile(r"^\s*A: (.+?)\((?:[^)]*)\)=(.*)$")


def clean(value: str) -> str:
    value = value.strip()
    value = re.sub(r"\s+\(Raw:.*\)$", "", value)
    if len(value) >= 2 and value[0] == value[-1] == '"':
        value = value[1:-1]
    return value


def truthy(value: str):
    value = value.strip().lower()
    if value in {"true", "(type 0x12)0xffffffff", "0xffffffff"}:
        return True
    if value in {"false", "(type 0x12)0x0", "0x0"}:
        return False
    return None


def new_component(tag, indent):
    return {
        "tag": tag,
        "indent": indent,
        "name": "",
        "exported": None,
        "actions": [],
        "authorities": "",
        "action_pending": False,
    }


def flush(comp, out):
    if not comp:
        return
    explicit = comp["exported"]
    if explicit is None:
        effective = bool(comp["actions"]) and comp["tag"] != "provider"
        explicit_text = "unset"
    else:
        effective = explicit
        explicit_text = "true" if explicit else "false"
    out.append(
        "\t".join(
            [
                comp["tag"],
                comp["name"] or "?",
                explicit_text,
                "true" if effective else "false",
                ";".join(comp["actions"]),
                comp["authorities"],
            ]
        )
    )


def main() -> int:
    if len(sys.argv) > 2:
        print(f"usage: {sys.argv[0]} <manifest.txt>", file=sys.stderr)
        return 2
    if len(sys.argv) == 2 and sys.argv[1] != "-":
        handle = open(sys.argv[1], encoding="utf-8", errors="replace")
    else:
        handle = sys.stdin

    comp = None
    out = []
    with handle:
        for line in handle:
            match = E_RE.match(line)
            if match:
                indent = len(match.group(1))
                tag = match.group(2)
                if comp and indent <= comp["indent"]:
                    flush(comp, out)
                    comp = None
                if tag in COMPONENT_TAGS:
                    comp = new_component(tag, indent)
                elif comp:
                    comp["action_pending"] = tag == "action"
                continue

            if not comp:
                continue
            attr = A_RE.match(line)
            if not attr:
                continue
            key = attr.group(1).split(":")[-1]
            value = clean(attr.group(2))
            if key == "name":
                if comp["action_pending"]:
                    comp["actions"].append(value)
                    comp["action_pending"] = False
                elif not comp["name"]:
                    comp["name"] = value
            elif key == "exported":
                comp["exported"] = truthy(value)
            elif key == "authorities":
                comp["authorities"] = value

        flush(comp, out)

    print("type\tname\texported\teffective_exported\tactions\tauthorities")
    for row in out:
        print(row)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
