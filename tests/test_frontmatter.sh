#!/usr/bin/env bash
# Frontmatter of the agents and skills that the plugins ship.

# agent_files: the *.md files in the core plugin's agents/ directory.
agent_files() {
  local f
  for f in "$AGENTS_DIR"/*.md; do
    [ -e "$f" ] && echo "$f"
  done
  return 0
}

# skill_files: every SKILL.md in every plugin.
skill_files() {
  local f
  for f in "$ROOT"/plugins/*/skills/*/SKILL.md; do
    [ -e "$f" ] && echo "$f"
  done
  return 0
}

# load_description FILE: set DESC to the description; fail when it is missing or not on one line.
# (Not run in a command substitution, so that fail ends the test.)
load_description() {
  DESC=$(fm_get "$1" description)
  case $DESC in
    "" | ">" | "|" | ">-" | "|-" | ">+" | "|+")
      fail "$1: description is missing or not written on a single line"
      ;;
  esac
  return 0
}

test_eleven_agents_expected_names() {
  local got="" f b
  assert_dir "$AGENTS_DIR" "core plugin has no agents directory"
  for f in $(agent_files); do
    b=$(basename "$f" .md)
    got="$got $b"
  done
  assert_eq "$AGENT_NAMES" "${got# }" "agent files in plugins/crewchief/agents"
}

test_agent_name_matches_file() {
  local f n=0 b name
  for f in $(agent_files); do
    n=$((n + 1))
    b=$(basename "$f" .md)
    name=$(fm_get "$f" name)
    assert_eq "$b" "$name" "$f: frontmatter name"
  done
  [ "$n" -eq 11 ] || fail "expected 11 agent files, found $n"
}

test_agent_models_match_tier_map() {
  local f n=0 b want model
  for f in $(agent_files); do
    n=$((n + 1))
    b=$(basename "$f" .md)
    case $b in
      scout | fact-checker) want=haiku ;;
      architect | debugger | specialist) want=opus ;;
      *) want=sonnet ;;
    esac
    model=$(fm_get "$f" model)
    assert_eq "$want" "$model" "$b: model alias"
  done
  [ "$n" -eq 11 ] || fail "expected 11 agent files, found $n"
}

test_no_ignored_plugin_agent_fields() {
  # Plugin agents ignore permissionMode, hooks and mcpServers, and initialPrompt is not for plugins.
  local f n=0 k
  for f in $(agent_files); do
    n=$((n + 1))
    for k in permissionMode hooks mcpServers initialPrompt; do
      if fm_has "$f" "$k"; then
        fail "$f: frontmatter key '$k' must not be set"
      fi
    done
  done
  [ "$n" -eq 11 ] || fail "expected 11 agent files, found $n"
}

test_agents_have_no_skill_preloads() {
  local f n=0
  for f in $(agent_files); do
    n=$((n + 1))
    if fm_has "$f" skills; then
      fail "$f: has a 'skills:' preload key"
    fi
  done
  [ "$n" -eq 11 ] || fail "expected 11 agent files, found $n"
}

test_skill_name_matches_dir() {
  local f n=0 dir name
  for f in $(skill_files); do
    n=$((n + 1))
    dir=$(basename "$(dirname "$f")")
    name=$(fm_get "$f" name)
    assert_eq "$dir" "$name" "$f: frontmatter name"
  done
  [ "$n" -ge 4 ] || fail "expected at least 4 skills (playbook, web-research, anti-ai-writing, write-like-me), found $n"
}

test_expected_skills_present() {
  assert_file "$ROOT/plugins/crewchief/skills/playbook/SKILL.md"
  assert_file "$ROOT/plugins/crewchief-extras/skills/web-research/SKILL.md"
  assert_file "$ROOT/plugins/crewchief-extras/skills/anti-ai-writing/SKILL.md"
  assert_file "$ROOT/plugins/crewchief-extras/skills/write-like-me/SKILL.md"
  assert_absent "$ROOT/plugins/crewchief/skills/fable-playbook" "old skill name"
  assert_absent "$ROOT/plugins/crewchief-extras/skills/trip-planner" "trip-planner is deleted"
}

test_descriptions_present_and_bounded() {
  local f n=0 len
  for f in $(agent_files); do
    n=$((n + 1))
    load_description "$f"
    len=$(nchars "$DESC")
    assert_le "$len" 600 "$f: description length"
  done
  [ "$n" -eq 11 ] || fail "expected 11 agent files, found $n"
  n=0
  for f in $(skill_files); do
    n=$((n + 1))
    load_description "$f"
    len=$(nchars "$DESC")
    assert_le "$len" 1024 "$f: description length"
  done
  [ "$n" -ge 4 ] || fail "expected at least 4 skills, found $n"
}

test_agent_descriptions_use_full_ids_for_cross_references() {
  # Cross-references in descriptions look like "(crewchief:builder)"; a bare "(builder)",
  # "(builder, frontend)" or "..., builder)" is a short name and must carry the prefix.
  local f n=0 d nm stripped
  for f in $(agent_files); do
    n=$((n + 1))
    d=$(fm_get "$f" description)
    for nm in $AGENT_NAMES; do
      stripped=${d//crewchief:$nm/}
      case $stripped in
        *"($nm"* | *" $nm)"*) fail "$f: description refers to '$nm' without the crewchief: prefix" ;;
      esac
    done
  done
  [ "$n" -eq 11 ] || fail "expected 11 agent files, found $n"
}
