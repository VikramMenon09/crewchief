#!/usr/bin/env bash
# The web-research skill's `scrape` launcher and scrape.py: finding Scrapling, the
# "not installed" exit code (3) and the re-exec into an override interpreter.
# Everything runs with env -i and a temp HOME, so the real uv tools are never used.

FIRST_LINE='web-research: Scrapling is not installed.'

# make_stub PATH BEHAVIOUR: write a fake python. It exits 0 (or 1 when BEHAVIOUR is
# probe-fails) when called with -c (the import probe); otherwise it prints "ARGV:<args>".
make_stub() {
  local stub=$1 probe=0
  [ "$2" = "probe-fails" ] && probe=1
  cat >"$stub" <<EOF
#!/bin/sh
for a in "\$@"; do
  if [ "\$a" = "-c" ]; then exit $probe; fi
done
echo "ARGV:\$*"
EOF
  chmod +x "$stub"
}

# clean_env VAR=value ...: run a command with a minimal environment.
clean() {
  env -i PATH=/usr/bin:/bin HOME="$TEST_TMP/home" "$@"
}

# python_without_scrapling: set PY3 to a python3 that lacks Scrapling, or skip.
python_without_scrapling() {
  require_tool python3
  PY3=$(command -v python3)
  if "$PY3" -c 'import bs4, markdownify, scrapling.fetchers' >/dev/null 2>&1; then
    skip "the default python3 already has Scrapling installed; cannot test the missing-deps path"
  fi
  PYDIR=$(dirname "$PY3")
}

test_launcher_exits_3_without_scrapling() {
  assert_file "$LAUNCHER" "launcher missing"
  run clean bash "$LAUNCHER" search test
  assert_rc 3 "$RC" "launcher without Scrapling"
  assert_eq "" "$OUT" "nothing may be printed on stdout"
}

test_launcher_first_stderr_line_is_exact() {
  assert_file "$LAUNCHER" "launcher missing"
  run clean bash "$LAUNCHER" search test
  assert_eq "$FIRST_LINE" "$(printf '%s\n' "$ERR" | head -n 1)" "first stderr line"
}

test_launcher_message_names_the_install_commands() {
  assert_file "$LAUNCHER" "launcher missing"
  run clean bash "$LAUNCHER" search test
  assert_contains "$ERR" 'uv tool install "scrapling[ai]"'
  assert_contains "$ERR" 'scrapling install'
}

test_launcher_message_names_the_builtin_fallback() {
  assert_file "$LAUNCHER" "launcher missing"
  run clean bash "$LAUNCHER" search test
  assert_contains "$ERR" 'Fall back to the built-in WebSearch and WebFetch tools.'
}

test_launcher_execs_override_python_with_isolated_scrape_py() {
  local stub=$TEST_TMP/fakepy
  assert_file "$LAUNCHER" "launcher missing"
  make_stub "$stub" probe-ok
  run clean CREWCHIEF_SCRAPLING_PYTHON="$stub" bash "$LAUNCHER" search q
  assert_rc 0 "$RC" "launcher with an override interpreter"
  assert_match "$OUT" '^ARGV:-I .*/scripts/scrape\.py search q$' "argv passed to the interpreter"
}

test_launcher_passes_through_the_fetch_subcommand_and_all_args() {
  local stub=$TEST_TMP/fakepy
  assert_file "$LAUNCHER" "launcher missing"
  make_stub "$stub" probe-ok
  run clean CREWCHIEF_SCRAPLING_PYTHON="$stub" bash "$LAUNCHER" fetch https://example.com --css "h1 a"
  assert_rc 0 "$RC"
  assert_match "$OUT" 'scrape\.py fetch https://example\.com --css h1 a$' "arguments must reach scrape.py in order"
}

test_launcher_skips_an_interpreter_whose_import_probe_fails() {
  local stub=$TEST_TMP/badpy
  assert_file "$LAUNCHER" "launcher missing"
  make_stub "$stub" probe-fails
  run clean CREWCHIEF_SCRAPLING_PYTHON="$stub" bash "$LAUNCHER" search q
  assert_rc 3 "$RC" "a candidate that cannot import Scrapling must be skipped"
  assert_not_contains "$OUT" 'ARGV:' "the failing interpreter must not be executed"
  assert_eq "$FIRST_LINE" "$(printf '%s\n' "$ERR" | head -n 1)"
}

test_launcher_finds_the_uv_tool_python_under_home() {
  # Third candidate: $HOME/.local/share/uv/tools/scrapling/bin/python
  local d=$TEST_TMP/home/.local/share/uv/tools/scrapling/bin
  assert_file "$LAUNCHER" "launcher missing"
  mkdir -p "$d"
  make_stub "$d/python" probe-ok
  run clean bash "$LAUNCHER" search q
  assert_rc 0 "$RC" "launcher with the default uv tool location"
  assert_match "$OUT" '^ARGV:-I .*/scripts/scrape\.py search q$'
}

test_scrape_py_exits_3_without_deps() {
  assert_file "$SCRAPE_PY" "scrape.py missing"
  python_without_scrapling
  run env -i PATH="$PYDIR:/usr/bin:/bin" HOME="$TEST_TMP/home" "$PY3" "$SCRAPE_PY" search q
  assert_rc 3 "$RC" "scrape.py without Scrapling"
  assert_eq "$FIRST_LINE" "$(printf '%s\n' "$ERR" | head -n 1)" "first stderr line"
  assert_contains "$ERR" 'scrapling install'
}

test_scrape_py_reexecs_into_the_override_interpreter() {
  local stub=$TEST_TMP/fakepy
  assert_file "$SCRAPE_PY" "scrape.py missing"
  python_without_scrapling
  make_stub "$stub" probe-ok
  run env -i PATH="$PYDIR:/usr/bin:/bin" HOME="$TEST_TMP/home" CREWCHIEF_SCRAPLING_PYTHON="$stub" "$PY3" "$SCRAPE_PY" search q
  assert_rc 0 "$RC" "scrape.py re-exec"
  assert_match "$OUT" "^ARGV:-I $SCRAPE_PY search q\$" "re-exec argv"
}

test_scrape_py_does_not_reexec_twice() {
  # CREWCHIEF_SCRAPE_REEXEC=1 marks an interpreter we already switched to: no loop, exit 3.
  local stub=$TEST_TMP/fakepy
  assert_file "$SCRAPE_PY" "scrape.py missing"
  python_without_scrapling
  make_stub "$stub" probe-ok
  run env -i PATH="$PYDIR:/usr/bin:/bin" HOME="$TEST_TMP/home" CREWCHIEF_SCRAPLING_PYTHON="$stub" CREWCHIEF_SCRAPE_REEXEC=1 "$PY3" "$SCRAPE_PY" search q
  assert_rc 3 "$RC" "second re-exec must be refused"
  assert_not_contains "$OUT" 'ARGV:'
}

test_scrape_py_shebang_is_portable() {
  assert_file "$SCRAPE_PY" "scrape.py missing"
  assert_eq '#!/usr/bin/env python3' "$(head -n 1 "$SCRAPE_PY")" "shebang"
}
