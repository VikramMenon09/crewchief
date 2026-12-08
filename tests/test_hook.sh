#!/usr/bin/env bash
# Behaviour of plugins/crewchief/scripts/crewchief-context.sh (the SessionStart and
# UserPromptSubmit hook). The script runs with a clean environment (env -i) so the
# caller's CLAUDE_PLUGIN_* variables cannot leak in.

MARKER='Crew Chief session rules (from the crewchief plugin the user installed).'

# hook MODE [VAR=value ...]: run the real script; sets OUT, ERR, RC.
hook() {
  local mode=$1
  shift
  assert_file "$HOOK" "hook script missing"
  run env -i PATH="$PATH" HOME="$TEST_TMP/home" "$@" bash "$HOOK" "$mode"
}

test_session_starts_with_marker_line() {
  hook session
  assert_rc 0 "$RC"
  assert_eq "$MARKER" "$(printf '%s\n' "$OUT" | head -n 1)" "first line"
}

test_session_default_lists_scout_and_gate_on() {
  hook session
  assert_rc 0 "$RC"
  assert_contains "$OUT" 'crewchief:scout'
  assert_contains "$OUT" 'Approval gate: ON'
  assert_not_contains "$OUT" 'Approval gate: OFF'
}

test_session_under_9000_chars() {
  hook session
  assert_lt "$(nchars "$OUT")" 9000 "session output size"
}

test_session_plus_gate_on_within_7000_chars() {
  hook session
  assert_lt "$(nchars "$OUT")" 7000 "session.md + gate-on.md budget"
}

test_gate_false_turns_gate_off() {
  hook session CLAUDE_PLUGIN_OPTION_GATE=false
  assert_rc 0 "$RC"
  assert_contains "$OUT" 'Approval gate: OFF'
  assert_not_contains "$OUT" 'Approval gate: ON'
  assert_eq "$MARKER" "$(printf '%s\n' "$OUT" | head -n 1)" "rules still start with the marker"
}

test_gate_off_values_are_case_insensitive() {
  local v
  for v in False FALSE 0 no NO off Off; do
    hook session CLAUDE_PLUGIN_OPTION_GATE="$v"
    assert_contains "$OUT" 'Approval gate: OFF' "GATE=$v"
    assert_not_contains "$OUT" 'Approval gate: ON' "GATE=$v"
  done
}

test_gate_other_values_keep_gate_on() {
  local v
  for v in true 1 yes banana ""; do
    hook session CLAUDE_PLUGIN_OPTION_GATE="$v"
    assert_contains "$OUT" 'Approval gate: ON' "GATE='$v'"
    assert_not_contains "$OUT" 'Approval gate: OFF' "GATE='$v'"
  done
}

test_gate_off_is_shorter_than_gate_on() {
  local on off
  hook session
  on=$(nchars "$OUT")
  hook session CLAUDE_PLUGIN_OPTION_GATE=false
  off=$(nchars "$OUT")
  assert_lt "$off" "$on" "gate-off.md must be shorter than gate-on.md"
}

test_prompt_default_is_short_reminder() {
  hook prompt
  assert_rc 0 "$RC"
  assert_match "$OUT" '^Crew Chief reminder:'
  assert_not_contains "$OUT" 'reminder (full):'
  assert_contains "$OUT" 'Gate ON:'
}

test_prompt_default_within_600_chars() {
  hook prompt
  assert_le "$(nchars "$OUT")" 600 "short reminder size"
}

test_prompt_full_reminder() {
  hook prompt CLAUDE_PLUGIN_OPTION_REMINDER=full
  assert_rc 0 "$RC"
  assert_match "$OUT" '^Crew Chief reminder \(full\):'
  assert_contains "$OUT" 'Gate ON:'
}

test_prompt_full_within_2000_chars() {
  hook prompt CLAUDE_PLUGIN_OPTION_REMINDER=full
  assert_le "$(nchars "$OUT")" 2000 "full reminder size"
}

test_prompt_full_is_longer_than_short() {
  local s f
  hook prompt
  s=$(nchars "$OUT")
  hook prompt CLAUDE_PLUGIN_OPTION_REMINDER=full
  f=$(nchars "$OUT")
  assert_lt "$s" "$f" "short reminder must be shorter than full"
}

test_prompt_reminder_off_is_silent() {
  hook prompt CLAUDE_PLUGIN_OPTION_REMINDER=off
  assert_rc 0 "$RC"
  assert_eq "" "$OUT" "stdout"
  assert_eq "" "$ERR" "stderr"
}

test_prompt_unknown_level_falls_back_to_short() {
  local default
  hook prompt
  default=$OUT
  hook prompt CLAUDE_PLUGIN_OPTION_REMINDER=bogus
  assert_rc 0 "$RC"
  assert_eq "$default" "$OUT" "unknown reminder level must behave like the default"
  assert_match "$OUT" '^Crew Chief reminder:'
}

test_prompt_empty_level_falls_back_to_short() {
  hook prompt CLAUDE_PLUGIN_OPTION_REMINDER=
  assert_match "$OUT" '^Crew Chief reminder:'
}

