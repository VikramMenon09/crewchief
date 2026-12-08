#!/usr/bin/env bash
# `claude plugin validate` on the marketplace and on every plugin. Offline; needs no login.
# HOME is a temp dir so nothing under the real ~/.claude is read or written.

# cc ARGS...: run `claude` from the repo root with a private HOME; sets OUT, ERR, RC.
cc() {
  cd "$ROOT" || fail "cannot cd to $ROOT"
  run env HOME="$TEST_TMP/home" CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 DISABLE_TELEMETRY=1 claude "$@"
}

test_validate_marketplace_strict() {
  require_tool claude
  assert_file "$ROOT/.claude-plugin/marketplace.json"
  cc plugin validate . --strict
  assert_rc 0 "$RC" "claude plugin validate . --strict
$OUT"
}

test_validate_crewchief_directory_profile() {
  require_tool claude
  cc plugin validate plugins/crewchief --strict --profile directory
  assert_rc 0 "$RC" "validate plugins/crewchief
$OUT"
}

test_validate_crewchief_extras_directory_profile() {
  require_tool claude
  cc plugin validate plugins/crewchief-extras --strict --profile directory
  assert_rc 0 "$RC" "validate plugins/crewchief-extras
$OUT"
}

test_validate_agent_board_directory_profile() {
  require_tool claude
  cc plugin validate plugins/agent-board --strict --profile directory
  assert_rc 0 "$RC" "validate plugins/agent-board
$OUT"
}

test_validate_reports_no_advice() {
  local n
  require_tool claude
  need jq
  cc plugin validate . --json
  assert_file "$ROOT/.claude-plugin/marketplace.json"
  printf '%s' "$OUT" | jq -e '.advice | type == "array"' >/dev/null 2>&1 ||
    fail "validate --json did not return an .advice array: $(_short "$OUT")"
  n=$(printf '%s' "$OUT" | jq '.advice | length')
  assert_eq 0 "$n" "number of advice items: $(printf '%s' "$OUT" | jq -c '.advice')"
}
