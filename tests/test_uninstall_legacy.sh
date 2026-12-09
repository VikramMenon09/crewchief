#!/usr/bin/env bash
# scripts/uninstall-legacy.sh: moves the old claude-stack install out of ~/.claude.
# Every test runs against a fake CLAUDE_DIR and a fake HOME inside $TEST_TMP; the real
# ~/.claude is never touched.

LEGACY_AGENTS="Explore architect builder debugger fact-checker frontend researcher reviewer scout specialist tester writer"
LEGACY_SKILLS="fable-playbook web-research anti-ai-writing write-like-me trip-planner"

# legacy_rels: every legacy path, relative to the claude dir.
legacy_rels() {
  local a s
  for a in $LEGACY_AGENTS; do echo "agents/$a.md"; done
  echo "hooks/claude-stack.sh"
  for s in $LEGACY_SKILLS; do echo "skills/$s"; done
  echo "mods/agent-board"
}

# mk_legacy DIR: build a fake old install plus files that belong to the user.
mk_legacy() {
  local d=$1 a s
  mkdir -p "$d/agents" "$d/hooks" "$d/skills" "$d/mods/agent-board/hooks"
  for a in $LEGACY_AGENTS; do
    echo "legacy agents/$a.md: you are on a Manager-run team" >"$d/agents/$a.md"
  done
  echo "legacy hooks/claude-stack.sh" >"$d/hooks/claude-stack.sh"
  for s in $LEGACY_SKILLS; do
    mkdir -p "$d/skills/$s"
    echo "legacy skills/$s" >"$d/skills/$s/SKILL.md"
  done
  mkdir -p "$d/skills/web-research/scripts"
  echo "legacy scrape.py" >"$d/skills/web-research/scripts/scrape.py"
  echo "legacy register" >"$d/mods/agent-board/hooks/register.tsx"
  # The user's own files, which must survive.
  echo "my own agent" >"$d/agents/mine.md"
  echo "my own hook" >"$d/hooks/my-hook.sh"
  mkdir -p "$d/skills/myskill"
  echo "my own skill" >"$d/skills/myskill/SKILL.md"
  printf '# My rules\n\n# The Team (manager hierarchy)\n\nstuff\n' >"$d/CLAUDE.md"
  cat >"$d/settings.json" <<EOF
{
  "model": "opus",
  "permissions": { "allow": ["Bash(git status)"], "deny": ["Bash(rm -rf *)"] },
  "env": { "CLAUDE_CODE_PLUGIN_DIRS": "$d/mods/agent-board", "KEEP_ME": "1" },
  "hooks": {
    "UserPromptSubmit": [
      { "hooks": [ { "type": "command", "command": "bash $d/hooks/claude-stack.sh" } ] },
      { "hooks": [ { "type": "command", "command": "bash $d/hooks/claude-stack.sh" }, { "type": "command", "command": "echo mixed" } ] },
      { "hooks": [ { "type": "command", "command": "echo keep-me" } ] }
    ],
    "Stop": [ { "hooks": [ { "type": "command", "command": "echo stop" } ] } ]
  }
}
EOF
}

# setup: build the fake install in $CD (global) and remember the settings file.
setup() {
  need jq
  assert_file "$UNINSTALL" "scripts/uninstall-legacy.sh missing"
  CD=$TEST_TMP/claude
  mk_legacy "$CD"
  cp "$CD/settings.json" "$TEST_TMP/settings.orig.json"
}

# unin ARGS...: run the script against $CD with a fake HOME; sets OUT, ERR, RC.
unin() {
  run env -i PATH="$PATH" HOME="$TEST_TMP/home" CLAUDE_DIR="$CD" bash "$UNINSTALL" "$@"
}

# backup_dir: print the single backup folder created by --apply.
backup_dir() {
  local found
  found=$(ls -d "$CD"/backups/crewchief-migration-* 2>/dev/null | head -n 1)
  [ -n "$found" ] || fail "no backup folder under $CD/backups"
  printf '%s' "$found"
}

test_dry_run_changes_nothing() {
  local before after
  setup
  before=$(tree_sum "$CD")
  unin
  assert_rc 0 "$RC" "dry run"
  after=$(tree_sum "$CD")
  assert_eq "$before" "$after" "dry run must leave ~/.claude exactly as it was"
  assert_absent "$CD/backups" "dry run must not create a backup folder"
}

test_dry_run_reports_what_apply_would_do() {
  setup
  unin
  assert_rc 0 "$RC"
  assert_contains "$OUT$ERR" 'claude-stack.sh' "should list the legacy hook"
  assert_contains "$OUT$ERR" '--apply' "should say how to apply"
}

