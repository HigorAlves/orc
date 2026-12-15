# Plan document template

Disclosed from `orc:writing-plans`. Read when you write `.orc/<branch>/files/plan.md`: the header, the risk rubric, the sections and the slice fields.

## Plan document

Every plan uses this shape. The plan holds no code and no pseudocode.

```markdown
# [Feature name] plan

> For agentic workers: `/orc:flow` Phase 5 builds this plan with `orc-implementer`, one slice per commit, from the `slices.json` ledger. Each slice is built test-first (`orc:tdd`).

**Goal:** [one sentence: what this builds]

**Approach:** [two or three sentences: where the change goes and why. No code.]

**Risk:** [low | medium | high] — blast radius [1-3] × reversibility [1-3] × data sensitivity [1-3] = [product]

**Rollback:** [a paragraph that a person can follow to undo the change. Say what a revert does not undo.]

**Migration:** [only when the change moves data or changes a schema: how, and in what order]

**Flags:** [only when the change ships behind a flag: the flag names]

## Assumptions
- [each gap that you filled with a default; the implementer and QA read this list]

## Out of scope
- [what a reader can expect that this change does not do]

## Slices

### Slice 1 — [title, specific enough to be a commit subject]
- est_loc: 120
- touchpoints: src/routes/export.ts (new), test/export.test.ts (new)
- parallel_group: 1
- depends_on: []
- acceptance:
  - POST /export returns 202 and a Location header
- done_when:
  - `pnpm vitest test/export.test.ts` passes, with a test that asserts the 202 and the Location header

[One or two sentences: what the slice changes. No code.]
```

In workspace mode, also add the sections from `orc:plan/P2` and a `repo:` line on each slice.

## Risk rubric

Score each factor from 1 to 3. Multiply the three. The level is low up to 4, medium up to 11, high from 12.

| Factor | 1 | 2 | 3 |
|---|---|---|---|
| Blast radius | one module and its tests | several modules, or one shared module | a subsystem, a contract that others implement, or infrastructure |
| Reversibility | a revert restores everything | a revert plus a manual step | data or external state that a revert does not undo |
| Data sensitivity | no user data and no secrets | internal records | credentials, payments, personal data |

What the level changes:

- **Low:** the normal rules. The rollback can be "revert the commits".
- **Medium:** one behaviour per slice. The rollback names each manual step.
- **High:** keep each slice small. Put a schema or data change in its own slice, before the code that reads it.
- **High:** write `Migration` or `Flags`. If neither applies, give the reason under Assumptions.
- A slice that changes CI, CODEOWNERS or a lockfile makes the plan high risk.

## Rollback

Write the steps that undo the change, in order. Then name what a revert does not undo:

- rows that a migration wrote or deleted;
- external state: a queue, a bucket, a third-party record, a webhook;
- messages already sent: email, notifications, events that other services consumed.

If a revert undoes everything, say so in one sentence.

## Slice header fields

- **`touchpoints`**: the files that this slice owns, as paths from the repository root. Mark a file that the slice creates with `(new)`. Confirm each file with the graph (`graphify affected`) or Grep. Do not guess. These files are the file-ownership boundary of the implementer.
- **`parallel_group`**: two slices share a group only when no `depends_on` edge connects them and their touchpoints do not overlap. Groups run in ascending order. Slices in one group can run as parallel implementer dispatches. If you have a doubt, give the slice its own group.
- **`depends_on`**: the ids of the earlier slices that this slice needs. Name a slice only when this slice cannot be built and tested without it. It sets the group order.
- **`acceptance`**: two to five testable criteria, each a command to run or a behaviour to observe. Never "works correctly". They are the contract of the implementer and the rubric of QA.
- **`done_when`**: one to five lines that a check can fail. Each line names a test or a command and its expected result. Each `acceptance` line has a `done_when` line that proves it.
- **`est_loc`**: see [LOC-BUDGET.md](LOC-BUDGET.md).
- **`ships_as_stack`**: optional. Set `true` when the slice must ship as a stacked PR group.
- **`repo`**: workspace mode only. The repository that owns the slice.

A plan that changes only documentation has no test. Each of its `done_when` lines names what a reader checks in the files or the diff.
