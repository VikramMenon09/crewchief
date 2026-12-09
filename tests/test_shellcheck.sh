#!/usr/bin/env bash
# Shell hygiene for the shipped scripts: shellcheck, and nothing newer than bash 3.2.
# The tests/ directory is not shellchecked (it cannot be run locally here); it is
# still scanned for bash 4 features below.

# shipped_scripts: every *.sh outside tests/, plus the extension-less `scrape` launcher.
shipped_scripts() {
  repo_find -type f -name '*.sh' | grep -v "^$ROOT/tests/"
  [ -f "$LAUNCHER" ] && echo "$LAUNCHER"
  return 0
}

test_shellcheck_clean() {
  require_tool shellcheck
  local f n=0 bad=""
  assert_file "$HOOK" "hook script missing"
  assert_file "$LAUNCHER" "scrape launcher missing"
  assert_file "$UNINSTALL" "uninstall-legacy.sh missing"
  for f in $(shipped_scripts); do
    n=$((n + 1))
    if ! shellcheck -x -s bash "$f" >"$TEST_TMP/sc.out" 2>&1; then
      bad="$bad
== $f
$(cat "$TEST_TMP/sc.out")"
    fi
  done
  [ -z "$bad" ] || fail "shellcheck findings:$bad"
  [ "$n" -ge 3 ] || fail "expected at least 3 shipped scripts, shellchecked $n"
}

test_no_bash4_features() {
  # macOS ships bash 3.2. Patterns are written with bracket expressions so that this
  # file does not match itself.
  local f bad="" hits n=0
  assert_file "$HOOK" "hook script missing"
  assert_file "$LAUNCHER" "scrape launcher missing"
  assert_file "$UNINSTALL" "uninstall-legacy.sh missing"
  for f in $(shipped_scripts) "$ROOT"/tests/*.sh; do
    n=$((n + 1))
    hits=$(grep -nE 'declare +-[A]|typeset +-[A]|local +-[A]|\$\{[A-Za-z_0-9]+(,,|\^\^)|\$\{[A-Za-z_0-9]+,\}|\$\{[A-Za-z_0-9]+\^\}|(^|[^A-Za-z_])[m]apfile|(^|[^A-Za-z_])[r]eadarray|[|]&|[&][>]>' "$f")
    [ -z "$hits" ] || bad="$bad
== $f
$hits"
  done
  [ -z "$bad" ] || fail "bash 4+ features found:$bad"
  [ "$n" -ge 4 ] || fail "scanned only $n scripts"
}
