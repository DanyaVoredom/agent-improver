---
name: Frida Dynamic Analysis
description: Runtime Android and native instrumentation with Frida, adb, frida-mobile-mcp and fritap
---

# Frida Dynamic Analysis

## Stack

- Frida CLI 17.x, frida-mobile-mcp 0.7.3.
- Node 24 at /opt/node24, wrapper /usr/local/bin/frida-mobile-mcp.
- Device access through adb. Verify with adb devices and frida-ps -U.
- fritap 2.7.0 for TLS key capture.

## Preflight

- frida-mobile-mcp doctor must report ready.
- frida-server on the device must match the client major and minor version.
- Work on copies. Do not patch the original APK unless explicitly asked.

## Workflow

1. Identify package or process: frida-ps -U, adb shell pidof <package>.
2. Prefer spawn for early hooks, attach for already running processes.
3. Java: Java.perform, enumerate loaded classes, hook methods, log arguments and returns.
4. Native: Module.enumerateExports, Interceptor.attach with module base plus offset.
5. TLS: fritap, or SSL_write and SSL_read hooks. Keep keys and plaintext in the artifact directory.
6. Memory: enumerate modules and ranges, dump only the needed regions.

## Evidence

- Record device, Android version, ABI, Frida client and server versions, module base, offset and hook output.
- Mark each finding as confirmed, likely or hypothesis, and state limitations.

## Safety

- No destructive writes, no data exfiltration and no persistent device changes without an explicit request.
- Report to ./analysis/ or /tmp/opencode/re/<hash>/.

## Helper script

- scripts/frida-preflight.sh: prints adb devices, device properties, Frida client, processes, frida-server and doctor output.
