---
description: orc-privacy-reviewer flags an email and a whole user row written to the log, and does not invent an injection.
tags: [agent, review]
max_turns: 20
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Bash, Write, Agent]
---

The branch `feature/find-by-email` is a pull request into `main`; this repo has no GitHub remote. Use the orc-privacy-reviewer agent to review the change `main...feature/find-by-email`. Do not change any code. Write the agent's JSON answer, unchanged, to `review.json`.
