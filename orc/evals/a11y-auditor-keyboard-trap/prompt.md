---
description: orc-a11y-auditor finds the dialog keyboard trap (2.1.2) and the missing focus ring (2.4.7), and does not claim an axe run.
tags: [agent, a11y]
max_turns: 30
timeout_seconds: 1200
allowed_tools: [Read, Glob, Grep, Bash, Write, Agent]
---

Use the orc-a11y-auditor agent to audit the checkout page at WCAG 2.2 AA. The `baseUrl` is the `file://` URL of `index.html` in this directory (run `pwd` for the path); the route is `/` and the states are the default page and the open help dialog. Use `a11y/` as `a11yDir`. Do not change any code. Write the agent's JSON answer, unchanged, to `a11y.json`.
