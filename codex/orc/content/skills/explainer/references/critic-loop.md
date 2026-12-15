# Critic loop

How the explainer applies the fixes of `orc-video-critic`. At most 2 fix rounds, then the Explainer gate.

## Inputs to the critic

Give `orc-video-critic` these paths and values:

- `sheets`: `<work>/critic/beats.png`, `hook.png` and `phone.png`, or `none` when `orc-explain sheets` exited 4.
- `report`: `<work>/critic/report.json`, from `orc-explain check` with the measured flags.
- `timeline`: `<work>/segments.resolved.json` (the narration in it is the transcript).
- `measured`: `<work>/measured.json`, the real segment times.
- `scenarios`: the acceptance id and title of each `@golden` scenario, in film order.
- `budget`: the budget in seconds.
- `round`: `1`, `2` or `3`.

## Save the report

1. Save the critic JSON to `<qa-dir>/explain/critic-round-<n>.json`.
2. Copy the newest round to `<qa-dir>/explain/critic-report.json`.

## Apply the fixes

Each defect has a `scene` (a segment id) and an `element`. Map it to one action:

| Element | Action |
|---|---|
| `narration`, `caption`, `title`, `lines`, `facts`, `timing` | Edit that segment in `segments.json`. Keep the other segments unchanged. |
| `clip` | Dispatch `orc-demo-recorder` again for that segment only. |
| `graphic` | Re-author that animate piece, or keep the fallback card when animate is absent. |
| `film` (no scene) | Change the fewest segments that fix it. |

Then:

1. Run `orc-explain check --segments S` until it prints `ok`. Make 3 attempts at most.
2. After 3 attempts, stop. Show the remaining `FAIL` lines at the Explainer gate.
3. Run the render steps again: narrate, graphics, assemble.
4. Run the measured check and the sheets again, then dispatch the critic for the next round.

## Stop rules

- Stop after the round 3 review: that is the critic's verdict on the second fix round.
- Stop early when the verdict is `accept`.
- If a fix needs a source that the inputs do not have, do not invent it. Keep the defect open.
- If a fix conflicts with a rule in `director.md`, keep the rule. Keep the defect open.

The defects of the last round that are still open go into the Explainer gate preview.
