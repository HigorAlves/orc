---
name: explainer
description: "Build the narrated what-was-made walkthrough for a QA packet: sourced script, timeline check, demo recorder, animate graphics, kokoro voice, orc-explain assemble, critic"
when_to_use: Use from /orc:explain and the flow explainer gate. Not for QA itself.
---

# Explainer

**Announce at start:** "I'm using the explainer skill to build the narrated walkthrough."

Inputs: `<qa-dir>` with `qa-manifest.json`, the session's `plan.md` (optional), the target **name** + optional `--base-url` override for the demo pass (resolved inline per `orc:qa-targets`; never the resolved JSON), settings `explainer_style` (`CLAUDE_PLUGIN_OPTION_EXPLAINER_STYLE`, default `isometric`) and `explainer_voice` (`CLAUDE_PLUGIN_OPTION_EXPLAINER_VOICE`, default `af_heart`). Budget: 90 seconds.

Paths: `S` = `<qa-dir>/explain/segments.json`, `W` = `<qa-dir>/explain`, `O` = `<qa-dir>/explainer-<branch>.mp4`.

## 1. Toolchain
`orc-explain setup` (first run: npm install kokoro-js into the user cache; model downloads on first narration). `command -v ffmpeg` missing ⇒ stop with one line, no explainer. animate missing ⇒ say `graphic segments will be plain title cards` and continue.

## 2. Script → `segments.json`
Schema: `references/segments-schema.md`. Director rules: `references/director.md`. Read both before you write.

Sources, in order: the plan's slice titles + acceptance (what was built), the manifest's acceptance rows (what was proven), `git log --format=%s <base>..HEAD` (what changed). **Never the raw diff** — the script describes behaviour, not code. Shape: `s01` graphic (feature title + 2–3 lines), one clip segment per golden scenario (caption = the first `AC` title that scenario proves; narration = one sentence of what the viewer sees), `sNN` graphic outcome (criteria passed/total, notable skips). `style` from setting, `voice` from setting.

1. List each claim in `facts[]` with its source. Cite the fact ids in each segment.
2. Write `{shown|spoken}` where the screen and the voice name an identifier differently.
3. Give each segment `start` and `end`; estimate clip lengths until step 3 below.
4. Run `orc-explain check --segments S`. Fix each `FAIL` line, then run it again.

## 3. Demo footage (`orc-demo-recorder`)
If `<qa-dir>/demo/` lacks the `source` of a clip segment, dispatch `orc-demo-recorder` via `Task`.

NOTE: inputs: `qaDir`, `repoPath`, the Playwright dir (`orc-playwright detect`), the target name + override, and each missing clip segment (`id`, `source`, scenario title, planned seconds).

1. If it escalates, stop and print its escalation block. Make no explainer.
2. If a segment is in its `failed` list, drop that segment and name it in the gate.
3. Set each clip segment's length to the recorded `seconds`. Shift the later segments.
4. Run `orc-explain check --segments S` again until it prints `ok`. Make 3 attempts at most.
5. After 3 attempts, stop. Show the remaining `FAIL` lines at the Explainer gate (§6).

## 4. Render
Rendering is local work. The Explainer gate (§6) comes after the critic, before any delivery.

1. `orc-explain narrate --segments S --work W`.
2. **Scene authoring** (only when animate is installed; otherwise skip, fallback cards apply). Run `orc-explain graphics --segments S --work W` once to create `<work>/pieces/<id>/` (`piece.json`, `brief.md`, the example's `src/`). Then, for each graphic segment, author `src/scenes.js` (and the `TIMELINE` in `src/head.html`) from that piece's `brief.md`, following animate's `craft.md` and the chosen style's `STYLE.md` + `kit.js` under `<animate skill root>/styles/<style>/`. One card-like scene per piece: the headline, then the lines, 16:9, timed to the narration length (`ffprobe -v error -show_entries format=duration -of csv=p=0 <work>/narration/<id>.wav`).
3. `ORC_ANIMATE_RENDER=1 orc-explain graphics --segments S --work W` (render pass reuses the authored pieces, never regenerates them).
4. `orc-explain assemble --segments S --work W --qa-dir <qa-dir> --out O`.

NOTE: `{shown|spoken}` resolves into `W/segments.resolved.json`. Assemble also writes `W/measured.json`, the real segment times.

## 5. Critic review (`orc-video-critic`, at most 2 fix rounds)
1. Run `orc-explain check --segments S --work W --qa-dir <qa-dir> --video O --report W/critic/report.json`.
2. Run `orc-explain sheets --video O --work W --out W/critic`. If it exits 4, send `sheets: none`.
3. Dispatch `orc-video-critic` via `Task` with the inputs in `references/critic-loop.md`.
4. Save its JSON as `W/critic-round-<n>.json` and `W/critic-report.json`.
5. If the verdict is `reject` and fewer than 2 fix rounds ran, apply its fixes per `references/critic-loop.md`.
6. After the fixes, render again (§4) and go back to step 1.
7. If the critic accepts, or 2 fix rounds ran, go to the Explainer gate.

NOTE: a check `FAIL` does not stop this loop. The critic reads the report as a fact.

## 6. Explainer gate (soft-inward, header `Explainer`; `guided`/`full` pre-approve)
```markdown
> **⛔ Gate — explainer**
>
> <N> segments, <seconds>s, style <style>, voice <voice>. Critic: <accept|reject> after <rounds> rounds, <K> open issues.
```
preview = `segments.json` rendered as `id · kind · caption/title · narration`, then the open defects (`priority · t · scene · fix`), P0 first. Options: **Accept (Recommended)** · **Edit script** (apply the user's wording changes, run §2 step 4, §4 and one critic pass, re-show) · **Cancel**. If the critic rejected, recommend **Edit script** instead.

## 7. Manifest
Add to `qa-manifest.json`: `explainer: { file: "explainer-<branch>.mp4", segments: "explain/segments.json", critic: { verdict, rounds, open, report: "explain/critic-report.json" } }`, append the file to `artifacts[]` (role `explainer`) and `curated[]`; append `## Explainer — <ISO>` to `steps.md` (segments, duration, style, voice, animate used yes/no, critic verdict and rounds). Delivery is `orc:evidence-publish`'s job (same gates; the PR comment links it as `EXPLAINER_URL`).

`graphics` writes an animate piece per graphic segment under `<work>/pieces/` and uses fallback cards unless the scenes were authored and `ORC_ANIMATE_RENDER=1` (see `animate.lock` notes: animate pieces are hand-authored canvas scenes, not data-driven).
