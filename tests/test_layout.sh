#!/usr/bin/env bash
# Repository layout after the restructure into plugins.

test_legacy_layout_is_gone() {
  local p
  for p in install.sh settings.json agents hooks/claude-stack.sh mods/agent-board \
    skills/fable-playbook skills/web-research skills/anti-ai-writing skills/write-like-me skills/trip-planner; do
    assert_absent "$ROOT/$p" "old path must be removed or moved"
  done
}

test_every_plugin_has_a_manifest() {
  local p
  for p in $PLUGINS; do
    assert_file "$ROOT/plugins/$p/.claude-plugin/plugin.json" "$p manifest"
  done
  assert_file "$ROOT/.claude-plugin/marketplace.json" "marketplace manifest"
}

test_root_claude_md_is_a_short_contributor_guide() {
  local f=$ROOT/CLAUDE.md t
  assert_file "$f"
  t=$(cat "$f")
  assert_le "$(printf '%s' "$t" | chars)" 2500 "CLAUDE.md size"
  assert_contains "$t" 'plugins/crewchief/scripts/context'
  assert_contains "$t" 'plugins/crewchief/skills/playbook/SKILL.md'
  assert_contains "$t" 'tests/run.sh'
  assert_not_contains "$t" 'manager hierarchy' "personal Team rules must not stay in the contributor guide"
}

test_gitignore_points_at_the_moved_mod_types() {
  local t
  assert_file "$ROOT/.gitignore"
  t=$(cat "$ROOT/.gitignore")
  assert_contains "$t" 'plugins/agent-board/.claude-plugin/types/'
  assert_not_contains "$t" 'mods/agent-board'
}

test_scripts_are_executable() {
  assert_exec "$HOOK"
  assert_exec "$LAUNCHER"
  assert_exec "$UNINSTALL"
}

test_agent_board_register_uses_split_owner_fix() {
  local f=$ROOT/plugins/agent-board/hooks/register.tsx
  assert_file "$f"
  assert_contains "$(cat "$f")" "const owner = oldKey.slice(prefix.length).split(':')[0] ?? ''"
}

test_no_home_placeholder_anywhere() {
  # The old installer substituted __HOME__ into scripts; nothing may still carry it.
  local f hits=""
  assert_file "$SCRAPE_PY" "scrape.py missing"
  for f in $(repo_find -type f ! -path "$ROOT/tests/*" ! -name '*.png'); do
    if grep -qI -e '__HOM[E]__' "$f"; then
      hits="$hits
$f"
    fi
  done
  [ -z "$hits" ] || fail "__HOME__ placeholder left in:$hits"
}
