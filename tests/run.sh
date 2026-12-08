#!/usr/bin/env bash
# Crew Chief test runner. Bash 3.2 compatible. Runs from any directory.
#
#   bash tests/run.sh                     run every tests/test_*.sh
#   bash tests/run.sh test_hook.sh ...    run only the named files
#
# Each test file defines test_* functions (found with `declare -F`). Every function runs in
# its own subshell with a private temp dir ($TEST_TMP) that is removed afterwards.
# Exit status: 0 when nothing failed, 1 on any failure (or when no test ran).
#
# Environment:
#   CREWCHIEF_REQUIRE_TOOLS=1   a missing `claude` or `shellcheck` fails instead of skipping
#   CREWCHIEF_ROOT=<dir>        run the suite against another checkout

TESTS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)

# ---- inner mode: run every test function of one file -------------------------------------
if [ "${1:-}" = "--run-file" ]; then
  file=$2
  # shellcheck source=lib.sh
  . "$TESTS_DIR/lib.sh"
  name=$(basename "$file")

  if ! bash -n "$file" 2>/dev/null; then
    echo "  FAIL $name (syntax error)"
    bash -n "$file" 2>&1 | sed 's/^/      /'
    exit 0
  fi
  # shellcheck disable=SC1090
  . "$file"

  fns=$(declare -F | awk '{print $3}' | grep '^test_' | LC_ALL=C sort)
  if [ -z "$fns" ]; then
    echo "  FAIL $name (defines no test_* functions)"
    exit 0
  fi

  for fn in $fns; do
    TEST_TMP=$(mktemp -d "${TMPDIR:-/tmp}/crewchief-test.XXXXXX") || exit 1
    TEST_TMP=$(cd "$TEST_TMP" && pwd -P)
    export TEST_TMP
    mkdir -p "$TEST_TMP/home"
    log=$TEST_TMP/.log
    (
      "$fn"
    ) >"$log" 2>&1
    rc=$?
    case $rc in
      0) echo "  PASS $name::$fn" ;;
      77)
        echo "  SKIP $name::$fn"
        sed 's/^/      /' "$log"
        ;;
      *)
        echo "  FAIL $name::$fn"
        sed 's/^/      /' "$log"
        ;;
    esac
    rm -rf "$TEST_TMP"
  done
  exit 0
fi

# ---- outer mode: discover files, run each, tally -----------------------------------------
files=""
if [ "$#" -gt 0 ]; then
  for a in "$@"; do
    case $a in
      /*) files="$files $a" ;;
      *) files="$files $TESTS_DIR/$(basename "$a")" ;;
    esac
  done
else
  for f in "$TESTS_DIR"/test_*.sh; do
    [ -e "$f" ] && files="$files $f"
  done
fi

report=$(mktemp "${TMPDIR:-/tmp}/crewchief-report.XXXXXX") || exit 1
trap 'rm -f "$report"' EXIT

echo "Crew Chief tests (root: ${CREWCHIEF_ROOT:-$(cd "$TESTS_DIR/.." && pwd -P)})"
for f in $files; do
  if [ ! -f "$f" ]; then
    echo "  FAIL $(basename "$f") (no such test file)" | tee -a "$report"
    continue
  fi
  echo "$(basename "$f")" | tee -a "$report" >/dev/null
  echo "$(basename "$f")"
  bash "$TESTS_DIR/run.sh" --run-file "$f" 2>&1 | tee -a "$report"
done

pass=$(grep -c '^  PASS ' "$report")
failed=$(grep -c '^  FAIL ' "$report")
skipped=$(grep -c '^  SKIP ' "$report")
total=$((pass + failed + skipped))

echo
echo "Summary: $total tests, $pass passed, $failed failed, $skipped skipped"
if [ "$failed" -gt 0 ]; then
  echo "Failed:"
  grep '^  FAIL ' "$report" | sed 's/^  /  - /'
  exit 1
fi
if [ "$((pass + failed))" -eq 0 ]; then
  echo "No tests ran."
  exit 1
fi
exit 0