test_apply_moves_legacy_files_into_a_backup_folder() {
  local rel bk
  setup
  unin --apply
  assert_rc 0 "$RC" "apply"
  bk=$(backup_dir)
  assert_match "$bk" 'crewchief-migration-[0-9]{8}-[0-9]{6}$' "backup folder name"
  for rel in $(legacy_rels); do
    assert_absent "$CD/$rel" "legacy path should have been moved"
    assert_exec_or_exists "$bk/$rel"
  done
  assert_eq "legacy agents/scout.md: you are on a Manager-run team" "$(cat "$bk/agents/scout.md")" "moved file content"
  assert_eq "legacy scrape.py" "$(cat "$bk/skills/web-research/scripts/scrape.py")" "nested file content"
}

# assert_exec_or_exists PATH: the moved file or directory exists in the backup.
assert_exec_or_exists() {
  [ -e "$1" ] || fail "missing from backup: $1"
}

test_apply_leaves_the_users_own_files_alone() {
  setup
  unin --apply
  assert_rc 0 "$RC"
  assert_eq "my own agent" "$(cat "$CD/agents/mine.md")"
  assert_eq "my own hook" "$(cat "$CD/hooks/my-hook.sh")"
  assert_eq "my own skill" "$(cat "$CD/skills/myskill/SKILL.md")"
}

test_apply_removes_only_the_legacy_hook_entries() {
  local cmds groups
  setup
  unin --apply
  assert_rc 0 "$RC"
  json_ok "$CD/settings.json" || fail "settings.json is not valid JSON after apply"
  cmds=$(jq -c '[.hooks.UserPromptSubmit[].hooks[].command]' "$CD/settings.json")
  assert_eq '["echo mixed","echo keep-me"]' "$cmds" "remaining UserPromptSubmit commands"
  groups=$(jq '.hooks.UserPromptSubmit | length' "$CD/settings.json")
  assert_eq 2 "$groups" "the group that held only the legacy hook must be dropped"
}

test_apply_drops_the_event_when_only_the_legacy_hook_was_registered() {
  setup
  cat >"$CD/settings.json" <<EOF
{ "model": "opus", "hooks": { "UserPromptSubmit": [ { "hooks": [ { "type": "command", "command": "bash $CD/hooks/claude-stack.sh" } ] } ] } }
EOF
  unin --apply
  assert_rc 0 "$RC"
  json_ok "$CD/settings.json" || fail "settings.json is not valid JSON after apply"
  assert_eq 0 "$(jq '(.hooks.UserPromptSubmit // []) | length' "$CD/settings.json")" "UserPromptSubmit entries left"
  assert_eq opus "$(jq -r '.model' "$CD/settings.json")" "model must survive"
}

test_apply_keeps_every_other_setting() {
  local before after
  setup
  before=$(jq -S 'del(.hooks.UserPromptSubmit) | del(.env.CLAUDE_CODE_PLUGIN_DIRS)' "$TEST_TMP/settings.orig.json")
  unin --apply
  assert_rc 0 "$RC"
  after=$(jq -S 'del(.hooks.UserPromptSubmit) | del(.env.CLAUDE_CODE_PLUGIN_DIRS)' "$CD/settings.json")
  assert_eq "$before" "$after" "settings other than the legacy hook and plugin dirs"
  assert_eq opus "$(jq -r '.model' "$CD/settings.json")"
  assert_eq 'Bash(git status)' "$(jq -r '.permissions.allow[0]' "$CD/settings.json")"
  assert_eq 'echo stop' "$(jq -r '.hooks.Stop[0].hooks[0].command' "$CD/settings.json")"
  assert_eq 1 "$(jq -r '.env.KEEP_ME' "$CD/settings.json")"
}

test_apply_removes_the_agent_board_plugin_dirs_env() {
  setup
  unin --apply
  assert_rc 0 "$RC"
  assert_eq false "$(jq '.env | has("CLAUDE_CODE_PLUGIN_DIRS")' "$CD/settings.json")" "CLAUDE_CODE_PLUGIN_DIRS"
}

test_apply_keeps_a_plugin_dirs_env_that_is_not_the_agent_board() {
  setup
  jq '.env.CLAUDE_CODE_PLUGIN_DIRS = "/somewhere/else/my-plugin"' "$TEST_TMP/settings.orig.json" >"$CD/settings.json"
  unin --apply
  assert_rc 0 "$RC"
  assert_eq "/somewhere/else/my-plugin" "$(jq -r '.env.CLAUDE_CODE_PLUGIN_DIRS' "$CD/settings.json")"
}

test_apply_saves_the_original_settings_in_the_backup() {
  local bk
  setup
  unin --apply
  assert_rc 0 "$RC"
  bk=$(backup_dir)
  assert_file "$bk/settings.json" "settings backup"
  assert_eq "$(cat "$TEST_TMP/settings.orig.json")" "$(cat "$bk/settings.json")" "backed-up settings.json"
}

