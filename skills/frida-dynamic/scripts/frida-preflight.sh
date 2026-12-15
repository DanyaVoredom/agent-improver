#!/usr/bin/env bash
set -u

section() {
	printf '\n## %s\n' "$1"
}

section "adb devices"
adb devices -l 2>&1 || true

section "device properties"
adb shell 'getprop ro.product.model; getprop ro.product.cpu.abi; getprop ro.build.version.release; getprop ro.build.version.sdk; getprop ro.build.type' 2>&1 || true

section "root"
termux 'su -c "id"' 2>&1 | head -3 || true

section "frida client"
frida --version 2>&1 || true
frida-ls-devices 2>&1 || true

section "local usb processes"
if adb devices 2>/dev/null | awk 'NR > 1 && $2 == "device" { found = 1 } END { exit !found }'; then
	timeout 15 frida-ps -U 2>&1 | head -20 || true
else
	echo "no adb device; skipped"
fi

section "remote tcp processes"
timeout 15 frida-ps -H 127.0.0.1:27042 2>&1 | head -20 || true

section "frida-server on device"
adb shell 'ls -l /data/local/tmp/frida-server* 2>/dev/null; /data/local/tmp/frida-server --version 2>/dev/null' 2>&1 | head -10 || true

section "fritap"
fritap --version 2>&1 | head -3 || true

section "mcp doctor"
frida-mobile-mcp doctor 2>&1 || true
