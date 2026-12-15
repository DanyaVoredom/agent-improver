---
name: Cloudflare Operations
description: Query and change Cloudflare through the remote Cloudflare MCP server with OAuth; inventory, DNS, Workers, R2, rules, verification and safe rollback
---

# Cloudflare Operations

Use for Cloudflare account, zone, DNS, Workers, R2, cache, WAF, rules and analytics tasks.

## Setup

- Remote MCP server cloudflare, URL https://mcp.cloudflare.com/mcp, protocol 2026-07-28, pool true.
- Disabled by default in the global config. Enable it in /mcps for the task and disable it afterward.
- Remote servers use OAuth. If the server status is needs authentication, sign in through /mcps and select cloudflare. Do not run the interactive auth command through a shell tool; its link can be hidden.
- Verify status with:

      opencode mcp list

  The cloudflare line must be enabled and connected before any tool call.

- The server exposes a large tool catalog. Load only the tools needed for the task; do not assume a tool name without checking the catalog.

## Workflow

1. Identify the credential and account: run the whoami or account listing tool first, then list zones and select one zone id.
2. Discover before writing: read the current DNS records, Workers, R2 buckets, rules, settings and analytics for the exact account and zone.
3. For a change, state the exact account id, zone id, resource id, current value and expected new value before calling the write tool.
4. Apply one change at a time. Do not batch unrelated changes.
5. Read the resource back after the change and compare before and after values.
6. If the result is wrong, apply the inverse change immediately and record what happened.

## Guardrails

- Read-only exploration is the default.
- DNS changes, cache purge, Worker deploys, R2 deletes, firewall rule changes or account settings need an explicit request from the user or parent agent.
- Never delete a zone, bucket, Worker or DNS record without a confirmed target and a rollback value.
- A cache purge is global for the selected zone or URL set. Confirm the exact URLs or tags first.
- Worker deploys need the target script name, environment and compatibility date. Keep the previous version available for rollback.
- Do not change billing, plans, members or API tokens unless the task explicitly asks and the account is confirmed.

## Report

Write in Russian to ./analysis/cloudflare-<task>.md or the artifact directory. Include:

- Account id, zone id and resource ids.
- Tool names and arguments used.
- Before and after values for every change.
- Verification output and timestamp.
- Rollback command or value and any open question.

Never print OAuth tokens, cookies, API keys or authorization headers. Redact account email addresses unless they are required evidence.

## Cleanup

- Disable cloudflare in /mcps when the task is finished.
- Leave no temporary DNS records, Workers, buckets or rules behind unless the task created them intentionally.
