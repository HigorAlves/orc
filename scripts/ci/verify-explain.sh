#!/usr/bin/env bash
# shellcheck disable=SC2015
# Fixture tests for bin/orc-explain — segments.json validation, the timeline and
# fact checks, {shown|spoken} resolution, cache setup (npm skipped), and the
# ffmpeg timeline assembly with fallback title cards and contact sheets.
set -euo pipefail
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cli="$repo_root/orc/bin/orc-explain"
status=0; pass_count=0
fail() { echo "verify-explain: FAIL — $1"; status=1; }
ok() { pass_count=$((pass_count + 1)); }
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
export XDG_CACHE_HOME="$tmp/cache" ORC_EXPLAIN_SKIP_NPM=1

cat > "$tmp/good.json" <<'EOF'
{ "schema": 1, "branch": "feat-x", "style": "isometric", "voice": "af_heart", "segments": [
  { "id": "s01", "kind": "graphic", "title": "Hello", "lines": ["a", "b"], "narration": "Intro." },
  { "id": "s02", "kind": "clip", "source": "demo/clip.webm", "caption": "AC 1.1 — works", "narration": "Clip." } ] }
EOF
bash "$cli" validate --segments "$tmp/good.json" >/dev/null && ok || fail "validate good"
jq '.segments[1] |= del(.source)' "$tmp/good.json" > "$tmp/bad1.json"
set +e; err="$(bash "$cli" validate --segments "$tmp/bad1.json" 2>&1)"; rc=$?; set -e
[ "$rc" -eq 2 ] && grep -q 's02' <<< "$err" && ok || fail "clip without source must exit 2 naming s02"
jq '.segments[0] |= del(.narration)' "$tmp/good.json" > "$tmp/bad2.json"
set +e; err="$(bash "$cli" validate --segments "$tmp/bad2.json" 2>&1)"; rc=$?; set -e
[ "$rc" -eq 2 ] && grep -q 's01' <<< "$err" && ok || fail "missing narration must exit 2 naming s01"

jq '.segments[0].id = "../x"' "$tmp/good.json" > "$tmp/bad3.json"
set +e; err="$(bash "$cli" validate --segments "$tmp/bad3.json" 2>&1)"; rc=$?; set -e
[ "$rc" -eq 2 ] && grep -q 'must be a slug' <<< "$err" && ok || fail "non-slug id must exit 2 (path traversal guard)"
cat > "$tmp/timed.json" <<'EOF'
{ "schema": 1, "branch": "feat-x", "style": "isometric", "voice": "af_heart",
  "facts": [ { "id": "f1", "claim": "Reports export to CSV", "source": "plan: slice 1" },
             { "id": "f2", "claim": "AC 1.1 passes in QA", "source": "qa-manifest: acceptance AC 1.1" } ],
  "segments": [
  { "id": "s01", "kind": "graphic", "title": "CSV export", "lines": ["Reports download as {CSV|a spreadsheet}"], "narration": "Reports export to a spreadsheet.", "facts": ["f1"], "start": 0, "end": 4 },
  { "id": "s02", "kind": "clip", "source": "demo/clip.webm", "caption": "AC 1.1 — works", "narration": "The user clicks {Export|export}.", "facts": ["f2"], "start": 4, "end": 7 } ] }
EOF
grep -q '^ok 2 segments' <<< "$(bash "$cli" check --segments "$tmp/timed.json")" && ok || fail "check: a sourced, contiguous timeline passes"
jq '.segments[1].facts = [] | .segments[1].caption = "Export takes 2 seconds"' "$tmp/timed.json" > "$tmp/nofact.json"
set +e; err="$(bash "$cli" check --segments "$tmp/nofact.json" --report "$tmp/nofact-report.json" 2>&1)"; rc=$?; set -e
[ "$rc" -eq 1 ] && grep -q 'FAIL s02 fact' <<< "$err" && jq -e '.ok == false and (.fails | map(.id) | index("s02"))' "$tmp/nofact-report.json" >/dev/null && ok || fail "check: a claim with no fact must exit 1 naming s02 and write the report"
jq '.segments[1].start = 5 | .segments[1].end = 8' "$tmp/timed.json" > "$tmp/gap.json"
set +e; err="$(bash "$cli" check --segments "$tmp/gap.json" 2>&1)"; rc=$?; set -e
[ "$rc" -eq 1 ] && grep -q 'gap of 1s after s01' <<< "$err" && ok || fail "check: a gap between segments must exit 1"
jq '.segments[1].facts = [1]' "$tmp/timed.json" > "$tmp/numfact.json"
set +e; err="$(bash "$cli" check --segments "$tmp/numfact.json" 2>&1)"; rc=$?; set -e
[ "$rc" -eq 1 ] && grep -q 'FAIL s02 fact: fact id 1 is not a string' <<< "$err" && ok || fail "check: a non-string fact id must exit 1, not crash (rc=$rc)"
jq '.segments[1].caption = "Input | Output {draft}"' "$tmp/timed.json" > "$tmp/literal.json"
grep -q '^ok 2 segments' <<< "$(bash "$cli" check --segments "$tmp/literal.json")" && ok || fail "check: a literal |, { or } outside {shown|spoken} must pass"
jq '.segments[1].caption = "{CSV|}"' "$tmp/timed.json" > "$tmp/badnote.json"
set +e; err="$(bash "$cli" check --segments "$tmp/badnote.json" 2>&1)"; rc=$?; set -e
[ "$rc" -eq 1 ] && grep -q 'FAIL s02 notation' <<< "$err" && ok || fail "check: {shown|} with an empty side must fail notation"
bash "$cli" resolve --segments "$tmp/timed.json" --out "$tmp/resolved.json" >/dev/null
jq -e '.segments[0].lines[0] == "Reports download as CSV" and .segments[1].narration == "The user clicks export."' "$tmp/resolved.json" >/dev/null && ok || fail "resolve: {shown|spoken} must show the left side and speak the right side"
set +e; err="$(ORC_ANIMATE_ROOT=/nonexistent ORC_ANIMATE_RENDER=1 bash "$cli" graphics --segments "$tmp/good.json" --work "$tmp/nopieces" 2>&1)"; rc=$?; set -e
[ "$rc" -eq 0 ] && ok || fail "render flag without animate must still be a no-op (rc=$rc)"
bash "$cli" setup >/dev/null
[ -f "$XDG_CACHE_HOME/orc/explain/package-lock.json" ] && jq -e '.packages["node_modules/kokoro-js"].version == "1.2.1"' "$XDG_CACHE_HOME/orc/explain/package-lock.json" >/dev/null && ok || fail "setup must stage a lockfile pinning kokoro-js"
[ -f "$XDG_CACHE_HOME/orc/explain/narrate.mjs" ] && [ -f "$XDG_CACHE_HOME/orc/explain/package.json" ] && ok || fail "setup must stage narrate.mjs + package.json"
[ -f "$XDG_CACHE_HOME/orc/explain/animate-piece.mjs" ] && [ -f "$XDG_CACHE_HOME/orc/explain/animate.lock" ] && ok || fail "setup must stage animate-piece.mjs + animate.lock"
gfx_out="$(ORC_ANIMATE_ROOT=/nonexistent bash "$cli" graphics --segments "$tmp/good.json" --work "$tmp/work")" && grep -q 'fallback cards' <<< "$gfx_out" && ok || fail "graphics without animate must exit 0 printing fallback cards"

