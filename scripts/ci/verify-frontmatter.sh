#!/usr/bin/env bash
# Lint plugin frontmatter against orc's house conventions (orc:write-a-skill):
#   skills:   name == dir name, kebab-case, <=64 chars; description present, <=1024 chars.
#   agents:   name present and orc- prefixed; description present.
#   commands: description present.
#   all three: model/effort, when set, are values Claude Code accepts;
#              a description with colon-space is quoted (ADR 0005).
# Run from the repo root. An optional first argument lints another tree
# (used by verify-frontmatter-fixtures.sh).
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "${1:-$repo_root}"

status=0

# Print the value of a frontmatter scalar key from the first --- block.
fm_value() {
  local file="$1" key="$2"
  awk -v k="$key" '
    NR==1 && $0!="---" { exit }
    NR==1 { infm=1; next }
    infm && $0=="---" { exit }
    infm {
      if (match($0, "^" k ":[[:space:]]*")) { print substr($0, RLENGTH+1); exit }
    }
  ' "$file"
}

# model: an alias, inherit, or a full claude-* ID. effort: a level the Claude 5
# lineup accepts (ultracode is a session setting, not an effort level).
check_model_effort() {
  local file="$1" model effort
  model="$(fm_value "$file" model)"
  effort="$(fm_value "$file" effort)"
  if [ -n "$model" ] && ! grep -qE '^(inherit|haiku|sonnet|opus|fable|best|claude-[a-z0-9-]+)$' <<< "$model"; then
    echo "verify-frontmatter: $file model '$model' is not an alias (haiku|sonnet|opus|fable|best), inherit, or a claude-* ID"; status=1
  fi
  if [ -n "$effort" ] && ! grep -qE '^(low|medium|high|xhigh|max)$' <<< "$effort"; then
    echo "verify-frontmatter: $file effort '$effort' is not one of low|medium|high|xhigh|max"; status=1
  fi
}

# ADR 0005: a plain (unquoted) description or when_to_use with ": " or a final ":"
# is a second YAML mapping, so the whole frontmatter stops loading. Quote it.
check_colon_space() {
  local file="$1" key raw
  for key in description when_to_use; do
    raw="$(fm_value "$file" "$key")"
    case "$raw" in ''|\"*|\'*|'>'*|'|'*) continue ;; esac
    case "$raw" in
      *': '*|*':') echo "verify-frontmatter: $file $key has an unquoted colon-space; quote the value (ADR 0005)"; status=1 ;;
    esac
  done
}

for f in orc/skills/*/SKILL.md orc/agents/*.md orc/commands/*.md; do
  [ -f "$f" ] || continue
  check_model_effort "$f"
  check_colon_space "$f"
done

# Skills
for skill_md in orc/skills/*/SKILL.md; do
  dir="$(basename "$(dirname "$skill_md")")"
  name="$(fm_value "$skill_md" name)"
  desc="$(fm_value "$skill_md" description)"
  if [ -z "$name" ]; then
    echo "verify-frontmatter: $skill_md missing 'name:'"; status=1; continue
  fi
  if [ "$name" != "$dir" ]; then
    echo "verify-frontmatter: $skill_md name '$name' != directory '$dir'"; status=1
  fi
  if ! grep -qE '^[a-z0-9]+(-[a-z0-9]+)*$' <<< "$name"; then
    echo "verify-frontmatter: skill name '$name' is not kebab-case"; status=1
  fi
  if [ "${#name}" -gt 64 ]; then
    echo "verify-frontmatter: skill name '$name' exceeds 64 chars"; status=1
  fi
  if [ -z "$desc" ]; then
    echo "verify-frontmatter: $skill_md missing 'description:'"; status=1
  elif [ "${#desc}" -gt 1024 ]; then
    echo "verify-frontmatter: $skill_md description is ${#desc} chars (>1024)"; status=1
  elif [ "${#desc}" -gt 300 ]; then
    # Soft warning only — the description catalog is always-resident context;
    # keep entries to trigger + boundary (see orc:writing-for-agents).
    echo "verify-frontmatter: note — $skill_md description is ${#desc} chars (>300; trigger+boundary target)"
  fi
done

# Agents
for agent in orc/agents/*.md; do
  name="$(fm_value "$agent" name)"
  desc="$(fm_value "$agent" description)"
  if [ -z "$name" ]; then
    echo "verify-frontmatter: $agent missing 'name:'"; status=1
  elif [ "${name#orc-}" = "$name" ]; then
    echo "verify-frontmatter: agent name '$name' is not 'orc-' prefixed"; status=1
  fi
  if [ -z "$desc" ]; then
    echo "verify-frontmatter: $agent missing 'description:'"; status=1
  fi
done

# Commands
for cmd in orc/commands/*.md; do
  desc="$(fm_value "$cmd" description)"
  if [ -z "$desc" ]; then
    echo "verify-frontmatter: $cmd missing 'description:'"; status=1
  fi
done

if [ "$status" -eq 0 ]; then
  echo "verify-frontmatter: OK (skill names, agent prefixes, descriptions, model/effort all conform)"
fi
exit "$status"
