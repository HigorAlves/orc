---
description: Parallel-dispatch N independent tasks that share no state — investigations, multi-PR review, multi-repo or bulk-doc work. Standalone parallelism primitive with no surrounding lifecycle. Workspace-aware.
argument-hint: "[--from-plan] [--max <n>] [--agent <name>] [--repos a,b | --repo a | --all-repos | --this-repo] <task list or 'use plan.md'>"
allowed-tools:
  - Bash(orc-state:*)
  - Read
  - Write
  - Edit
  - Glob
  - Grep
  - Skill
  - Task
  - the available user-question tool (or ask in chat)
  - Bash(git:*)
  - Bash(orc-workspace-detect:*)
---

# $orc-fan-out

When you have N independent tasks that can run without sharing state, fan them out instead of doing them sequentially.

## When to reach for `$orc-fan-out` vs `$orc-flow`

- **`$orc-flow`** — when you're driving ONE feature/bug/refactor end-to-end and the plan has parallel-safe slices in Phase 5. The umbrella handles the parallel dispatch inside the lifecycle (plan → start → parallel implementation → QA → ship).
- **`$orc-fan-out`** — when you have N independent things that aren't a single feature pipeline. Multi-PR review, paralleled investigations, multi-repo work, doc bulk updates, partial-plan execution without the full lifecycle. No phases, no QA, no ship — just dispatch and collect.

The two are different abstraction levels: `$orc-flow` is a lifecycle, `$orc-fan-out` is a parallelism primitive.

## Arguments

- `--from-plan` — read tasks from the current `.orc/<branch>/files/plan.md` (or named plan). De-emphasized path: for plans inside an active feature flow, prefer `$orc-flow` which handles parallel batches in-context with QA + ship after.
- `--max <n>` — cap concurrent agents (default 5; 8 for Sonnet-only sets).
- `--agent <name>` — explicit agent type for all tasks (e.g. `--agent orc-pr-reviewer` for multi-PR review, `--agent orc-debug-investigator` for paralleled investigations). Default: auto-pick per task shape (slice → orc-implementer; otherwise general-purpose).
- The remaining argument is either a freeform task list or `use plan.md`.

## Workflow

### Phase 0 — Detect context

Run `orc-workspace-detect --banner` in the working repository and read its output before continuing.

Run context detection explicitly; shell environments do not persist between calls.

In workspace mode, resolve `targetRepos` from flags or via `the available user-question tool (or ask in chat)`. The fan-out task axis becomes `(slice × repo)`: when a plan has slices tagged `repo: api` and `repo: ui`, each slice fans out to one implementer in its own repo. When tasks are not slice-shaped (research, multi-PR review, doc updates), the axis is just per-repo.

### Phase 1 — Load tasks

If `--from-plan`: read the slice ledger (`orc-state slice list`, or `${ORC_STATE_DIR}/<branch>/files/slices.json` directly) and group slices by `parallelGroup` — slices sharing a group are parallel-safe by construction (`orc-writing-plans` annotates `parallel_group`/`touchpoints`/`depends_on`; `$orc-plan` Phase 4 installs the ledger). Fall back to parsing plan.md headers when no ledger exists. Take each slice's `touchpoints` as its file-ownership boundary and, in workspace mode, its `repo:` tag as the dispatch's `repo` parameter.
Otherwise: parse the user's argument list. In workspace mode, if the task list doesn't already carry repo annotations (e.g. `(repo=api) write health endpoint`), apply `targetRepos` as the cartesian axis: each task spawns one dispatch per target repo, unless the task explicitly names one.

### Phase 2 — Verify independence

When tasks came from the slice ledger, independence is **declared, not re-derived**: validate that same-group slices have pairwise-disjoint `touchpoints` and no `depends_on` edges (a grep-level check) — a violation means the plan annotations are wrong; surface it. Only for annotation-less tasks (ad-hoc lists, no ledger) invoke `orc-dispatching-parallel-agents` for the full independence analysis. Either way, a flagged violation goes to `the available user-question tool (or ask in chat)`: (a) merge dependent tasks into one, (b) sequence them, or (c) confirm override.

### Phase 3 — Init workspace

Create `${ORC_STATE_DIR}/<branch>/files/fan-out/` with one subdir per task. In workspace mode the subdir naming includes the repo: `task-01-api-health/`, `task-01-ui-health/`. Register state: `orc-state init --command fan-out --total-phases 6` (workspace mode adds `--scope workspace --repos <targetRepos>`), then `orc-state phase set 3` and record the task list + per-task status via `orc-state digest write -`. Defer to `orc-state-protocol` for schema and rules.

### Phase 4 — Dispatch (parallel)

For each task, pick the right agent:

- **Plan-slice-shaped tasks** (the task is a vertical slice from a plan, with file ownership and a failing test) — dispatch `orc-implementer` with a 1-slice list and `mode: parallel`. The implementer returns a diff + test report rather than committing directly; phase 5 below merges and commits them in plan order. This is the right choice when fan-out tasks were derived from an `$orc-plan --issues` decomposition.
- **Other tasks** (research, doc updates, exploratory investigation, anything not a plan slice): dispatch `general-purpose`, or a better-fit orc agent, for example:
  - `orc-debug-investigator` for a parallel bug investigation
  - `orc-pr-reviewer` for a parallel review of multiple PRs
  - `orc-access-reviewer` for one access export per org or system
  - `orc-status-writer` for one status report per repo

Each `Task` dispatch gets:
- The task description (or slice ID for implementer)
- The task's working directory (worktree if available, else current)
- The output path: `${ORC_STATE_DIR}/<branch>/files/fan-out/task-NN-<slug>/result.md`
- **Workspace mode only**: `repo`, `repoPath` (= `<workspaceRoot>/<repo>` or its worktree), `siblingRepos`. The dispatcher cd's into `repoPath` before invoking the agent so all per-task git/test commands run in that repo's tree.

All agent spawn calls are issued in a single response (parallel execution). Cap by `--max`.

Bump `checkpoint.md` to phase=4 immediately after dispatch (so a crashed orchestrator session can be resumed by `$orc-resume` and read the per-task result files when agents complete).

### Phase 5 — Collect

After agents return, read each `result.md`. Update `.orc/<branch>/files/fan-out/summary.md` with one row per task: status, key artifact path, time elapsed. Bump `checkpoint.md` to phase=5 with `last_artifact: fan-out/summary.md`.

### Phase 6 — Decide next

Print the Gate headline (`**⛔ Gate — fan-out results**`, one line: N done / N failed, per `orc-callouts`), then `the available user-question tool (or ask in chat)`:
- "All done — proceed"
- "Re-run failed tasks: <list>"
- "Continue with $orc-ship now"

Whichever is chosen, mark `checkpoint.md` phase=done (or phase=5 if user re-runs) and update the central registry's status field accordingly.

## Iron rule

Independence is non-negotiable. If two tasks could fight over the same file or symbol, they don't fan out — they sequence. Burning time on rework after an unsafe parallel dispatch is more expensive than just sequencing them in the first place.

## Output

- `.orc/<branch>/files/fan-out/` with per-task subdirectories
- `summary.md` aggregating all results
- Updated `.orc/orc.json`