test_reminder_level_is_case_insensitive() {
  hook prompt CLAUDE_PLUGIN_OPTION_REMINDER=FULL
  assert_match "$OUT" '^Crew Chief reminder \(full\):'
  hook prompt CLAUDE_PLUGIN_OPTION_REMINDER=Off
  assert_eq "" "$OUT" "REMINDER=Off must be silent"
}

test_prompt_gate_false_uses_gate_off_line() {
  hook prompt CLAUDE_PLUGIN_OPTION_GATE=False
  assert_contains "$OUT" 'Gate OFF:'
  assert_not_contains "$OUT" 'Gate ON'
  hook prompt CLAUDE_PLUGIN_OPTION_GATE=False CLAUDE_PLUGIN_OPTION_REMINDER=full
  assert_contains "$OUT" 'Gate OFF:'
  assert_not_contains "$OUT" 'Gate ON'
}

test_works_without_claude_plugin_root() {
  # env -i already drops CLAUDE_PLUGIN_ROOT; the script must find its context next to itself.
  hook session
  assert_rc 0 "$RC"
  assert_eq "$MARKER" "$(printf '%s\n' "$OUT" | head -n 1)"
}

test_claude_plugin_root_selects_context_dir() {
  local root=$TEST_TMP/fakeroot
  mkdir -p "$root/scripts/context"
  printf 'CUSTOM SESSION RULES\n' >"$root/scripts/context/session.md"
  printf 'CUSTOM GATE\n' >"$root/scripts/context/gate-on.md"
  hook session CLAUDE_PLUGIN_ROOT="$root"
  assert_rc 0 "$RC"
  assert_contains "$OUT" 'CUSTOM SESSION RULES'
  assert_contains "$OUT" 'CUSTOM GATE'
  assert_not_contains "$OUT" "$MARKER" "must read the root it was given, not its own copy"
}

test_stdin_is_ignored() {
  local a b
  hook session
  a=$OUT
  b=$(printf '{"hook_event_name":"SessionStart","source":"startup"}' | env -i PATH="$PATH" HOME="$TEST_TMP/home" bash "$HOOK" session)
  assert_eq "$a" "$b" "stdin must not change the output"
}

test_unknown_mode_is_silent_exit_zero() {
  hook bogus
  assert_rc 0 "$RC"
  assert_eq "" "$OUT" "stdout"
  assert_eq "" "$ERR" "stderr"
}

test_no_mode_is_silent_exit_zero() {
  assert_file "$HOOK" "hook script missing"
  run env -i PATH="$PATH" HOME="$TEST_TMP/home" bash "$HOOK"
  assert_rc 0 "$RC"
  assert_eq "" "$OUT" "stdout"
}

test_output_is_plain_text_not_json() {
  local mode
  need jq
  for mode in session prompt; do
    hook "$mode"
    [ -n "$OUT" ] || fail "$mode printed nothing"
    case $OUT in
      "{"*) fail "$mode output starts with '{' (must be plain text, not JSON)" ;;
    esac
    if printf '%s' "$OUT" | jq -e . >/dev/null 2>&1; then
      fail "$mode output parses as JSON (must be plain text)"
    fi
  done
}

test_missing_context_files_do_not_break_the_hook() {
  # A copied script with only session.md next to it: the other files are missing.
  local plug=$TEST_TMP/plug
  mkdir -p "$plug/scripts/context"
  cp "$HOOK" "$plug/scripts/crewchief-context.sh"
  cp "$CONTEXT_DIR/session.md" "$plug/scripts/context/session.md" 2>/dev/null ||
    printf '%s\nonly session\n' "$MARKER" >"$plug/scripts/context/session.md"
  run env -i PATH="$PATH" HOME="$TEST_TMP/home" bash "$plug/scripts/crewchief-context.sh" session
  assert_rc 0 "$RC"
  assert_eq "" "$ERR" "a missing file must not print errors"
  assert_eq "$MARKER" "$(printf '%s\n' "$OUT" | head -n 1)" "the file that exists is still emitted"
  assert_not_contains "$OUT" 'Approval gate' "gate files were absent"
  run env -i PATH="$PATH" HOME="$TEST_TMP/home" bash "$plug/scripts/crewchief-context.sh" prompt
  assert_rc 0 "$RC"
  assert_eq "" "$OUT" "prompt with no reminder files"
  assert_eq "" "$ERR" "stderr"
}

test_empty_context_dir_is_silent_exit_zero() {
  local plug=$TEST_TMP/plug2
  mkdir -p "$plug/scripts/context"
  assert_file "$HOOK" "hook script missing"
  cp "$HOOK" "$plug/scripts/crewchief-context.sh"
  run env -i PATH="$PATH" HOME="$TEST_TMP/home" bash "$plug/scripts/crewchief-context.sh" session
  assert_rc 0 "$RC"
  assert_eq "" "$OUT" "stdout"
  assert_eq "" "$ERR" "stderr"
}

test_hook_script_is_executable() {
  assert_exec "$HOOK"
}