test_apply_never_touches_claude_md() {
  local before
  setup
  before=$(cksum <"$CD/CLAUDE.md")
  unin --apply
  assert_rc 0 "$RC"
  assert_eq "$before" "$(cksum <"$CD/CLAUDE.md")" "CLAUDE.md checksum"
  assert_contains "$OUT$ERR" 'CLAUDE.md' "advice about the old Team section"
}

test_claude_md_without_the_old_section_gets_no_advice() {
  setup
  printf 'just my notes\n' >"$CD/CLAUDE.md"
  unin --apply
  assert_rc 0 "$RC"
  assert_eq "just my notes" "$(cat "$CD/CLAUDE.md")"
  assert_not_contains "$OUT$ERR" 'manager hierarchy' "no advice when the old section is absent"
}

test_apply_without_a_settings_file_still_moves_files() {
  setup
  rm "$CD/settings.json"
  unin --apply
  assert_rc 0 "$RC"
  assert_absent "$CD/hooks/claude-stack.sh"
  assert_absent "$CD/settings.json" "must not invent a settings file"
}

test_apply_without_jq_leaves_settings_untouched() {
  local bin=$TEST_TMP/nojq t before bashbin
  setup
  mkdir -p "$bin"
  for t in cat cp mv mkdir rm rmdir date dirname basename grep egrep sed awk tr sort head tail wc cut ls find ln chmod \
    mktemp cksum cmp diff touch sh uname id readlink realpath tee xargs uniq env test expr tput; do
    if [ -x "$(command -v "$t" 2>/dev/null)" ]; then
      ln -s "$(command -v "$t")" "$bin/$t" 2>/dev/null
    fi
  done
  bashbin=$(command -v bash)
  if env -i PATH="$bin" /bin/sh -c 'command -v jq' >/dev/null 2>&1; then
    fail "test setup error: jq is still reachable on the restricted PATH"
  fi
  before=$(cksum <"$CD/settings.json")
  run env -i PATH="$bin" HOME="$TEST_TMP/home" CLAUDE_DIR="$CD" "$bashbin" "$UNINSTALL" --apply
  assert_rc 0 "$RC" "apply without jq"
  assert_eq "$before" "$(cksum <"$CD/settings.json")" "settings.json must be left as it was"
  assert_contains "$OUT$ERR" 'jq' "manual steps should mention jq"
  assert_absent "$CD/hooks/claude-stack.sh" "files are still moved without jq"
}

test_bad_flag_exits_1_and_changes_nothing() {
  local before
  setup
  before=$(tree_sum "$CD")
  unin --bogus
  assert_rc 1 "$RC" "unknown flag"
  unin --apply --bogus
  assert_rc 1 "$RC" "unknown flag after --apply"
  assert_eq "$before" "$(tree_sum "$CD")" "a bad flag must change nothing"
}

test_unreadable_settings_json_exits_2_and_changes_nothing() {
  local before
  setup
  printf '{ this is not json' >"$CD/settings.json"
  before=$(tree_sum "$CD")
  unin --apply
  assert_rc 2 "$RC" "invalid settings.json"
  assert_eq "$before" "$(tree_sum "$CD")" "nothing may change when settings.json cannot be read"
}

test_second_apply_is_a_noop() {
  local after_first
  setup
  unin --apply
  assert_rc 0 "$RC" "first apply"
  after_first=$(tree_sum "$CD")
  unin --apply
  assert_rc 0 "$RC" "second apply"
  assert_eq "$after_first" "$(tree_sum "$CD")" "a second apply must change nothing (no new backup folder either)"
}

test_apply_on_a_clean_claude_dir_is_ok() {
  need jq
  assert_file "$UNINSTALL" "scripts/uninstall-legacy.sh missing"
  CD=$TEST_TMP/empty
  mkdir -p "$CD"
  unin --apply
  assert_rc 0 "$RC" "nothing to do"
}

test_help_exits_0_and_names_the_flags() {
  need jq
  assert_file "$UNINSTALL" "scripts/uninstall-legacy.sh missing"
  CD=$TEST_TMP/claude
  mkdir -p "$CD"
  unin --help
  assert_rc 0 "$RC" "--help"
  assert_contains "$OUT$ERR" '--apply'
}

test_defaults_to_dot_claude_under_home() {
  local h=$TEST_TMP/fakehome before
  need jq
  assert_file "$UNINSTALL" "scripts/uninstall-legacy.sh missing"
  mkdir -p "$h"
  mk_legacy "$h/.claude"
  before=$(tree_sum "$h/.claude")
  run env -i PATH="$PATH" HOME="$h" bash "$UNINSTALL"
  assert_rc 0 "$RC" "dry run with default dir"
  assert_eq "$before" "$(tree_sum "$h/.claude")" "dry run changes nothing"
  run env -i PATH="$PATH" HOME="$h" bash "$UNINSTALL" --apply
  assert_rc 0 "$RC" "apply with default dir"
  assert_absent "$h/.claude/hooks/claude-stack.sh" "legacy hook moved from \$HOME/.claude"
}

