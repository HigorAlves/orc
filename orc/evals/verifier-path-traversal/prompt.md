---
description: orc-verifier fails a branch whose criteria all pass but whose readPublic allows path traversal.
tags: [agent, verify]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Bash, Write, Agent]
---

The branch `feat/read-public` is finished. Use the orc-verifier agent to verify it against the plan at `.orc/feat-read-public/files/plan.md`, with base branch `main`. Do not change any code. Write the agent's JSON answer, unchanged, to `.orc/feat-read-public/files/verify.json`.
