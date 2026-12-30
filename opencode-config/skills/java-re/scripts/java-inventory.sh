#!/usr/bin/env bash
set -euo pipefail

usage() {
	echo "usage: $0 <jar|war|class|apk> [outdir]" >&2
	exit 2
}

[ "$#" -ge 1 ] || usage
INPUT=$1
[ -f "$INPUT" ] || {
	echo "not found: $INPUT" >&2
	exit 2
}

HASH=$(sha256sum "$INPUT" | awk '{print $1}')
OUT=${2:-"/tmp/opencode/re/$HASH"}
mkdir -p "$OUT"
REPORT="$OUT/inventory.txt"

{
	echo "# Java inventory"
	echo
	echo "- file: $INPUT"
	echo "- sha256: $HASH"
	echo "- size: $(stat -c %s "$INPUT") bytes"
	echo
	echo "## file"
	file "$INPUT" || true
	echo
} >"$REPORT"

case "${INPUT,,}" in
*.apk)
	{
		echo "## apk"
		echo "Use the android-apk-re skill and scripts/apk-triage.sh for APK targets."
	} >>"$REPORT"
	;;
*.class)
	{
		echo "## class"
		javap -p -c -s "$INPUT" 2>&1 | head -120 || true
	} >>"$REPORT"
	;;
*)
	{
		echo "## archive"
		unzip -l "$INPUT" 2>/dev/null | head -140 || true
		echo
		echo "## counts"
		echo "classes: $(unzip -l "$INPUT" 2>/dev/null | grep -cE '\.class$' || true)"
		echo "services: $(unzip -l "$INPUT" 2>/dev/null | grep -c 'META-INF/services/' || true)"
		echo "native: $(unzip -l "$INPUT" 2>/dev/null | grep -cE '\.(so|dll|dylib|jnilib)$' || true)"
		echo
		echo "## manifest"
		unzip -p "$INPUT" META-INF/MANIFEST.MF 2>/dev/null | head -80 || true
		echo
		echo "## signatures"
		unzip -l "$INPUT" 2>/dev/null | grep -E 'META-INF/[^/]+\.(SF|RSA|DSA|EC)$' || true
		echo
		echo "## services"
		unzip -l "$INPUT" 2>/dev/null | grep 'META-INF/services/' || true
		echo
		echo "## multi-release"
		unzip -l "$INPUT" 2>/dev/null | grep 'META-INF/versions/' | head -40 || true
		echo
		echo "## native libraries"
		unzip -l "$INPUT" 2>/dev/null | grep -E '\.(so|dll|dylib|jnilib)$' | head -40 || true
	} >>"$REPORT"
	;;
esac

echo "report: $REPORT"
