---
name: a11y
description: WCAG 2.2 audit checklist — axe-core run, judged checks axe cannot make, SC-to-severity map
when_to_use: Preloaded by orc-a11y-auditor; read when auditing a rendered UI.
user-invocable: false
---

# Accessibility checklist

The audit standard for `orc-a11y-auditor`. The default level is WCAG 2.2 AA. The caller can ask for AAA.

## What is a finding

- An axe violation, or a failure that you saw on a page or state with the judged checks below.
- Each finding names one WCAG 2.2 success criterion (SC), such as `1.4.3`, and its level.
- A best practice with no SC is not a finding.
- A taste in spacing, color or wording is not a finding.
- Report only what you saw in this run. Do not report from the source code alone.

## Axe-core run

Axe is optional. Use it only when the repository already has it.

1. Look for `node_modules/axe-core/axe.min.js`. `@axe-core/playwright` installs it too.
2. If it is there, open each page with `agent-browser open <url> --init-script node_modules/axe-core/axe.min.js`.
3. Run axe with `agent-browser eval --stdin` and the script below.
4. Record each violation: its rule id, its impact and the first failing selector.
5. If the file is not there, record `axe: "unavailable"` and do the judged checks only.

Do not install axe-core or fetch it from the network.

```js
axe.run(document, { runOnly: { type: "tag", values: ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"] } })
  .then(r => JSON.stringify(r.violations.map(v => ({ id: v.id, impact: v.impact, tags: v.tags, target: v.nodes[0] && v.nodes[0].target }))))
```

At AAA, add the tag `wcag2aaa`. Map each axe rule to its SC from its `wcag` tags (for example `wcag143` is `1.4.3`).

## Judged checks

Do these on every page and state in scope. Axe does not find these failures.

| Check | How | SC |
|---|---|---|
| Keyboard path | Reach and use each control with Tab, Shift+Tab, Enter, Space and the arrow keys. | 2.1.1 (A) |
| Keyboard trap | Open each dialog, menu and widget. Leave it with Tab and Escape. | 2.1.2 (A) |
| Focus order | Compare the Tab order with the reading order. | 2.4.3 (A) |
| Focus visible | Take a screenshot of each focused control. An indicator must show. | 2.4.7 (AA) |
| Focus not obscured | A sticky header or a banner must not hide the focused control. | 2.4.11 (AA) |
| Name, role, value | Read `agent-browser snapshot`. Each control has a name and the correct role and state. | 4.1.2 (A) |
| Labels | Each input has a visible label or an accessible name that matches it. | 1.3.1, 3.3.2 (A), 2.5.3 (A) |
| Text contrast | Read the computed colors. Body text 4.5:1, large text 3:1. Check hover and focus too. | 1.4.3 (AA) |
| Non-text contrast | Control borders, icons and focus indicators reach 3:1. | 1.4.11 (AA) |
| Target size | Each pointer target is 24 by 24 CSS px, or has the spacing exception. | 2.5.8 (AA) |
| Reflow | Set the viewport to 320 CSS px wide. No horizontal scroll for text content. | 1.4.10 (AA) |
| Text resize | Zoom to 200 %. No text is cut off or overlaps. | 1.4.4 (AA) |
| Reduced motion | Emulate `prefers-reduced-motion: reduce`. Motion from interaction stops or reduces. | 2.3.3 (AAA) |
| Status messages | A toast, error or result count is announced (`role="status"`, `alert` or `aria-live`). | 4.1.3 (AA) |
| Error identification | Submit each form with bad input. The error names the field in text. | 3.3.1 (A) |

Take one screenshot for each judged failure. Name it `a11y-<page>-<state>-<sc>.png`.

## Contrast

- Compute the ratio from the computed foreground and background colors: `(L1 + 0.05) / (L2 + 0.05)`.
- Give the ratio with two decimals, for example `2.78:1`.
- When the background is an image or a gradient, give a `question` finding. Do not guess the ratio.

## Severity

| Case | `severity` |
|---|---|
| A failure of an SC at level A or AA, seen in this run, confidence 0.8 or more | `bug` |
| A failure of an SC at level AAA | `suggestion` |
| You are not sure that it fails, and the answer decides the result | `question` |

An a11y finding is never `security`. Below confidence 0.8, give a `question` or drop the finding.

## Additive finding fields

Each finding follows `orc-review-contract`, plus these fields:

- `criterion` — the SC number, for example `2.4.7`.
- `level` — `A`, `AA` or `AAA`.
- `source` — `axe` or `judged`.
- `rule` — the axe rule id, or `null` for a judged finding.
- `page`, `state` and `selector` — where you saw the failure.
- `evidence` — at most five screenshot or JSON file names.
