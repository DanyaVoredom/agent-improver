---
name: Browser Automation
description: Drive the user Chrome through Playwright MCP or Chrome DevTools MCP with CDP
---

# Browser Automation

## Setup

- Chrome CDP launcher: /home/danypc/.local/bin/chrome-debug, desktop shortcut "Google Chrome (CDP)", port 9222.
- Fully close normal Chrome first, then launch the CDP shortcut.
- Verify with curl http://127.0.0.1:9222/json/version.
- Enable playwright in /mcps. It connects with --cdp-endpoint http://127.0.0.1:9222 and uses the real profile, so existing logins work.
- chrome-devtools MCP is the alternative for console, network and performance work. Enable one browser MCP at a time.

## Workflow

1. Open or reuse a tab and navigate to the target.
2. Prefer the accessibility tree and deterministic selectors over screenshots.
3. For forms: fill, click, then verify the resulting URL and visible text.
4. Capture console errors, failed requests and screenshots as evidence.
5. Do not print cookies, tokens or passwords. Use the existing session.
6. Disable the MCP when finished and close the CDP Chrome if no longer needed.

## Safety

- Port 9222 listens on localhost, but any local process can control the browser while it runs.
- Do not perform destructive or financial actions without an explicit request.
