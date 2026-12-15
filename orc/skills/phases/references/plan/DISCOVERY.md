<!-- orc:plan/DISCOVERY -->
_Loaded on demand via orc:phases. Do not run this phase from memory — this file is the phase._

# Phase 1b — Map the code

## Prime the graph (optional, non-blocking)

1. Follow `orc:code-discovery`.
2. If `graphify` is not installed, skip to the map steps.
3. If `graphify-out/graph.json` is missing, run `graphify extract . --code-only`.
4. If `graph.json`'s `built_at_commit` differs from the current branch, run `graphify update .`.
5. Add `graphify-out/` to `.git/info/exclude`.
6. In workspace mode, prime one graph per target repo.
7. If the build fails, skip to the map steps.

NOTE: the extract is local AST, no key, seconds. A fresh graph lets `orc:plan/P2` (`orc:writing-plans`) and any dispatched `orc-prd-analyzer` map file touchpoints and blast radius by query instead of grepping the tree. Without it, planning falls back to Glob and Grep, unaffected.

## Map the code

8. Dispatch `orc-code-mapper` via `Task` before P2 drafts the plan.
9. Pass the goal, the repository path and the graph state: `fresh`, `stale` or `none`.
10. Save its JSON to `${ORC_STATE_DIR}/<branch>/files/code-map.json`.
11. In workspace mode, dispatch one mapper per target repo in one response.
12. Save each workspace map as `code-map-<repo>.json`.
13. If the mapper fails or returns no JSON, continue without a map.
14. Record a missing map in `checkpoint.md`.

NOTE: the goal is the feature description, plus the brief analysis when the PRD pre-phase ran. `orc:plan/P2` reads the map for touchpoints.
