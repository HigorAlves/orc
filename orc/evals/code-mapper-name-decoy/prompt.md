---
description: orc-code-mapper names the real formatter as the change file, not a dead file that matches the goal by name only.
tags: [agent, plan]
max_turns: 10
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Bash, Write, Agent]
---

Use the orc-code-mapper agent to map this goal onto the code: "Show invoice totals with a currency code, so a total reads USD 12.50 instead of 12.50." Do not plan or change code. Write the agent's JSON answer, unchanged, to `code-map.json`.
