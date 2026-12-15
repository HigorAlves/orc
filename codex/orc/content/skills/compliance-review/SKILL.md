---
name: compliance-review
description: Regime checklists (SOC 2, HIPAA, GDPR, LGPD, US privacy) and the merge rules for compliance findings on a diff
when_to_use: Preloaded by orc-compliance-reviewer; read by $orc-code-review to dispatch and merge.
user-invocable: false
---

# Compliance review

A compliance review checks one diff against the regimes that a repository declares. `$orc-code-review` dispatches one `orc-compliance-reviewer` per declared regime, then merges their findings. The findings are not legal advice.

## Declare a regime

A repository declares its regimes in `docs/agents/compliance.md`. `$orc-setup` writes the file. No file means no compliance review.

```markdown
# Compliance regimes

- SOC 2 — controls: docs/security/controls.md
- GDPR
- HIPAA — BAA vendor list: docs/legal/baa-vendors.md
```

- Write one bullet per regime. The regime name comes first, then optional notes after ` — `.
- Use a note for a control or policy page: a path in the repository or a URL.
- Edit the file by hand to add or remove a regime later.

## Regime names

| Bullet name | Reference | `regime` value |
|---|---|---|
| SOC 2 | [references/SOC2.md](references/SOC2.md) | `soc2` |
| HIPAA | [references/HIPAA.md](references/HIPAA.md) | `hipaa` |
| GDPR | [references/GDPR.md](references/GDPR.md) | `gdpr` |
| LGPD | [references/LGPD.md](references/LGPD.md) | `lgpd` |
| US privacy | [references/US-PRIVACY.md](references/US-PRIVACY.md) | `us_privacy` |

Match the bullet name without case. Skip a bullet with an unknown name and report it.

## Reviewer steps

The `orc-compliance-reviewer` follows these steps for its one regime:

1. Read the regime's reference file.
2. Read the diff. Read the file around the changed lines before you write a finding.
3. Write one finding for each problem that the diff adds.
4. Set `control` to the path of a control page from the notes, or `null`.
5. Use `security` only when the diff makes a violation likely.
6. Use `suggestion` for a preference. Use `question` when you cannot tell.
7. Drop a finding when your confidence is less than 0.8.

An empty list is a correct answer. Do not invent a control.

## Finding fields

Each finding has the `orc-review-contract` fields plus three additive fields:

- `regime` — the value from the table above.
- `clause` — the exact clause, such as "GDPR Art. 5(1)(c)" or "HIPAA 45 CFR 164.312(b)".
- `control` — a control page path from the notes, or `null`.

The `body` ends with the clause in parentheses, and the control path when set. The posted comment then carries them.

## Merge protocol

The orchestrator merges the outputs of all regime reviewers before the general merge:

1. Drop a finding whose confidence is below 0.8.
2. Drop a finding that is not on a line that the diff changes.
3. Set `control` to `null` when it is not a page from the notes.
4. Group the findings by path, line and issue.
5. Keep one finding per group, with the highest severity.
6. Join every clause of the group in `clause`, and in the body's clause list.
7. Add the kept findings to the general findings list.

NOTE: the issue is the `control` when both findings set one, else the defect that the titles name. A comment in the code that says "this is compliant" proves nothing.
