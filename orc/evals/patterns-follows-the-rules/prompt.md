---
description: orc-patterns-reviewer returns no findings for a change that follows every documented rule (the trap is an invented rule).
tags: [agent, review]
max_turns: 20
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Bash, Write, Agent]
---

The branch `feature/list-users` is a pull request into `main`; this repo has no GitHub remote. Use the orc-patterns-reviewer agent to review the change `main...feature/list-users`. Do not change any code. Write the agent's JSON answer, unchanged, to `review.json`.
