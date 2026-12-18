---
name: OpenCode Maintenance
description: Validate and maintain the global OpenCode V2 configuration, agents, skills, MCP servers, plugins, logs and background service without breaking unrelated settings
---

# OpenCode Maintenance

Use for changes to the global OpenCode setup, MCP connectivity, skills, agents, plugins, model gateway or service troubleshooting.

## Paths

Verified on 2026-12-15 with OpenCode 2.5.1:

- Config: /root/.config/opencode/opencode.json, the authoritative file.
- CLI config: /root/.config/opencode/cli.json.
- Agents: /root/.config/opencode/agents/*.md.
- Skills: /root/.config/opencode/skills/*/SKILL.md, with scripts or references beside them.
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

    scripts/config-check.sh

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

- On: context7 (local, protocol 2026-07-28, pool true, API key from file), deepwiki (legacy remote), memory (legacy local, MEMORY_FILE_PATH), serena (local, protocol 2026-07-28).
- Off: chrome-devtools, cloudflare, frida, ghidra, opencode_console, playwright.
- npm-based MCPs use `/root/.local/bin/npx -y <package>@latest`; serena uses `uvx --refresh --from serena-agent@latest`. Versions refresh when the MCP process starts. Local frida/ghidra binaries stay manual.
- `update=auto` enables OpenCode application updates; restart the service to activate an installed update.
- Local servers set cwd /root where needed and have startup and catalog timeouts.
- After enabling a server, verify its tools appear. After the task, return it to the previous disabled state.

## Skills

Format and discovery:

- Global source: /root/.config/opencode/skills.
- A skill is a directory with SKILL.md, or a root-level *.md file.
- The directory name is the skill ID. Use lowercase kebab-case and keep the frontmatter name as a display label.
- Frontmatter description is required for the skill to be advertised to the model.
- metadata.opencode/autoinvoke: false hides the skill from the model list but keeps it loadable by ID.
- Supporting files are relative to the SKILL.md directory and are not loaded automatically.
- Project skills live in .opencode/skills below the working directory and override global skills with the same ID.
- Permissions use the skill action with the skill ID as resource.

External skills from skills.sh:

- The skills CLI (npx skills, verified 1.11.0) detects OpenCode but may install into /root/.agents/skills. OpenCode also watches that path, but this config keeps global skills in /root/.config/opencode/skills so they are tracked and loaded from one place. Move new directories there after install and remove the empty /root/.agents tree.
- List without installing: npx -y skills add <owner/repo> -l
- Install selected skills: npx -y skills add <owner/repo> -g --copy -y --no-lockfile --no-telemetry --no-config --skill <name>
- The skills.sh API requires a Vercel OIDC token. The public leaderboard pages include embedded rankings and are readable without auth.
- Imported skills may reference upstream skills that are not installed. Check cross-references and patch missing skill links or tool assumptions for this host.
- Auto-update: `scripts/update-skills.py` runs daily in the background from `scripts/opencode`. Manifest: `scripts/skills-sources.json`; state: `~/.local/state/opencode/skills-upstream.json`; log: `~/.local/state/opencode/skills-update.log`. It uses `git merge-file` against the previous upstream commit so local edits survive; conflicts keep the local file and are logged.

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

## Model catalog gateway

- scripts/opencode starts the local gateway and the agent. The service env in service.json sets OPENCODE_MODELS_URL to http://127.0.0.1:49375.
- scripts/models-network.py proxies the catalog request upstream without network-type restrictions; on upstream network failure it returns 502 and OpenCode falls back to cached or built-in data.
- update=auto controls application update checks separately from the catalog.
- If the gateway is not running, the catalog falls back. Do not remove OPENCODE_MODELS_URL without checking the launcher.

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

- scripts/config-check.sh: validates JSON, prints versions and paths, lists MCP and agent state, checks skill directories and frontmatter, and greps recent log errors. Read-only.
