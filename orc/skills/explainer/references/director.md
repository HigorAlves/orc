# Director rules

How to write the script and the timeline in `segments.json`. `orc-explain check` enforces the rules marked **checked**. Read this file before you write the script.

## What the film is

- The voice leads the film. Each segment is one chapter, with a caption or a title card in the picture.
- Show what the viewer sees. The narration of a clip segment describes what is on screen at that moment, not what the code does.
- Make one clip segment for each `@golden` scenario. Copy its acceptance title into `caption` without a change.
- Open with a hook: the `s01` graphic says what the film is about in its first 3 seconds.
- Close with the outcome graphic: criteria passed of total, and the notable skips.
- Do not propose music, avatars or effects.

## Facts

Every claim that the film shows or says has a source. **Checked.**

- List each claim once in the doc-level `facts[]`: `{ "id": "f1", "claim": "...", "source": "..." }`.
- Start each `source` with its kind: `plan:`, `ac:`, `qa-manifest:` or `commit:`.
- In each segment, list the fact ids that it uses in `facts[]`. A segment with no fact fails.
- Write a number on screen or in the voice only when a cited claim contains that number.
- If a number is an example, write `Example data` in that same text.
- Do not invent a figure, a name or a result. Take facts from the plan, the acceptance rows, the manifest and the commits only.

| Source kind | Example |
|---|---|
| `plan:` | `plan: slice 2 — CSV export endpoint` |
| `ac:` | `ac: AC 2.1 — the file downloads` |
| `qa-manifest:` | `qa-manifest: acceptance AC 2.1 result pass` |
| `commit:` | `commit: abc1234 feat(reports): add CSV export` |

## `{shown|spoken}`

Use this notation where the screen and the voice name an identifier differently. **Checked** for syntax.

- Write `{CSV|C S V}` or `{/orc:qa|orc Q A}`. The screen shows the left side. The voice says the right side.
- `orc-explain` puts the left side into `title`, `lines` and `caption`. It gives the right side to the voice.
- A `{` with a `|` before the next brace is notation. It must have both sides.
- Any other `{`, `}` or `|` is literal text.
- Never quote a file name, code or a credential, in either side.

## Timeline

Each segment has `start` and `end` in seconds of the planned film. **Checked.**

- Start the first segment at `0`.
- Start each segment at the `end` of the segment before it. A gap or an overlap fails.
- Keep the last `end` at or under the budget: 90 seconds unless the caller gives another.
- Give a clip segment the length of its recorded clip, from `orc-demo-recorder`.
- Give a graphic segment at least the read time of its text (below). A short graphic is a warning.

Read time of a graphic: `max(1.5, 1 + 0.3 × words on screen)` seconds.

## Narration

- Write sentences of 8 to 18 words, in the present tense.
- Keep each segment at 25 words or fewer. **Checked.**
- Keep to 3 words a second of the segment length or fewer. **Checked.**
- Describe what the viewer sees now. Define a term the first time that you use it.

## Measured checks

After the render, `orc-explain check` with `--work`, `--qa-dir` and `--video` measures the film. The critic reads this report. A measured FAIL is a fact.

| Check | Level | Rule |
|---|---|---|
| `sync` | FAIL | The narration audio is longer than its segment by more than 0.5 s. |
| `clip` | WARN | The clip is longer than its segment by more than 1 s. |
| `budget` | FAIL | The rendered film is longer than the budget. |
| `measured` | WARN | `ffprobe` is absent, so the measured checks did not run. |

## Report shape

`--report <file>` writes:

```json
{ "ok": false, "budget": 90, "planned": 42, "measured": 44.6,
  "fails": [ { "id": "s03", "check": "sync", "msg": "narration is 7.1s; the segment is 5s" } ],
  "warns": [ { "id": "s01", "check": "read", "msg": "9 words on screen need 3.7s; the segment has 3s" } ] }
```

Exit codes: `0` no FAIL, `1` one or more FAIL, `2` usage or an invalid `segments.json`.
