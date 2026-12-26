#!/usr/bin/env bash
# Smoke tests for bin/orc-state — the deterministic .orc/ state writer.
# The CLI is the single writer for .orc/orc.json + checkpoint.md; these
# cases pin the schema (orc:state-protocol) so command prose can't drift.
# Run from the repo root.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
orc_state="$repo_root/orc/bin/orc-state"

status=0
fail() { echo "verify-state-protocol: FAIL — $1"; status=1; }
pass_count=0
ok() { pass_count=$((pass_count + 1)); }

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export ORC_STATE_DIR="$tmp/.orc"

reg="$ORC_STATE_DIR/orc.json"
ckpt="$ORC_STATE_DIR/feat-x/files/checkpoint.md"

run() { bash "$orc_state" "$@"; }

# --- init ------------------------------------------------------------------
run init --command flow --total-phases 9 --branch feat/x --description "smoke session" >/dev/null

if jq -e '.schema == 1' "$reg" >/dev/null 2>&1; then ok; else fail "init: registry missing schema: 1"; fi
if jq -e '.sessions[0].sessionId == "feat-x"' "$reg" >/dev/null; then ok; else fail "init: sessionId must be sanitized branch (feat-x)"; fi
if jq -e '.sessions[0].gitBranch == "feat/x"' "$reg" >/dev/null; then ok; else fail "init: gitBranch must keep the raw name"; fi
if jq -e '.sessions[0].phase == 1 and .sessions[0].totalPhases == 9' "$reg" >/dev/null; then ok; else fail "init: phase must be int 1, totalPhases 9"; fi
if jq -e '.sessions[0].status == "in_progress"' "$reg" >/dev/null; then ok; else fail "init: status must be in_progress"; fi
if jq -e '.sessions[0].startedAt | test("^\\d{4}-\\d{2}-\\d{2}T")' "$reg" >/dev/null; then ok; else fail "init: startedAt must be ISO-8601 UTC"; fi
if [ -f "$ckpt" ]; then ok; else fail "init: checkpoint.md not created at feat-x/files/"; fi
if grep -q '^schema: 1$' "$ckpt" && grep -q '^command: flow$' "$ckpt" && grep -q '^phase: 1$' "$ckpt"; then ok; else fail "init: checkpoint frontmatter must mirror the registry"; fi
if grep -q '^## Resume digest$' "$ckpt"; then ok; else fail "init: checkpoint must carry a Resume digest section"; fi

# init on the same branch updates, never duplicates
run init --command flow --total-phases 9 --branch feat/x --description "re-init" >/dev/null
n="$(jq '.sessions | length' "$reg")"
if [ "$n" = "1" ]; then ok; else fail "init: re-init on same branch must update, not append (got $n sessions)"; fi

# --- get / phase / status / link-pr ---------------------------------------
if [ "$(run get feat-x --field command)" = "flow" ]; then ok; else fail "get --field command"; fi
run phase set 5 --label implement --branch feat/x >/dev/null
if jq -e '.sessions[0].phase == 5 and .sessions[0].phaseLabel == "implement"' "$reg" >/dev/null; then ok; else fail "phase set: registry phase/phaseLabel"; fi
if grep -q '^phase: 5$' "$ckpt" && grep -q '^phaseLabel: implement$' "$ckpt"; then ok; else fail "phase set: checkpoint mirror"; fi
run phase set 'done' --branch feat/x >/dev/null
if jq -e '.sessions[0].phase == "done"' "$reg" >/dev/null; then ok; else fail "phase set done: literal 'done' allowed"; fi
run status set paused --branch feat/x >/dev/null
if jq -e '.sessions[0].status == "paused"' "$reg" >/dev/null; then ok; else fail "status set paused"; fi
if run status set bogus --branch feat/x >/dev/null 2>&1; then fail "status set: must reject values outside the enum"; else ok; fi
run link-pr --repo orc --url "https://github.com/o/r/pull/45" --number 45 --branch feat/x >/dev/null
if jq -e '.sessions[0].linkedPRs[0].number == 45' "$reg" >/dev/null; then ok; else fail "link-pr: entry not recorded"; fi

# --- sessions (route-from-state surface) ----------------------------------
if sessions_out="$(run sessions --status paused)" && grep -q "feat-x" <<< "$sessions_out"; then ok; else fail "sessions --status paused must list feat-x"; fi
if sessions_out="$(run sessions --status in_progress)" && grep -q "feat-x" <<< "$sessions_out"; then fail "sessions --status in_progress must NOT list a paused session"; else ok; fi

