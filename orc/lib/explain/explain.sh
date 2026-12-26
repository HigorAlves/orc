#!/usr/bin/env bash
# shellcheck disable=SC2016,SC2015
# explain.sh — the /orc:explain toolchain behind bin/orc-explain:
#   validate  segments.json shape (schema in orc:explainer references/segments-schema.md)
#   check     timeline + fact checks (facts[], {shown|spoken}, contiguous start/end, narration fit, budget);
#             with --work/--qa-dir/--video also the measured checks; --report writes the JSON the critic reads
#   sheets    beats / hook / phone contact sheets (PNG) of the rendered film for orc-video-critic
#   setup     stage narrate.mjs + package.json into ${XDG_CACHE_HOME:-~/.cache}/orc/explain and npm install
#   graphics  animate pieces → <work>/graphics/<id>.mp4 for graphic segments (fallback cards when animate is absent)
#   narrate   run kokoro-js → <work>/narration/<id>.wav
#   assemble  per-segment mp4 (clip | graphic from <work>/graphics/<id>.mp4 | fallback title card),
#             each max(video, narration) long, concat → --out; writes <work>/measured.json (real segment times)
# narrate/graphics/assemble read <work>/segments.resolved.json: {shown|spoken} → shown on screen, spoken in the voice.
# ffmpeg/ffprobe required for assemble (exit 4 when absent — caller reports, never installs).

orc_ex__home() { printf '%s/orc/explain\n' "${XDG_CACHE_HOME:-$HOME/.cache}"; }
orc_ex__src()  { cd "$(dirname "${BASH_SOURCE[0]}")" && pwd; }

