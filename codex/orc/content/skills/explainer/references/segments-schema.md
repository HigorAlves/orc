# segments.json schema (version 1)

```json
{ "schema": 1, "branch": "feat-x", "style": "isometric", "voice": "af_heart",
  "facts": [ { "id": "f1", "claim": "Reports export to CSV", "source": "plan: slice 1" },
             { "id": "f2", "claim": "AC 1.1 passes in QA", "source": "qa-manifest: acceptance AC 1.1" } ],
  "segments": [
  { "id": "s01", "kind": "graphic", "title": "CSV export", "lines": ["Reports download as {CSV|C S V}"], "narration": "Intro.", "facts": ["f1"], "start": 0, "end": 4 },
  { "id": "s02", "kind": "clip", "source": "demo/s02.webm", "caption": "AC 1.1 — works", "narration": "Clip.", "facts": ["f2"], "start": 4, "end": 9 } ] }
```

| Field | Applies to | Rule |
|---|---|---|
| `schema` | doc | must be `1` |
| `branch` | doc | sanitized branch, used in the output filename |
| `style` | doc | one of animate's seven: `cut-paper`, `crosshatch`, `isometric`, `math`, `pixel`, `riso`, `sketchbook` |
| `voice` | doc | kokoro voice id; `af_heart` default, `pf_dora` / `pm_alex` for pt-BR |
| `facts[]` | doc | `{id, claim, source}`. `source` starts with `plan:`, `ac:`, `qa-manifest:` or `commit:` |
| `id` | segment | slug, unique within the doc |
| `kind` | segment | `graphic` or `clip` |
| `title`, `lines[]` | graphic only | `title` required; `lines` optional beat lines |
| `source` | clip only | required; path relative to `<qa-dir>` |
| `caption` | clip | optional burned-in caption |
| `narration` | segment | required; spoken text, ≤ 25 words |
| `facts[]` | segment | ids of the doc facts that the segment shows or says (at least one) |
| `start`, `end` | segment | planned seconds, contiguous from `0`, with the last `end` ≤ budget |

Text fields can hold `{shown|spoken}` (`director.md`).

`orc-explain validate --segments S` enforces the shape (exit 2 naming the segment id). `orc-explain check --segments S` enforces `facts`, `{shown|spoken}`, `start`/`end` and the narration fit (exit 1 naming the segment id). Rules: `director.md`.
