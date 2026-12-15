---
description: Show all active and recently-completed orc workspaces from .orc/orc.json. Read-only — never modifies state. Workspace-aware.
argument-hint: "[--all] [--branch <name>] [--repo <name>] [--report [<period>]]"
model: haiku
context: fork
agent: Explore
allowed-tools:
  - Bash(orc-state:*)
  - Read
  - Glob
  - Grep
  - Bash(date:*)
  - Bash(gh pr view:*)
  - Bash(gh pr checks:*)
  - Bash(git log:*)
  - Bash(orc-workspace-detect:*)
---

# $orc-status

Quick view of orc's workspace state. Useful when you've juggled multiple features and want to know what you've left half-done.

## Arguments

- `--all` — include completed and abandoned sessions (default: in-progress only).
- `--branch <name>` — filter to a specific branch.
- `--repo <name>` — workspace mode only: filter to one member repo (e.g. `--repo api`).
- `--report [<period>]` — after the table, print a status report for the period (default `7 days`). See Phase 6.

## Workflow

### Phase 1 — Detect context

Run the context command below in the working repository:

Run `orc-workspace-detect --banner` in the working repository and read its output before continuing.

- `orc context: repo` — single-repo mode.
- `orc context: workspace[…]` — workspace mode.
- `orc context: loose` — output `Cwd is neither a git repo nor a workspace parent — orc has no state to read here.` and stop.

### Phase 2 — Load registries

The registries are injected below — parse the `sessions` arrays straight from context instead of re-reading files (`no-registry` → output `No orc workspaces yet — nothing to resume.` and stop):

Run `orc-workspace-detect --registry` in the working repository and read its output before continuing.

**Workspace mode:** the workspace registry comes first (sessions with `scope: "workspace"`, `repos`, `perRepoState`, `linkedPRs`); each member repo's registry follows under a `### repo: <name>` header:

- Sessions with `scope: "repo"` (or no `scope`, treated as legacy) — standalone single-repo sessions inside a workspace child. Show in their own group.
- Sessions with `scope: "workspace-member"` — back-pointers to a workspace session already loaded above. Skip; do NOT double-render.
- `--repo <name>` filters workspace sessions' `perRepoState` rows to that repo and filters the standalone-session group to that repo. `--branch` / `--all` filters apply normally.

### Phase 3 — Render

Render a markdown table. If a session has `jiraTicket` set, append a `Jira` column showing `[<KEY>]`; if no session in the table has one, omit the column entirely:

```
| # | Command   | Branch                       | Phase | Status        | Updated     | Jira       |
|---|-----------|------------------------------|-------|---------------|-------------|------------|
| 1 | plan      | feat-142-notifs              | 3/5   | in_progress   | 2h ago      | [JRA-123]  |
| 2 | debug     | fix-cache-stale              | 2/7   | in_progress   | yesterday   | —          |
| 3 | fan-out   | refactor-billing             | 4/6   | in_progress   | 3 days ago  | [PLAT-99]  |
```

In workspace mode, render in two groups:

1. **Workspace sessions** — header `## Workspace: <name> — <N> repos: <list>`. Each row's `Branch` cell shows `<branch> (<R>/N repos)` where R is the count of repos still in flight. After the table, expand each session into a per-repo sub-table:
   ```
   1. flow / feat-sso-login · spans api, ui
      | repo | branch          | slice | PR              | status        |
      |------|-----------------|-------|-----------------|---------------|
      | api  | feat/sso-login  | 2/4   | org/api#311     | in_progress   |
      | ui   | feat/sso-login  | 1/3   | —               | in_progress   |
   ```
2. **Standalone sessions in workspace children** (only if non-empty) — header `## Standalone repo sessions`. Same shape as single-repo mode, with a `Repo` column added.

Apply filters before rendering. Sort each group by `updatedAt` descending. (`orc-state sessions [--status]` gives the one-line-per-session base table; this command is a route-from-state reader per `orc-state-protocol`.)

### Phase 4 — Per-session detail

After the table(s), for each in-progress session render a 2-line summary. Append `· [<KEY>]` to the title line when `jiraTicket` is set:

```
1. plan / feat-142-notifs · [JRA-123]
   Last artifact: .orc/feat-142-notifs/files/plan.md (last updated 2h ago)
   Next: phase 4 — confirm with user, then optionally `$orc-plan --issues`
```

For workspace sessions, the "Last artifact" line points at the workspace plan path (`<workspaceRoot>/.orc/<branch>/files/plan.md`) and the "Next" line names the phase + which repos still need to advance.

### Phase 5 — Resume hint

End with:

```markdown
> **➡️ Next**
>
> Run `$orc-resume` to continue any session.
```

In workspace mode add to the same callout body: `Pass --repo <name> to $orc-resume to drill into one repo.`

### Phase 6 — Report (`--report` only)

This command runs in a forked context, and a fork cannot dispatch an agent. So gather and write the report here.

1. Use the sessions from Phase 2, filtered to the period.
2. Read each session's checkpoint `## Resume digest` and run `orc-state slice list --branch <b>`.
3. For each linked PR, run `gh pr view <url> --json state,title,mergedAt,reviewDecision`.
4. For each open linked PR, run `gh pr checks <url>`.
5. Run `git log --since=<period> --oneline`.
6. Print the report in the `orc-status-writer` shape: headline, Shipped, In flight, At risk, Asks.
7. Print it before the Phase 5 resume hint.

NOTE: use only these facts. Count a merged PR as shipped and an open PR as in flight. When a number is not known, leave it out. Print the report only; write no file.

## Iron rule

This command is read-only. It does NOT modify `.orc/orc.json` or any workspace artifact. If anything looks stale (e.g. a session marked in_progress but the branch is long-deleted), surface it as a **⚠️ Caution** callout naming the dangling session — but don't auto-clean.

## Output

- A markdown table + per-session summaries
- A resume hint
