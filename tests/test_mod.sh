#!/usr/bin/env bash
# The agent-board mod's own tests, run through `claude plugin test` (offline, bundled runner).

test_agent_board_mod_tests_pass() {
  require_tool claude
  assert_dir "$ROOT/plugins/agent-board" "agent-board plugin dir"
  cd "$ROOT" || fail "cannot cd to $ROOT"
  run env HOME="$TEST_TMP/home" CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 DISABLE_TELEMETRY=1 claude plugin test plugins/agent-board
  assert_rc 0 "$RC" "claude plugin test plugins/agent-board"
  assert_contains "$OUT
$ERR" ' 0 fail' "no failing mod tests"
  assert_match "$OUT
$ERR" '(^|[[:space:]])[1-9][0-9]* pass' "at least one mod test must have run"
}
