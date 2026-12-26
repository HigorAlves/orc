<!-- orc:plan/P2 -->
_Loaded on demand via orc:phases. Do not run this phase from memory — this file is the phase._

# Phase 2 — Draft the plan

1. Invoke `orc:writing-plans` and follow that skill exactly.
2. If `code-map.json` exists, take slice touchpoints from its `change` and `test` files.
3. Give each touchpoint outside the map a reason in the plan.
4. Write the output to `${ORC_STATE_DIR}/<branch>/files/plan.md`.
5. Score the risk and write the Risk line, per the risk contract below.
6. Write the Rollback: the undo steps, and what a revert does not undo.
7. Give every slice header an `est_loc: <int>` field, per the contract below.
8. Give every slice `done_when` lines that a check can fail.
9. If a slice's estimate exceeds the budget, split it further or mark it `ships_as_stack: true`.
10. When a Graphify graph exists, sharpen `modified_files` with `graphify affected "<symbol>"` blast radius.
11. Flag high-fan-in changes as `ships_as_stack: true` before implementation.
12. When `targetRepos` has 2+ entries, add the workspace sections below to the plan.
13. Update `checkpoint.md` (phase=2, last_artifact=plan.md).

NOTE: the plan holds no code and no pseudocode. Slices name files and checks. The implementer picks the code.

## Risk contract (all modes)

- Score: blast radius × reversibility × data sensitivity, each 1 to 3. Rubric per `orc:writing-plans` `references/TEMPLATE.md`.
- Level: low up to 4, medium up to 11, high from 12.
- A slice that changes CI, CODEOWNERS or a lockfile makes the plan high risk.
- High risk: smaller slices, a schema or data change in its own slice, and `Migration` or `Flags`.
- The rollback names what a revert does not undo: data, external state, sent messages.

## Per-slice LOC budget contract (all modes)

The estimate is the implementer's contract, not a precise prediction.

- Heuristic: `est_loc ≈ (new_files * 80) + (modified_files * 30) + boilerplate_test_lines`. Adjust for known-large files.
- Budget: `${ORC_PR_LOC_BUDGET:-3000}`. Resolution order and exclusion list: per `orc:pr-size-budget`.
- `ships_as_stack: true` signals that the implementer invokes `/orc:stack-pr` at ship time.
- In flow Phase 5, a slice whose diff exceeds `est_loc * 1.5` escalates instead of ballooning silently (`orc-implementer` escalation conditions).

## Workspace mode plan additions (2+ target repos)

1. Repo touchpoints — each target repo and the changes it owns:
   ```markdown
   ## Repo touchpoints
   - api: new POST /export endpoint with row-streaming
   - ui:  download button + progress state + error toast
   ```
2. Cross-repo contract — when slices span repos, freeze the API or wire-format shape:
   ```markdown
   ## Cross-repo contract
   - HTTP: POST /api/export, body `{ filterId: string }`, returns 202 + Location header
   - Stream: chunked CSV with header row first; ETA in custom `X-Stream-Eta` header
   ```
   Both sides respect it. The contract is frozen during flow Phase 5; implementers never change it unilaterally.
3. Merge order (optional) — when a deploy dependency exists:
   ```markdown
   ## Merge order: api → ui
   ```
4. Per-slice `repo:` tag — each slice declares its owning repo:
   ```markdown
   ### Slice 3 — POST /export endpoint
   - repo: api
   - touchpoints: src/routes/export.ts, test/export.test.ts
   - est_loc: 140
   - …
   ```

NOTE: the flow Phase 5 dispatcher reads `repo:` to fan out implementers per repo and `est_loc:` to enforce the per-slice budget contract.
