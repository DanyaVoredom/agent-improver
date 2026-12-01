---
name: Java Reverse Engineering
description: Decompile and analyze JAR, class, smali and Java bytecode with jadx, javap, CFR and rizin
---

# Java Reverse Engineering

Use for JAR, WAR, class files, Java bytecode and Android smali.

## Tools

- jadx for APK, JAR and class decompilation.
- javap -p -c -s for bytecode, descriptors and signatures.
- CFR at /usr/local/bin/cfr for JAR and class decompilation.
- apktool for smali and resources.
- rizin and rabin2 for archives and embedded native code.

## Workflow

1. Inventory: file, sha256, unzip -l. For a JAR read META-INF/MANIFEST.MF, class list and resources.
2. Decompile: jadx -d <out> <target>, cfr <target> --outputdir <out>.
3. Bytecode: javap -p -c -s -classpath <target> <fully.qualified.Class>.
4. Manifest: Main-Class, Premain-Class, Agent-Class, Class-Path and signing.
5. Entry points: main, premain, agentmain, servlet init, Android onCreate and ContentProvider.
6. Obfuscation: string decryption, reflection, class loaders and JNI calls.
7. Verify: compare decompiled logic with javap bytecode, then run a minimal harness when safe.

## Report

- Reference classes and methods by package and descriptor.
- Include evidence, confidence, commands and open questions.
- Save under ./analysis/ or /tmp/opencode/re/<hash>/.
- Do not invent class or method names.
