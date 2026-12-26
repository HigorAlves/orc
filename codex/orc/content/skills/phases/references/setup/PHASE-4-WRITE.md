<!-- orc-setup/P4 -->
_Loaded on demand via orc-phases. Do not run this phase from memory — this file is the phase._

# Phase 4 — Write

1. Write the three `docs/agents/*.md` files.
2. If Section D picked a regime, also write `docs/agents/compliance.md`.
3. Pick the memory file. If `AGENTS.md` exists, edit it. Else, if `AGENTS.md` exists, edit it.
4. If **neither** exists, ask which one to create. Never pick silently.
5. If an `## Agent skills` block already exists, update it in place. Never append a duplicate.
6. Write the block that the `orc-setup/P3` preview showed. Do not touch the sections around it.

NOTE: never create one memory file when the other one already exists.

7. If the tracker is local markdown, go to step 12. Local markdown has no labels.
8. Diff the written vocabulary against `gh label list`, or the Jira project's labels via `acli`.
9. If no label is missing, say so and go to step 12.

> 🛑 Tracker write: steps 10–11 create labels on the tracker. This is a hard-outward Tracker gate per `orc-gates` §1. `--auto` never skips it.

10. Print `**📋 Preview — tracker writes**`. List each `gh label create <name> --description <role>` verbatim.
11. Ask with `the available user-question tool (or ask in chat)`. On yes, run exactly the previewed commands.

NOTE: for Jira, list the `acli` equivalent of each command. After step 11, `$orc-triage` can apply labels and does not fail on a missing one.

12. Close with `**➡️ Next**`. Name the surfaces that this run unlocked: `$orc-triage`, `$orc-wayfinder`, `orc-to-issues`, `orc-to-prd`.

NOTE: the user can edit `docs/agents/*.md` directly later.
