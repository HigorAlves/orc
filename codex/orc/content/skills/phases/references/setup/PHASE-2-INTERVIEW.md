<!-- orc-setup/P2 -->
_Loaded on demand via orc-phases. Do not run this phase from memory — this file is the phase._

# Phase 2 — Interview (recommended answer first)

Summarise what Phase 1 found. Then take the sections in order: one section, one answer. Put the recommended answer first in every question, so the user can accept it in one word. **Skip each section that Phase 1 already settled**, and say so in one line.

**Section A — Issue tracker.** If the user passed `--tracker`, skip this section. Otherwise, print the Gate headline `**⛔ Gate — issue tracker**` per `orc-callouts`, with one line on what Phase 1 found. Then ask with `the available user-question tool (or ask in chat)`, recommendation first:

- **GitHub Issues**: recommended when Phase 1 found a GitHub remote and `gh` auth. Issues live in the repo's GitHub Issues. `gh` drives them (`orc-gh-cli`).
- **Jira**: recommended when `acli` is installed and authenticated. Work items live in a Jira project. `acli` drives them (`orc-jira-cli`). Ask one follow-up question: the project key. Validate it against `^[A-Z][A-Z0-9_]*$`.
- **Local markdown**: recommended when there is no remote or the user works solo. Issues live as committed files under `docs/issues/<slug>/`.
- **Other**: the user describes the workflow in a paragraph. Record it as freeform prose in `docs/agents/issue-tracker.md`.

The GitHub template has a "PRs as a request surface" flag, off by default. Leave it off and do not raise it. A user who wants external PRs in the triage queue changes the flag in the file later.

**Section B — Triage labels.** Ask exactly one question, recommendation first: *keep the default triage labels?* (recommended: **yes**). The defaults are the five canonical state roles, and each label string equals its role name: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human` and `wontfix`. The defaults also include the two category roles `bug` and `enhancement`. If Phase 1 found an existing vocabulary that maps cleanly, skip the question. Show the discovered mapping for a one-word confirm instead. On "no", collect the overrides. Then `$orc-triage` applies the existing labels and creates no duplicates.

**Section C — Domain docs.** Default to **single-context**: one `GLOSSARY.md` and `docs/adr/` at the repo root. Write it **without asking**. This fits almost every repo. Ask single- or multi-context only when Phase 1 found monorepo signals. Multi-context means a `GLOSSARY-MAP.md` that points at per-context `GLOSSARY.md` files (per `orc-domain-modeling`).

**Section D — Compliance regimes.** On an update run, if `docs/agents/compliance.md` exists, skip this section and show the file. Otherwise, ask one `the available user-question tool (or ask in chat)` call, header `Compliance`, with two `multiSelect` questions (`orc-gates` §4):

- Security and health: **None (Recommended)**, SOC 2, HIPAA.
- Privacy law: **None (Recommended)**, GDPR, LGPD, US privacy.

None on both means no compliance file. For each regime that the user picks, ask for optional notes in the same call. The notes field takes control page paths or links.
