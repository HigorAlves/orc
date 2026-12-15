---
name: writing-plans
description: Cut a spec into vertical slices that an engineer with no context can build — files, done_when checks, est_loc, dependencies, a risk score and a rollback. No code in the plan.
when_to_use: Use when you have a spec or requirements for a multi-step task, before touching code.
license: MIT
metadata:
  author: Jesse Vincent
  source: Derived from https://github.com/obra/superpowers
---

# Writing Plans

## Overview

Write the plan for an engineer who knows nothing of this codebase and does not know good test design well. For each slice, give the files to change, what to test and how to show that the slice is done.

The plan names files and checks. It holds no code and no pseudocode: `orc-implementer` picks the shape of the code and builds each slice test-first (`orc-tdd`).

Save the plan to `.orc/<branch>/files/plan.md`. `$orc-plan` Phase 2 and `$orc-flow` Phase 3 call this skill. Read [TEMPLATE.md](references/TEMPLATE.md) before you write the file.

## Scope

If the spec covers several independent subsystems, plan the one that the spec is about. Write the split under Assumptions and suggest one plan for each other subsystem. Each plan gives working, testable software on its own.

## Files

Before you cut the slices, list the files that the change creates or changes, and what each file is for. In an existing codebase, follow `orc-code-discovery`: when a Graphify graph exists, `graphify query` and `graphify path` show the modules that a change touches. Otherwise use Glob and Grep.

- Give each file one clear purpose. Prefer small, focused files to large files that do too much.
- Keep files that change together in the same place. Split by purpose, not by technical layer.
- Follow the patterns of the codebase. You can plan a split of a file that is too large.

## Slices

- Make each slice one vertical change that one commit can hold: a test, the code, one behaviour.
- Do not plan a horizontal layer. Make slice 1 the thinnest end-to-end path that proves the approach.
- List the files of the slice in `touchpoints`. Confirm each file with the graph or Grep.
- Write in `done_when` the lines that a check can fail: a test or command and its result.
- Set `depends_on` only when the slice cannot be built and tested without the other slice.
- Write what the slice changes in one or two sentences. Do not write code.

## LOC budget

Each slice produces a diff small enough to review in one sitting. Target **≤ `${ORC_PR_LOC_BUDGET:-3000}` LOC per task** (additions plus deletions, tests included, after exclusions). Defer to `orc-pr-size-budget` for the exclusion list and the resolution order.

Give every slice an honest `est_loc: <int>`. Read [LOC-BUDGET.md](references/LOC-BUDGET.md) for the formula, the Graphify blast-radius refinement and the **1.5× budget** signal (split further, or mark `ships_as_stack: true`).

## Risk and rollback

Score the plan before you cut the slices. Risk = blast radius × reversibility × data sensitivity, each 1 to 3. The product sets the level: low up to 4, medium up to 11, high from 12.

- Plan for that level. If the code shows a higher risk, raise the level and say why under Assumptions.
- Treat a slice that changes CI, CODEOWNERS or a lockfile as high risk.
- At high risk, keep each slice small and write `Migration` or `Flags`. If neither applies, give the reason under Assumptions.
- Write a rollback that a person can follow. Say what a revert does not undo: data, external state, sent messages.

The rubric for each score and the header lines are in [TEMPLATE.md](references/TEMPLATE.md).

## Assumptions and out of scope

- Write each gap that you filled with a default under **Assumptions**. The implementer and QA read it.
- Write each non-goal under **Out of scope**. The person at the plan gate reads it.
- If the implementer must not do something, write it under Assumptions too.

## No placeholders

Each slice holds the real content that an engineer needs. These are plan failures:

- "TBD", "TODO", "implement later" or "fill in details".
- "Add error handling", "add validation" or "handle edge cases".
- "Write tests for the above", with no behaviour and no place where the test checks it.
- "Same as slice 2": repeat the content, because the engineer can read the slices out of order.
- A `done_when` line with no result to observe, such as "works correctly".
- A type, function or method that no slice adds and that the code does not have.

## Self-review

After you write the whole plan, run the checklist in [plan-document-reviewer-prompt.md](plan-document-reviewer-prompt.md). In short:

1. **Spec coverage**: for each requirement, find the slice that builds it and the `done_when` line that proves it.
2. **Placeholders**: search the plan for the patterns above and correct them.
3. **Names**: a later slice uses the names that an earlier slice adds. `clearLayers()` then `clearFullLayers()` is a defect.
4. **Risk**: the level matches the three scores, and the rollback says what a revert does not undo.

Correct each problem in place. If a requirement has no slice, add the slice.

## Execution handoff

Inside `$orc-plan`, the plan gate comes next. Standalone, read [HANDOFF.md](references/HANDOFF.md) for the execution choice.
