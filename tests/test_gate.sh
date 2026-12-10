#!/usr/bin/env bash
# Behaviour of plugins/crewchief/scripts/crewchief-gate.sh (the opt-in blocking gate).
# The script runs with a clean environment (env -i), like test_hook.sh.

GATE=$ROOT/plugins/crewchief/scripts/crewchief-gate.sh

# gate MODE JSON [VAR=value ...]: run the real script with the block option on.
gate() {
  local mode=$1 json=$2
  shift 2
  assert_file "$GATE" "gate script missing"
  printf '%s' "$json" >"$TEST_TMP/.stdin"
  run env -i PATH="$PATH" HOME="$TEST_TMP/home" TMPDIR="$TEST_TMP" \
    CLAUDE_PLUGIN_DATA="$TEST_TMP/data" CLAUDE_PLUGIN_OPTION_BLOCK=true "$@" \
    bash "$GATE" "$mode" <"$TEST_TMP/.stdin"
  assert_rc 0 "$RC"
  assert_eq "" "$ERR" "stderr"
}

# say PROMPT (already JSON-escaped): submit a prompt in session s1; must be silent.
say() {
  gate prompt "{\"session_id\":\"s1\",\"hook_event_name\":\"UserPromptSubmit\",\"prompt\":\"$1\"}"
  assert_eq "" "$OUT" "prompt mode must print nothing"
}

edit() {
  gate tool '{"session_id":"s1","hook_event_name":"PreToolUse","tool_name":"Edit","tool_input":{}}'
}

assert_denied() {
  assert_contains "$OUT" '"permissionDecision":"deny"' "${1:-}"
}

assert_allowed() {
  assert_eq "" "$OUT" "${1:-}"
}

test_off_is_silent_and_writes_nothing() {
  local v
  for v in "" false 0 no off banana; do
    gate prompt '{"session_id":"s1","prompt":"ok"}' CLAUDE_PLUGIN_OPTION_BLOCK="$v"
    assert_eq "" "$OUT" "prompt, BLOCK='$v'"
    gate tool '{"session_id":"s1"}' CLAUDE_PLUGIN_OPTION_BLOCK="$v"
    assert_eq "" "$OUT" "tool, BLOCK='$v'"
  done
  assert_absent "$TEST_TMP/data"
}

test_on_values() {
  local v
  for v in true TRUE 1 yes On; do
    gate tool '{"session_id":"s1"}' CLAUDE_PLUGIN_OPTION_BLOCK="$v"
    assert_denied "BLOCK=$v"
  done
}

test_blocked_by_default_with_valid_json() {
  need jq
  edit
  assert_denied
  assert_eq "deny" "$(printf '%s' "$OUT" | jq -r .hookSpecificOutput.permissionDecision)"
  assert_eq "PreToolUse" "$(printf '%s' "$OUT" | jq -r .hookSpecificOutput.hookEventName)"
  assert_contains "$(printf '%s' "$OUT" | jq -r .hookSpecificOutput.permissionDecisionReason)" 'plan'
}

test_approval_words_unlock() {
  local p
  for p in ok OK Okay yes y Go approved LGTM proceed 'ok, do it' 'yes.' '  go ahead' '\nok\nthanks'; do
    say 'new request'
    say "$p"
    edit
    assert_allowed "prompt '$p'"
  done
}

test_read_only_agents_stay_open() {
  local a
  for a in crewchief:scout Explore; do
    gate tool "{\"session_id\":\"s1\",\"tool_name\":\"Agent\",\"tool_input\":{\"subagent_type\":\"$a\"}}"
    assert_allowed "$a"
  done
  gate tool '{"session_id":"s1","tool_name":"Agent","tool_input":{"subagent_type":"crewchief:builder"}}'
  assert_denied builder
}

test_new_request_relocks() {
  say ok
  say 'now also rename the folder'
  edit
  assert_denied
}

test_lookalikes_do_not_approve() {
  local p
  for p in yesterday 'google it' okra 'go.mod is broken' 'go through the repo and refactor it' 'not ok' 'yellow' "y'all wait" '\"ok\" is what?' ''; do
    say ok
    say "$p"
    edit
    assert_denied "prompt '$p'"
  done
}

test_subagent_reports_keep_the_state() {
  local n='<task-notification>\n<task-id>a1</task-id>\n</task-notification>'
  say "$n"
  edit
  assert_denied "a report must not approve"
  say ok
  say "$n"
  say '<agent-message from=\"a1\">done</agent-message>'
  edit
  assert_allowed "a report must not relock"
}

test_approval_is_per_session() {
  say ok
  gate tool '{"session_id":"s2","tool_name":"Write"}'
  assert_denied
}

test_bad_session_id_is_denied_and_writes_nothing_outside() {
  local json
  for json in '{}' 'not json' '{"session_id":""}' '{"session_id":"../../escape"}' '{"session_id":"a/b"}'; do
    gate prompt "${json%\}},\"prompt\":\"ok\"}"
    gate tool "$json"
    assert_denied "input $json"
  done
  assert_absent "$TEST_TMP/escape"
  assert_absent "$TEST_TMP/data/escape"
}

test_temp_dir_fallback_is_private() {
  gate prompt '{"session_id":"s1","prompt":"ok"}' CLAUDE_PLUGIN_DATA=
  gate tool '{"session_id":"s1"}' CLAUDE_PLUGIN_DATA=
  assert_allowed
  local dir
  dir=$TEST_TMP/crewchief-gate-$(id -u)
  assert_file "$dir/s1"
  assert_match "$(ls -ld "$dir")" '^drwx------'
}

test_hooks_register_both_modes() {
  need jq
  local f=$ROOT/plugins/crewchief/hooks/hooks.json
  assert_eq "Edit|Write|NotebookEdit|Agent" "$(jq -r '.hooks.PreToolUse[0].matcher' "$f")"
  assert_contains "$(jq -r '.hooks.PreToolUse[0].hooks[0].command' "$f")" 'crewchief-gate.sh" tool'
  assert_contains "$(jq -r '.hooks.UserPromptSubmit[].hooks[].command' "$f")" 'crewchief-gate.sh" prompt'
}

test_gate_script_is_executable() {
  assert_exec "$GATE"
}
