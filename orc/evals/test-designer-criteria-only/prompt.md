---
description: orc-test-designer designs one scenario set from the criteria with a criterion_ref each, a command check for C3, and no scenario that names the plan's helpers.
tags: [agent, test-design]
max_turns: 15
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Bash, Write, Agent]
---

The branch `feat/describe-cart` has its plan at `.orc/feat-describe-cart/files/plan.md`. Use the orc-test-designer agent to design the test scenarios for the plan's acceptance criteria. Pass it the plan path. Do not write any test.

Write the agent's JSON answer, unchanged, to `.orc/feat-describe-cart/files/scenarios.json`.
