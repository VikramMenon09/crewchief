#!/usr/bin/env bash
# Install this Claude Code configuration into ~/.claude (or $CLAUDE_DIR).
# Usage: ./install.sh [--dry-run] [--help]
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: install.sh [--dry-run] [--help]

Installs this Claude Code configuration into ${CLAUDE_DIR:-$HOME/.claude}.

  --dry-run   print every action, write nothing
  --help      show this help

Existing files that differ are backed up to
  <target>/backups/claude-stack-<YYYYmmdd-HHMMSS>/<relative path>
before being overwritten. Nothing in the target is ever deleted.
USAGE
}

DRY_RUN=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; usage >&2; exit 1 ;;
  esac
done

# Resolve the script's own directory (works with spaces and symlinks to the script dir).
SRC="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
TARGET="${CLAUDE_DIR:-$HOME/.claude}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$TARGET/backups/claude-stack-$STAMP"

ITEMS=(CLAUDE.md settings.json agents hooks skills mods)
SUBST_FILES=(settings.json skills/web-research/scripts/scrape.py)
EXEC_FILES=(hooks/claude-stack.sh skills/web-research/scripts/scrape.py)

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

installed=0
unchanged=0
backed_up=0
settings_replaced=0

in_list() { # in_list needle item...
  local needle="$1" x; shift
  for x in "$@"; do [ "$x" = "$needle" ] && return 0; done
  return 1
}

say() { if [ "$DRY_RUN" -eq 1 ]; then echo "[dry-run] $*"; else echo "$*"; fi; }

install_file() { # install_file <relative path>
  local rel="$1" src="$SRC/$1" dest="$TARGET/$1" stage="$1"
  # Stage the file as it would be installed (placeholder replaced) so the
  # comparison with an existing install is meaningful.
  if in_list "$rel" "${SUBST_FILES[@]}"; then
    stage="$WORK/staged"
    HOME_VAL="$HOME" perl -pe 's/__HOME__/$ENV{HOME_VAL}/g' "$src" > "$stage"
  else
    stage="$src"
  fi

  if [ -f "$dest" ] && cmp -s "$stage" "$dest"; then
    say "unchanged   $rel"
    unchanged=$((unchanged + 1))
  else
    if [ -e "$dest" ]; then
      say "backup      $rel -> $BACKUP_DIR/$rel"
      if [ "$DRY_RUN" -eq 0 ]; then
        mkdir -p "$(dirname -- "$BACKUP_DIR/$rel")"
        cp -p "$dest" "$BACKUP_DIR/$rel"
      fi
      backed_up=$((backed_up + 1))
      [ "$rel" = "settings.json" ] && settings_replaced=1
    fi
    say "install     $rel"
    if [ "$DRY_RUN" -eq 0 ]; then
      mkdir -p "$(dirname -- "$dest")"
      cp "$stage" "$dest"
    fi
    installed=$((installed + 1))
  fi

  if in_list "$rel" "${EXEC_FILES[@]}"; then
    say "chmod +x    $rel"
    if [ "$DRY_RUN" -eq 0 ]; then chmod +x "$dest"; fi
  fi
}

echo "Source: $SRC"
echo "Target: $TARGET"
[ "$DRY_RUN" -eq 1 ] && echo "(dry run: nothing will be written)"
echo

for item in "${ITEMS[@]}"; do
  if [ ! -e "$SRC/$item" ]; then
    echo "warning: $item not found in repo, skipping" >&2
    continue
  fi
  while IFS= read -r f; do
    install_file "${f#"$SRC"/}"
  done < <(find "$SRC/$item" -type f ! -name .DS_Store | LC_ALL=C sort)
done

echo
echo "Summary"
echo "  installed: $installed"
echo "  unchanged: $unchanged"
if [ "$backed_up" -gt 0 ]; then
  echo "  backed up: $backed_up (in $BACKUP_DIR)"
else
  echo "  backed up: 0"
fi
echo
echo "Note: settings.json is replaced wholesale by this repo's version (any previous"
if [ "$settings_replaced" -eq 1 ]; then
  echo "copy is in $BACKUP_DIR/settings.json)."
else
  echo "copy, if one differed, is saved under $TARGET/backups/)."
fi
echo "Merge any personal settings back by hand."

echo
echo "Checks"
SCRAPLING_PY="$HOME/.local/share/uv/tools/scrapling/bin/python"
if command -v uv >/dev/null 2>&1; then
  echo "  ok:   uv found ($(command -v uv))"
else
  echo "  warn: uv not found (needed by the web-research skill)"
fi
if [ -x "$SCRAPLING_PY" ]; then
  echo "  ok:   scrapling python found ($SCRAPLING_PY)"
else
  echo "  warn: scrapling venv python missing at $SCRAPLING_PY (install: uv tool install scrapling)"
fi
if command -v claude >/dev/null 2>&1; then
  echo "  ok:   claude CLI found ($(command -v claude))"
else
  echo "  warn: claude CLI not on PATH"
fi
