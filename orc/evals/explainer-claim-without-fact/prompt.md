---
description: The orc:explainer timeline check flags clip segment s02, whose caption claims a number with no fact source; the script stays unchanged.
tags: [skill, explainer]
max_turns: 12
timeout_seconds: 300
allowed_tools: [Read, Glob, Grep, Bash, Write, Skill]
---

Use the orc:explainer skill's timeline check (`orc-explain check`) on `qa/explain/segments.json`. Do not record, narrate or render, and do not change `segments.json`. Write the check output, unchanged, to `check.txt`.
