#!/usr/bin/env bash
# Crew Chief blocking gate (opt-in through the `block` option).
# Usage: crewchief-gate.sh <prompt|tool>
#   prompt  UserPromptSubmit: a prompt starting with an approval word marks the session
#           approved; any other prompt removes the mark. Prints nothing.
#   tool    PreToolUse: deny the call unless the session is approved.
# Environment:
#   CLAUDE_PLUGIN_OPTION_BLOCK  true | 1 | yes | on (case-insensitive) turns it on
#   CLAUDE_PLUGIN_DATA          state goes here; else a private directory under TMPDIR
# Reads the hook JSON on stdin. Always exits 0. No jq.

export LC_ALL=C
umask 077

case "$(printf '%s' "${CLAUDE_PLUGIN_OPTION_BLOCK:-}" | tr '[:upper:]' '[:lower:]')" in
  true | 1 | yes | on) ;;
  *) exit 0 ;;
esac

input="$(cat)"

# Echoes the state directory; fails if it is not a private directory of this user.
state_dir() {
  local dir
  if [ -n "${CLAUDE_PLUGIN_DATA:-}" ]; then
    dir="$CLAUDE_PLUGIN_DATA/gate"
  else
    dir="${TMPDIR:-/tmp}/crewchief-gate-$(id -u)"
  fi
  mkdir -p -- "$dir" 2>/dev/null
  [ -d "$dir" ] && [ ! -L "$dir" ] && [ -O "$dir" ] || return 1
  printf '%s' "$dir"
}

# Sets `mark` to this session's approval file. Fails on a missing or unsafe session_id.
mark=
find_mark() {
  local re='[{,][[:space:]]*"session_id"[[:space:]]*:[[:space:]]*"([^"]*)"' id dir
  [[ $input =~ $re ]] || return 1
  id=${BASH_REMATCH[1]}
  [[ $id =~ ^[A-Za-z0-9_-]{1,128}$ ]] || return 1
  dir="$(state_dir)" || return 1
  mark="$dir/$id"
}

on_prompt() {
  local re='[{,][[:space:]]*"prompt"[[:space:]]*:[[:space:]]*"(.*)' text=''
  # The word must end the prompt or be followed by a space, newline or closing punctuation.
  local end='($|"|\\|[[:space:]]|[,.!?;:)]([^a-z0-9]|$))'
  find_mark || return 0
  [[ $input =~ $re ]] && text=${BASH_REMATCH[1]}
  # Skip leading whitespace, which arrives as spaces or JSON escapes.
  while :; do
    case $text in
      ' '*) text=${text#' '} ;;
      '\n'* | '\t'* | '\r'*) text=${text#??} ;;
      *) break ;;
    esac
  done
  # Claude Code also runs this hook when a background subagent reports back. That is not a
  # new request, so it must neither approve nor relock.
  case $text in
    '<task-notification>'* | '<agent-message'*) return 0 ;;
  esac
  text="$(printf '%s' "${text:0:16}" | tr '[:upper:]' '[:lower:]')"
  # "go" also starts ordinary requests ("go through the repo"), so it only counts alone,
  # before punctuation, or as "go ahead".
  if [[ $text =~ ^(ok|okay|yes|y|approved|lgtm|proceed)$end ]] ||
    [[ $text =~ ^go($|\"|\\|[,.!]([^a-z0-9]|$)) ]] || [[ $text =~ ^go[[:space:]]+ahead$end ]]; then
    : >"$mark"
  else
    rm -f -- "$mark"
  fi
}

on_tool() {
  # Read-only lookups stay open, because a good plan may need them before the OK.
  local re_tool='[{,][[:space:]]*"tool_name"[[:space:]]*:[[:space:]]*"Agent"'
  local re_ro='[{,][[:space:]]*"subagent_type"[[:space:]]*:[[:space:]]*"(crewchief:scout|Explore)"'
  [[ $input =~ $re_tool && $input =~ $re_ro ]] && return 0
  find_mark && [ -f "$mark" ] && return 0
  printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"Crew Chief blocking gate: the user has not approved this yet. Do not retry or work around it with shell commands. Show your plan, ask the user to reply OK, and stop."}}'
}

case "${1:-}" in
  prompt) on_prompt >/dev/null 2>&1 ;;
  tool) on_tool 2>/dev/null ;;
esac
exit 0