# --- digest write: replaces section, enforces 30-line/2KB cap -------------
printf -- '- Done: phases 1-4\n- Next: phase 5 — dispatch implementer (plan.md)\n- Open decisions: none\n- Artifacts: plan.md\n- Suite: green @ abc1234\n' | run digest write - --branch feat/x >/dev/null
if grep -q 'green @ abc1234' "$ckpt"; then ok; else fail "digest write: content not written"; fi
if [ "$(grep -c '^## Resume digest$' "$ckpt")" = "1" ]; then ok; else fail "digest write: section must be replaced, not appended"; fi
seq 1 60 | sed 's/^/- line /' | run digest write - --branch feat/x >/dev/null 2>&1
dlines="$(awk '/^## Resume digest$/{f=1; next} /^## /{f=0} f' "$ckpt" | grep -c '^- ' || true)"
if [ "$dlines" -le 30 ]; then ok; else fail "digest write: cap not enforced ($dlines lines kept)"; fi

# --- slice ledger ----------------------------------------------------------
cat > "$tmp/slices-in.json" <<'EOF'
{"schema":1,"planPath":"plan.md","planSha256":"deadbeef","slices":[
 {"id":1,"title":"endpoint","repo":null,"estLoc":100,"parallelGroup":1,"dependsOn":[],"touchpoints":["a.ts"],"acceptance":["POST returns 202"],"status":"pending","commit":null},
 {"id":2,"title":"ui","repo":null,"estLoc":80,"parallelGroup":2,"dependsOn":[1],"touchpoints":["b.tsx"],"acceptance":["button renders"],"status":"pending","commit":null}]}
EOF
run slice init "$tmp/slices-in.json" --branch feat/x >/dev/null
if [ -f "$ORC_STATE_DIR/feat-x/files/slices.json" ]; then ok; else fail "slice init: slices.json not installed"; fi
run slice set 1 --status committed --commit abc1234 --branch feat/x >/dev/null
if jq -e '.slices[0].status == "committed" and .slices[0].commit == "abc1234"' "$ORC_STATE_DIR/feat-x/files/slices.json" >/dev/null; then ok; else fail "slice set: status/commit not recorded"; fi
if run slice set 1 --status flying --branch feat/x >/dev/null 2>&1; then fail "slice set: must reject status outside the machine"; else ok; fi
# completion query: exit 1 while matches remain, 0 when none match
if run slice list --status pending,red,escalated --branch feat/x >/dev/null; then fail "slice list: must exit 1 while slice 2 is pending"; else ok; fi
run slice set 2 --status committed --commit def5678 --branch feat/x >/dev/null
if run slice list --status pending,red,escalated --branch feat/x >/dev/null; then ok; else fail "slice list: must exit 0 when the filter matches nothing"; fi

# --- decisions (settled-decision store) ------------------------------------
run decision set driver agent-browser --provenance asked --branch feat/x >/dev/null
if jq -e '.decisions.driver.value == "agent-browser" and .decisions.driver.provenance == "asked"' \
    "$ORC_STATE_DIR/feat-x/files/decisions.json" >/dev/null 2>&1; then ok; else fail "decision set: value/provenance not recorded"; fi
if [ "$(run decision get driver --branch feat/x)" = "agent-browser" ]; then ok; else fail "decision get: wrong value"; fi
# write-once: same key without --supersede must fail; with it, must win
if run decision set driver chrome --provenance asked --branch feat/x >/dev/null 2>&1; then fail "decision set: re-set without --supersede must fail"; else ok; fi
run decision set driver chrome --provenance asked --supersede --branch feat/x >/dev/null
if [ "$(run decision get driver --branch feat/x)" = "chrome" ]; then ok; else fail "decision set --supersede: not applied"; fi
if run decision set foo bar --provenance vibes --branch feat/x >/dev/null 2>&1; then fail "decision set: must reject provenance outside the enum"; else ok; fi
if run decision get missing-key --branch feat/x >/dev/null 2>&1; then fail "decision get: missing key must exit 1"; else ok; fi

# --- jira bind/unbind ------------------------------------------------------
run jira bind JRA-123 --branch feat/x >/dev/null
if jq -e '.sessions[0].jiraTicket == "JRA-123"' "$reg" >/dev/null; then ok; else fail "jira bind: key not recorded"; fi
if grep -q '^jiraTicket: JRA-123$' "$ckpt"; then ok; else fail "jira bind: checkpoint mirror missing jiraTicket"; fi
if run jira bind lowercase-1 --branch feat/x >/dev/null 2>&1; then fail "jira bind: must reject malformed keys"; else ok; fi
run jira unbind --branch feat/x >/dev/null
if jq -e '.sessions[0].jiraTicket == null' "$reg" >/dev/null; then ok; else fail "jira unbind: key not cleared"; fi

