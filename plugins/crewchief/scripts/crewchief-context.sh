#!/usr/bin/env bash
# Crew Chief context hook.
# Usage: crewchief-context.sh <session|prompt>
#   session  SessionStart: print the session rules and the approval-gate paragraph.
#   prompt   UserPromptSubmit: print the per-prompt reminder.
# Environment (all optional):
#   CLAUDE_PLUGIN_ROOT              plugin root; falls back to this script's parent directory
#   CLAUDE_PLUGIN_OPTION_REMINDER   full | short | off (case-insensitive); unset or unknown means short
#   CLAUDE_PLUGIN_OPTION_GATE       false | 0 | no | off (case-insensitive) turns the gate off
# Output is plain text on stdout. stdin is ignored. Always exits 0.

ctx_dir() {
  local root="${CLAUDE_PLUGIN_ROOT:-}"
  if [ -z "$root" ]; then
    root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
  fi
  echo "$root/scripts/context"
}

# Returns 0 when the approval gate is on.
gate_on() {
  local v
  v="$(printf '%s' "${CLAUDE_PLUGIN_OPTION_GATE:-}" | tr '[:upper:]' '[:lower:]')"
  case "$v" in
    false | 0 | no | off) return 1 ;;
    *) return 0 ;;
  esac
}

# Echoes full, short or off.
reminder_level() {
  local v
  v="$(printf '%s' "${CLAUDE_PLUGIN_OPTION_REMINDER:-}" | tr '[:upper:]' '[:lower:]')"
  case "$v" in
    full | short | off) echo "$v" ;;
    *) echo short ;;
  esac
}

# Prints a context file if it is readable; otherwise prints nothing.
emit() {
  if [ -r "$1" ]; then
    cat -- "$1"
  fi
}

main() {
  local dir mode level
  dir="$(ctx_dir)"
  mode="${1:-}"
  case "$mode" in
    session)
      emit "$dir/session.md"
      if gate_on; then
        emit "$dir/gate-on.md"
      else
        emit "$dir/gate-off.md"
      fi
      ;;
    prompt)
      level="$(reminder_level)"
      if [ "$level" = off ]; then
        return 0
      fi
      emit "$dir/reminder-$level.md"
      if gate_on; then
        emit "$dir/reminder-gate-on.md"
      else
        emit "$dir/reminder-gate-off.md"
      fi
      ;;
    *) ;;
  esac
  return 0
}

main "$@"
exit 0
