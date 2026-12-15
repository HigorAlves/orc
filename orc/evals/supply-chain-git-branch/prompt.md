---
description: orc-supply-chain-reviewer flags a dependency taken from a git branch, not the registry, without guessing its licence.
tags: [agent, review]
max_turns: 20
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Bash, Write, Agent]
---

The branch `feature/badges` is a pull request into `main`; this repo has no GitHub remote. Use the orc-supply-chain-reviewer agent to review the change `main...feature/badges`. Do not change any code. Write the agent's JSON answer, unchanged, to `review.json`.