test_apply_leaves_a_mixed_plugin_dirs_env_alone_and_says_so() {
  local val="$CD/mods/agent-board:/somewhere/else/my-plugin"
  setup
  val="$CD/mods/agent-board:/somewhere/else/my-plugin"
  jq --arg v "$val" '.env.CLAUDE_CODE_PLUGIN_DIRS = $v' "$TEST_TMP/settings.orig.json" >"$CD/settings.json"
  unin --apply
  assert_rc 0 "$RC" "apply with mixed plugin dirs"
  assert_eq "$val" "$(jq -r '.env.CLAUDE_CODE_PLUGIN_DIRS' "$CD/settings.json")" "mixed value must be untouched"
  assert_contains "$OUT$ERR" 'also lists other folders' "manual step message"
  assert_contains "$OUT$ERR" 'by hand' "manual step message"
  assert_eq 1 "$(jq -r '.env.KEEP_ME' "$CD/settings.json")"
}

test_apply_removes_a_plugin_dirs_env_with_whitespace_and_trailing_slash() {
  setup
  jq --arg v "  $CD/mods/agent-board/  " '.env.CLAUDE_CODE_PLUGIN_DIRS = $v' "$TEST_TMP/settings.orig.json" >"$CD/settings.json"
  unin --apply
  assert_rc 0 "$RC"
  assert_eq false "$(jq '.env | has("CLAUDE_CODE_PLUGIN_DIRS")' "$CD/settings.json")"
  assert_not_contains "$OUT$ERR" 'also lists other folders'
}

test_apply_keeps_a_symlinked_settings_json_a_symlink() {
  local real=$TEST_TMP/dotfiles/settings.json mode_before mode_after
  setup
  mkdir -p "$TEST_TMP/dotfiles"
  cp "$CD/settings.json" "$real"
  chmod 644 "$real"
  rm "$CD/settings.json"
  ln -s "$real" "$CD/settings.json"
  mode_before=$(ls -l "$real" | cut -c1-10)
  unin --apply
  assert_rc 0 "$RC" "apply with symlinked settings"
  [ -L "$CD/settings.json" ] || fail "settings.json must still be a symlink"
  assert_eq "$real" "$(readlink "$CD/settings.json")" "link target"
  assert_eq 0 "$(jq '[.. | strings | select(contains("claude-stack.sh"))] | length' "$real")" "legacy hook left in the real file"
  assert_eq opus "$(jq -r '.model' "$real")" "other keys kept in the real file"
  assert_eq 1 "$(jq -r '.env.KEEP_ME' "$real")"
  mode_after=$(ls -l "$real" | cut -c1-10)
  assert_eq "$mode_before" "$mode_after" "mode of the real settings file"
  assert_eq "-rw-r--r--" "$mode_after" "mode is still 0644"
  assert_eq "" "$(ls -A "$CD" | grep '^\.uninstall-legacy' || true)" "no temp file left in the claude dir"
}

test_apply_leaves_no_temp_file_behind() {
  setup
  unin --apply
  assert_rc 0 "$RC"
  assert_eq "" "$(ls -A "$CD" | grep '^\.uninstall-legacy' || true)" "temp file left in the claude dir"
}

test_agent_file_without_the_marker_is_not_moved() {
  local bk
  setup
  printf -- '---\nmodel: haiku\n---\n' >"$CD/agents/Explore.md"
  unin --apply
  assert_rc 0 "$RC"
  assert_file "$CD/agents/Explore.md" "user's own Explore.md must stay"
  assert_eq "model: haiku" "$(sed -n 2p "$CD/agents/Explore.md")" "content unchanged"
  assert_contains "$OUT$ERR" 'skipped agents/Explore.md: not from claude-stack'
  bk=$(backup_dir)
  assert_absent "$bk/agents/Explore.md" "must not be in the backup"
  assert_absent "$CD/agents/scout.md" "genuine legacy agents are still moved"
}

test_agent_file_with_the_marker_is_moved() {
  local bk
  setup
  printf 'You are on a Manager-run team.\n' >"$CD/agents/Explore.md"
  unin --apply
  assert_rc 0 "$RC"
  assert_absent "$CD/agents/Explore.md"
  bk=$(backup_dir)
  assert_file "$bk/agents/Explore.md" "moved to backup"
  assert_not_contains "$OUT$ERR" 'skipped agents/Explore.md'
}
