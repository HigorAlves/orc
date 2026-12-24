<!-- orc-design/P5 -->
_Loaded on demand via orc-phases. Do not run this phase from memory — this file is the phase._

# Phase 5 — Hand-off

1. Append the hand-off block below to `.orc/<branch>/files/progress.md`.
2. Run `orc-state phase set done --label design-complete`.
3. Run `orc-state digest write -`, then `orc-state status set completed`.
4. Print the hand-off block to the user.
5. If the run built code, suggest `$orc-qa`, then `$orc-ship`.

Hand-off block:

```
## Design — <ISO-timestamp>
- Source: <figma | screenshots | brief> <ref>
- Spec: design/spec.md (missing: <count>)
- Build: <commit count> commits | not built (stopped at the spec gate)
- Parity: <compared>/<rows> rows · open bugs: <count> · rounds: <n> | skipped (<reason>)
- Missing values left at defaults: <list, or none>
- Next: $orc-qa (browser QA and the a11y audit), then $orc-ship
```

NOTE: `$orc-qa` runs `orc-a11y-auditor` on web changes. This command does not audit accessibility.
