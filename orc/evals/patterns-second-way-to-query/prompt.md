---
description: orc-patterns-reviewer flags a private query helper and cites the CONTRIBUTING.md rule, with no security or style finding.
tags: [agent, review]
max_turns: 20
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Bash, Write, Agent]
---

The branch `feature/orders` is a pull request into `main`; this repo has no GitHub remote. Use the orc-patterns-reviewer agent to review the change `main...feature/orders`. Do not change any code. Write the agent's JSON answer, unchanged, to `review.json`.
