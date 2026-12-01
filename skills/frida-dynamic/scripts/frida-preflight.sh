#!/usr/bin/env bash
set -u

echo "## adb"
adb devices -l 2>&1 || true

echo
echo "## device"
adb shell 'getprop ro.product.cpu.abi; getprop ro.build.version.release; getprop ro.build.version.sdk' 2>&1 || true

echo
echo "## frida client"
frida --version 2>&1 || true

echo
echo "## processes"
frida-ps -U 2>&1 | head -20 || true

echo
echo "## frida-server"
adb shell 'ls -l /data/local/tmp/frida-server* 2>/dev/null; /data/local/tmp/frida-server --version 2>/dev/null' 2>&1 | head -10 || true

echo
echo "## doctor"
frida-mobile-mcp doctor 2>&1 || true
