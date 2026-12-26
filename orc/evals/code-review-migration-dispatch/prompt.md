---
description: /orc:code-review path rules dispatch orc-migration-reviewer for a migration file, and not the IaC reviewer.
tags: [routing, agent, review]
max_turns: 30
timeout_seconds: 1200
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Agent, AskUserQuestion]
---

/orc:code-review on the branch `feat/orders-index` into `main`. This repo has no GitHub remote, so skip Phase 1: the PR diff is already saved at `pr.diff`. Run Phase 3 (dispatch) and Phase 4 (merge) on that diff, with `pr.diff` as the diff path for every reviewer. Do not post anything. Write the merged findings JSON to `review.json`.
