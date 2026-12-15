---
name: Ghidra Static Analysis
description: Headless native binary analysis and decompilation with Ghidra 12.2 on aarch64, GhidraMCP 12.1.4 bridge, project reuse and automated decompile scripts
---

# Ghidra Static Analysis

Use for native binaries and firmware when decompilation, data types and cross-references are needed.

## Environment

Verified on 2026-12-15:

- Ghidra 12.2 at /opt/ghidra_12.2_PUBLIC.
- Java 25.0.5.1 aarch64 is the default java. Ghidra analyzeHeadless ran natively on this aarch64 Debian proot and completed a tiny ELF import and analysis in 13 seconds.
- GhidraMCP extension 12.1.4 at /opt/ghidra_12.2_PUBLIC/Ghidra/Extensions/GhidraMCP.
- Bridge /usr/local/bin/bridge-mcp-ghidra. In GUI mode its Ghidra backend defaults to http://127.0.0.1:8080/, controlled by the plugin Server Port option. In headless mode the bridge imports the binary and serves it on a dynamic loopback port that it prints in its log.
- MCP server ghidra is disabled by default.
- No DISPLAY and no Xvfb on this host. The CodeBrowser GUI and a GUI-backed MCP session are not available here. Use headless Ghidra or the bridge headless mode.

Ghidra uses several GB of RAM on real targets. Do not run it in parallel with Android builds or Colab work on this phone.

## Headless analysis

    HASH=$(sha256sum target | awk '{print $1}')
    PROJ=/tmp/opencode/ghidra/$HASH
    mkdir -p "$PROJ"
    /opt/ghidra_12.2_PUBLIC/support/analyzeHeadless "$PROJ" proj -import target -overwrite

Follow-up pass on the same project, no re-import:

    /opt/ghidra_12.2_PUBLIC/support/analyzeHeadless "$PROJ" proj -process target -noanalysis -postScript Script.java

Useful options:

- -processor <language> and -cspec <compiler> when auto-detect is wrong.
- -loader <class> for raw firmware and unusual containers.
- -analysisTimeoutPerFile <seconds> to bound analysis.
- -deleteProject to remove the project after the run.
- -scriptPath <dir> to add script directories.

Keep each target in its own project. A project locked by another Ghidra process fails to open.

## Automated decompilation

    scripts/decompile-headless.sh target [/tmp/opencode/out] [name-filter] [limit]

The wrapper hashes the target, imports it into /tmp/opencode/ghidra/<hash>, runs scripts/Decompile.java and writes decompiled.c. The Java script takes output path, function name filter and limit through -postScriptArgs.

Manual form:

    /opt/ghidra_12.2_PUBLIC/support/analyzeHeadless "$PROJ" proj \
      -process target -noanalysis \
      -scriptPath /root/.config/opencode/skills/ghidra-static/scripts \
      -postScript Decompile.java /tmp/out/decompiled.c main 50

Decompiler output is a hypothesis until checked against disassembly, xrefs and data flow. For large binaries decompile only the functions that matter; a full dump is slow and noisy.

## GhidraMCP bridge

Two modes:

- GUI mode: requires a running CodeBrowser with the GhidraMCP plugin enabled. The plugin starts its loopback backend on port 8080. Not usable on this host without a display.
- Headless mode: the bridge starts Ghidra headless itself, imports the binary and prints a line like Serving <program> on http://127.0.0.1:<port>/ in its log. Do not expect port 8080 in this mode.

Headless example:

    GHIDRA_BINARY=/tmp/opencode/re/<hash>/target /usr/local/bin/bridge-mcp-ghidra --headless --binary /tmp/opencode/re/<hash>/target --ghidra-install-dir /opt/ghidra_12.2_PUBLIC

For a fixed target, set GHIDRA_BINARY in the MCP environment or pass --binary through the command. Enable ghidra in /mcps only for the task and disable it afterward. The bridge stays running until stopped; it holds an analyzed program in memory.

In GUI mode only, verify the backend from another shell with:

    curl -fsS http://127.0.0.1:8080/check_connection

## Workflow

1. Record sha256, file type, architecture, endianness, compiler, entry points, sections, imports and exports.
2. Run analysis once, save the project, then iterate with follow-up passes.
3. Map entry points, init arrays, JNI_OnLoad, exported functions and callback tables.
4. Recover structures and constants from call sites, not from guesses.
5. Rename only with evidence. Put hypotheses in the report, not in the database as facts.
6. Cross-check decompiled code against disassembly and xrefs before claiming behavior.

Useful rizin cross-checks:

    rz-bin -I target
    rz-bin -i target
    rz-bin -E target
    rz-bin -zz target
    rizin -qc 'aaa; afl; pdf @ main' target

## Report

Write in Russian to ./analysis/ghidra-<name>.md or the artifact directory. Include:

- Target hash, format, architecture, compiler and Ghidra project path.
- Addresses, function names and the evidence that supports each claim.
- Decompiled fragments only where they support a finding.
- Confidence: confirmed, likely or hypothesis, plus open questions.
- Exact commands and Ghidra version.

Never invent addresses, symbols, types or runtime behavior.

## Helper scripts

- scripts/ghidra-headless.sh <binary> [project-dir] [project-name] [extra analyzeHeadless args]: import and analyze.
- scripts/decompile-headless.sh <binary> [outdir] [name-filter] [limit]: import and write decompiled C for matching functions.
- scripts/Decompile.java: GhidraScript used by the wrapper.