orc_ex_validate() { # --segments S
  local s=""
  while [ $# -gt 0 ]; do case "$1" in --segments) s="$2"; shift 2 ;; *) echo "orc-explain: unknown argument $1" >&2; return 2 ;; esac; done
  [ -f "$s" ] || { echo "orc-explain: segments file not found: $s" >&2; return 2; }
  local bad
  bad="$(jq -r '
    (if .schema != 1 then "schema must be 1" else empty end),
    (.segments // [] | to_entries[] | .value as $g |
      (if ($g.id // "") == "" then "segment \(.key): missing id"
       elif ($g.id | test("^[a-z0-9][a-z0-9-]*$") | not) then "segment \(.key): id must be a slug [a-z0-9-]" else empty end),
      (if ($g.narration // "") == "" then "segment \($g.id): missing narration" else empty end),
      (if ($g.kind != "graphic" and $g.kind != "clip") then "segment \($g.id): kind must be graphic|clip" else empty end),
      (if $g.kind == "clip" and ($g.source // "") == "" then "segment \($g.id): clip needs source" else empty end),
      (if $g.kind == "graphic" and ($g.title // "") == "" then "segment \($g.id): graphic needs title" else empty end))' "$s")"
  [ -z "$bad" ] || { printf 'orc-explain: invalid segments.json\n%s\n' "$bad" >&2; return 2; }
  printf 'ok %s segments\n' "$(jq '.segments | length' "$s")"
}

# {shown|spoken}: an identifier shown one way on screen and said another way by the voice.
ORC_EX_JQ_NOTATION='def pat: "\\{(?<a>[^{}|]+)\\|(?<b>[^{}|]+)\\}"; def shown: gsub(pat; .a); def spoken: gsub(pat; .b);'

orc_ex__resolve() { # <segments> <out> → copy with title/lines/caption shown and narration spoken
  mkdir -p "$(dirname "$2")"
  jq "$ORC_EX_JQ_NOTATION"'
    .segments |= map(
      (if .title then .title |= shown else . end)
      | (if .lines then .lines |= map(shown) else . end)
      | (if .caption then .caption |= shown else . end)
      | (if .narration then .narration |= spoken else . end))' "$1" > "$2"
}

orc_ex_resolve() { # --segments S --out O
  local s="" o=""
  while [ $# -gt 0 ]; do case "$1" in --segments) s="$2"; shift 2 ;; --out) o="$2"; shift 2 ;; *) echo "orc-explain: unknown argument $1" >&2; return 2 ;; esac; done
  orc_ex_validate --segments "$s" >/dev/null || return 2
  [ -n "$o" ] || { echo "orc-explain: resolve needs --out" >&2; return 2; }
  orc_ex__resolve "$s" "$o" && printf '%s\n' "$o"
}

# Static checks: each row is {level: FAIL|WARN, id, check, msg}. Rules: orc:explainer references/director.md.
orc_ex__static_checks() { # <segments> <budget>
  jq -c --argjson budget "$2" "$ORC_EX_JQ_NOTATION"'
    def words: [splits("\\s+") | select(length > 0)] | length;
    def nums: [scan("(?<![A-Za-z0-9_.])[0-9]+(?:[.,][0-9]+)*")];
    def row($l; $id; $c; $m): {level: $l, id: $id, check: $c, msg: $m};
    . as $d | ($d.facts // []) as $F
    | ([$F[] | select(.id | type == "string" and . != "") | {key: .id, value: .}] | from_entries) as $byid
    | ($d.segments // []) as $S
    | ($F | to_entries[] | .value as $f
        | if ($f.id // "") == "" then row("FAIL"; "facts[\(.key)]"; "fact"; "fact needs an id")
          elif ($f.id | type) != "string" then row("FAIL"; "facts[\(.key)]"; "fact"; "fact id must be a string")
          elif ($f.claim // "") == "" then row("FAIL"; $f.id; "fact"; "fact needs a claim")
          elif (($f.source // "") | test("^(plan|ac|qa-manifest|commit): *[^ ]") | not) then
            row("FAIL"; $f.id; "fact"; "source must start with plan:, ac:, qa-manifest: or commit:")
          else empty end),
      ($S | to_entries[] | .key as $i | .value as $g
        | ([$g.title, ($g.lines // [])[], $g.caption, $g.narration] | map(select(type == "string"))) as $texts
        | ([($g.facts // [])[] | strings | $byid[.].claim // empty] | join(" ")) as $claims
        | ($texts[] | select(gsub(pat; "") | test("\\{[^{}]*\\|"))
            | row("FAIL"; $g.id; "notation"; "malformed {shown|spoken} in: \(.)")),
          (if ($g.facts // []) | length == 0 then row("FAIL"; $g.id; "fact"; "no fact: every shown or spoken claim needs a facts[] source") else empty end),
          (($g.facts // [])[] | if type != "string" then row("FAIL"; $g.id; "fact"; "fact id \(tojson) is not a string")
            elif $byid[.] == null then row("FAIL"; $g.id; "fact"; "unknown fact id \(.)") else empty end),
          ([$texts[] | (shown, spoken) | select(test("Example data") | not) | nums[]] | unique[]
            | select(. as $n | $claims | contains($n) | not)
            | row("FAIL"; $g.id; "fact"; "number \(.) is in no cited fact claim")),
          (($g.narration // "" | spoken | words) as $w
            | if $w > 25 then row("FAIL"; $g.id; "narration"; "\($w) words; the limit is 25") else empty end),
          (if ($g.start | type) != "number" or ($g.end | type) != "number" then row("FAIL"; $g.id; "timeline"; "needs numeric start and end")
           elif $g.end <= $g.start then row("FAIL"; $g.id; "timeline"; "end \($g.end) is not after start \($g.start)")
           else
             ($g.end - $g.start) as $len
             | (if $i == 0 and $g.start != 0 then row("FAIL"; $g.id; "timeline"; "first segment starts at \($g.start), not 0") else empty end),
               (if $i > 0 and ($S[$i - 1].end | type) == "number" then
                  ($g.start - $S[$i - 1].end) as $delta
                  | if $delta > 0.01 then row("FAIL"; $g.id; "timeline"; "gap of \($delta)s after \($S[$i - 1].id)")
                    elif $delta < -0.01 then row("FAIL"; $g.id; "timeline"; "overlap of \(0 - $delta)s with \($S[$i - 1].id)")
                    else empty end
                else empty end),
               (($g.narration // "" | spoken | words) as $w
                 | if $w > 3 * $len then row("FAIL"; $g.id; "fit"; "\($w) words in \($len)s is over 3 words a second") else empty end),
               (if $g.kind == "graphic" then
                  ([$g.title, ($g.lines // [])[]] | map(select(type == "string") | shown | words) | add // 0) as $tw
                  | ([1.5, 1 + 0.3 * $tw] | max) as $need
                  | if $len < $need then row("WARN"; $g.id; "read"; "\($tw) words on screen need \($need)s; the segment has \($len)s") else empty end
                else empty end)
           end)),
      (($S | last | .end) as $e
        | if ($e | type) == "number" and $e > $budget then row("FAIL"; "film"; "budget"; "planned \($e)s is over the \($budget)s limit") else empty end)' "$1"
}

orc_ex_check() { # --segments S [--budget N] [--work W] [--qa-dir Q] [--video V] [--report R]
  local s="" budget=90 w="" q="" v="" r=""
  while [ $# -gt 0 ]; do case "$1" in
    --segments) s="$2"; shift 2 ;; --budget) budget="$2"; shift 2 ;; --work) w="$2"; shift 2 ;;
    --qa-dir) q="$2"; shift 2 ;; --video) v="$2"; shift 2 ;; --report) r="$2"; shift 2 ;;
    *) echo "orc-explain: unknown argument $1" >&2; return 2 ;; esac; done
  orc_ex_validate --segments "$s" >/dev/null || return 2
  case "$budget" in ''|*[!0-9.]*) echo "orc-explain: --budget must be a number" >&2; return 2 ;; esac
  local rows measured=null id kind src start end d
  rows="$(orc_ex__static_checks "$s" "$budget")"
  if [ -n "$w$q$v" ]; then
    if ! command -v ffprobe >/dev/null 2>&1; then
      rows="$rows"$'\n'"$(jq -cn '{level: "WARN", id: "film", check: "measured", msg: "ffprobe absent: measured checks skipped"}')"
    else
      while IFS=$'\t' read -r id kind src start end; do
        if [ -n "$w" ] && [ -f "$w/narration/$id.wav" ] && [ -n "$end" ]; then
          d="$(orc_ex__dur "$w/narration/$id.wav")"
          rows="$rows"$'\n'"$(jq -cn --arg id "$id" --argjson d "$d" --argjson len "$(awk -v a="$start" -v b="$end" 'BEGIN{print b-a}')" \
            'if $d > $len + 0.5 then {level: "FAIL", id: $id, check: "sync", msg: "narration is \($d * 10 | round / 10)s; the segment is \($len)s"} else empty end')"
        fi
        if [ -n "$q" ] && [ "$kind" = "clip" ] && [ -f "$q/$src" ] && [ -n "$end" ]; then
          d="$(orc_ex__dur "$q/$src")"
          rows="$rows"$'\n'"$(jq -cn --arg id "$id" --argjson d "$d" --argjson len "$(awk -v a="$start" -v b="$end" 'BEGIN{print b-a}')" \
            'if $d > $len + 1 then {level: "WARN", id: $id, check: "clip", msg: "clip is \($d * 10 | round / 10)s; the segment plans \($len)s"} else empty end')"
        fi
      done < <(jq -r '.segments[] | [.id, .kind, (.source // ""), (.start // "" | tostring), (.end // "" | tostring)] | @tsv' "$s")
      if [ -n "$v" ] && [ -f "$v" ]; then
        measured="$(orc_ex__dur "$v")"
        rows="$rows"$'\n'"$(jq -cn --argjson d "$measured" --argjson b "$budget" \
          'if $d > $b then {level: "FAIL", id: "film", check: "budget", msg: "film is \($d * 10 | round / 10)s; the limit is \($b)s"} else empty end')"
      fi
    fi
  fi
  local report
  report="$(printf '%s\n' "$rows" | jq -s --argjson budget "$budget" --argjson measured "$measured" \
    --argjson planned "$(jq '.segments | last | .end // null' "$s")" \
    'map(select(. != null)) | {ok: (map(select(.level == "FAIL")) | length == 0), budget: $budget, planned: $planned,
      measured: $measured, fails: map(select(.level == "FAIL") | del(.level)), warns: map(select(.level == "WARN") | del(.level))}')"
  if [ -n "$r" ]; then mkdir -p "$(dirname "$r")"; printf '%s\n' "$report" > "$r"; fi
  printf '%s' "$report" | jq -r '(.fails[] | "FAIL \(.id) \(.check): \(.msg)"), (.warns[] | "WARN \(.id) \(.check): \(.msg)")'
  if printf '%s' "$report" | jq -e '.ok' >/dev/null; then
    printf 'ok %s segments, planned %ss\n' "$(jq '.segments | length' "$s")" "$(printf '%s' "$report" | jq -r '.planned')"
  else
    return 1
  fi
}

orc_ex_setup() {
  local home; home="$(orc_ex__home)"
  mkdir -p "$home"
  cp "$(orc_ex__src)/narrate.mjs" "$(orc_ex__src)/package.json" "$(orc_ex__src)/package-lock.json" "$(orc_ex__src)/animate-piece.mjs" "$(orc_ex__src)/animate.lock" "$home/"
  if [ "${ORC_EXPLAIN_SKIP_NPM:-0}" != "1" ]; then
    # exact versions from the shipped lockfile; no lifecycle scripts from transitive deps
    (cd "$home" && npm ci --ignore-scripts --no-fund --no-audit >/dev/null)
  fi
  printf '%s\n' "$home"
}

orc_ex_narrate() { # --segments S --work W
  local s="" w=""
  while [ $# -gt 0 ]; do case "$1" in --segments) s="$2"; shift 2 ;; --work) w="$2"; shift 2 ;; *) return 2 ;; esac; done
  orc_ex_validate --segments "$s" >/dev/null || return 2
  local home; home="$(orc_ex__home)"
  export ORC_EXPLAIN_VOICE="${ORC_EXPLAIN_VOICE:-${CLAUDE_PLUGIN_OPTION_EXPLAINER_VOICE:-af_heart}}"
  [ -d "$home/node_modules/kokoro-js" ] || { echo "orc-explain: kokoro-js not installed — run: orc-explain setup" >&2; return 3; }
  orc_ex__resolve "$s" "$w/segments.resolved.json" || return 2
  node "$home/narrate.mjs" "$w/segments.resolved.json" "$w/narration"
}

orc_ex__animate_root() {
  local r="${ORC_ANIMATE_ROOT:-}"
  [ -n "$r" ] || r="$(find "$HOME/.claude/plugins/cache/animate/animate" -mindepth 3 -maxdepth 3 -path '*/skills/animate' 2>/dev/null | sort -V | tail -1)"
  [ -n "$r" ] && [ -f "$r/tools/build.mjs" ] && printf '%s' "$r"
}

# animate pieces are hand-authored canvas scenes (see animate.lock notes): the generated piece carries the brief but not
# scene code, so rendering is opt-in (ORC_ANIMATE_RENDER=1, after the scenes were authored) — default is fallback cards.
orc_ex_graphics() { # --segments S --work W
  local s="" w=""
  while [ $# -gt 0 ]; do case "$1" in --segments) s="$2"; shift 2 ;; --work) w="$2"; shift 2 ;; *) return 2 ;; esac; done
  orc_ex_validate --segments "$s" >/dev/null || return 2
  local style; style="$(jq -r '.style // empty' "$s")"; style="${style:-${CLAUDE_PLUGIN_OPTION_EXPLAINER_STYLE:-isometric}}"
  local root; root="$(orc_ex__animate_root || true)"
  [ -n "$root" ] || { echo "orc-explain: animate not installed — fallback cards will be used for graphic segments"; return 0; }
  mkdir -p "$w/graphics"
  local pieces line id dir out
  if [ "${ORC_ANIMATE_RENDER:-0}" = "1" ] && [ ! -d "$w/pieces" ]; then
    echo "orc-explain: ORC_ANIMATE_RENDER=1 but no authored pieces at $w/pieces — run graphics once without it, author src/scenes.js per brief.md, then re-run" >&2
    return 1
  fi
  if [ "${ORC_ANIMATE_RENDER:-0}" = "1" ]; then
    # render pass: reuse the authored pieces — animate-piece.mjs re-copies the example and would wipe src/scenes.js
    pieces="$(jq -c --arg w "$w" '.segments[] | select(.kind == "graphic") | {id, pieceDir: "\($w)/pieces/\(.id)"}' "$s")"
  else
    orc_ex__resolve "$s" "$w/segments.resolved.json" || return 2
    pieces="$(node "$(orc_ex__home)/animate-piece.mjs" "$w/segments.resolved.json" "$w" "$root" "$style")" || return 1
  fi
  if [ "${ORC_ANIMATE_RENDER:-0}" != "1" ]; then
    echo "orc-explain: animate pieces written to $w/pieces (scenes need authoring; set ORC_ANIMATE_RENDER=1 to render) — fallback cards will be used"
    return 0
  fi
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    id="$(printf '%s' "$line" | jq -r .id)"; dir="$(printf '%s' "$line" | jq -r .pieceDir)"
    node "$root/tools/build.mjs" "$dir" && node "$root/tools/export.mjs" "$dir" --formats 16:9 || { echo "orc-explain: animate render failed for $id — fallback card" >&2; continue; }
    out="$(find "$dir/renders" -maxdepth 1 -name 'final-[0-9]*x[0-9]*.mp4' 2>/dev/null | head -1)"
    [ -n "$out" ] && cp "$out" "$w/graphics/$id.mp4"
  done <<< "$pieces"
}

orc_ex__dur() { ffprobe -v error -show_entries format=duration -of csv=p=0 "$1" 2>/dev/null || printf '0'; }
orc_ex__font() { local f; for f in /System/Library/Fonts/Helvetica.ttc /usr/share/fonts/truetype/dejavu/DejaVuSans.ttf; do [ -f "$f" ] && { printf '%s' "$f"; return; }; done; }

# drawtext needs an ffmpeg built with libfreetype; Homebrew-minimal builds lack it.
orc_ex__has_drawtext() { grep -q ' drawtext ' < <(ffmpeg -hide_banner -filters 2>/dev/null); }

orc_ex__card() { # <out.mp4> <title> <lines-joined-by-\n> <seconds>
  local out="$1" title="$2" lines="$3" secs="$4" ff="" font t1 t2
  mkdir -p "$(dirname "$out")"
  if ! orc_ex__has_drawtext; then # no text rendering available — plain card, narration still carries the content
    echo "orc-explain: ffmpeg lacks drawtext — title card rendered without text" >&2
    ffmpeg -nostdin -v error -y -f lavfi -i "color=c=0x1d1d1b:s=1920x1080:d=$secs" -r 30 -c:v libx264 -pix_fmt yuv420p -an "$out"
    return 0
  fi
  font="$(orc_ex__font)"; [ -n "$font" ] && ff="fontfile=$font:"
  t1="$(mktemp)"; t2="$(mktemp)"; printf '%s' "$title" > "$t1"; printf '%b' "$lines" > "$t2"
  ffmpeg -nostdin -v error -y -f lavfi -i "color=c=0x1d1d1b:s=1920x1080:d=$secs" \
    -vf "drawtext=${ff}textfile=$t1:fontcolor=white:fontsize=72:x=(w-text_w)/2:y=h/2-160,drawtext=${ff}textfile=$t2:fontcolor=0xa29f98:fontsize=40:line_spacing=18:x=(w-text_w)/2:y=h/2-20" \
    -r 30 -c:v libx264 -pix_fmt yuv420p -an "$out"
  rm -f "$t1" "$t2"
}

orc_ex__segment() { # <video-in> <wav|""> <caption|""> <out.mp4> → renders video padded to max(video,narration) with audio
  local vin="$1" wav="$2" cap="$3" out="$4" vd ad target vf ff="" font tf
  vd="$(orc_ex__dur "$vin")"; ad=0; [ -n "$wav" ] && [ -f "$wav" ] && ad="$(orc_ex__dur "$wav")"
  target="$(awk -v a="$vd" -v b="$ad" 'BEGIN{printf "%.2f", (a>b?a:b)+0.3}')"
  vf="scale=1920:1080:force_original_aspect_ratio=decrease,pad=1920:1080:(ow-iw)/2:(oh-ih)/2,fps=30,tpad=stop_mode=clone:stop_duration=$(awk -v t="$target" -v v="$vd" 'BEGIN{d=t-v; printf "%.2f", (d>0?d:0)}')"
  if [ -n "$cap" ] && orc_ex__has_drawtext; then
    font="$(orc_ex__font)"; [ -n "$font" ] && ff="fontfile=$font:"
    tf="$(mktemp)"; printf '%s' "$cap" > "$tf"
    vf="$vf,drawtext=${ff}textfile=$tf:fontcolor=white:fontsize=38:box=1:boxcolor=0x00000099:boxborderw=18:x=(w-text_w)/2:y=h-120"
  fi
  if [ -n "$wav" ] && [ -f "$wav" ]; then
    ffmpeg -nostdin -v error -y -i "$vin" -i "$wav" -vf "$vf" -af "apad" -t "$target" -c:v libx264 -pix_fmt yuv420p -c:a aac -b:a 128k -ar 48000 -ac 2 "$out"
  else
    ffmpeg -nostdin -v error -y -i "$vin" -f lavfi -i anullsrc=r=48000:cl=stereo -vf "$vf" -t "$target" -c:v libx264 -pix_fmt yuv420p -c:a aac -b:a 128k -shortest "$out"
  fi
  [ -n "${tf:-}" ] && rm -f "$tf"
  return 0
}

orc_ex_assemble() { # --segments S --work W --qa-dir Q --out O
  local s="" w="" q="" o=""
  while [ $# -gt 0 ]; do case "$1" in --segments) s="$2"; shift 2 ;; --work) w="$2"; shift 2 ;; --qa-dir) q="$2"; shift 2 ;; --out) o="$2"; shift 2 ;; *) return 2 ;; esac; done
  command -v ffmpeg >/dev/null 2>&1 && command -v ffprobe >/dev/null 2>&1 || { echo "orc-explain: ffmpeg not installed — explainer skipped" >&2; return 4; }
  orc_ex_validate --segments "$s" >/dev/null || return 2
  mkdir -p "$w/segments"; local list="$w/list.txt"; : > "$list"
  orc_ex__resolve "$s" "$w/segments.resolved.json" || return 2
  local id kind title lines src cap wav vin t0=0 sd rows=""
  while IFS=$'\x1f' read -r id kind title lines src cap; do
    wav="$w/narration/$id.wav"; [ -f "$wav" ] || wav=""
    if [ "$kind" = "clip" ]; then
      vin="$q/$src"; [ -f "$vin" ] || { echo "orc-explain: clip source missing: $vin" >&2; return 1; }
    else
      vin="$w/graphics/$id.mp4"
      if [ ! -f "$vin" ]; then # fallback card when animate did not render this segment
        local secs; secs="$(awk -v a="$( [ -n "$wav" ] && orc_ex__dur "$wav" || printf 3 )" 'BEGIN{printf "%.2f", (a<3?3:a)}')"
        orc_ex__card "$vin" "$title" "$lines" "$secs"
      fi
      cap=""
    fi
    orc_ex__segment "$vin" "$wav" "$cap" "$w/segments/seg-$id.mp4"
    printf "file '%s'\n" "$w/segments/seg-$id.mp4" >> "$list"
    sd="$(orc_ex__dur "$w/segments/seg-$id.mp4")"
    rows="$rows$(jq -cn --arg id "$id" --argjson a "$t0" --argjson d "$sd" '{id: $id, start: $a, end: ($a + $d)}')"$'\n'
    t0="$(awk -v a="$t0" -v b="$sd" 'BEGIN{printf "%.3f", a+b}')"
  done < <(jq -r '.segments[] | [.id, .kind, (.title // ""), ((.lines // []) | join("\\n")), (.source // ""), (.caption // "")] | join("\u001f")' "$w/segments.resolved.json")
  ffmpeg -nostdin -v error -y -f concat -safe 0 -i "$list" -c copy "$o"
  # real segment times of the film: the beats sheet and the critic read them
  printf '%s' "$rows" | jq -s '{segments: .}' > "$w/measured.json"
  printf '%s\n' "$o"
}

# Contact sheets for orc-video-critic: beats (a frame 0.3 s into each segment), hook (every 0.5 s from 0 to 3 s),
# phone (one small frame each second, to judge text size at phone width).
orc_ex_sheets() { # --video V --work W --out D
  local v="" w="" o=""
  while [ $# -gt 0 ]; do case "$1" in --video) v="$2"; shift 2 ;; --work) w="$2"; shift 2 ;; --out) o="$2"; shift 2 ;; *) echo "orc-explain: unknown argument $1" >&2; return 2 ;; esac; done
  [ -n "$v" ] && [ -n "$o" ] || { echo "orc-explain: sheets needs --video and --out" >&2; return 2; }
  command -v ffmpeg >/dev/null 2>&1 && command -v ffprobe >/dev/null 2>&1 || { echo "orc-explain: ffmpeg not installed — no contact sheets" >&2; return 4; }
  [ -f "$v" ] || { echo "orc-explain: video not found: $v" >&2; return 1; }
  mkdir -p "$o"
  local dur n=0 t frames rows
  dur="$(orc_ex__dur "$v")"
  frames="$(mktemp -d)"
  if [ -n "$w" ] && [ -f "$w/measured.json" ]; then
    while IFS= read -r t; do
      n=$((n + 1))
      ffmpeg -nostdin -v error -y -ss "$t" -i "$v" -frames:v 1 -vf scale=480:-2 "$frames/b$(printf '%03d' "$n").png" || true
    done < <(jq -r '.segments[] | .start + 0.3' "$w/measured.json")
  else # no measured times: a frame every 5 s
    while IFS= read -r t; do
      n=$((n + 1))
      ffmpeg -nostdin -v error -y -ss "$t" -i "$v" -frames:v 1 -vf scale=480:-2 "$frames/b$(printf '%03d' "$n").png" || true
    done < <(awk -v d="$dur" 'BEGIN{for (x = 0.3; x < d; x += 5) printf "%.1f\n", x}')
  fi
  rows=$(( (n + 3) / 4 )); [ "$rows" -ge 1 ] || rows=1
  ffmpeg -nostdin -v error -y -framerate 1 -i "$frames/b%03d.png" -vf "tile=4x$rows:padding=8:color=white" -frames:v 1 "$o/beats.png"
  ffmpeg -nostdin -v error -y -i "$v" -t 3.5 -vf "fps=2,scale=480:-2,tile=4x2:padding=8:color=white" -frames:v 1 "$o/hook.png"
  rows="$(awk -v d="$dur" 'BEGIN{r = int((d + 5) / 6); print (r < 1 ? 1 : r)}')"
  ffmpeg -nostdin -v error -y -i "$v" -vf "fps=1,scale=320:-2,tile=6x$rows:padding=4:color=white" -frames:v 1 "$o/phone.png"
  rm -rf "$frames"
  printf '%s\n' "$o/beats.png" "$o/hook.png" "$o/phone.png"
}

if [ "${BASH_SOURCE[0]:-}" = "${0:-}" ]; then
  set -euo pipefail
  sub="${1:-}"; shift 2>/dev/null || true
  case "$sub" in
    validate) orc_ex_validate "$@" ;;
    check)    orc_ex_check "$@" ;;
    resolve)  orc_ex_resolve "$@" ;;
    sheets)   orc_ex_sheets "$@" ;;
    setup)    orc_ex_setup "$@" ;;
    graphics) orc_ex_graphics "$@" ;;
    narrate)  orc_ex_narrate "$@" ;;
    assemble) orc_ex_assemble "$@" ;;
    --help|-h|help|'') printf 'usage: orc-explain validate --segments S | check --segments S [--budget N] [--work W] [--qa-dir Q] [--video V] [--report R] | resolve --segments S --out O | sheets --video V --work W --out D | setup | graphics --segments S --work W | narrate --segments S --work W | assemble --segments S --work W --qa-dir Q --out O\n' ;;
    *) printf 'orc-explain: unknown subcommand %s\n' "$sub" >&2; exit 2 ;;
  esac
fi
