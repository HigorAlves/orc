<!-- orc:code-review/P4 -->
_Loaded on demand (orc:phases protocol). Do not run this phase from memory — this file is the phase._

# Phase 4 — Merge and compute the event

1. Merge the `orc-compliance-reviewer` outputs per `orc:compliance-review` Merge protocol.
2. Concatenate the `findings` arrays from every agent.
3. If two findings share path, line and issue, keep one with the higher severity.
4. Compare `orc-second-opinion` with the other reviewers; record each disagreement for P6.
5. Sort by severity priority, then path, then line.
6. Unless `--include-nits`, drop every `nit` finding.
7. Drop any finding whose `path` is not in the diff.
8. Drop any finding with `confidence` below 0.8, except a `question` finding.
9. Scan each agent `summary` for an approval phrase.
10. If it matches and that agent has a blocking finding, record a Caution for P6.
11. Compute the event with the rule below.
12. Write findings and event to `${ORC_STATE_DIR}/<branch>/files/review-findings.json` with `headSha` and `generatedAt`.
13. In multi-PR mode, tag each finding `[repo:<name>]` and compute one event per PR.

Severity priority: `bug`, `security`, `api-surface`, then `test`, then `suggestion`, `question`, then `nit`.

Disagreements: another reviewer's finding on a line in `orc-second-opinion`'s `cleared[]`. Or both flag one line with different severities: keep the higher one. A disagreement never drops a finding.

Approval phrases: approve, lgtm, looks good, no concerns, non-blocking. Case-insensitive. Blocking severities: `bug`, `security`, `api-surface`.

Event rule (`orc:review-contract`):

```
if no findings or every severity == nit:          APPROVE
elif any severity in {bug, security, api-surface}: REQUEST_CHANGES
elif any severity == test and not --soft-tests:    REQUEST_CHANGES
else:                                              COMMENT
```

NOTE: the findings file is what `/orc:resume` re-enters from. A matching `headSha` means no re-dispatch; a mismatch offers reuse or re-review.
