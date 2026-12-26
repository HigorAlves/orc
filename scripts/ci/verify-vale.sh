#!/usr/bin/env bash
# Vale gate for the authoring standard: the ASD-STE100 rules in .vale/styles/STE
# (orc/skills/skill-writing/references/AUTHORING-STANDARD.md).
#
#   verify-vale.sh [<base-ref>]   compare with the merge base of <base-ref> (default origin/main)
#
# Vale has no baseline, so this script decides which hits fail:
#   1. Error rules (unapproved words, phrasal verbs) on every line of the
#      agent-facing files: orc/commands, orc/agents, orc/skills/*/SKILL.md.
#   2. Error and warning rules on each line that the branch adds or changes,
#      in every Markdown file except codex/ (generated) and orc/evals/ (test data).
# Suggestion rules (passive, compound tense, one verb) never fail.
# Frontmatter is skipped: verify-ste.sh budgets the description.
# Hits in vale.ini-ignored text (quotes, code, tables) never appear.
# The working tree counts, so a local run also checks uncommitted edits.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$repo_root"
base="${1:-origin/main}"

for tool in vale jq git; do
  command -v "$tool" >/dev/null || { echo "verify-vale: $tool is not installed" >&2; exit 2; }
done
mb="$(git merge-base "$base" HEAD)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT

# Vale JSON → "file<TAB>line<TAB>check<TAB>message".
# Vale reads copies with blank frontmatter lines. Line numbers stay the same,
# and a frontmatter that a strict YAML parser rejects cannot stop the run.
alerts() {
  local level="$1"; shift
  [ "$#" -gt 0 ] || return 0
  local f src="$tmp/src" out="$tmp/vale.json"
  rm -rf "$src"
  for f in "$@"; do
    mkdir -p "$src/$(dirname "$f")"
    awk 'NR==1 && $0=="---" { fm = 1; print ""; next }
         fm { if ($0 == "---") fm = 0; print ""; next }
         { print }' "$f" > "$src/$f"
  done
  if ! (cd "$src" && vale --config="$repo_root/.vale.ini" --no-exit --output=JSON \
        --minAlertLevel="$level" "$@") > "$out"; then
    echo "verify-vale: vale failed:" >&2; cat "$out" >&2; exit 2
  fi
  jq -r 'to_entries[] | .key as $f | .value[] | [$f, .Line, .Check, .Message] | @tsv' "$out"
}

# 1. Error rules on the agent-facing files.
agent_files=()
while IFS= read -r f; do agent_files+=("$f"); done < <(
  { find orc/commands orc/agents -maxdepth 1 -name '*.md'; find orc/skills -maxdepth 2 -name SKILL.md; } | sort)
alerts error "${agent_files[@]}" > "$tmp/fail"

# 2. Error and warning rules on added lines.
changed=()
while IFS= read -r f; do [ -f "$f" ] && changed+=("$f"); done < <(
  { git diff --name-only --diff-filter=AMR "$mb" -- '*.md'
    git ls-files --others --exclude-standard -- '*.md'; } \
  | grep -vE '^(codex|orc/evals)/' | sort -u)

if [ "${#changed[@]}" -gt 0 ]; then
  # "file<TAB>line" for each added line: tracked edits from the diff, untracked files in full.
  # Count only "+" lines: a user setting such as diff.interHunkContext puts context lines in a hunk.
  git diff --no-color --no-ext-diff --src-prefix=a/ --dst-prefix=b/ -U0 "$mb" -- "${changed[@]}" | awk '
    /^diff --git / { hunk = 0; next }
    !hunk && /^\+\+\+ b\// { f = substr($0, 7); next }
    /^@@ / { split($3, a, ","); ln = substr(a[1], 2) + 0; hunk = 1; next }
    hunk && /^\+/ { print f "\t" ln; ln++; next }
    hunk && /^ / { ln++ }' > "$tmp/added"
  while IFS= read -r f; do
    awk -v f="$f" '{print f "\t" NR}' "$f" >> "$tmp/added"
  done < <(git ls-files --others --exclude-standard -- "${changed[@]}")

  alerts warning "${changed[@]}" \
    | awk -F'\t' 'NR==FNR {add[$1 FS $2]; next} ($1 FS $2) in add' "$tmp/added" - >> "$tmp/fail"
fi

sort -u -t$'\t' -k1,1 -k2,2n -k3,3 "$tmp/fail" -o "$tmp/fail"
if [ -s "$tmp/fail" ]; then
  awk -F'\t' '{printf "verify-vale: %s:%s: %s: %s\n", $1, $2, $3, $4}' "$tmp/fail"
  echo "verify-vale: $(wc -l < "$tmp/fail" | tr -d ' ') hits. Rules: .vale/styles/STE. Standard: orc/skills/skill-writing/references/AUTHORING-STANDARD.md"
  exit 1
fi
echo "verify-vale: OK (${#agent_files[@]} agent-facing files, ${#changed[@]} changed files since $(git rev-parse --short "$mb"))"
