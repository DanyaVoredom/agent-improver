---
name: Browser Automation
description: Drive Chromium through Playwright MCP, Chrome DevTools MCP or a raw CDP endpoint; headless setup, selectors, evidence, cleanup and safety
---

# Browser Automation

Use for web UI automation, form flows, authenticated sessions, console and network inspection, screenshots and performance traces.

## Environment

Verified on 2026-12-15:

- Chromium 156.0.8078.114 at /usr/bin/chromium.
- Playwright 1.66.0 CLI is installed globally. Its bundled Chromium for Testing 160.0.8195.19 is in /root/.cache/ms-playwright/chromium-1259; the headless shell is alongside it.
- This phone host has no DISPLAY and no Xvfb. Use headless Chromium here. A headed browser requires a desktop or X forwarding.
- MCP servers playwright and chrome-devtools are installed and disabled by default.
- playwright MCP command uses --executable-path /usr/bin/chromium --no-sandbox --headless --isolated.
- chrome-devtools MCP command uses --headless --isolated --executablePath /usr/bin/chromium --chromeArg=--no-sandbox --chromeArg=--disable-dev-shm-usage.
- Both MCPs launch their own isolated browser instance. Neither is configured for a CDP endpoint or the user's profile.
- One browser MCP at a time. Chromium plus the agent can exhaust the phone RAM.

## Choose a mode

- Playwright MCP: fastest for navigation, clicking, filling fields, accessibility snapshots and repeatable flows.
- chrome-devtools MCP: console, network, DOM, performance traces and Lighthouse-style analysis.
- Raw CDP: when an MCP is not needed, or the task needs a persistent profile over port 9222. Use scripts/chrome-cdp.sh.

Do not enable both MCPs together. Enable the needed server in /mcps, use it, then disable it.

## CDP launcher

    scripts/chrome-cdp.sh start [port]
    scripts/chrome-cdp.sh status [port]
    scripts/chrome-cdp.sh stop [port]

Defaults: port 9222, profile /tmp/opencode/chrome-cdp-9222, headless mode. Set HEADFUL=1 to start with a display. The script writes a pidfile and log into the profile directory and never touches a normal user profile.

Verify by hand:

    curl -fsS http://127.0.0.1:9222/json/version
    curl -fsS http://127.0.0.1:9222/json/list

The CDP port has full browser control. Keep it on loopback, do not expose it to the LAN, and stop the browser when finished.

To point an MCP at an existing CDP endpoint, add the endpoint argument to that MCP command in the config, for example --cdp-endpoint http://127.0.0.1:9222 for Playwright. Config changes reload live. Do not assume this is already configured.

## Workflow

1. Confirm the target URL, the account state and whether login is required.
2. Start the browser or enable the chosen MCP.
3. Navigate and read the accessibility tree or DOM before clicking.
4. Prefer role, label, text and test-id selectors over absolute CSS paths and coordinates.
5. For forms, fill fields, submit, then verify URL, status and visible confirmation text.
6. Capture console errors and failed network requests before and after the action.
7. Take a screenshot only as supporting evidence, not as the primary selector source.
8. Stop the browser and disable the MCP when done.

## Evidence

Record:

- URL, title, timestamp and browser version.
- Exact selector and action.
- Resulting URL, HTTP status and visible text.
- Console errors, failed requests and response status codes.
- Screenshot path under /tmp/opencode/browser/ or the artifact directory.
- Whether the session used a fresh profile or an existing authenticated profile.

Never print cookies, tokens, passwords, session storage or authorization headers. If a secret appears in a screenshot or DOM dump, redact it before writing the report.

## Safety

- Read-only exploration is the default.
- Destructive, financial, account-changing or publishing actions need an explicit request.
- Do not bypass authentication or paywalls unless the task explicitly targets an account the user controls.
- Isolated profiles are disposable. Do not delete a real user profile directory.

## Helper script

- scripts/chrome-cdp.sh start|status|stop [port]: headless Chromium with a dedicated profile, pidfile, log and /json/version verification.
