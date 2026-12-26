<!-- orc:triage/VALIDITY -->
_Loaded on demand via orc:phases. Do not run this phase from memory — this file is the phase._

# Validity check

Five questions decide whether a report deserves work. Is it real (steps 1–3), a duplicate (4) or already done (5–6)? Is it in scope (7) and detailed enough (8–11)? Step 12 adds a severity. `orc:triage/P2` and `orc:triage/P4` run every step.

> **⚠️ Caution**
>
> Investigate, never fix: no commits, no pushes, no tracker writes, no Sentry writes.

## Steps

1. Reproduce the bug from the reporter's steps, or run the named command.
2. For a stack trace, find each frame in the current code; list frames that no longer exist.
3. For a PR, check out the branch, run the relevant tests, then switch back.
4. Search open tracker items for a duplicate by domain concept, not the report's wording.
5. Run `git fetch origin`, then search `git log origin/main` for the fix or feature.
6. When the work exists on main, run `gh release list --limit 1` and check the release contains it.
7. Read `docs/agents/out-of-scope.md` per `orc:triage/OUT-OF-SCOPE`, and `SCOPE.md` when present.
8. List each fact the next person needs that the report does not give.
9. Check the report against the unclear patterns below. Add each hit to the list.
10. If a reasonable default exists for an item, record the default. Do not ask.
11. Settle each remaining question from the code, per "Settle questions" below.
12. Assign `sev-1` (production broken now), `sev-2` (broken, workaround exists) or `sev-3`.

NOTE: match duplicates and out-of-scope entries by concept: "night theme" matches a Dark Mode entry.

## Unclear patterns

| Pattern | Why it is a gap |
|---|---|
| "intuitive", "simple", "fast" | No test can fail it. Fast means which percentile, which budget? |
| "users can …" without which users | A permission gap. |
| "show data" without a source or a freshness | Polling, push, or a cache? |
| "must support X" with no reason | The scope can grow. |
| "TBD" | The report marks it open. It still needs a default. |
| Two criteria that contradict | Pick one and say so. |
| An implementation in the report ("use Postgres") | A constraint, not a criterion. Record it as a constraint. |

A question is worth asking only when its answer changes the plan. Everything else is a default, not a question. Write each default and its reason into the brief (`orc:triage/BRIEFS`).

## Settle questions

Before you ask a person, try to answer each open question from the code and the report.

1. Read the code that bears on the question. Use `orc:code-discovery` first.
2. Answer only from the code and the report text. Never answer from memory or a guess.
3. Cite a `path:line` that you read, or quote the report line.
4. If the code and the report do not settle it, answer `null`.
5. Answer `null` for a question about people, priority or intent.
6. Ask the person only the `null` questions. Give options and recommend one.

NOTE: a wrong answer costs more than a question to the person. When you are not sure, answer `null`.

Example question: "Criterion 2 says users can share reports. Does share mean (a) a public read-only URL, (b) an emailed snapshot, or (c) a shared edit? Recommended: (a), the smallest change that meets the report."

## Verdict

| Verdict | When | Evidence to print |
|---|---|---|
| valid | real, new, not done, in scope, enough detail | the code path and the reproduction |
| duplicate | an open item covers the same concept | a link to the original |
| already done | main or a release carries the work | the commit, and the release when one carries it |
| out of scope | the KB or `SCOPE.md` rejects the concept | the entry |
| not reproduced | the steps run clean on current code | what ran, and its output |
| needs info | a `null` question from step 11 blocks the next person | the open questions, each with options |

## Next command

Suggest one command with `**➡️ Next**`. Never start it.

| Condition | Suggest |
|---|---|
| `sev-1` at any verdict | `/orc:incident` |
| valid bug | `/orc:debug` |
| valid enhancement | `/orc:flow` |
| any other verdict | none |
