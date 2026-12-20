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
function flush(   i, n, start, file) {
  if (name == "") return
  n = count
  while (n > 0 && lines[n] == "") n--
  start = 1
  while (start <= n && lines[start] == "") start++
  if (start > n && desc == "") {
    name = ""
    count = 0
    desc = ""
    return
  }
  file = out "/" name ".md"
  if (desc != "") {
    print "---" > file
    print "description: " desc > file
    print "---" > file
  }
  for (i = start; i <= n; i++) print lines[i] > file
  close(file)
  name = ""
  count = 0
  desc = ""
  delete lines
}
BEGIN { inblock = 0; seen = 0; name = ""; count = 0; desc = "" }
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
inblock && /^<!-- description: .* -->$/ {
  desc = $0
  sub(/^<!-- description: /, "", desc)
  sub(/ -->$/, "", desc)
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
