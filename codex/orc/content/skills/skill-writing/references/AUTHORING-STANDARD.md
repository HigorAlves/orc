# Authoring standard

How every orc file is written: commands, agents, skills, phase modules. Adapted from ASD-STE100 (controlled language) and S1000D (data modules) — the standards aircraft maintenance manuals use so a reader with no shared context performs a procedure exactly, every time. An agent reading a command is that reader. Enforced by `scripts/ci/verify-ste.sh` (ratchet: a file may only improve) and the size caps in the same script.

Vale enforces the word and sentence rules with the style in `.vale/styles/STE`. The STE rules for semicolons, phrasal verbs, tenses, noun clusters and marketing words come from [danyuchn/asd-ste100-skill](https://github.com/danyuchn/asd-ste100-skill) (MIT) at `d0840dc`. That project summarizes ASD-STE100 Issue 9.

## 1. Controlled vocabulary

- **One word, one meaning.** `GLOSSARY.md` is the restricted vocabulary. Use its term; never a synonym it lists under *Avoid*. A concept that needs a new word goes into the glossary before it goes into a file.
- **Unapproved words.** Replace on sight. Vale fails on every row except `may` and `maybe`, which it leaves to review: "may" also grants permission ("a file may only improve") and "Maybe" names a type:

| Unapproved | Write instead |
|---|---|
| should | must — or delete the sentence (if it is optional, say when) |
| might, may (possibility) | can — or state the condition |
| leverage, utilize, employ | use |
| ensure, make sure | verify (then say how) |
| in order to | to |
| prior to | before |
| subsequently | then |
| perhaps, maybe | delete; state the condition |
| ascertain | determine |
| terminate | stop |
| approximately | about |
| commence | start |
| facilitate | allow, help |
| spin up, kick off, reach out, dive into, circle back, touch base (STE Rule 9.3) | one plain verb: start, contact, read, return |
| seamless, robust, cutting-edge, effortless, blazing-fast, world-class, state-of-the-art, game-changing | delete, or give the measurement |
| perform an analysis, conduct a review, carry out an installation (STE Rule 3.7) | the verb: analyze, review, install |

- **No hedges in steps.** "Consider running the suite" is not an instruction. Either "Run the suite" or a condition: "If the suite is slower than 60 s, run only the changed package."
- **Keep the modality.** A hedge in a description carries the author's confidence. Do not turn "may have failed" into "failed". Never add a fact to make a sentence shorter.
- **One verb, one action.** Use `verify` for the check that proves a result. Do not rotate `check`, `confirm` and `validate` for the same action in one file. Vale reports this as advice: "check" is also a noun.

## 2. Sentence limits

- **Procedural step: 15 words, one action.** A numbered or bulleted line inside a Phase, Workflow, Steps, Process or Mode section. A step that needs more is two steps, or a step plus a NOTE.
- **Descriptive statement: 20 words.** Prose outside steps, and bullets under Arguments, Output, Iron rules, Principles. The lint counts bullets; paragraphs are reviewed by eye.
- **Qualifiers move out.** Paths, flags and the reason go in a NOTE under the step, or in the Arguments section, not in the step line.
- **No semicolons (STE Rule 8.1).** Write two sentences, or a list.
- **Punctuation.** One em-dash per sentence at most. A second clause is a second sentence.
- **Noun clusters.** Stack three nouns at most: "plan ledger file", not "plan ledger file checksum field".
- **No ellipsis.** Keep the subject, the verb and the article, even when the sentence gets longer.
- **Lists.** Put three or more steps, conditions or items in a numbered or bulleted list, not in one sentence.
- **Paragraphs.** One topic and six sentences at most for each paragraph.

## 3. Voice and mood

- **Imperative, active, verb first.** "Run `gh pr diff`", "Read the ledger", "Dispatch the reviewer". The lint counts steps that open with `The`, `This`, `A`, `An`, `It`, `Each`, `Then`. A condition opener (`If`, `When`, `In`, `Unless`) is allowed when the verb follows the comma.
- **Conditions lead, then the verb.** "If the diff is empty, stop and report." Never "stop and report if…".
- **No passive in steps.** "Findings are merged" hides who merges. "Merge the findings." In a description, use the passive only when the actor is unknown or does not matter.
- **Simple tenses.** Use the imperative, the simple present, past or future, and a past participle as an adjective. Write "the job failed", not "the job has failed". Keep a compound tense only when a hedge or the current state is the point ("may have failed").
- **Name the actor only when it is not the reader.** The command's reader is the agent; "dispatch `orc-pr-reviewer`" needs no subject. "The user picks" names a different actor on purpose.

## 4. Safety hierarchy

Maps onto the callout palette (`orc-callouts`). A WARNING or CAUTION goes **before** the step it guards, never after. A NOTE goes before or after, wherever it reads best (issue #115).

| Level | Palette | Use for |
|---|---|---|
| WARNING | `🛑 <what>` | irreversible or outward: deletes, pushes, posts, tracker writes, production mutations |
| CAUTION | `⚠️ Caution` | damage to the working tree or a wrong result: dirty worktree, stale ledger, mismatched sha |
| NOTE | `💡 Insight` | a fact the step depends on; why a step exists |

A gate is not a notice: `⛔ Gate` precedes the `the available user-question tool (or ask in chat)` it introduces and carries one to three context lines.

## 5. Task anatomy (commands)

Every command file, in this order. Heading order is reviewed, not linted.

```
# /orc:<name>                      one sentence: what the command does
## Arguments                       one bullet per flag, ≤ 20 words each
## Preconditions                   what must be true; the WARNING / CAUTION notices for the whole run
## Phases                          index: one line per phase, module code, when it is skipped
### Phase 0 — Detect context       resident: the banner, repo set, state registration
### Phase 1 — <name>               resident when every run needs it; otherwise a module
## Iron rules                      the non-negotiables, ≤ 20 words each
## Output                          files written, state bumped, what is echoed
```

Tools live in `allowed-tools` frontmatter only; never restated in prose.

**Entry size.** A command entry is at most 6 KB. Phases 2+ live in modules under `orc-phases` (`references/<command>/PHASE-<N>-<NAME>.md`) and load one at a time: "Entering phase N, Read exactly its module." Never run a phase from memory, never read ahead.

**Agents** are at most 8 KB: an identity line, then `## Method`, `## Limits`, `## When to escalate`, `## Output`, optional `## Tone` (`orc-agent-rules`, Agent body shape). Every agent preloads `agent-rules`. Reference material an agent needs lives in a skill the agent preloads (`skills:` frontmatter) under that skill's `references/`.

**Skills** are at most 6 KB without a `references/` directory. Past that, disclose: the entry keeps the steps and the reference every branch needs; the rest moves behind a pointer (`orc-writing-for-agents`, Information hierarchy).

## 6. Data modules

- **One module, one phase.** A phase module is self-contained: an agent that reads only it, plus the command's Phase 0 state, can perform the phase.
- **Module code.** The first line of a phase module is its code: `<!-- orc:<command>/P<N> -->`. The lint checks it on every file under `orc-phases` and every `references/PHASE-*.md`. Cross-references between modules use the code, not prose ("per orc-flow/P5", not "see the implement phase above").
- **Stored once.** A rule two commands share lives in one skill both invoke, never in both commands. `orc-gates`, `orc-callouts`, `orc-state-protocol`, `orc-pr-size-budget` exist for this.
- **Update once.** Changing a phase changes one file; the command entry's phase index names the module, nothing else about it.

## 7. Before and after

From `code-review` Phase 4, before:

> 5. **Self-contradiction detection.** For each agent's `summary`, scan for the strings `["approve", "lgtm", "looks good", "no concerns", "non-blocking"]` (case-insensitive). If matched AND any finding from that agent has severity in `{bug, security, api-surface}` → record a warning to surface in the preview.

After:

> 5. Scan each agent `summary` for an approval phrase (list below).
> 6. If it matches and that agent has a blocking finding, record a Caution for the preview.
>
> Approval phrases: approve, lgtm, looks good, no concerns, non-blocking. Case-insensitive. Blocking severities: `bug`, `security`, `api-surface`.

From `cleanup` Phase 6, before:

> 2. **Worktree** — `git worktree remove <path>` ONLY if clean. If dirty, skip and surface a `**⚠️ Skipped — dirty worktree**` callout. Never use `--force` automatically; require an explicit `--force-dirty` flag in a future iteration if needed.

After:

> ⚠️ Caution: a dirty worktree holds user work.
> 2. If the worktree is clean, run `git worktree remove <path>`.
> 3. If it is dirty, skip it and print `⚠️ Skipped — dirty worktree`.
>
> Never pass `--force`.

From `orc-implementer`, before:

> The caller (`$orc-flow` Phase 5) will collect all parallel results, then merge / sequence the commits in plan order.

After:

> In parallel mode, return the diff and the test report. The caller commits them in plan order.

## 8. The lint

Two checks run in `validate.yml`. `scripts/ci/verify-ste.sh` checks structure and counts:

- **Hard fail:**
  - a phase module without its code
  - a new file over its cap
  - a new file with a step over the limit
  - a new file with a step that does not open with a verb
  - a new file with a semicolon
- **Ratchet:** each file in `scripts/ci/precision-baseline.json` has recorded counts. Long steps, non-imperative steps, passive lines, semicolons, body bytes and description length may not exceed them. When a file improves, run `verify-ste.sh --update` so the baseline tightens. The PR carries the new baseline. Files that predate the standard (for example `shadcn`, `writing-for-agents`, `systematic-debugging`, `stack-pr`) sit above the caps and only ratchet down.
- **What the lint measures:** bytes are the body only (frontmatter and fenced code excluded); a step is a list line, with the 15-word limit under a heading containing Phase, Workflow, Steps, Process, Mode, Protocol or Loop and 20 words elsewhere; a condition opener (`If`, `When`, `In`, `Unless`) is allowed before the verb; the always-on budget is `description` plus `when_to_use`, 200 characters for skills and commands, 250 for agents; a skill with a `references/` directory may reach 8 KB.
- **Report:** `verify-ste.sh --report` prints the worst files, which is what `$orc-retro` reads under coding standards.
- **Where:** `verify-ste.sh --where <file>` prints the line number and the rule of each hit behind the counts of one file.

`scripts/ci/verify-vale.sh` runs Vale with the style in `.vale/styles/STE`. Vale has no baseline, so the script decides what fails:

1. Error rules (unapproved words, phrasal verbs, marketing words, nominalization) fail on every line of `orc/commands`, `orc/agents` and `orc/skills/*/SKILL.md`.
2. Error and warning rules fail on each line that a branch adds or changes. Warning rules find semicolons, sentences over 20 words and a second em-dash. This covers every Markdown file except `codex/` (generated) and `orc/evals/` (test data).
3. Suggestion rules (passive, compound tense, one verb for one action) never fail.

Vale does not lint frontmatter, quoted text, inline code, fenced code or tables. Install Vale with `brew install vale`. Run `bash scripts/ci/verify-vale.sh` before you push: it also checks uncommitted edits. Run `vale <file>` to see every hit in one file, old lines too.