if command -v ffmpeg >/dev/null 2>&1 && command -v ffprobe >/dev/null 2>&1; then
  mkdir -p "$tmp/qa/demo" "$tmp/work/narration"
  ffmpeg -v error -y -f lavfi -i color=c=green:s=320x180:d=1 -c:v libvpx "$tmp/qa/demo/clip.webm"
  ffmpeg -v error -y -f lavfi -i anullsrc=r=24000:cl=mono -t 3 "$tmp/work/narration/s01.wav"
  ffmpeg -v error -y -f lavfi -i anullsrc=r=24000:cl=mono -t 2 "$tmp/work/narration/s02.wav"
  bash "$cli" assemble --segments "$tmp/good.json" --work "$tmp/work" --qa-dir "$tmp/qa" --out "$tmp/qa/explainer-feat-x.mp4" >/dev/null
  [ -s "$tmp/qa/explainer-feat-x.mp4" ] && ok || fail "assemble output"
  d="$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$tmp/qa/explainer-feat-x.mp4" | cut -d. -f1)"
  [ "$d" -ge 4 ] && [ "$d" -le 6 ] && ok || fail "duration must be ≈ 3s (card padded to narration) + 2s (clip padded to narration) (got ${d}s)"
  streams="$(ffprobe -v error -select_streams a -show_entries stream=codec_type -of csv=p=0 "$tmp/qa/explainer-feat-x.mp4")" && grep -q audio <<< "$streams" && ok || fail "output must carry an audio track"
  jq -e '.segments | length == 2 and .[1].start > 0 and .[1].end > .[1].start' "$tmp/work/measured.json" >/dev/null && ok || fail "assemble must write measured.json with real segment times"
  ffmpeg -v error -y -f lavfi -i anullsrc=r=24000:cl=mono -t 5 "$tmp/work/narration/s02.wav"
  set +e; err="$(bash "$cli" check --segments "$tmp/timed.json" --work "$tmp/work" 2>&1)"; rc=$?; set -e
  [ "$rc" -eq 1 ] && grep -q 'FAIL s02 sync' <<< "$err" && ok || fail "check: narration longer than its segment must fail sync"
  bash "$cli" sheets --video "$tmp/qa/explainer-feat-x.mp4" --work "$tmp/work" --out "$tmp/sheets" >/dev/null
  [ -s "$tmp/sheets/beats.png" ] && [ -s "$tmp/sheets/hook.png" ] && [ -s "$tmp/sheets/phone.png" ] && ok || fail "sheets must write beats, hook and phone PNGs"
else
  echo "verify-explain: note — ffmpeg absent, assemble cases skipped"
  set +e; bash "$cli" assemble --segments "$tmp/good.json" --work "$tmp/work" --qa-dir "$tmp" --out "$tmp/o.mp4" >/dev/null 2>&1; rc=$?; set -e
  [ "$rc" -eq 4 ] && ok || fail "assemble without ffmpeg must exit 4"
  set +e; bash "$cli" sheets --video "$tmp/o.mp4" --out "$tmp/sheets" >/dev/null 2>&1; rc=$?; set -e
  [ "$rc" -eq 4 ] && ok || fail "sheets without ffmpeg must exit 4"
fi
[ "$status" -eq 0 ] && echo "verify-explain: OK ($pass_count cases)"
exit "$status"
