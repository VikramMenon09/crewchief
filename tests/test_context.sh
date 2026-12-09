#!/usr/bin/env bash
# The rules text files in plugins/crewchief/scripts/context/ and the playbook skill:
# presence, required content and size budgets (see the spec's WP-A table).

MARKER='Crew Chief session rules (from the crewchief plugin the user installed).'

test_context_files_exist() {
  local f
  for f in session gate-on gate-off reminder-full reminder-short reminder-gate-on reminder-gate-off; do
    assert_file "$CONTEXT_DIR/$f.md" "context file"
  done
}

test_session_md_first_line_is_marker() {
  assert_file "$CONTEXT_DIR/session.md"
  assert_eq "$MARKER" "$(head -n 1 "$CONTEXT_DIR/session.md")"
}

test_session_and_gate_on_within_7000_chars() {
  assert_file "$CONTEXT_DIR/session.md"
  assert_file "$CONTEXT_DIR/gate-on.md"
  assert_lt "$(cat "$CONTEXT_DIR/session.md" "$CONTEXT_DIR/gate-on.md" | chars)" 7000 "session.md + gate-on.md"
}

test_gate_on_has_marker_and_non_interactive_clause() {
  local t
  assert_file "$CONTEXT_DIR/gate-on.md"
  t=$(cat "$CONTEXT_DIR/gate-on.md")
  assert_contains "$t" 'Approval gate: ON'
  assert_contains "$t" 'non-interactive'
  assert_contains "$t" 'still write the opening text'
  assert_contains "$t" 'list what you held'
  assert_contains "$t" 'destructive or outward-facing'
}

test_gate_off_has_marker_and_is_short() {
  local t
  assert_file "$CONTEXT_DIR/gate-off.md"
  t=$(cat "$CONTEXT_DIR/gate-off.md")
  assert_contains "$t" 'Approval gate: OFF'
  assert_contains "$t" 'destructive or outward-facing'
  assert_le "$(printf '%s' "$t" | chars)" 600 "gate-off.md size"
}

test_reminder_gate_lines_are_exact_one_liners() {
  local on=$CONTEXT_DIR/reminder-gate-on.md off=$CONTEXT_DIR/reminder-gate-off.md
  assert_file "$on"
  assert_file "$off"
  assert_eq "Gate ON: plan, then stop for the user's OK before edits or agent dispatch." "$(cat "$on")"
  assert_eq "Gate OFF: show the plan and proceed; still stop before destructive or outward-facing steps." "$(cat "$off")"
  assert_eq 1 "$(grep -c '' "$on")" "reminder-gate-on.md line count"
  assert_eq 1 "$(grep -c '' "$off")" "reminder-gate-off.md line count"
}

test_reminder_short_starts_right_and_fits_with_either_gate_line() {
  local s=$CONTEXT_DIR/reminder-short.md
  assert_file "$s"
  assert_match "$(head -n 1 "$s")" '^Crew Chief reminder:'
  assert_le "$(cat "$s" "$CONTEXT_DIR/reminder-gate-on.md" | chars)" 450 "short reminder + gate-on line"
  assert_le "$(cat "$s" "$CONTEXT_DIR/reminder-gate-off.md" | chars)" 450 "short reminder + gate-off line"
}

test_reminder_full_starts_right_and_fits_with_either_gate_line() {
  local f=$CONTEXT_DIR/reminder-full.md
  assert_file "$f"
  assert_match "$(head -n 1 "$f")" '^Crew Chief reminder \(full\):'
  assert_le "$(cat "$f" "$CONTEXT_DIR/reminder-gate-on.md" | chars)" 1600 "full reminder + gate-on line"
  assert_le "$(cat "$f" "$CONTEXT_DIR/reminder-gate-off.md" | chars)" 1600 "full reminder + gate-off line"
}

test_hook_prompt_short_within_450_chars() {
  # The hook adds the gate line to the short reminder; the whole prompt output must fit.
  assert_file "$HOOK"
  run env -i PATH="$PATH" HOME="$TEST_TMP/home" bash "$HOOK" prompt
  assert_le "$(nchars "$OUT")" 450 "short prompt reminder"
}

test_playbook_skill_frontmatter_and_size() {
  local f=$ROOT/plugins/crewchief/skills/playbook/SKILL.md
  assert_file "$f"
  assert_eq playbook "$(fm_get "$f" name)"
  assert_le "$(fm_get "$f" description | chars)" 600 "playbook description"
  assert_le "$(chars <"$f")" 14000 "playbook SKILL.md size"
}

test_playbook_honours_gate_off() {
  local f=$ROOT/plugins/crewchief/skills/playbook/SKILL.md
  assert_file "$f"
  assert_contains "$(cat "$f")" 'Approval gate: OFF'
}
