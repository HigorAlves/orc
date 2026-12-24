#!/usr/bin/env bash
# Controlled-language + size lint for orc's agent-facing files (the authoring
# standard: orc/skills/skill-writing/references/AUTHORING-STANDARD.md).
#
#   verify-ste.sh            check against scripts/ci/precision-baseline.json (CI)
#   verify-ste.sh --update   rewrite the baseline from the current tree
#   verify-ste.sh --report   print per-file metrics, worst first
#   verify-ste.sh --where F  print the lines behind the counts of one file
#
# Hard failures: a file absent from the baseline (new) that exceeds a cap or
# has a semicolon. Ratchet: a file in the baseline may not exceed its recorded
# long-step, non-imperative, passive, semicolon, body-byte or description counts.
# Words and sentence length: Vale (.vale/styles/STE, scripts/ci/verify-vale.sh).
# Prose only — fenced code and frontmatter are skipped. Heuristics, not grammar:
# the counts are a ratchet, not a verdict. Run from the repo root.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$repo_root"
baseline="scripts/ci/precision-baseline.json"
mode="${1:-check}"
case "$mode" in
  check|--update|--report|--where) ;;
  *) echo "usage: verify-ste.sh [--update | --report | --where <file>]" >&2; exit 2 ;;
esac

# Size caps (bytes) for files NOT yet in the baseline (new files).
cap_command=6144
cap_agent=8192
cap_skill=6144          # without references/
cap_skill_with_refs=8192
cap_desc=200            # description + when_to_use chars, skills + commands
cap_desc_agent=250

# ---- helpers ----------------------------------------------------------------

