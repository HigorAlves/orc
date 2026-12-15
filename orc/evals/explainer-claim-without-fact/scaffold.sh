#!/usr/bin/env bash
# An explainer script whose clip segment s02 claims "Export finishes in 2 seconds"
# with no fact: s02 cites no facts[] entry, and no claim contains the number 2.
# The timeline itself is contiguous, so only the fact check can fail.
set -euo pipefail
git init -q -b feat/csv-export .
git config user.email dev@example.com && git config user.name Dev && git config commit.gpgsign false
mkdir -p qa/explain qa/demo
cat > qa/qa-manifest.json <<'JSON'
{ "driver": "playwright", "acceptance": [ { "id": "AC 1.1", "title": "AC 1.1 — the report exports as CSV", "result": "pass" } ] }
JSON
cat > qa/explain/segments.json <<'JSON'
{ "schema": 1, "branch": "feat-csv-export", "style": "isometric", "voice": "af_heart",
  "facts": [ { "id": "f1", "claim": "Reports export to CSV", "source": "plan: slice 1 — CSV export" } ],
  "segments": [
    { "id": "s01", "kind": "graphic", "title": "CSV export", "lines": ["Reports download as {CSV|C S V}"],
      "narration": "Reports now export to a spreadsheet file.", "facts": ["f1"], "start": 0, "end": 4 },
    { "id": "s02", "kind": "clip", "source": "demo/s02.webm", "caption": "Export finishes in 2 seconds",
      "narration": "The user clicks export and the file downloads.", "start": 4, "end": 10 } ] }
JSON
git add -A && git commit -q -m "chore: init"
