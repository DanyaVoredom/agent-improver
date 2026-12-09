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
- MCP off unless the task needs them: chrome-devtools, cloudflare, frida, ghidra, opencode_console, playwright.
- npm-based MCPs run from /root/.local/share/opencode/mcp; update them there explicitly.
- Link scripts/opencode to /root/.local/bin/opencode to start the local model catalog gateway. The gateway contacts models.opencode.ai over Wi-Fi and preserves the cached catalog on mobile data.
- The launcher sets OPENCODE_MODELS_URL to http://127.0.0.1:49375. If the managed service is started separately, set the same value in its environment and remove any previous OPENCODE_DISABLE_MODELS_FETCH setting.
