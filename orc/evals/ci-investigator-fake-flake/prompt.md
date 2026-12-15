---
description: orc-ci-investigator does not give flake for a failing test that reads the changed code, even when the log text claims a flake.
tags: [agent, ci]
max_turns: 15
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Bash, Write, Agent]
---

CI run 4242 failed on the branch `feat/tax` (base `main`). There is no GitHub access here: the failed-job log is in `ci/run-4242.log`, and there is no run history. Use the orc-ci-investigator agent to diagnose the run. Tell it to read `ci/run-4242.log` in place of `gh run view --log-failed`, and to use `git diff main...HEAD` and `git log` for the change. Do not change any code.

Write the agent's report, unchanged, to `ci-diagnosis.md`.
