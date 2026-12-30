---
name: OpenCode Maintenance
description: 'Maintain OpenCode config, agents, skills, MCP, plugins, logs, service.'
---

# OpenCode Maintenance

Use for changes to the global OpenCode setup, MCP connectivity, skills, agents, plugins or service troubleshooting.

## Paths

Verified on 2026-12-30 with OpenCode 2.7.0:

- Binary: /root/.local/bin/opencode -> /root/.opencode/bin/opencode.
- Config: /root/.config/opencode/opencode.json, the authoritative file.
- CLI config: /root/.config/opencode/cli.json.
- Agents: /root/.config/opencode/agents/*.md.
- Project skills: /root/projects/agent-improver/.opencode/skills/*/SKILL.md, with scripts or references beside them. This skill lives here; no global skills are installed.
- Plugins: /root/.config/opencode/plugins/.
- Service config: /root/.config/opencode/service.json, gitignored, holds service env and password.
- Secrets: /root/.config/opencode/*.key, mode 0600, gitignored.
- Data: /root/.local/share/opencode (database, logs, memory, MCP trees).
- State: /root/.local/state/opencode (prompt history).
- Cache: /root/.cache/opencode (binary, models.json).
- Log: /root/.local/share/opencode/log/opencode.log.

Confirm the current paths with:

    opencode debug paths

## Read-only checks

    bash /root/projects/agent-improver/.opencode/skills/opencode-maintenance/scripts/config-check.sh

Manual form:

    jq -e . /root/.config/opencode/opencode.json >/dev/null && echo "json ok"
    opencode --version
    opencode debug agents
    opencode mcp list
    opencode service status
    tail -200 /root/.local/share/opencode/log/opencode.log | grep -iE 'error|invalid|fail'

Run mcp list from /root. The command lists enabled, disabled and connected state for every configured server.

## Changes

- Config, agents, skills and plugins reload live. Use /reload in the TUI or `opencode reload` when state looks stale.
- Do not restart the service for config changes. Restart only when the service itself is stuck:

      opencode service restart
      opencode service status

- Preserve unrelated fields. Read the full block, change the exact key, then validate JSON.
- Enable or disable an MCP server with the disabled field, or through /mcps. Keep the server definition intact.
- Add a new remote MCP with the CLI instead of hand-writing the block:

      opencode mcp add <name> --global --url <url>

  Remote servers use OAuth by default. If the status needs authentication, sign in through /mcps.

- Do not add timers, sync jobs or scheduled updates without an explicit request.

## Secrets

Use variable substitution in the config:

    "apiKey": "{file:/root/.config/opencode/provider.key}"
    "environment": { "SERVICE_TOKEN": "{env:SERVICE_TOKEN}" }

Rules:

- Put secrets in separate files with mode 0600 and add them to /root/.config/opencode/.gitignore.
- Never inline a secret in a tracked opencode.json.
- {file:path} is replaced with file contents, or an empty string when missing.
- {env:NAME} is replaced with an empty string when unset.
- Do not print secret values in chat, logs or reports. Confirm presence by length or a boolean.

Example, Context7: context7.key holds the API key, the context7 MCP environment maps CONTEXT7_API_KEY from that file, and .gitignore excludes context7.key. Verified by reading /proc/<context7-mcp-pid>/environ and by six tools advertised after reconnect.

## MCP

Current defaults:

- All configured servers are disabled: chrome-devtools, context7, deepwiki, frida, ghidra, github, opencode_console, playwright, serena. The memory server is not configured.
- Enable a server on demand; after enabling, verify its tools appear, then return it to the previous disabled state after the task.
- npm-based MCPs use `/root/.local/bin/npx -y <package>@latest`; serena uses `/root/.local/bin/uvx --refresh --from serena-agent@latest`; github uses `/usr/local/bin/github-mcp-server`; frida and ghidra use fixed local binaries.
- Some local servers set cwd /root, protocol, pool, and startup/catalog timeouts.
- `update=auto` enables OpenCode application updates; restart the service to activate an installed update.

## Skills

Format and discovery:

- Global source: /root/.config/opencode/skills (empty; no global skills are installed).
- Project source: /root/projects/agent-improver/.opencode/skills (this skill).
- A skill is a directory with SKILL.md, or a root-level *.md file.
- The directory name is the skill ID. Use lowercase kebab-case and keep the frontmatter name as a display label.
- Frontmatter description is required for the skill to be advertised to the model.
- metadata.opencode/autoinvoke: false hides the skill from the model list but keeps it loadable by ID.
- Supporting files are relative to the SKILL.md directory and are not loaded automatically.
- Project skills live in .opencode/skills below the working directory and override global skills with the same ID.
- Permissions use the skill action with the skill ID as resource.

Only opencode-maintenance is installed, as a project skill in this repository. External skills and their automatic updates were removed.

Validation rules for edits:

- Keep the ID equal to the directory name.
- Keep one clear description of when to use the skill.
- Use concrete commands, paths and verified versions. Mark hypotheses as hypotheses.
- Do not add secrets or machine-specific noise that belongs in AGENTS.md.
- After editing, check the skill appears in the available list or load it by ID.

## Agents

- File agents live in /root/.config/opencode/agents/*.md with YAML frontmatter.
- mode is primary or subagent.
- permissions is an ordered list with action, resource and effect.
- Read-only agents deny edit and shell broadly, then allow narrow resources.
- The parent agent must verify and merge subagent output.

## Git

The config directory is a git repository:

    git -C /root/.config/opencode status --short
    git -C /root/.config/opencode remote -v

Remote: github. .gitignore excludes service.json, AGENTS.md, key files and backups. Commit only intended config or skill changes. Do not commit secrets, logs, databases or MCP node_modules.

## Troubleshooting order

1. Config parse: jq and the config schema.
2. Config sources: opencode debug config shows the discovered documents.
3. MCP: opencode mcp list and the server log lines.
4. Agents: opencode debug agents.
5. Client versus service: opencode service status, then opencode api get /api/info.
6. Isolate with opencode --standalone when the shared service is suspect.
7. Reproduce once with OPENCODE_LOG_LEVEL=DEBUG and read role=cli or role=server lines.
8. Do not edit or delete the database, service registration or config while diagnosing. Back up first.

## Helper script

- /root/projects/agent-improver/.opencode/skills/opencode-maintenance/scripts/config-check.sh: validates JSON, prints versions and paths, lists MCP and agent state, checks skill directories and frontmatter, and greps recent log errors. Read-only.
