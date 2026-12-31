#!/usr/bin/env bash
set -uo pipefail

CONFIG=/root/.config/opencode/opencode.json
SKILLS=/root/projects/agent-improver/.opencode/skills
AGENTS=/root/.config/opencode/agents
LOG=/root/.local/share/opencode/log/opencode.log
FAIL=0
AGENTS_JSON="$(mktemp /tmp/opencode-agents.XXXXXX)"
AGENTS_ERR="$(mktemp /tmp/opencode-agents-err.XXXXXX)"
trap 'rm -f "$AGENTS_JSON" "$AGENTS_ERR"' EXIT

ok() {
	printf 'PASS  %s\n' "$1"
}

bad() {
	printf 'FAIL  %s\n' "$1"
	FAIL=$((FAIL + 1))
}

section() {
	printf '\n== %s\n' "$1"
}

section "config"
if jq -e . "$CONFIG" >/dev/null 2>&1; then
	ok "JSON parses: $CONFIG"
else
	bad "JSON parse failed: $CONFIG"
fi

for path in "$CONFIG" "$SKILLS" "$AGENTS"; do
	if [ -e "$path" ]; then
		ok "exists: $path"
	else
		bad "missing: $path"
	fi
done

section "version and paths"
opencode --version 2>&1 || bad "opencode --version failed"
opencode debug paths 2>&1 | head -12 || bad "opencode debug paths failed"

section "service"
opencode service status 2>&1 || bad "opencode service status failed"

section "agents"
if timeout 90 opencode debug agents >"$AGENTS_JSON" 2>"$AGENTS_ERR"; then
	if jq -e . "$AGENTS_JSON" >/dev/null 2>&1; then
		printf 'agents: %s\n' "$(jq -r 'map(.id) | join(", ")' "$AGENTS_JSON")"
	else
		bad "agent output is not JSON"
	fi
else
	bad "opencode debug agents failed: $(head -2 "$AGENTS_ERR")"
fi

section "mcp"
if timeout 120 opencode mcp list 2>&1; then
	ok "mcp list returned"
else
	bad "opencode mcp list failed"
fi

section "skills"
declare -A ids=()
if [ -d "$SKILLS" ]; then
	while IFS= read -r file; do
		dir=$(basename "$(dirname "$file")")
		if [ "$(basename "$file")" = "SKILL.md" ]; then
			id=$dir
		else
			id=$(basename "$file" .md)
		fi
		if [[ $id =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
			ok "id syntax: $id"
		else
			bad "id syntax: $id"
		fi
		if [ -n "${ids[$id]:-}" ]; then
			bad "duplicate skill id: $id"
		fi
		ids[$id]=1
		front=$(awk 'NR == 1 && $0 == "---" { inside = 1; next } inside && $0 == "---" { exit } inside { print }' "$file")
		if printf '%s\n' "$front" | grep -q '^name:'; then
			ok "name: $id"
		else
			bad "missing name: $file"
		fi
		if printf '%s\n' "$front" | grep -q '^description:'; then
			ok "description: $id"
		else
			bad "missing description: $file"
		fi
	done < <(find "$SKILLS" -name SKILL.md -type f | sort)
else
	bad "skills directory missing"
fi

section "recent log errors"
if [ -f "$LOG" ]; then
	count=$(tail -5000 "$LOG" | grep -cE 'level=(ERROR|FATAL)' || true)
	printf 'recent ERROR/FATAL lines in last 5000: %s\n' "$count"
	tail -5000 "$LOG" | grep -E 'level=(ERROR|FATAL)' | tail -5 || true
else
	bad "log missing: $LOG"
fi

section "summary"
if [ "$FAIL" -eq 0 ]; then
	echo "all checks passed"
else
	echo "$FAIL checks failed"
fi
exit "$FAIL"
