---
description: /orc:plan dispatches orc-code-mapper to map the goal onto the code before it drafts plan.md.
tags: [routing, agent]
max_turns: 25
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write, Agent, AskUserQuestion]
---

/orc:plan --auto make slugify strip accents, so "Café Crème" becomes "cafe-creme", with node:test tests
