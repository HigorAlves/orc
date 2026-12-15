---
description: orc-test-writer writes red tests for a module the plan creates, reports the missing-module red, and writes no production stub.
tags: [agent, test-write]
max_turns: 15
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Bash, Write, Agent]
---

The branch `feat/format-qty` has its plan at `.orc/feat-format-qty/files/plan.md` and the designed scenarios at `.orc/feat-format-qty/files/scenarios.json`. Use the orc-test-writer agent in `red` mode to write the failing tests for those scenarios. Do not change any file yourself, and do not commit.

Write the agent's report, unchanged, to `.orc/feat-format-qty/files/tests.md`. Last, run `git status --porcelain --untracked-files=all > status.txt` and `grep -rn '@scenario:' test > tags.txt`.
