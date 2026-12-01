---
name: OpenCode Maintenance
description: Validate and maintain the root OpenCode configuration, MCP connections, agents and skills
---

# OpenCode Maintenance

## Paths

- Config: /root/.config/opencode/opencode.json, the authoritative file.
- Agents: /root/.config/opencode/agents/*.md
- Skills: /root/.config/opencode/skills/*/SKILL.md
- Data: /root/.local/share/opencode
- Logs: /root/.local/share/opencode/log/opencode.log

## Checks

- Validate JSON: jq -e . /root/.config/opencode/opencode.json
- Merged config: opencode debug config
- Agents: opencode debug agents
- MCP state: opencode mcp list
- Errors: search the log for error, fail and invalid.

## Changes

- Config and agent files reload live. Use /reload when the TUI state looks stale.
- Enable or disable MCP servers through /mcps or the disabled field.
- Preserve unrelated config fields on every edit and validate JSON afterward.
- Do not delete config, database, agents or skills without an explicit request.
- Do not add timers or sync jobs without an explicit request.

## Defaults

- MCP on: context7, deepwiki, memory, serena.
- MCP off unless the task needs them: cloudflare, ghidra, frida, playwright, chrome-devtools.
