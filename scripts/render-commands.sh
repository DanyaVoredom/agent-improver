#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONTRACT="$ROOT/contract.md"
OUT="${1:-}"

if [ -z "$OUT" ]; then
	echo "Usage: render-commands.sh OUT_DIR" >&2
	exit 1
fi

mkdir -p "$OUT"

awk -v out="$OUT" '
function flush(   i, n, file) {
  if (name == "") return
  n = count
  while (n > 0 && lines[n] == "") n--
  if (n == 0) {
    name = ""
    count = 0
    return
  }
  file = out "/" name ".md"
  for (i = 1; i <= n; i++) print lines[i] > file
  close(file)
  name = ""
  count = 0
  delete lines
}
BEGIN { inblock = 0; seen = 0; name = ""; count = 0 }
/^<!-- commands:start -->$/ { inblock = 1; seen = 1; next }
/^<!-- commands:end -->$/ { inblock = 0; flush(); next }
inblock && /^### \// {
  flush()
  line = $0
  sub(/^### \/+/, "", line)
  sub(/[[:space:]]+$/, "", line)
  if (line !~ /^[a-z0-9][a-z0-9-]*$/) {
    print "render-commands: invalid command name: " line > "/dev/stderr"
    exit 1
  }
  name = line
  next
}
inblock && name != "" {
  count++
  lines[count] = $0
}
END {
  if (!seen) {
    print "render-commands: commands block not found" > "/dev/stderr"
    exit 1
  }
  if (inblock) {
    print "render-commands: commands block not closed" > "/dev/stderr"
    exit 1
  }
  flush()
}
' "$CONTRACT"
