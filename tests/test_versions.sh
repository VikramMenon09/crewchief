#!/usr/bin/env bash
# Versions, engines and the changelog (spec decision Q7).

MARKET=$ROOT/.claude-plugin/marketplace.json

manifest() { # plugin -> path
  echo "$ROOT/plugins/$1/.claude-plugin/plugin.json"
}

test_plugin_versions_present_and_as_planned() {
  need jq
  assert_file "$(manifest crewchief)"
  assert_eq 1.1.0 "$(jq -r '.version // "MISSING"' "$(manifest crewchief)")" "crewchief version"
  assert_file "$(manifest crewchief-extras)"
  assert_eq 1.0.0 "$(jq -r '.version // "MISSING"' "$(manifest crewchief-extras)")" "crewchief-extras version"
  assert_file "$(manifest agent-board)"
  assert_eq 0.2.0 "$(jq -r '.version // "MISSING"' "$(manifest agent-board)")" "agent-board version"
}

test_marketplace_entries_have_no_version() {
  need jq
  assert_file "$MARKET"
  assert_eq 3 "$(jq '.plugins | length' "$MARKET")" "plugin entries"
  assert_eq 0 "$(jq '[.plugins[] | select(has("version"))] | length' "$MARKET")" "entries carrying a version"
  assert_eq false "$(jq 'has("version")' "$MARKET")" "marketplace-level version"
}

test_entry_names_match_manifest_names() {
  local name src dir
  need jq
  assert_file "$MARKET"
  for name in $(jq -r '.plugins[].name' "$MARKET"); do
    src=$(jq -r ".plugins[] | select(.name == \"$name\") | .source" "$MARKET")
    dir=$ROOT/${src#./}
    assert_file "$dir/.claude-plugin/plugin.json" "manifest for entry $name"
    assert_eq "$name" "$(jq -r '.name' "$dir/.claude-plugin/plugin.json")" "manifest name for entry $name"
  done
}

test_engines_declared() {
  need jq
  assert_eq ">=2.1.275" "$(jq -r '.engines["claude-code"] // "MISSING"' "$(manifest crewchief)")" "crewchief engines"
  assert_eq ">=2.1.275" "$(jq -r '.engines["claude-code"] // "MISSING"' "$(manifest crewchief-extras)")" "crewchief-extras engines"
  assert_eq ">=2.1.299" "$(jq -r '.engines["claude-code"] // "MISSING"' "$(manifest agent-board)")" "agent-board engines"
}

test_changelog_has_release_entries() {
  local t
  assert_file "$ROOT/CHANGELOG.md"
  t=$(cat "$ROOT/CHANGELOG.md")
  assert_contains "$t" '## [1.0.0]'
  assert_contains "$t" 'claude-stack' "the 1.0.0 entry covers the rename from claude-stack"
  grep -E 'agent-board.*0\.2\.0|0\.2\.0.*agent-board' "$ROOT/CHANGELOG.md" >/dev/null ||
    fail "CHANGELOG.md has no line naming agent-board 0.2.0"
}
