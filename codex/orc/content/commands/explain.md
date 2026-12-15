---
description: Build a narrated "what was made" walkthrough from a QA packet — golden-path demo clips (Playwright, overlays off) + animate graphics + local kokoro-js voice, assembled by orc-explain; critic review, then one preview gate; delivered via the evidence-publish gates
when_to_use: Use after $orc-qa passes or on any .orc evidence packet.
argument-hint: "[--qa-dir <dir>] [--target <name>] [--style <animate-style>] [--voice <kokoro-voice>] [--auto[=guided|full]]"
allowed-tools:
  - Bash(orc-state:*)
  - Bash(orc-report:*)
  - Bash(orc-explain:*)
  - Bash(orc-qa-video:*)
  - Bash(orc-targets:*)
  - Bash(orc-playwright:*)
  - Bash(npx playwright:*)
  - Bash(orc-workspace-detect:*)
  - Bash(git log:*)
  - Bash(git branch --show-current:*)
  - Bash(jq:*)
  - Bash(ffprobe:*)
  - Read
  - Write
  - Edit
  - Glob
  - Grep
  - Skill
  - Task
  - the available user-question tool (or ask in chat)
effort: medium
---

# $orc-explain

Turn a QA packet into a short narrated walkthrough of what was built and proven: demo footage of the golden path, motion-graphic title/callout/outcome segments, one voice track. Everything renders locally (kokoro-js, ffmpeg, optional animate plugin). Nothing is uploaded without the evidence-publish gates.

## Arguments

- `--qa-dir <dir>` — packet to explain. Default: the active session's `${ORC_STATE_DIR}/<sanitized-branch>/files/qa/`; else the newest `.orc/evidence/*/` packet; else ask.
- `--target <name>` — target for the demo pass when the packet has no `demo/` clips (`orc-qa-targets`); default: the session's settled `target`.
- `--style <s>` — animate style (`cut-paper|crosshatch|riso|sketchbook|math|pixel|isometric`); default userConfig `explainer_style`.
- `--voice <v>` — kokoro voice id; default userConfig `explainer_voice` (`af_heart`; `pf_dora` for pt-BR).
- `--auto[=guided|full]` — autopilot (`orc-gates` §6). Pre-approves the Explainer gate; delivery gates always ask.

## Workflow

### Phase 0 — Context
Run `orc-workspace-detect --banner` in the working repository and read its output before continuing.
Resolve the packet dir (above). `qa-manifest.json` missing ⇒ stop: `🛑 No QA packet — run $orc-qa first`.

### Phase 1 — Build
Invoke `orc-explainer` with the packet dir, the plan path when the session has one, the target name + override (only if the demo pass is needed; the skill resolves credentials inline, never as a standalone command), style, voice. It writes `explain/segments.json` with a source for each claim and runs `orc-explain check`. It dispatches `orc-demo-recorder` for missing clips, narrates, authors the animate scenes (when animate is installed) and renders `explainer-<branch>.mp4`. Then `orc-video-critic` reviews the film (at most 2 fix rounds; report in `explain/critic-report.json`). Last, it runs the **Explainer gate** with the open issues and updates the manifest + `steps.md`.

### Phase 2 — Deliver
Invoke `orc-evidence-publish` with `qaDir`, the manifest verdict, and `explainerFile`. Its questions (Jira upload / private Artifact / PR comment) are hard-outward — always asked. Keep-local is the default.

### Phase 3 — Record
Session present ⇒ `orc-state digest write -` with `Explainer: explainer-<branch>.mp4 (<seconds>s, critic <verdict>)` and append `## Explainer — <ISO>` to `progress.md`.

## Iron rules
- No delivery without the Explainer gate (unless `--auto`); no upload without the publish gates.
- No claim in the script without a fact source; no gate before the critic review.
- The script never quotes code or file names and never includes credentials.
- Missing ffmpeg ⇒ one line, stop. Missing animate ⇒ title cards, continue, say so.
