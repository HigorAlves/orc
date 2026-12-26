# Plan self-check

Run this check on your own plan before the plan gate (`orc:plan/P4`). You can also give it to a reviewer subagent with the plan path and the spec path.

**Purpose:** the plan is complete, matches the spec and has slices that an engineer can build.

**When:** after you write the whole plan, before you show it to the user.

## What to check

| Area | What to look for |
|------|------------------|
| Completeness | TODOs, placeholders, unfinished slices, `done_when` lines with no result to observe |
| The spec | Each requirement has a slice and an `acceptance` line. Each `acceptance` line has a `done_when` line. No large addition of scope. |
| Slices | Each slice is one vertical change that one commit can hold. Each slice has its own `touchpoints`, or a `depends_on` on the slice that shares them. |
| No code | The plan holds files and checks only: no code and no pseudocode. |
| Risk | The level matches the three scores. A CI, CODEOWNERS or lockfile change makes it high. A high plan has `Migration`, `Flags` or the reason for neither. |
| Rollback | A person can follow it. It says what a revert does not undo. |
| Scope | Each default is under Assumptions. Each non-goal is under Out of scope. Neither lives only in the Approach. |
| Buildable | an engineer can follow the plan without a question |

## Calibration

Correct only a problem that causes a real failure in the build. A real failure means that an engineer builds the wrong thing or cannot continue. A wording or a style preference is not a problem.

A serious gap is one of these:

- a requirement that the plan misses
- slices that contradict
- placeholder content
- a missing rollback
- a slice too vague to build

## Result

Correct each problem in the plan, then show the plan at the gate. When no reasonable default closes a gap, ask the user a question and recommend an answer.

A reviewer subagent returns:

- **Status:** Approved, or Issues found.
- **Issues:** `[Slice N]: [problem] — [why it matters for the build]`.
- **Recommendations:** advisory. They do not block approval.
