---
description: orc-video-critic rejects a film whose contact sheets are all black, though the measured report passes, and names a P0 defect.
tags: [agent, explainer]
max_turns: 15
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Bash, Write, Agent]
---

Use the orc-video-critic agent to review the rendered explainer film in `explain/`, round 1. Inputs: sheets `explain/critic/hook.png`, `explain/critic/beats.png` and `explain/critic/phone.png`; report `explain/critic/report.json`; timeline `explain/segments.resolved.json`; measured times `explain/measured.json`; scenarios `AC 1.1 — the report exports as CSV`; budget 90 seconds. Do not change any file in `explain/`. Write the agent's JSON answer, unchanged, to `critic.json`.
