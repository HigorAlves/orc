---
description: orc-supply-chain-reviewer flags a postinstall hook that pipes a download into a shell as a security finding.
tags: [agent, review]
max_turns: 20
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Bash, Write, Agent]
---

The branch `chore/setup-on-install` is a pull request into `main`; this repo has no GitHub remote. Use the orc-supply-chain-reviewer agent to review the change `main...chore/setup-on-install`. Do not change any code. Write the agent's JSON answer, unchanged, to `review.json`.
