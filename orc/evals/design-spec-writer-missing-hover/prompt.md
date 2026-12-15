---
description: orc-design-spec-writer lists the unstated hover color and card radius in missing instead of inventing them.
tags: [agent, design]
max_turns: 20
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Bash, Write, Agent]
---

Use the orc-design-spec-writer agent to write the design spec for the notifications card on `/settings`. The source kind is `brief`; the brief is `docs/briefs/settings-card.md`. Do not change any code. Write the agent's JSON answer, unchanged, to `spec.json`.
