#!/usr/bin/env bash
# Shared helpers for the Crew Chief test suite. Bash 3.2 compatible.
# Sourced by tests/run.sh and by every tests/test_*.sh. Defines no test_* functions.
#
# Each test_* function runs in its own subshell with a private $TEST_TMP.
# An assertion that fails prints a message and exits that subshell with status 1.
# skip() exits with status 77.

# Repo root: this file lives in <root>/tests. CREWCHIEF_ROOT overrides it (used to point
# the suite at another checkout).
ROOT=${CREWCHIEF_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)}

AGENTS_DIR=$ROOT/plugins/crewchief/agents
CONTEXT_DIR=$ROOT/plugins/crewchief/scripts/context
HOOK=$ROOT/plugins/crewchief/scripts/crewchief-context.sh
LAUNCHER=$ROOT/plugins/crewchief-extras/skills/web-research/scripts/scrape
SCRAPE_PY=$ROOT/plugins/crewchief-extras/skills/web-research/scripts/scrape.py
UNINSTALL=$ROOT/scripts/uninstall-legacy.sh
PLUGINS="crewchief crewchief-extras agent-board"
AGENT_NAMES="architect builder debugger fact-checker frontend researcher reviewer scout specialist tester writer"

# ---- failure and skipping ---------------------------------------------------------------

fail() {
  echo "    $*" >&2
  exit 1
}

skip() {
  echo "    skipped: $*"
  exit 77
}

# require_tool NAME: skip when missing, or fail when CREWCHIEF_REQUIRE_TOOLS=1 (as in CI).
require_tool() {
  if command -v "$1" >/dev/null 2>&1; then
    return 0
  fi
  if [ "${CREWCHIEF_REQUIRE_TOOLS:-}" = "1" ]; then
    fail "required tool is missing: $1 (CREWCHIEF_REQUIRE_TOOLS=1)"
  fi
  skip "tool not installed: $1"
}

# need NAME: the tool is needed for the test to mean anything; always a failure when missing.
need() {
  command -v "$1" >/dev/null 2>&1 || fail "required tool is missing: $1"
}

# ---- assertions -------------------------------------------------------------------------

_short() {
  # Truncate long values in failure messages.
  local s=$1
  if [ "${#s}" -gt 400 ]; then
    s="${s:0:400}...[truncated, ${#1} chars]"
  fi
  printf '%s' "$s"
}

assert_eq() { # expected actual [message]
  if [ "$1" != "$2" ]; then
    fail "${3:-assert_eq}: expected '$(_short "$1")' but got '$(_short "$2")'"
  fi
  return 0
}

assert_contains() { # haystack needle [message]
  case $1 in
    *"$2"*) return 0 ;;
  esac
  fail "${3:-assert_contains}: expected to find '$2' in: $(_short "$1")"
}

assert_not_contains() { # haystack needle [message]
  case $1 in
    *"$2"*) fail "${3:-assert_not_contains}: did not expect '$2' in: $(_short "$1")" ;;
  esac
  return 0
}

assert_match() { # text extended-regex [message]
  if ! printf '%s\n' "$1" | grep -Eq -- "$2"; then
    fail "${3:-assert_match}: '$2' did not match: $(_short "$1")"
  fi
  return 0
}

assert_lt() { # actual limit [message]: actual < limit
  if ! [ "$1" -lt "$2" ] 2>/dev/null; then
    fail "${3:-assert_lt}: expected '$1' < '$2'"
  fi
  return 0
}

assert_le() { # actual limit [message]: actual <= limit
  if ! [ "$1" -le "$2" ] 2>/dev/null; then
    fail "${3:-assert_le}: expected '$1' <= '$2'"
  fi
  return 0
}

assert_rc() { # expected-rc actual-rc [message]
  if [ "$1" != "$2" ]; then
    fail "${3:-exit status}: expected exit $1 but got $2${ERR:+ (stderr: $(_short "$ERR"))}"
  fi
  return 0
}

assert_file() { # path [message]
  [ -f "$1" ] || fail "${2:-missing file}: $1"
  return 0
}

assert_dir() { # path [message]
  [ -d "$1" ] || fail "${2:-missing directory}: $1"
  return 0
}

assert_absent() { # path [message]
  [ ! -e "$1" ] || fail "${2:-should not exist}: $1"
  return 0
}

assert_exec() { # path
  [ -x "$1" ] || fail "not executable (or missing): $1"
  return 0
}

# ---- running things ---------------------------------------------------------------------

# run CMD...: sets OUT (stdout), ERR (stderr) and RC. Trailing newlines are stripped.
run() {
  OUT=$("$@" 2>"$TEST_TMP/.stderr")
  RC=$?
  ERR=$(cat "$TEST_TMP/.stderr")
  return 0
}

# chars: count characters on stdin (UTF-8 aware when a UTF-8 locale is installed).
chars() {
  local loc
  for loc in en_US.UTF-8 C.UTF-8 en_US.utf8 C.utf8; do
    if [ "$(LC_ALL=$loc locale charmap 2>/dev/null)" = "UTF-8" ]; then
      LC_ALL=$loc wc -m | tr -d ' '
      return 0
    fi
  done
  wc -m | tr -d ' '
}

# nchars STRING: character count of a string (no trailing newline added).
nchars() {
  printf '%s' "$1" | chars
}

# json_ok FILE: succeeds when FILE parses as JSON.
json_ok() {
  jq -e . "$1" >/dev/null 2>&1
}

# ---- repo scanning ----------------------------------------------------------------------

# repo_find EXPR...: find under $ROOT, skipping .git, node_modules, .impeccable and .claude
# (the last one holds nested worktrees when the suite runs from the main checkout).
repo_find() {
  find "$ROOT" \( -name .git -o -name node_modules -o -name .impeccable -o -name .claude \) -prune -o "$@" -print
}

# ---- frontmatter ------------------------------------------------------------------------

# fm_keys FILE: top-level keys of the first frontmatter block, one per line.
fm_keys() {
  awk '
    NR == 1 { if ($0 != "---") exit; infm = 1; next }
    infm && $0 == "---" { exit }
    infm && /^[A-Za-z_][A-Za-z0-9_-]*:/ { k = $0; sub(/:.*/, "", k); print k }
  ' "$1"
}

# fm_get FILE KEY: value of a top-level key (single-line form), quotes not stripped.
fm_get() {
  awk -v key="$2" '
    NR == 1 { if ($0 != "---") exit; infm = 1; next }
    infm && $0 == "---" { exit }
    infm {
      k = $0; sub(/:.*/, "", k)
      if (k == key) { v = $0; sub(/^[^:]*:[ \t]*/, "", v); print v; exit }
    }
  ' "$1"
}

# fm_has FILE KEY
fm_has() {
  fm_keys "$1" | grep -qx -- "$2"
}

# ---- fixtures ---------------------------------------------------------------------------

# tree_sum DIR: a stable listing of every path and file checksum under DIR.
tree_sum() {
  (
    cd "$1" || exit 1
    find . | LC_ALL=C sort | while IFS= read -r p; do
      if [ -f "$p" ] && [ ! -L "$p" ]; then
        printf '%s %s\n' "$(cksum <"$p" | tr -d ' ')" "$p"
      else
        printf 'path %s\n' "$p"
      fi
    done
  )
}