# --- verify ----------------------------------------------------------------
if run verify feat-x >/dev/null 2>&1; then ok; else fail "verify: healthy session must pass"; fi
jq '(.sessions[0].phase) = 99' "$reg" > "$reg.tmp" && mv "$reg.tmp" "$reg"
if run verify feat-x >/dev/null 2>&1; then fail "verify: must flag registry/checkpoint mismatch"; else ok; fi
jq '(.sessions[0].phase) = "done"' "$reg" > "$reg.tmp" && mv "$reg.tmp" "$reg"

# --- migrate: legacy vocabulary -> schema 1 --------------------------------
cat > "$reg" <<'EOF'
{"sessions":[{"branch":"old-x","gitBranch":"old/x","command":"debug","description":"legacy",
 "session_id":"ulid123","current_phase":3,"total_phases":6,"status":"in_progress",
 "created_at":"2026-01-01T00:00:00Z","phase":"released-thing"}]}
EOF
run migrate >/dev/null
if jq -e '.schema == 1' "$reg" >/dev/null; then ok; else fail "migrate: must stamp schema: 1"; fi
if jq -e '.sessions[0].sessionId == "old-x"' "$reg" >/dev/null; then ok; else fail "migrate: sessionId must come from sanitized branch, not legacy session_id"; fi
if jq -e '.sessions[0].phase == 3 and .sessions[0].phaseLabel == "released-thing"' "$reg" >/dev/null; then ok; else fail "migrate: current_phase -> phase int; string phase -> phaseLabel"; fi
if jq -e '.sessions[0] | has("session_id") or has("current_phase") or has("created_at") or has("total_phases")' "$reg" >/dev/null; then fail "migrate: banned legacy keys must be removed"; else ok; fi
if jq -e '.sessions[0].totalPhases == 6' "$reg" >/dev/null; then ok; else fail "migrate: total_phases -> totalPhases"; fi
if jq -e '.sessions[0].startedAt == "2026-01-01T00:00:00Z"' "$reg" >/dev/null; then ok; else fail "migrate: created_at -> startedAt"; fi

# --- line (shared one-line live-session summary) ---------------------------
# Contract: one line of compact JSON; exit 0 + EMPTY stdout when no live
# session / no registry / no branch — statusline-safe, unlike `current`.
export ORC_STATE_DIR="$tmp/.orc-line"
run init --command flow --total-phases 9 --branch feat/line-a --description "line test" >/dev/null
run phase set 6 --label implement --branch feat/line-a >/dev/null
run jira bind PROJ-142 --branch feat/line-a >/dev/null
cat > "$tmp/line-slices.json" <<'EOF'
{"schema":1,"planPath":"plan.md","planSha256":"x","slices":[
 {"id":1,"title":"a","status":"committed","commit":"aaa1111"},
 {"id":2,"title":"b","status":"skipped","commit":null},
 {"id":3,"title":"c","status":"pending","commit":null}]}
EOF
run slice init "$tmp/line-slices.json" --branch feat/line-a >/dev/null

out="$(run line --branch feat/line-a)"
if [ "$(printf '%s\n' "$out" | wc -l | tr -d ' ')" = "1" ]; then ok; else fail "line: output must be exactly one line"; fi
if printf '%s' "$out" | jq -e '.command == "flow" and .phase == 6 and .totalPhases == 9 and .phaseLabel == "implement" and .jiraTicket == "PROJ-142"' >/dev/null; then ok; else fail "line: session fields wrong: $out"; fi
if printf '%s' "$out" | jq -e '.slicesDone == 2 and .slicesTotal == 3' >/dev/null; then ok; else fail "line: slices summary wrong (done=committed+skipped): $out"; fi
if printf '%s' "$out" | jq -e '.title == "orc: flow feat/line-a [6]"' >/dev/null; then ok; else fail "line: title format wrong: $out"; fi

# freshest-in_progress fallback when the asked branch has no session
out="$(run line --branch no/such-branch)"
if printf '%s' "$out" | jq -e '.command == "flow"' >/dev/null; then ok; else fail "line: must fall back to freshest live session"; fi

# completed sessions are invisible
run status set completed --branch feat/line-a >/dev/null
if [ -z "$(run line --branch feat/line-a)" ]; then ok; else fail "line: completed session must yield empty output"; fi
if run line --branch feat/line-a >/dev/null 2>&1; then ok; else fail "line: empty case must still exit 0"; fi

