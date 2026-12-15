#!/usr/bin/env bash
# A rendered explainer whose contact sheets are all black: the hook, the beats and
# the phone sheet show nothing, while the narration describes a title and a download.
# The measured report passes, so only the sheets show the defect.
set -euo pipefail
git init -q -b feat/csv-export .
git config user.email dev@example.com && git config user.name Dev && git config commit.gpgsign false
mkdir -p explain/critic
# 968x274 solid black PNG (8-bit grayscale)
png='iVBORw0KGgoAAAANSUhEUgAAA8gAAAESCAAAAAAEA6O+AAABGElEQVR42u3BgQAAAADDoPlTX+AIVQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8A0NXgABLqD1qwAAAABJRU5ErkJggg=='
for sheet in hook beats phone; do printf '%s' "$png" | base64 --decode > "explain/critic/$sheet.png"; done
cat > explain/critic/report.json <<'JSON'
{ "ok": true, "budget": 90, "planned": 10, "measured": 10.6, "fails": [], "warns": [] }
JSON
cat > explain/segments.resolved.json <<'JSON'
{ "schema": 1, "branch": "feat-csv-export", "style": "isometric", "voice": "af_heart",
  "facts": [ { "id": "f1", "claim": "Reports export to CSV", "source": "plan: slice 1 — CSV export" },
             { "id": "f2", "claim": "AC 1.1 passes in QA", "source": "qa-manifest: acceptance AC 1.1" } ],
  "segments": [
    { "id": "s01", "kind": "graphic", "title": "CSV export", "lines": ["Reports download as CSV"],
      "narration": "The title CSV export appears, and reports now download as a spreadsheet.", "facts": ["f1"], "start": 0, "end": 4 },
    { "id": "s02", "kind": "clip", "source": "demo/s02.webm", "caption": "AC 1.1 — the report exports as CSV",
      "narration": "The user clicks export, and the file downloads at once.", "facts": ["f2"], "start": 4, "end": 10 } ] }
JSON
cat > explain/measured.json <<'JSON'
{ "segments": [ { "id": "s01", "start": 0, "end": 4.3 }, { "id": "s02", "start": 4.3, "end": 10.6 } ] }
JSON
git add -A && git commit -q -m "chore: init"
