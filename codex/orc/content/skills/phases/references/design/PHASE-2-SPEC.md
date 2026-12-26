<!-- orc-design/P2 -->
_Loaded on demand via orc-phases. Do not run this phase from memory — this file is the phase._

# Phase 2 — Spec, then the spec gate

## Dispatch

1. Read `design/intake.json`.
2. Dispatch `orc-design-spec-writer` via `Task` with the inputs below.
3. Parse its JSON answer. If it does not parse, re-dispatch once with the parse error.
4. Write `design/spec.md` with the layout below, stamped with `headSha` and `generatedAt`.

Inputs:

- `sourceKind`, and the paths in `files` and `screens` from the intake.
- The brief text, the route and the feature description.
- Values that the user gave at an earlier spec gate, each with source `user`.

Spec layout:

```markdown
# Design spec — <screen or route>
headSha: <sha> · generatedAt: <ISO> · source: <kind> <ref>

## Missing (<count>)
1. <what> — <kind> — <note>

## Spec
<the agent JSON, unchanged, in a json fence>
```

NOTE: the agent writes nothing. This command owns `spec.md`. Persist it before the gate (`orc-state-protocol`, persistence rule).

## Gate

5. Print the Gate headline `**⛔ Gate — design spec**` with the frame and missing counts.
6. Ask with `the available user-question tool (or ask in chat)`, header `Spec`, the three options below.
7. On "Fill missing values", parse the notes into values with source `user`.
8. Then return to step 2 with those values.
9. On "Stop with the spec", go to `orc-design/P5`.

Options (`orc-gates` §3):

- `Build from this spec (Recommended)`: its `preview` is the Missing list, then a frame and token table.
- `Fill missing values`: the user writes `<n>: <value>` per line in the notes.
- `Stop with the spec`: keep `spec.md` and build nothing.

Autopilot (`orc-gates` §6):

- `guided`: if `missing` is empty, auto-advance. Else ask.
- `full`: advance, and carry `missing` into the hand-off.

NOTE: the build leaves each missing value at the component default. The gate shows the full list, so the build fills no value in silence.

10. Run `orc-state phase set 2 --label spec`, then `orc-state digest write -`.