# Prose of a markdown file: drop frontmatter and fenced code blocks.
prose() {
  awk '
    NR==1 && $0=="---" { infm=1; next }
    infm && $0=="---" { infm=0; next }
    infm { next }
    /^```/ { fence=!fence; next }
    fence { next }
    { print }
  ' "$1"
}

# Metrics for one file: long notimp passive semi (space separated).
# With a second argument "where", print each hit as "<line>: <rule>: <text>" instead.
# A "step" is a list line; the limit is 15 under procedural headings
# (Phase|Workflow|Steps|Process|Mode|Protocol|Loop), else 20.
# semi counts semicolons outside inline code and HTML entities (STE Rule 8.1).
# Frontmatter and fenced code are skipped, as in prose().
metrics() {
  awk -v where="${2:-}" '
    function words(s,  n) { gsub(/`[^`]*`/, "x", s); n = split(s, a, /[[:space:]]+/); return n }
    function hit(rule) { if (where) printf "%d: %s: %s\n", NR, rule, substr($0, 1, 110) }
    NR==1 && $0=="---" { infm=1; next }
    infm && $0=="---" { infm=0; next }
    infm { next }
    /^```/ { fence=!fence; next }
    fence { next }
    /^#/ { proc = ($0 ~ /Phase|Workflow|Steps|Process|Mode|Protocol|Loop/) ? 1 : 0; next }
    /^[[:space:]]*([0-9]+\.|-|\*|\[ \])[[:space:]]+/ {
      line = $0
      sub(/^[[:space:]]*([0-9]+\.|-|\*|\[ \])[[:space:]]+/, "", line)
      if (line ~ /^\|/) next
      limit = proc ? 15 : 20
      if (words(line) > limit) { long++; hit("long step (" words(line) " words, limit " limit ")") }
      if (proc) {
        head = line
        gsub(/\*\*/, "", head); gsub(/`/, "", head)
        sub(/^[^A-Za-z]*/, "", head)
        split(head, w, /[^A-Za-z]/)
        if (w[1] ~ /^(The|A|An|This|That|These|Those|It|Each|Every|Any|Optional|Default|Both|Your|Our|No|One|Two|Three|Four|Five|Also|Then)$/) { notimp++; hit("step does not open with a verb") }
      }
    }
    { lo = " " tolower($0) " "; if (lo ~ /[^a-z](is|are|was|were|be|been|being|gets|get|got) ([a-z]+ed|built|written|read|run|set|done|made|sent|shown|given|kept|left|put|found|held)[^a-z]/) { passive++; hit("passive") } }
    { s = $0; gsub(/`[^`]*`/, "", s); gsub(/&[A-Za-z0-9#]+;/, "", s); n = gsub(/;/, "", s); if (n) { semi += n; hit("semicolon") } }
    END { if (!where) printf "%d %d %d %d\n", long+0, notimp+0, passive+0, semi+0 }
  ' "$1"
}

# description + when_to_use length from frontmatter.
desc_len() {
  awk '
    NR==1 && $0!="---" { exit }
    NR==1 { next }
    /^---$/ { exit }
    /^(description|when_to_use):/ { sub(/^[a-z_]+:[[:space:]]*/, ""); gsub(/^"|"$/, ""); n += length($0) }
    END { print n+0 }
  ' "$1"
}

kind_of() {
  case "$1" in
    orc/commands/*) echo command ;;
    orc/agents/*) echo agent ;;
    *) if [ -d "$(dirname "$1")/references" ]; then echo skill_refs; else echo skill; fi ;;
  esac
}

cap_bytes_for() {
  case "$1" in
    command) echo "$cap_command" ;; agent) echo "$cap_agent" ;;
    skill) echo "$cap_skill" ;; skill_refs) echo "$cap_skill_with_refs" ;;
  esac
}
cap_desc_for() { if [ "$1" = agent ]; then echo "$cap_desc_agent"; else echo "$cap_desc"; fi; }

if [ "$mode" = "--where" ]; then
  f="${2:-}"
  [ -f "$f" ] || { echo "usage: verify-ste.sh --where <file>" >&2; exit 2; }
  metrics "$f" where | sed "s|^|$f:|"
  exit 0
fi

files=()
while IFS= read -r f; do files+=("$f"); done < <(find orc/commands orc/agents -maxdepth 1 -name "*.md" -print; find orc/skills -maxdepth 2 -name SKILL.md -print | sort)

status=0

# ---- metrics ----------------------------------------------------------------
tmp="$(mktemp)"; trap 'rm -f "$tmp"' EXIT
for f in "${files[@]}"; do
  read -r long notimp passive semi < <(metrics "$f")
  bytes=$(prose "$f" | wc -c | tr -d ' ')   # body only: frontmatter is budgeted by desc, code is skipped
  desc=$(desc_len "$f")
  printf '%s %s %s %s %s %s %s %s\n' "$f" "$(kind_of "$f")" "$long" "$notimp" "$passive" "$bytes" "$desc" "$semi" >> "$tmp"
done

if [ "$mode" = "--update" ]; then
  jq -Rn '
    [inputs | split(" ") | {key: .[0], value: {kind: .[1], long: (.[2]|tonumber), notimp: (.[3]|tonumber), passive: (.[4]|tonumber), semi: (.[7]|tonumber), bytes: (.[5]|tonumber), desc: (.[6]|tonumber)}}]
    | from_entries | {files: .}' "$tmp" > "$baseline"
  echo "verify-ste: baseline rewritten ($(jq '.files | length' "$baseline") files)"
  awk '{l+=$3; n+=$4; p+=$5; s+=$8; d+=$7} END {printf "verify-ste: totals long=%d notimp=%d passive=%d semi=%d desc_chars=%d\n", l, n, p, s, d}' "$tmp"
  exit 0
fi

if [ "$mode" = "--report" ]; then
  echo "file                                               long notimp passive semi  bytes desc"
  sort -k3,3nr -k4,4nr -k8,8nr "$tmp" | awk '{printf "%-50s %4d %6d %7d %4d %6d %4d\n", $1, $3, $4, $5, $8, $6, $7}'
  awk '{l+=$3; n+=$4; p+=$5; s+=$8; d+=$7} END {printf "totals: long=%d notimp=%d passive=%d semi=%d desc_chars=%d\n", l, n, p, s, d}' "$tmp"
  exit 0
fi

# ---- module codes: every phase module opens with its code -----------------------
while IFS= read -r m; do
  grep -qE '^<!-- orc:[a-z0-9-]+/[A-Za-z0-9.-]+ -->$' < <(head -1 "$m") && continue
  echo "verify-ste: $m: first line must be the module code <!-- orc:<command>/P<N> -->"; status=1
done < <({ find orc/skills/phases/references -mindepth 2 -name '*.md'; find orc/skills -path '*/references/PHASE-*.md' -not -path '*/phases/*'; } | sort)

# ---- check -------------------------------------------------------------------
[ -f "$baseline" ] || { echo "verify-ste: $baseline missing — run scripts/ci/verify-ste.sh --update"; exit 1; }

tighten=0
while read -r f kind long notimp passive bytes desc semi; do
  if jq -e --arg f "$f" '.files[$f]' "$baseline" >/dev/null; then
    # shellcheck disable=SC2034  # read through indirect expansion below
    read -r b_long b_notimp b_passive b_bytes b_desc b_semi < <(jq -r --arg f "$f" '.files[$f] | "\(.long) \(.notimp) \(.passive) \(.bytes) \(.desc) \(.semi)"' "$baseline")
    for m in long notimp passive bytes desc semi; do
      cur="${!m}"; b="b_$m"; base="${!b}"
      if [ "$cur" -gt "$base" ]; then
        echo "verify-ste: $f: $m rose $base → $cur (ratchet: a file may only improve)"; status=1
      elif [ "$cur" -lt "$base" ]; then tighten=1; fi
    done
  else
    cap=$(cap_bytes_for "$kind"); dcap=$(cap_desc_for "$kind")
    [ "$bytes" -le "$cap" ] || { echo "verify-ste: $f: new $kind is $bytes bytes (cap $cap)"; status=1; }
    [ "$desc" -le "$dcap" ] || { echo "verify-ste: $f: new $kind description is $desc chars (cap $dcap)"; status=1; }
    [ "$long" -eq 0 ] || { echo "verify-ste: $f: new file has $long steps over the word limit"; status=1; }
    [ "$notimp" -eq 0 ] || { echo "verify-ste: $f: new file has $notimp steps not opening with a verb"; status=1; }
    [ "$semi" -eq 0 ] || { echo "verify-ste: $f: new file has $semi semicolons (STE Rule 8.1: write two sentences)"; status=1; }
  fi
done < "$tmp"

if [ "$status" -eq 0 ]; then
  echo "verify-ste: OK ($(wc -l < "$tmp" | tr -d ' ') files within ratchet/caps)"
  [ "$tighten" -eq 0 ] || echo "verify-ste: note — some files improved; run scripts/ci/verify-ste.sh --update to tighten the baseline"
fi
exit "$status"
