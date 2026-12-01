---
name: Ghidra Static Analysis
description: Static binary analysis with Ghidra 12.2, the GhidraMCP bridge and headless fallback
---

# Ghidra Static Analysis

Use for native binaries and firmware when decompilation and cross-references are needed.

## Stack

- Ghidra 12.2 at /opt/ghidra_12.2_PUBLIC, Java 25.
- Extension GhidraMCP 7.1.0 in /opt/ghidra_12.2_PUBLIC/Ghidra/Extensions/GhidraMCP.
- Bridge /usr/local/bin/bridge-mcp-ghidra, MCP server name ghidra, disabled by default.

## GUI and MCP

1. Start Ghidra, open the project and enable GhidraMCPPlugin in File > Configure.
2. Verify curl http://127.0.0.1:8089/check_connection returns status ok.
3. Enable ghidra in /mcps.
4. Use the ghidra tools for listing, decompilation, xrefs, renaming and type recovery.
5. Disable ghidra in /mcps when the task is finished.

## Headless

- /opt/ghidra_12.2_PUBLIC/support/analyzeHeadless <project-dir> <name> -import <binary> -noanalysis
- Add -process or -postScript for follow-up analysis.
- Use the bridge --project option only when a fixed project is required.

## Workflow

- Record sha256, architecture, compiler, entry points, imports and exports.
- Rename only with evidence. Mark hypotheses as hypotheses.
- Cross-check decompiler output against disassembly and xrefs.

## Report

- Include addresses, function names, evidence, confidence, commands and open questions.
- Save under ./analysis/ or /tmp/opencode/re/<hash>/.
- Do not invent addresses or symbol names.

## Helper script

- scripts/ghidra-headless.sh <binary> [project-dir] [project-name] [extra analyzeHeadless args]: imports and analyzes a binary with Ghidra 12.2.
