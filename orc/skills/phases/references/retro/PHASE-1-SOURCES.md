<!-- orc:retro/P1 -->
_Loaded on demand via orc:phases. Do not run this phase from memory — this file is the phase._

# Phase 1 — Primary sources

Read the session itself, never a summary of it. Sources in order of signal:

1. Read the session files under `${ORC_STATE_DIR}/<branch>/files/` (list below).
2. Run `orc-state usage summary` for per-agent tokens and wall time, costliest first.
3. Run `git log --no-merges <base>..HEAD` for the branch.
4. Read the current conversation, or `--transcript <path>` when given.
5. Read the repo's own guardrails (list below).
6. If no session state exists, say so and work from the conversation and git log.
7. Gather the signals below. Print each signal that fired, with its source.

Session files:

- `checkpoint.md` — phases, digest.
- `progress.md` — the slice-by-slice history.
- `slices.json` — which slices went red more than once, which escalated.
- `diagnosis.md`, `qa/steps.md`, `review-findings.json`.

Git log evidence: commit count, fixups, reverts, "retry" subjects.

Guardrails: the `lint`, `check` and `test` scripts in `package.json` or the build tool; the pre-commit config; the CI workflows.

NOTE: read the guardrails before proposing a check. A check that exists but sits unwired or silently broken is the finding, not a reinvention.

## Signals

Machine-readable signals from the state files and git. Each one that fires is evidence for a P2 category.

| Signal | Source | Points to |
|---|---|---|
| Slice iterations | `slices.json`: `retries` above 0 | the plan or the tests misled the implementer |
| Slice escalations | `slices.json`: `status: "escalated"`, and its `note` | a gap that triage or the plan could settle with a default |
| LOC overrun | `slices.json`: `actualLoc` more than 2× `estLoc` | a missing rule for slice size |
| Test-change requests | a `DISAGREE` or an escalation that cites a locked test | the test-design conventions are incomplete |
| CI drift | `ci-diagnosis.md`: a `Verdict:` or Class cell `environment-drift` | a local check is missing |
| Fix-up commits | `git log`: commit count against slice count, plus `fixup!`, revert and "retry" subjects | slices that did not close in one commit |
| Unplanned files | `git log --name-only` against the plan's touchpoints | the plan missed a file |

```bash
jq -c '.slices[] | select((.retries // 0) > 0 or .status == "escalated") | {id, status, retries, note}' F/slices.json
jq -c '.slices[] | select((.estLoc // 0) > 0 and (.actualLoc // 0) > 2 * .estLoc) | {id, estLoc, actualLoc}' F/slices.json
grep -E '^Verdict:|^\|' F/ci-diagnosis.md | grep 'environment-drift'
git log --no-merges --oneline <base>..HEAD | grep -ciE 'fixup!|revert|retry'
```

NOTE: `F` is `${ORC_STATE_DIR}/<branch>/files`. One signal is an incident. The same signal twice is a pattern.