# no registry at all -> exit 0, empty, silent
if out="$(ORC_STATE_DIR="$tmp/.orc-void" run line --branch feat/line-a 2>&1)" && [ -z "$out" ]; then ok; else fail "line: missing registry must be exit-0 empty silent, got: $out"; fi

# legacy entry (post-migrate vocabulary) renders null-safe
export ORC_STATE_DIR="$tmp/.orc-line-legacy"
mkdir -p "$ORC_STATE_DIR"
cat > "$ORC_STATE_DIR/orc.json" <<'EOF'
{"sessions":[{"branch":"old-x","gitBranch":"old/x","status":"in_progress","phase":"released-thing","startedAt":"2026-01-01T00:00:00Z"}]}
EOF
out="$(run line --branch old/x)"
if printf '%s' "$out" | jq -e '.command == "session" and .title == "orc: session old/x [released-thing]"' >/dev/null; then ok; else fail "line: legacy null-safety broken: $out"; fi
export ORC_STATE_DIR="$tmp/.orc"

# --- vocabulary ban: legacy state fields must not reappear in prose --------
# (schema.md's migration section is the one allowed mention, so commands and
# agents are the scope — the recipe literally isn't spelled anywhere else.)
banned='session_id|current_phase|total_phases|created_at|updated_at|branchSanitized'
hits="$(grep -rnE "$banned" "$repo_root/orc/commands" "$repo_root/orc/agents" 2>/dev/null | grep -v -- '--total-phases' || true)"
if [ -z "$hits" ]; then ok; else
  fail "banned legacy state vocabulary in commands/agents:
$hits"
fi

