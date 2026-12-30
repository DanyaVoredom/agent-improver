#!/usr/bin/env bash
set -euo pipefail

usage() {
	echo "usage: $0 <apk|aab|xapk|apks> [outdir]" >&2
	exit 2
}

[ "$#" -ge 1 ] || usage
INPUT=$1
[ -f "$INPUT" ] || {
	echo "not found: $INPUT" >&2
	exit 2
}

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
HASH=$(sha256sum "$INPUT" | awk '{print $1}')
OUT=${2:-"/tmp/opencode/re/$HASH"}
mkdir -p "$OUT"
REPORT="$OUT/triage.md"

find_build_tool() {
	local tool=$1
	if command -v "$tool" >/dev/null 2>&1; then
		command -v "$tool"
		return 0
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
		found=$(find "$root/build-tools" -maxdepth 2 -name "$tool" -type f 2>/dev/null | sort -V | tail -1 || true)
		if [ -n "$found" ]; then
			printf '%s\n' "$found"
			return 0
		fi
	done
	return 0
}

AAPT2=$(find_build_tool aapt2)
APKSIGNER=$(find_build_tool apksigner)

KIND=unknown
case "${INPUT,,}" in
*.apk) KIND=apk ;;
*.aab) KIND=aab ;;
*.xapk | *.apks) KIND=container ;;
esac
if [ "$KIND" = unknown ]; then
	if unzip -l "$INPUT" 2>/dev/null | grep -q 'AndroidManifest.xml'; then
		KIND=apk
	elif unzip -l "$INPUT" 2>/dev/null | grep -q 'base/manifest/AndroidManifest.xml'; then
		KIND=aab
	elif unzip -l "$INPUT" 2>/dev/null | grep -qE '\.apk$'; then
		KIND=container
	fi
fi

{
	echo "# Android package triage"
	echo
	echo "- file: $INPUT"
	echo "- sha256: $HASH"
	echo "- size: $(stat -c %s "$INPUT") bytes"
	echo "- kind: $KIND"
	echo "- aapt2: ${AAPT2:-not found}"
	echo "- apksigner: ${APKSIGNER:-not found}"
	echo
	echo "## file"
	file "$INPUT" || true
	echo
	echo "## archive"
	unzip -l "$INPUT" 2>/dev/null | head -160 || true
} >"$REPORT"

case "$KIND" in
apk)
	{
		echo
		echo "## badging"
		if [ -n "$AAPT2" ]; then "$AAPT2" dump badging "$INPUT" 2>&1 || true; else echo "aapt2 not found"; fi
		echo
		echo "## permissions"
		if [ -n "$AAPT2" ]; then "$AAPT2" dump permissions "$INPUT" 2>&1 || true; else echo "aapt2 not found"; fi
		echo
		echo "## certificate"
		if [ -n "$APKSIGNER" ]; then
			"$APKSIGNER" verify --print-certs --verbose "$INPUT" 2>&1 |
				grep -v -E '^(WARNING: A restricted method|WARNING: java\.lang\.System|WARNING: Use --enable-native-access|WARNING: Restricted methods)' || true
		else
			echo "apksigner not found"
		fi
	} >>"$REPORT"

	if [ -n "$AAPT2" ]; then
		"$AAPT2" dump xmltree "$INPUT" --file AndroidManifest.xml >"$OUT/manifest.txt" 2>"$OUT/manifest.err" || true
		{
			echo
			echo "## components"
			if [ -s "$OUT/manifest.txt" ] && command -v python3 >/dev/null 2>&1; then
				python3 "$SCRIPT_DIR/manifest-components.py" "$OUT/manifest.txt" 2>&1 || true
			else
				echo "manifest not decoded or python3 missing"
			fi
		} >>"$REPORT"
	fi

	mkdir -p "$OUT/extracted"
	unzip -q -o "$INPUT" 'lib/*' 'assets/*' 'classes*.dex' -d "$OUT/extracted" 2>/dev/null || true

	{
		echo
		echo "## dex and abi"
		find "$OUT/extracted" -maxdepth 2 -name 'classes*.dex' -printf '%f %s bytes\n' 2>/dev/null | sort || true
		find "$OUT/extracted/lib" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null | sort || true
		echo
		echo "## assets"
		find "$OUT/extracted/assets" -type f -printf '%s %p\n' 2>/dev/null | sort -rn | head -40 || true
	} >>"$REPORT"
	;;
aab)
	{
		echo
		echo "## aab"
		echo "AAB manifest is protobuf. Component and resource facts need bundletool or another decoder."
		unzip -l "$INPUT" 'base/manifest/*' 'base/dex/*' 'base/lib/*' 'BundleConfig.pb' 2>/dev/null | head -80 || true
	} >>"$REPORT"
	mkdir -p "$OUT/extracted"
	unzip -q -o "$INPUT" 'base/lib/*' 'base/dex/*' -d "$OUT/extracted" 2>/dev/null || true
	;;
container)
	{
		echo
		echo "## nested packages"
		echo "Run this script again on each extracted APK."
		unzip -l "$INPUT" 2>/dev/null | grep -E '\.apk$' || true
	} >>"$REPORT"
	;;
*)
	echo "unrecognized container; inspect the archive listing" >>"$REPORT"
	;;
esac

{
	echo
	echo "## native libraries"
	find "$OUT/extracted" -type f -name '*.so' -print0 2>/dev/null | while IFS= read -r -d '' so; do
		echo
		echo "### $so"
		echo "- sha256: $(sha256sum "$so" | awk '{print $1}')"
		if command -v rz-bin >/dev/null 2>&1; then
			RZ_COLOR=0 rz-bin -I "$so" 2>&1 | head -25 || true
			RZ_COLOR=0 rz-bin -E "$so" 2>&1 | head -25 || true
		else
			echo "rz-bin not found"
		fi
	done
} >>"$REPORT"

echo "report: $REPORT"
