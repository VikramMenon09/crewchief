#!/usr/bin/env bash
# Clean up an old claude-stack install before switching to the Crew Chief plugins.
# Usage: uninstall-legacy.sh [--apply] [--help]
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: uninstall-legacy.sh [--apply] [--help]

Finds files left behind by the old claude-stack installer in
${CLAUDE_DIR:-$HOME/.claude} and moves them to a backup folder.

  (no flag)   dry run: print what would happen, change nothing
  --apply     do it
  --help      show this help

With --apply, each legacy path that exists is MOVED (never deleted) to
  <target>/backups/crewchief-migration-<YYYYmmdd-HHMMSS>/<relative path>
settings.json is copied there too, then only these entries are removed from it:
  - UserPromptSubmit hooks whose command contains claude-stack.sh
  - env.CLAUDE_CODE_PLUGIN_DIRS, if it holds only the mods/agent-board path
    (if it also lists other folders it is left alone and you are told to edit it)
Legacy agents/*.md files are only moved if they contain "Manager-run team";
a same-named file of your own (e.g. agents/Explore.md) stays where it is.
settings.json is rewritten in place, so a symlinked settings.json stays a symlink.
Everything else in settings.json is kept. CLAUDE.md is never touched.

Exit codes: 0 ok (including nothing to do), 1 bad flag,
            2 settings.json is not valid JSON (nothing was changed).
USAGE
}

APPLY=0
for arg in "$@"; do
  case "$arg" in
    --apply) APPLY=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; usage >&2; exit 1 ;;
  esac
done

TARGET="${CLAUDE_DIR:-$HOME/.claude}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$TARGET/backups/crewchief-migration-$STAMP"

say() { if [ "$APPLY" -eq 0 ]; then echo "[dry-run] $*"; else echo "$*"; fi; }

LEGACY_PATHS=(
  agents/Explore.md agents/architect.md agents/builder.md agents/debugger.md
  agents/fact-checker.md agents/frontend.md agents/researcher.md agents/reviewer.md
  agents/scout.md agents/specialist.md agents/tester.md agents/writer.md
  hooks/claude-stack.sh
  skills/fable-playbook skills/web-research skills/anti-ai-writing
  skills/write-like-me skills/trip-planner
  mods/agent-board
)

# jq filter: drop claude-stack.sh hook entries (and groups/arrays left empty) and the
# agent-board plugin dir env entry. Every step tolerates missing keys.
JQ_FILTER='
  def isstr: type == "string";
  (if (.hooks? | type) == "object" and (.hooks.UserPromptSubmit? | type) == "array" then
     .hooks.UserPromptSubmit |= (
       map(if (.hooks? | type) == "array"
           then .hooks |= map(select(((.command? // "") | tostring | contains("claude-stack.sh")) | not))
           else . end)
       | map(select(((.hooks? | type) != "array") or (.hooks | length > 0)))
     )
     | if (.hooks.UserPromptSubmit | length) == 0 then del(.hooks.UserPromptSubmit) else . end
     | if (.hooks | length) == 0 then del(.hooks) else . end
   else . end)
  | (if (.env? | type) == "object" and (.env.CLAUDE_CODE_PLUGIN_DIRS? | isstr)
        and (.env.CLAUDE_CODE_PLUGIN_DIRS | test("^\\s*[^\\s:;,]*mods/agent-board/?\\s*$")) then
     del(.env.CLAUDE_CODE_PLUGIN_DIRS)
     | if (.env | length) == 0 then del(.env) else . end
   else . end)
'

# Prints "mixed" when CLAUDE_CODE_PLUGIN_DIRS mentions mods/agent-board but is not only that path.
JQ_MIXED='
  if (.env? | type) == "object" and (.env.CLAUDE_CODE_PLUGIN_DIRS? | type) == "string"
     and (.env.CLAUDE_CODE_PLUGIN_DIRS | contains("mods/agent-board"))
     and ((.env.CLAUDE_CODE_PLUGIN_DIRS | test("^\\s*[^\\s:;,]*mods/agent-board/?\\s*$")) | not)
  then "mixed" else "ok" end
'

echo "Target: $TARGET"
if [ "$APPLY" -eq 0 ]; then
  echo "(dry run: nothing will be changed; re-run with --apply to do it)"
else
  echo "Backup: $BACKUP_DIR"
fi
echo

settings="$TARGET/settings.json"
# Validate settings.json before touching anything, so an error leaves everything as it was.
if [ -f "$settings" ] && command -v jq >/dev/null 2>&1; then
  if ! jq -e . "$settings" >/dev/null 2>&1; then
    echo "error: $settings is not valid JSON; nothing was changed." >&2
    exit 2
  fi
fi

moved=0
for rel in "${LEGACY_PATHS[@]}"; do
  case "$rel" in
    agents/*.md)
      # Only move agent files from the old install (they all say "Manager-run team").
      if { [ -e "$TARGET/$rel" ] || [ -L "$TARGET/$rel" ]; } && ! grep -q 'Manager-run team' "$TARGET/$rel" 2>/dev/null; then
        say "skipped $rel: not from claude-stack"
        continue
      fi
      ;;
  esac
  if [ -e "$TARGET/$rel" ] || [ -L "$TARGET/$rel" ]; then
    say "move        $rel -> $BACKUP_DIR/$rel"
    if [ "$APPLY" -eq 1 ]; then
      mkdir -p "$(dirname -- "$BACKUP_DIR/$rel")"
      mv "$TARGET/$rel" "$BACKUP_DIR/$rel"
    fi
    moved=$((moved + 1))
  fi
done

settings_changed=0
manual_steps=0
plugin_manual=0
tmp=""
trap 'rm -f "${tmp:-}"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
if [ -f "$settings" ]; then
  if command -v jq >/dev/null 2>&1; then
    # Temp file lives next to settings.json (same filesystem) when applying; it is always removed.
    if [ "$APPLY" -eq 1 ]; then tmp_dir="$TARGET"; else tmp_dir="${TMPDIR:-/tmp}"; fi
    tmp="$(mktemp "${tmp_dir%/}/.uninstall-legacy.XXXXXX")"
    jq "$JQ_FILTER" "$settings" > "$tmp"
    # Compare normalized forms so formatting differences do not count as a change.
    if [ "$(jq -S . "$settings")" = "$(jq -S . "$tmp")" ]; then
      say "settings    $settings: no legacy entries found"
    else
      say "settings    $settings: remove claude-stack.sh hook and agent-board plugin dir (backup copy in $BACKUP_DIR/settings.json)"
      if [ "$APPLY" -eq 1 ]; then
        mkdir -p "$BACKUP_DIR"
        cp -p "$settings" "$BACKUP_DIR/settings.json"
        # Write through (not mv) so a symlinked settings.json keeps its link, mode and owner.
        cat "$tmp" > "$settings"
      fi
      settings_changed=1
    fi
    rm -f "$tmp"
    tmp=""
    if [ "$(jq -r "$JQ_MIXED" "$settings")" = "mixed" ]; then
      plugin_manual=1
      echo "note: CLAUDE_CODE_PLUGIN_DIRS also lists other folders; remove $TARGET/mods/agent-board from it by hand (in $settings)."
    fi
  else
    manual_steps=1
    echo "note: jq not found, so settings.json was left alone. Edit $settings by hand:"
    echo "  - remove the UserPromptSubmit hook whose command contains claude-stack.sh"
    echo "  - remove env.CLAUDE_CODE_PLUGIN_DIRS if it points at mods/agent-board"
  fi
fi

if [ -f "$TARGET/CLAUDE.md" ] && grep -q '^# The Team (manager hierarchy)' "$TARGET/CLAUDE.md"; then
  echo
  echo "Advice: $TARGET/CLAUDE.md still contains the old '# The Team (manager hierarchy)' section."
  echo "This script never edits CLAUDE.md. Remove that section yourself once the"
  echo "Crew Chief plugins are installed; they inject the same rules."
fi

echo
echo "Summary"
echo "  paths moved:      $moved"
echo "  settings changed: $settings_changed"
if [ "$manual_steps" -eq 1 ]; then echo "  manual steps:     settings.json (needs jq)"; fi
if [ "$plugin_manual" -eq 1 ]; then echo "  manual steps:     CLAUDE_CODE_PLUGIN_DIRS in settings.json"; fi
if [ "$moved" -eq 0 ] && [ "$settings_changed" -eq 0 ] && [ "$manual_steps" -eq 0 ] && [ "$plugin_manual" -eq 0 ]; then
  echo "Nothing to do."
elif [ "$APPLY" -eq 0 ]; then
  echo "Dry run only. Re-run with --apply to make these changes."
fi
