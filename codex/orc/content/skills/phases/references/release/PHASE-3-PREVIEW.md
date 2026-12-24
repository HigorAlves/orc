<!-- orc-release/P3 -->
_Loaded on demand via orc-phases. Do not run this phase from memory — this file is the phase._

# Phase 3 — Preview + gate

1. Render the preview below with the evidence from `orc-release/P2`.
2. Below the commit list, show the `orc-release-writer` notes as the release-notes body.
3. If `--dry-run`, set `status: done` and `dry_run: true` in the checkpoint.
4. If `--dry-run`, stop here.
5. Print the gate headline `**⛔ Gate — release**`, per `orc-callouts`.
6. Ask with `the available user-question tool (or ask in chat)`. The options are below.

NOTE: the commit list, grouped by type, makes the bump auditable. The bump and the commit list stay as computed.

```markdown
> **📋 Release preview**
>
> `<last-tag>` → `<next-version>` (**<major|minor|patch>**) — <N> commits since <last-tag>.
```

```
Breaking:
  <sha7> <subject> (#PR)
Features:
  <sha7> <subject> (#PR)
Fixes:
  <sha7> <subject> (#PR)
Other (no bump):
  <sha7> <subject>
```

Gate options:

- "Release `<next-version>` — proceed"
- "Override the bump — pick major / minor / patch myself". Render the preview again with the chosen version, then gate again.
- "Abort"
