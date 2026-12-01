---
name: Cloudflare Operations
description: Query and change Cloudflare through the Cloudflare MCP server with OAuth
---

# Cloudflare Operations

## Setup

- MCP server cloudflare is disabled by default. Enable it in /mcps for a Cloudflare task.
- URL is https://mcp.cloudflare.com/mcp with protocol 2026-07-28 and pool true.
- OAuth is already configured. If status shows needs authentication, sign in through /mcps.
- The server exposes a large tool catalog, about 3053 tools. Enable it only for the task and disable it afterward.

## Workflow

1. Identify the credential with whoami or the account listing tools.
2. Discover before writing: zones, DNS records, Workers, R2, rules and account settings.
3. For a change, state the exact account, zone, resource and expected effect. Wait for an explicit request if the parent did not ask for the change.
4. Read the resource back after the change and compare before and after values.

## Report

- Include account id, zone id, resource ids, tool names, before and after values.
- Never print tokens, cookies or other secrets.

## Safety

- Read-only by default.
- No delete, purge, DNS change or deploy without an explicit request.
