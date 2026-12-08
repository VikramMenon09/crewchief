#!/usr/bin/env bash
# Content of the manifests and hook registrations (exact values from the spec, section 3).

MARKET=$ROOT/.claude-plugin/marketplace.json

# jqv FILE FILTER: print a jq result (raw); a missing file fails the test.
jqv() {
  assert_file "$1"
  jq -r "$2" "$1"
}

test_marketplace_identity_and_plugin_list() {
  need jq
  assert_eq crewchief "$(jqv "$MARKET" '.name')" "marketplace name"
  assert_eq "Vikram Menon" "$(jqv "$MARKET" '.owner.name')" "owner"
  assert_eq "agent-board crewchief crewchief-extras" "$(jqv "$MARKET" '[.plugins[].name] | sort | join(" ")')" "plugin entries"
}

test_marketplace_sources_point_at_plugin_dirs() {
  local p src
  need jq
  for p in $PLUGINS; do
    src=$(jqv "$MARKET" ".plugins[] | select(.name == \"$p\") | .source")
    assert_eq "./plugins/$p" "$src" "$p source"
    assert_file "$ROOT/plugins/$p/.claude-plugin/plugin.json"
  done
}

test_marketplace_entries_have_descriptions() {
  need jq
  assert_eq 0 "$(jqv "$MARKET" '[.plugins[] | select((.description // "") == "")] | length')" "entries without a description"
}

test_core_plugin_identity() {
  local f=$ROOT/plugins/crewchief/.claude-plugin/plugin.json
  need jq
  assert_eq crewchief "$(jqv "$f" '.name')"
  assert_eq "Crew Chief" "$(jqv "$f" '.displayName')"
  assert_eq MIT "$(jqv "$f" '.license')"
  assert_eq "./.claude-plugin/icon.png" "$(jqv "$f" '.icon')"
  assert_eq "https://vikrammenon09.github.io/crewchief/" "$(jqv "$f" '.homepage')"
  assert_eq "https://github.com/VikramMenon09/crewchief" "$(jqv "$f" '.repository')"
}

test_core_plugin_reminder_option() {
  local f=$ROOT/plugins/crewchief/.claude-plugin/plugin.json
  need jq
  assert_eq string "$(jqv "$f" '.userConfig.reminder.type')" "type"
  assert_eq short "$(jqv "$f" '.userConfig.reminder.default')" "default"
  assert_eq "full short off" "$(jqv "$f" '.userConfig.reminder.options | join(" ")')" "options"
}

test_core_plugin_gate_option() {
  local f=$ROOT/plugins/crewchief/.claude-plugin/plugin.json
  need jq
  assert_eq boolean "$(jqv "$f" '.userConfig.gate.type')" "type"
  assert_eq true "$(jqv "$f" '.userConfig.gate.default')" "default"
}

test_core_hooks_register_session_and_prompt() {
  local f=$ROOT/plugins/crewchief/hooks/hooks.json cmd
  need jq
  cmd=$(jqv "$f" '.hooks.SessionStart[0].hooks[0].command')
  assert_eq 'bash "${CLAUDE_PLUGIN_ROOT}/scripts/crewchief-context.sh" session' "$cmd" "SessionStart command"
  cmd=$(jqv "$f" '.hooks.UserPromptSubmit[0].hooks[0].command')
  assert_eq 'bash "${CLAUDE_PLUGIN_ROOT}/scripts/crewchief-context.sh" prompt' "$cmd" "UserPromptSubmit command"
  assert_eq command "$(jqv "$f" '.hooks.SessionStart[0].hooks[0].type')" "SessionStart type"
  assert_eq 5 "$(jqv "$f" '.hooks.SessionStart[0].hooks[0].timeout')" "SessionStart timeout"
  assert_eq 5 "$(jqv "$f" '.hooks.UserPromptSubmit[0].hooks[0].timeout')" "UserPromptSubmit timeout"
}

test_extras_plugin_identity() {
  local f=$ROOT/plugins/crewchief-extras/.claude-plugin/plugin.json
  need jq
  assert_eq crewchief-extras "$(jqv "$f" '.name')"
  assert_eq "Crew Chief Extras" "$(jqv "$f" '.displayName')"
  assert_eq MIT "$(jqv "$f" '.license')"
  assert_eq "./.claude-plugin/icon.png" "$(jqv "$f" '.icon')"
}

test_agent_board_identity_and_module_hook() {
  local f=$ROOT/plugins/agent-board/.claude-plugin/plugin.json h=$ROOT/plugins/agent-board/hooks/hooks.json
  need jq
  assert_eq agent-board "$(jqv "$f" '.name')"
  assert_eq "Agent Board" "$(jqv "$f" '.displayName')"
  assert_eq "./types/index.d.ts" "$(jqv "$f" '.types')"
  assert_eq "./register.tsx" "$(jqv "$h" '.modules | join(" ")')" "modules"
}

test_manifests_have_author_and_keywords() {
  local p
  need jq
  for p in $PLUGINS; do
    f=$ROOT/plugins/$p/.claude-plugin/plugin.json
    assert_eq "Vikram Menon" "$(jqv "$f" '.author.name')" "$p author"
    assert_eq "https://github.com/VikramMenon09" "$(jqv "$f" '.author.url')" "$p author url"
    assert_match "$(jqv "$f" '.keywords | length')" '^[1-9]' "$p keywords"
  done
}
