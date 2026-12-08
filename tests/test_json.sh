#!/usr/bin/env bash
# Every JSON file in the repo must parse.

test_all_json_parses() {
  need jq
  local files f bad="" n=0
  files=$(repo_find -type f -name '*.json')
  [ -n "$files" ] || fail "found no *.json files under $ROOT; is the repo root wrong?"
  while IFS= read -r f; do
    n=$((n + 1))
    json_ok "$f" || bad="$bad
  $f"
  done <<EOF
$files
EOF
  [ -z "$bad" ] || fail "invalid JSON in:$bad"
  [ "$n" -ge 1 ] || fail "no JSON files were checked"
}

test_json_check_detects_invalid_json() {
  # Guards the checker itself: a broken file must be rejected, a good one accepted.
  need jq
  printf '{"a": 1,}\n' >"$TEST_TMP/bad.json"
  printf '{"a": 1}\n' >"$TEST_TMP/good.json"
  json_ok "$TEST_TMP/good.json" || fail "json_ok rejected valid JSON"
  if json_ok "$TEST_TMP/bad.json"; then
    fail "json_ok accepted invalid JSON"
  fi
}
