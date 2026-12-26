# Execution handoff

Disclosed from `orc:writing-plans`. Read after you save the plan outside `/orc:plan`: the execution choice and the skill or command for each option.

Inside `/orc:plan`, do not offer this choice. The plan gate (`orc:plan/P4`) comes next, and `--issues` runs `orc:to-issues` in `orc:plan/P5`.

## Execution choice

After you save the plan, offer the choice:

**"Plan saved to `.orc/<branch>/files/plan.md`. Three options:**

**1. `/orc:flow` (recommended)**: `orc-implementer` builds one slice per commit from the slice ledger. Slices in one `parallel_group` run in parallel.

**2. Inline**: build the slices in this session with `orc:executing-plans`, with a checkpoint between batches.

**3. Issues**: break the plan into tracker issues with `orc:to-issues`, one issue per slice.

**Which option?"**

## After the choice

- **`/orc:flow`**: install the ledger first (`orc-state slice init`, shape per `orc:state-protocol`). Phase 5 reads the ledger, not the prose.
- **Inline**: use `orc:executing-plans`. Build each slice test-first with `orc:tdd`.
- **Issues**: use `orc:to-issues`. Each issue carries the acceptance and `done_when` lines of its slice.
