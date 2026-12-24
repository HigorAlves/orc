<!-- orc-qa/P4 -->
_Loaded on demand via orc-phases. Do not run this phase from memory — this file is the phase._

# Phase 4 — Browser QA (web mode only)

1. Invoke `orc-browser-qa`.
2. Execute its protocol end-to-end, in the order below.
3. Add nothing to the protocol.
4. Confirm the driver wrote `qa-manifest.json` into the packet dir.

Protocol order (`orc-browser-qa`):

- Step 0 — target resolution (`orc-qa-targets`).
- Step 1 — env attach or provision for local targets.
- Step 1b — the driver gate; `--driver`, `--target` or a settled decision skips it.
- Step 2 — the acceptance-criteria load, all drivers.
- Then Driver P (Playwright, default), Driver A (validator dispatch) or Driver B (Claude-in-Chrome inline).

NOTE: the skill is the single source of truth, shared with `$orc-flow` Phase 6. This command adds nothing to it. In workspace mode the target is the one repo picked in Phase 0.

## Accessibility audit

After the protocol, audit the changed routes. This step belongs to `$orc-qa`, not to the shared protocol.

5. List the routes that the diff renders. Use the acceptance criteria to find their states.
6. Dispatch `orc-a11y-auditor` via `Task` with the inputs below.
7. Save its JSON to `qa/a11y/a11y-report.json`.
8. Add the `a11y` field below to `qa-manifest.json` with `jq`.
9. Add each screenshot that the auditor names to the manifest `artifacts[]`, prefixed with `a11y/`.
10. If the auditor escalates, record `status: "not_run"` and its reason in the field.

Auditor inputs: `baseUrl` of the resolved target, the routes and states, `a11yDir` (`qa/a11y/`), level `AA`, credential references.

Manifest field (additive). `orc-qa/P5` reads it:

```json
"a11y": { "report": "a11y/a11y-report.json", "status": "ran", "level": "AA", "axe": "ran",
  "findings": 3, "blocking": 1, "pages": ["/checkout"], "reason": "" }
```

NOTE: `blocking` counts findings of severity `bug` or `security`: WCAG A or AA failures seen at confidence 0.8 or more.
