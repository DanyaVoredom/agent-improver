---
name: Android APK RE
description: Analyze Android APK/AAB files statically and dynamically with apktool, jadx, aapt2, adb, rizin and Frida
---

# Android APK RE

Use for APK/AAB triage, manifest review, native libraries, certificate checks and runtime behavior.

## Setup

- Work on a copy under /tmp/opencode/re/<sha256>/.
- Keep artifacts there or in ./analysis/.
- Do not modify the original APK/AAB.

## Triage

1. sha256sum, file, unzip -l.
2. aapt2 dump badging app.apk
3. apksigner verify --print-certs app.apk
4. Record package, versionCode, minSdk, targetSdk, ABIs, permissions and exported components.

## Decompile

- apktool d -f -o <dir>/apktool app.apk
- jadx -d <dir>/jadx app.apk
- Read AndroidManifest.xml, res/xml, assets, lib/<abi> and META-INF.
- Search for URLs, keys, API endpoints and loadLibrary calls.

## Native

- For each ABI present: rabin2 -I lib/arm64-v8a/libfoo.so, rabin2 -zz, rizin -qc 'aaa; afl; pdf @ sym.Java_*'.
- Inspect JNI_OnLoad, RegisterNatives and exported JNI functions.

## Dynamic

- adb devices, then frida-ps -U. Match Frida client and frida-server versions.
- Install only if requested. Prefer frida -U -f <package> -l script.js --no-pause for early hooks.
- For TLS, use fritap or hook SSL_write/SSL_read.
- Capture process, threads, modules, arguments and return values as evidence.

## Verification and report

- Cross-check static offsets with runtime module base plus offset.
- Report target hash, package, ABIs, certificate, exported components, findings with evidence, confidence and commands.
- Write a Russian report to ./analysis/apk-<package>.md or the artifact directory.
- Never invent offsets or function names.

## Helper script

- scripts/apk-triage.sh <apk|aab> [outdir]: writes hash, file, badging, certificate, archive listing and native library triage to triage.md.
