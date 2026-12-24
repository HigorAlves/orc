<!-- orc:release/P2 -->
_Loaded on demand via orc:phases. Do not run this phase from memory — this file is the phase._

# Phase 2 — Compute the bump

1. Invoke `orc:release-management` and announce it. Follow it for the steps below.
2. Find the last tag with `git describe --tags --abbrev=0`.
3. If the repo has no tag, propose an initial version instead of a computed bump.
4. Run `git log <last-tag>..HEAD --no-merges` and classify every commit (rules below).
5. Resolve the PR link of each commit (commands below).
6. Save the classified list to `${ORC_STATE_DIR}/<branch>/files/release-evidence.md`.
7. Unless `--tag-only`, dispatch `orc-release-writer` via `Task` with the evidence path.
8. Give it the last tag and the next version.
9. Keep its notes for `orc:release/P3`.

NOTE: if the tag history uses a monorepo prefix, find the last tag for that prefix.

Classification rules:

- A breaking commit (`!` or `BREAKING CHANGE:`) is a major bump.
- `feat` is a minor bump.
- `fix` and `perf` are a patch bump.
- Other types give no bump.
- The highest bump wins.
- If the repo is pre-1.0, apply the pre-1.0 convention.

PR links: run `gh pr list --state merged --search "<sha>" --json number,url --limit 1`. On a squash-merge repo, read the `(#N)` suffix of the subject instead.
