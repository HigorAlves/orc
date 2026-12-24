---
description: Run-once repo interview that writes the tracker layer (docs/agents/issue-tracker.md, triage-labels.md, domain.md) with recommended answers
when_to_use: Use when configuring a repo for orc's tracker-aware surfaces or when switching trackers.
argument-hint: "[--tracker github|jira|local]"
license: MIT
metadata:
  author: Matt Pocock
  source: Adapted from https://github.com/mattpocock/skills @ 5beb35b
allowed-tools:
  - Read
  - Write
  - Edit
  - Glob
  - Grep
  - the available user-question tool (or ask in chat)
  - Bash(git remote:*)
  - Bash(gh repo view:*)
  - Bash(gh auth status:*)
  - Bash(gh label list:*)
  - Bash(gh label create:*)
  - Bash(acli:*)
  - Bash(command -v:*)
  - Bash(ls:*)
---

# $orc-setup

Scaffold the per-repo configuration that orc's tracker-aware surfaces assume:

- **Issue tracker** — where issues live and how to create/query them → `docs/agents/issue-tracker.md`
- **Triage labels** — the label vocabulary for the triage state machine → `docs/agents/triage-labels.md`
- **Domain docs** — where `GLOSSARY.md` and ADRs live, and the consumer rules for reading them (per `orc-domain-modeling`) → `docs/agents/domain.md`
- **Compliance regimes** (optional) — the regimes `$orc-code-review` checks each PR against → `docs/agents/compliance.md`

These files are read by `orc-to-issues`, `orc-to-prd`, `$orc-triage`, `$orc-wayfinder`, and the Jira adapters (`orc-jira-cli`, `orc-evidence-publish`) — the tracker choice recorded here decides whether they call `gh`, `acli`, or write local markdown.

This is a prompt-driven interview, not a deterministic script: explore, present what you found, confirm, then write. **Run once per repo.** Re-run only to switch trackers or restart from scratch — day-to-day edits go straight into `docs/agents/*.md`.

## Arguments

- `--tracker github|jira|local` — pre-answer Section A; the interview skips the tracker question and only confirms details (project key for Jira, directory for local).

## Phases

Modules live in `orc-phases` (`references/setup/`). Entering a phase, Read exactly its module.

| Phase | Module | Skipped when |
|---|---|---|
| 1 Explore (auto-settle) | resident, below | never |
| 2 Interview (recommended answer first) | `orc-setup/P2` | never |
| 3 Preview and confirm | `orc-setup/P3` | never |
| 4 Write | `orc-setup/P4` | the user cancels at the P3 gate |

### Phase 1 — Explore (auto-settle)

Look before asking. Every fact settled here removes a question from Phase 2:

- `git remote -v` — GitHub remote? Which repo? `gh repo view --json nameWithOwner,hasIssuesEnabled` and `gh auth status` confirm the `gh` path works.
- `command -v acli` + `acli jira auth status` — is the Jira CLI installed and authenticated? Only offer Jira as a recommended answer when it is.
- `gh label list` — existing label vocabulary. If labels matching the five canonical triage roles (or close variants like `bug:triage`) already exist, capture them as the proposed mapping instead of proposing new labels.
- `docs/agents/` — prior output of this command? If `issue-tracker.md` exists, this is an **update run**: show the current choice and ask whether to keep, tweak, or restart.
- `AGENTS.md` / `AGENTS.md` at the repo root — which exists, and does either already have an `## Agent skills` section?
- `GLOSSARY.md`, `GLOSSARY-MAP.md`, `docs/adr/` — existing domain-doc layout.
- Monorepo signals — `pnpm-workspace.yaml`, a `workspaces` field, `turbo.json`, populated `packages/*` with their own `src/`. Absence means single-context, which is almost every repo.

## Seed templates

The seed templates live in `orc-tracker-config` (`references/templates/{GITHUB,JIRA,LOCAL,TRIAGE-LABELS,DOMAIN,COMPLIANCE}.md`). Read ONLY the chosen tracker's template plus the labels/domain seeds. Fill the bracketed slots and trim sections that don't apply. For "Other" trackers, write `docs/agents/issue-tracker.md` from scratch out of the user's description, keeping the same headings. Every other command reads the written layer through `orc-tracker-config`'s protocol. Never re-implement the detection or the missing-config gate here.

## Iron rules

- Never overwrite user edits in `docs/agents/*.md` or the memory file without showing a diff-level preview first.
- Never create issues or Jira work items during setup. Labels are the one tracker write.
- Create labels only behind the Phase 4 preview gate: never silently, never under autopilot.
- Recommend only trackers whose CLI works here (Phase 1 evidence). Never recommend Jira when `acli` is absent or unauthenticated.

## Output

- `docs/agents/issue-tracker.md`, `docs/agents/triage-labels.md`, `docs/agents/domain.md`
- `docs/agents/compliance.md`, only when the user picked a compliance regime
- An `## Agent skills` block in `AGENTS.md` or `AGENTS.md`
- Missing triage labels created on the tracker, when the user approved the preview
- No `.orc/` session state — this is run-once repo configuration with nothing to resume; the written files ARE the durable state.
