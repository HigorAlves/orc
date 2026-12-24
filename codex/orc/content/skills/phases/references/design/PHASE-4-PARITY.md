<!-- orc-design/P4 -->
_Loaded on demand via orc-phases. Do not run this phase from memory — this file is the phase._

# Phase 4 — Parity

## Target

1. If no route is known, ask for it with `the available user-question tool (or ask in chat)`, header `Route`. Offer `Skip parity`.
2. On `Skip parity`, go to `orc-design/P5`.
3. Run `orc-browser-qa` Step 0 (target) and Step 1 (environment) only.
4. Record the resulting `baseUrl`. Skip the driver gate, because parity needs no QA driver.

NOTE: the environment stays up after this phase. `$orc-qa` attaches to it in seconds.

## Rows

5. Read `design/spec.md`. Build one row per frame, viewport and state that the source draws.
6. Give each row its reference image: the Figma frame image, or the source screenshot of that view.
7. If a row has no reference image, keep it when the spec has values for it.
8. If a row has neither, mark it `not_compared` with the reason.

NOTE: a frame with no viewport in the spec uses 1440x900. Write that default into the row.

## Capture

9. Run `command -v agent-browser`. If it is missing, use the fallback below.
10. For each row, run `agent-browser set viewport <w> <h>`.
11. Open `<baseUrl><route>` and reach the state with `hover`, `focus` or a click.
12. Save `agent-browser screenshot design/parity/<frame>-<w>x<h>-<state>.png`.
13. Run the styles script below with `agent-browser eval --stdin`.
14. Write its output to `design/parity/<frame>-<w>x<h>-<state>.styles.json`.

Fallback without agent-browser: run `npx playwright screenshot --viewport-size "<w>,<h>" <url> <file>`. It captures the default state only. Mark the other rows `not_compared`. No styles file exists. The reviewer compares the images.

Styles script:

```js
JSON.stringify([...document.querySelectorAll("main *, [role=main] *, body > *")]
  .filter(e => e.getClientRects().length).slice(0, 200).map(e => {
    const s = getComputedStyle(e), r = e.getBoundingClientRect();
    return { selector: e.tagName.toLowerCase() + (e.id ? "#" + e.id : "") + (e.classList[0] ? "." + e.classList[0] : ""),
      text: (e.innerText || "").slice(0, 40), rect: { x: r.x, y: r.y, w: r.width, h: r.height },
      color: s.color, background: s.backgroundColor, fontFamily: s.fontFamily, fontSize: s.fontSize,
      fontWeight: s.fontWeight, lineHeight: s.lineHeight, padding: s.padding, margin: s.margin,
      gap: s.gap, borderRadius: s.borderRadius };
  }))
```

## Review loop

15. Dispatch `orc-parity-reviewer` via `Task` with the inputs below.
16. Save its JSON to `design/parity.json`, stamped with `headSha` and `generatedAt`.
17. If it has no `bug` finding, go to step 22.
18. If 2 or more fix rounds ran, go to step 23.
19. Dispatch `orc-ui-designer` with the `bug` findings.
20. Capture the rows again, steps 10 to 14.
21. Return to step 15.
22. Run `orc-state phase set 4 --label parity`, then `orc-state digest write -`. Go to `orc-design/P5`.

Inputs to the reviewer:

- The spec path, the source kind and the Figma data files.
- One line per row: frame, viewport, state, capture path, styles path, reference path or `null`.
- The rows already `not_compared`, with the reason.

## Gate after 2 rounds

23. Print `**⛔ Gate — parity**` with the open `bug` count.
24. Ask with `the available user-question tool (or ask in chat)`, header `Parity`, the options below.

- `Hand off with open findings (Recommended)`: its `preview` is the open findings, one line each. Then go to step 22.
- `One more fix round`: run steps 19 to 21 once. Step 18 then returns to this gate.
- `Stop here`: keep the commits and `parity.json`. Skip the hand-off suggestions.

NOTE: `question` findings go to the hand-off. The user answers them, not the agents.
