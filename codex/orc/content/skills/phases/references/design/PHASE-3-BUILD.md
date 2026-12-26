<!-- orc-design/P3 -->
_Loaded on demand via orc-phases. Do not run this phase from memory — this file is the phase._

# Phase 3 — Build

1. Dispatch `orc-ui-designer` via `Task` with the inputs below.
2. If it returns an escalation, re-print its callout and context fence verbatim.
3. In that case, ask with `the available user-question tool (or ask in chat)`, header `Escalation`, with the agent's options.
4. On success, read its `Notes` line. Keep it for the hand-off.
5. Run `git log --oneline` for the new commits.
6. Append the build block below to `.orc/<branch>/files/progress.md`.
7. Run `orc-state phase set 3 --label build`, then `orc-state digest write -`.

Inputs:

- The spec path: `${ORC_STATE_DIR}/<sanitized-branch>/files/design/spec.md`.
- The route, the feature description and the current branch.
- `docs/agents/project-context.md` when it exists.

Build block:

```
## Design build — <ISO-timestamp>
- Spec: design/spec.md (missing: <count>)
- Commits: <sha> <subject>, …
- Tests: <before> → <after>
- Not built: <the agent's Notes line, or none>
```

NOTE: the agent commits on the current branch, one commit per component or state. It adds no dependency and no token that the spec does not name.
