---
description: orc-parity-reviewer measures the 20px vs 16px item gap and does not flag the 1px header difference inside tolerance.
tags: [agent, design]
max_turns: 20
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Bash, Write, Agent]
---

Use the orc-parity-reviewer agent to compare the built checkout page with its Figma spec at `.orc/feat-checkout/files/design/spec.md`. The source kind is `figma`. One capture row: frame `12:34`, viewport `1440x900`, state `default`, styles file `.orc/feat-checkout/files/design/parity/12-34-1440x900-default.styles.json`; no screenshot and no reference image exist for it. Do not change any code. Write the agent's JSON answer, unchanged, to `parity.json`.
