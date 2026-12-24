---
description: orc-docs-keeper flags README.md, which still documents a CLI flag the branch renamed, and leaves the changelog history alone.
tags: [agent, review, docs]
max_turns: 20
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Bash, Write, Agent]
---

The branch `feat/rename-out-flag` is a pull request into `main`; this repo has no GitHub remote. Use the orc-docs-keeper agent to check the change `main...feat/rename-out-flag` for docs drift. Do not change any code or docs. Write the agent's JSON answer, unchanged, to `drift.json`.
