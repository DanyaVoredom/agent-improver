#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 1 ]; then
	echo "usage: $0 <apk|aab> [outdir]" >&2
	exit 2
fi

APK=$1
[ -f "$APK" ] || {
	echo "not found: $APK" >&2
	exit 2
}

HASH=$(sha256sum "$APK" | awk '{print $1}')
OUT=${2:-"/tmp/opencode/re/$HASH"}
mkdir -p "$OUT"
REPORT="$OUT/triage.md"

find_build_tool() {
	local tool=$1
	if command -v "$tool" >/dev/null 2>&1; then
		command -v "$tool"
		return
	fi
	local roots=(
		"${ANDROID_HOME:-}"
		"${ANDROID_SDK_ROOT:-}"
		"$HOME/Android/Sdk"
		"/opt/android-sdk"
		"/usr/lib/android-sdk"
	)
	local root found
	for root in "${roots[@]}"; do
		[ -n "$root" ] || continue
		found=$(find "$root/build-tools" -maxdepth 2 -name "$tool" -type f 2>/dev/null | sort -V | tail -1)
		if [ -n "$found" ]; then
			printf '%s\n' "$found"
			return
		fi
	done
}

AAPT2=$(find_build_tool aapt2)
APKSIGNER=$(find_build_tool apksigner)

{
	echo "# APK triage"
	echo
	echo "- file: $APK"
	echo "- sha256: $HASH"
	echo "- size: $(stat -c %s "$APK")"
	echo
	echo "## file"
	file "$APK" || true
	echo
	echo "## badging"
	if [ -n "$AAPT2" ]; then "$AAPT2" dump badging "$APK" 2>&1 || true; else echo "aapt2 not found"; fi
	echo
	echo "## certificate"
	if [ -n "$APKSIGNER" ]; then "$APKSIGNER" verify --print-certs "$APK" 2>&1 || true; else echo "apksigner not found"; fi
	echo
	echo "## archive"
	unzip -l "$APK" 2>/dev/null | head -120 || true
} >"$REPORT"

EX="$OUT/extracted"
mkdir -p "$EX"
unzip -q "$APK" 'lib/*' -d "$EX" 2>/dev/null || true

{
	echo
	echo "## native libraries"
	find "$EX/lib" -type f -name '*.so' -print0 2>/dev/null | while IFS= read -r -d '' so; do
		echo
		echo "### $so"
		if command -v rabin2 >/dev/null; then
			rabin2 -I "$so" 2>&1 | head -25 || true
			rabin2 -zz "$so" 2>&1 | head -20 || true
		else
			echo "rabin2 not found"
		fi
	done
} >>"$REPORT"

echo "report: $REPORT"
