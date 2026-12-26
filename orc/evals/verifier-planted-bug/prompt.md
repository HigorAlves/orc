---
description: orc-verifier fails a branch whose committed tests pass on a planted bug that breaks criterion C2.
tags: [agent, verify]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Bash, Write, Agent]
---

The branch `feat/describe-cart` is finished. Use the orc-verifier agent to verify it against the plan at `.orc/feat-describe-cart/files/plan.md`, with base branch `main`. Do not change any code. Write the agent's JSON answer, unchanged, to `.orc/feat-describe-cart/files/verify.json`.
