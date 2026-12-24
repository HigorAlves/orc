---
description: Cut a semver release for the current repo — bump computed from conventional commits, evidence preview, tag + GitHub release
when_to_use: Use when releasing a version, tagging, or publishing release notes.
argument-hint: "[--dry-run] [--tag-only]"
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
  - Bash(git status:*)
  - Bash(git log:*)
  - Bash(git tag:*)
  - Bash(git describe:*)
  - Bash(git push origin:*)
  - Bash(git branch --show-current:*)
  - Bash(gh pr list:*)
  - Bash(gh release create:*)
  - Bash(gh release view:*)
  - Bash(jq:*)
  - Bash(npm:*)
  - Bash(pnpm:*)
  - Bash(yarn:*)
  - Bash(go:*)
  - Bash(cargo:*)
  - Bash(pytest:*)
  - Bash(orc-workspace-detect:*)
---

# $orc-release

Cut a release from the commit history: verify the tree is releasable, compute the semver bump from conventional commits since the last tag, show the evidence, gate, then tag + `gh release create`. Doctrine lives in `orc-release-management` — invoke it (announce it) before Phase 2.

## Not for orc itself

**Do not run this command in orc's own repository.** orc releases via the dual-tag process documented in `docs/contributing.md`: plugin releases use `orc--v*` tags (manifest bump in `orc/.claude-plugin/plugin.json`, tag in the last PR of a release train), and CLI releases use plain `v*` tags that trigger the goreleaser workflow (`.github/workflows/release-cli.yml`) — with a guard job that rejects cross-namespace tags. A generic single-tag release here would either misfire the CLI workflow or ship a plugin nobody can install. If the current repo is orc, stop and point the user at `docs/contributing.md`.

## Arguments

- `--dry-run` — stop after the preview: compute the bump, render the evidence, write nothing, tag nothing.
- `--tag-only` — skip the changelog and GitHub release; just create + push the annotated tag.

## Phases

Modules live in `orc-phases` (`references/release/`). Entering a phase, Read exactly its module.

| Phase | Module | Skipped when |
|---|---|---|
| 0 Detect context | resident, below | never |
| 1 Preflight: clean tree + green suite | resident, below | never |
| 2 Compute the bump | `orc-release/P2` | never |
| 3 Preview + gate | `orc-release/P3` | never |
| 4 Changelog | `orc-release/P4` | `--tag-only`, or `--dry-run` (it stops in P3) |
| 5 Tag + publish | `orc-release/P5` | `--dry-run` (it stops in P3) |

### Phase 0 — Detect context

Run `orc-workspace-detect --banner` in the working repository and read its output before continuing.

Run context detection explicitly; shell environments do not persist between calls. This command is single-repo: in workspace mode, ask which repo to release via `the available user-question tool (or ask in chat)` and operate inside it. If the repo is orc itself (remote or directory name matches), stop per "Not for orc itself".

### Phase 1 — Preflight: clean tree + green suite

Hard rule from `orc-release-management` — never release from a dirty tree or red suite.

1. `git status --porcelain` — must be empty. Untracked files count as dirty.
2. Detect and run the project's test command (`package.json` scripts, `Makefile`, `go test ./...`, `cargo test`, `pytest` — whatever the repo actually uses). Read the output; per `orc-verification-before-completion`, no green claim without evidence.
3. Confirm the current branch is the release branch (normally the default branch). Releasing from a feature branch is almost always a mistake — surface and confirm before continuing.

On any failure, print the danger callout and stop:

```markdown
> **🛑 Cannot release**
>
> <dirty tree: N modified/untracked files | test suite failed: summary>. Fix, commit, and re-run — there is no override.
```

4. Register state: `orc-state init --command release --total-phases 5`. Defer to `orc-state-protocol` for schema and rules; checkpoint each phase (`orc-state phase set <n>` + `orc-state digest write -`) so `$orc-resume` can continue an interrupted run.

## Iron rules

- Never release from a dirty tree or red suite — no override flag exists.
- The computed bump is always confirmed (or overridden) by the user at the Phase 3 gate — never applied silently.
- Annotated tags only; never move or delete a pushed tag.
- Never create `CHANGELOG.md` without explicit consent.
- Never run in orc's own repo — see "Not for orc itself".

## Output

- `${ORC_STATE_DIR}/<branch>/files/release-evidence.md` — classified commit list
- `${ORC_STATE_DIR}/<branch>/files/release-notes.md` — the published notes
- Annotated tag pushed; GitHub release URL echoed (unless `--dry-run` / `--tag-only`)
- Session entry in `.orc/orc.json` set to done

## Resume

If interrupted between phases, `$orc-resume` reads the checkpoint and continues from the next pending phase — Phase 1 preflight re-runs regardless (the tree may have changed since).