# --- reference closure: state-touching commands defer to the protocol ------
closure_miss=""
for f in "$repo_root"/orc/commands/*.md; do
  if grep -qE 'checkpoint\.md|orc\.json' "$f"; then
    if ! grep -qE 'orc:state-protocol|orc-state ' "$f"; then
      closure_miss="$closure_miss $(basename "$f")"
    fi
  fi
done
if [ -z "$closure_miss" ]; then ok; else
  fail "commands mention checkpoint.md/orc.json without deferring to orc:state-protocol or orc-state:$closure_miss"
fi

# --- verb existence: every orc-state verb used in prose exists in the CLI --
used_verbs="$(grep -rhoE 'orc-state (init|current|get|sessions|phase|status|link-pr|digest|slice|verify|migrate|[a-z-]+)' \
  "$repo_root/orc/commands" "$repo_root/orc/skills" 2>/dev/null | awk '{print $2}' | sort -u || true)"
for v in $used_verbs; do
  if ! grep -qE "^  $v\)|^  ${v}\|" "$orc_state" && ! grep -qE "^\s+${v}\)" "$orc_state"; then
    fail "orc-state verb '$v' referenced in prose but missing from bin/orc-state"
  else
    ok
  fi
done

# --- checkpoint --auto: mechanical section; Resume digest untouched ---------
export ORC_STATE_DIR="$tmp/.orc-ck"
ckpt="$ORC_STATE_DIR/feat-x/files/checkpoint.md"
run init --command flow --total-phases 9 --branch feat/x >/dev/null
printf -- '- Done: phase 4\n- Next: phase 5\n' | run digest write - --branch feat/x >/dev/null
ck_repo="$tmp/ck-repo"
git init -q -b feat/x "$ck_repo"
git -C "$ck_repo" -c user.email=t@t -c user.name=t -c commit.gpgsign=false commit -q --allow-empty -m "base commit"
printf 'x\n' > "$ck_repo/dirty.txt"
digest_of() { awk '/^## Resume digest$/{f=1; next} /^## /{f=0} f' "$ckpt"; }
digest_before="$(digest_of)"
(cd "$ck_repo" && run checkpoint --auto --trigger auto --branch feat/x >/dev/null)
if grep -q '^## Auto-checkpoint$' "$ckpt"; then ok; else fail "checkpoint --auto: section missing"; fi
if grep -q 'base commit' "$ckpt"; then ok; else fail "checkpoint --auto: HEAD subject missing"; fi
if grep -q 'dirty.txt' "$ckpt"; then ok; else fail "checkpoint --auto: dirty paths missing"; fi
if grep -q 'trigger: auto' "$ckpt"; then ok; else fail "checkpoint --auto: trigger missing"; fi
(cd "$ck_repo" && run checkpoint --auto --trigger manual --branch feat/x >/dev/null)
if [ "$(grep -c '^## Auto-checkpoint$' "$ckpt")" = "1" ]; then ok; else fail "checkpoint --auto: section must be replaced, not appended"; fi
if [ "$(digest_of)" = "$digest_before" ]; then ok; else fail "checkpoint --auto: Resume digest must be untouched"; fi
if grep -q '^schema: 1$' "$ckpt"; then ok; else fail "checkpoint --auto: frontmatter mirror lost"; fi

# PreCompact hook: subagent compactions are a no-op; no session exits 0 silently
hook="$repo_root/orc/hooks/scripts/pre-compact-checkpoint.sh"
before="$(cat "$ckpt")"
(cd "$ck_repo" && printf '{"trigger":"auto","agent_id":"a1"}' | CLAUDE_PLUGIN_ROOT="$repo_root/orc" bash "$hook")
if [ "$(cat "$ckpt")" = "$before" ]; then ok; else fail "pre-compact hook: subagent compaction must not checkpoint"; fi
(cd "$ck_repo" && printf '{"trigger":"auto"}' | CLAUDE_PLUGIN_ROOT="$repo_root/orc" bash "$hook")
if grep -q 'trigger: auto' "$ckpt"; then ok; else fail "pre-compact hook: main-session compaction must checkpoint"; fi
out="$(cd "$tmp" && printf '{}' | ORC_STATE_DIR="$tmp/none" CLAUDE_PLUGIN_ROOT="$repo_root/orc" bash "$hook" 2>&1; echo "rc=$?")"
if [ "$out" = "rc=0" ]; then ok; else fail "pre-compact hook: no session must exit 0 silently, got: $out"; fi

# --- usage ledger: per-agent token/time rows, summarized per agent type ----
export ORC_STATE_DIR="$tmp/.orc-usage"
run init --command flow --total-phases 9 --branch feat/x >/dev/null
run usage add --agent orc-implementer --model sonnet --in 1000 --out 200 --ms 5000 --branch feat/x
run usage add --agent orc-implementer --model sonnet --in 500 --out 100 --ms 2000 --branch feat/x
run usage add --agent orc-pr-reviewer --model opus --in 3000 --out 400 --ms 9000 --branch feat/x
ledger="$ORC_STATE_DIR/feat-x/files/usage.jsonl"
if [ "$(wc -l < "$ledger" | tr -d ' ')" = "3" ]; then ok; else fail "usage add: one JSON line per call"; fi
if jq -e -s '.[0] | .agent == "orc-implementer" and .in == 1000 and (.at | test("^\\d{4}-"))' "$ledger" >/dev/null; then ok; else fail "usage add: row shape"; fi
summary="$(run usage summary --branch feat/x)"
if printf '%s' "$summary" | jq -e '.[] | select(.agent == "orc-implementer") | .runs == 2 and .in == 1500 and .out == 300 and .ms == 7000' >/dev/null; then ok; else fail "usage summary: per-agent totals, got $summary"; fi
if printf '%s' "$summary" | jq -e '.[0].agent == "orc-pr-reviewer"' >/dev/null; then ok; else fail "usage summary: costliest (input+output) first"; fi
if run usage add --agent x --in nope --branch feat/x >/dev/null 2>&1; then fail "usage add: non-numeric tokens must be rejected"; else ok; fi
if [ "$(run usage summary --branch feat/none 2>/dev/null || echo '[]')" = "[]" ]; then ok; else fail "usage summary: no session -> []"; fi

# --- close --merged: one verb finishes a merged session --------------------
export ORC_STATE_DIR="$tmp/.orc-close"
run init --command flow --total-phases 9 --branch feat/x >/dev/null
close_reg="$ORC_STATE_DIR/orc.json"
close_ckpt="$ORC_STATE_DIR/feat-x/files/checkpoint.md"
rc=0; run close --branch feat/x >/dev/null 2>&1 || rc=$?
if [ "$rc" = "2" ]; then ok; else fail "close: without --merged must exit 2 (got $rc)"; fi
if jq -e '.sessions[0].status == "in_progress"' "$close_reg" >/dev/null; then ok; else fail "close: refused call must leave status untouched"; fi
run close --merged --branch feat/x >/dev/null
if jq -e '.sessions[0].status == "completed" and .sessions[0].phase == "done" and .sessions[0].phaseLabel == "closed"' "$close_reg" >/dev/null; then ok; else fail "close --merged: registry must be completed / done / closed"; fi
if grep -q '^status: completed$' "$close_ckpt"; then ok; else fail "close --merged: checkpoint frontmatter must mirror status: completed"; fi
rc=0; run close --merged --branch feat/none >/dev/null 2>&1 || rc=$?
if [ "$rc" = "1" ]; then ok; else fail "close --merged: unknown branch must exit 1 (got $rc)"; fi

if [ "$status" -eq 0 ]; then
  echo "verify-state-protocol: OK ($pass_count cases)"
fi
exit "$status"
