#!/usr/bin/env bash
# Re-render every shipped raster from its source at its exact pixel size.
# Chrome lookup: $CHROME, the macOS app, then google-chrome / chromium on PATH.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd "$here/../.." && pwd)"
src="$here/src"

find_chrome() {
  local c
  if [[ -n "${CHROME:-}" ]]; then
    [[ -x "$CHROME" ]] || { echo "render.sh: CHROME is set but not executable: $CHROME" >&2; return 1; }
    printf '%s\n' "$CHROME"; return 0
  fi
  c="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
  if [[ -x "$c" ]]; then printf '%s\n' "$c"; return 0; fi
  for c in google-chrome chromium chromium-browser; do
    if command -v "$c" >/dev/null 2>&1; then command -v "$c"; return 0; fi
  done
  echo "render.sh: no Chrome found. Set CHROME=/path/to/chrome, or install Google Chrome or Chromium." >&2
  return 1
}
chrome="$(find_chrome)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
profile="$tmp/profile"

# png_size FILE -> "W H", read from the IHDR chunk (no sips, works on Linux)
png_size() {
  local w h
  read -r w h < <(od -An -tu1 -j16 -N8 "$1" | awk '{print $1*16777216+$2*65536+$3*256+$4, $5*16777216+$6*65536+$7*256+$8}')
  echo "$w $h"
}

# shoot W H OUT URL [transparent]
shoot() {
  local w="$1" h="$2" out="$3" url="$4" bg=()
  [[ "${5:-}" == transparent ]] && bg=(--default-background-color=00000000)
  "$chrome" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
    --user-data-dir="$profile" ${bg[@]+"${bg[@]}"} --window-size="$w,$h" --screenshot="${out%.png}.part.png" "$url" >/dev/null 2>&1 || true
  [[ -s "${out%.png}.part.png" ]] || { echo "render.sh: Chrome produced nothing for $out" >&2; exit 1; }
  mv "${out%.png}.part.png" "$out"
  local got
  got="$(png_size "$out")"
  if [[ "$got" != "$w $h" ]]; then
    echo "render.sh: $out is ${got/ /x}, wanted ${w}x${h}" >&2; exit 1
  fi
  printf '%-62s %sx%s\n' "${out#"$root"/}" "$w" "$h"
}

# page SRC_HTML W H OUT : an HTML frame
page() { shoot "$2" "$3" "$4" "file://$src/$1"; }

# svg SVG SIZE OUT : an SVG scaled to SIZE x SIZE on a transparent background
n=0
svg() {
  n=$((n + 1))
  local wrap="$tmp/svg$n.html"
  printf '<!doctype html><meta charset="utf-8"><style>html,body{margin:0;background:transparent}img{display:block;width:%spx;height:%spx}</style><img src="file://%s" alt="">\n' "$2" "$2" "$1" > "$wrap"
  shoot "$2" "$2" "$3" "file://$wrap" transparent
}

page og.html 1200 630 "$root/docs/assets/og.png"
page gallery-1-plan-gate-route.html 1270 760 "$here/gallery-1-plan-gate-route.png"
page gallery-2-team-by-tier.html 1270 760 "$here/gallery-2-team-by-tier.png"
page gallery-3-install-one-command.html 1270 760 "$here/gallery-3-install-one-command.png"
page gallery-4-PLACEHOLDER-real-screenshot.html 1270 760 "$here/gallery-4-PLACEHOLDER-real-screenshot.png"
page mock-1-plan-and-stop.html 1270 760 "$here/mock-1-plan-and-stop.png"
page mock-2-routing.html 1270 760 "$here/mock-2-routing.png"
page mock-3-agent-board.html 1270 760 "$here/mock-3-agent-board.png"
page mock-4-one-model-vs-crew.html 1270 760 "$here/mock-4-one-model-vs-crew.png"
page thumb.html 240 240 "$here/thumbnail-240.png"

svg "$here/icon.svg" 1024 "$root/docs/assets/icon.png"
svg "$here/icon.svg" 1024 "$root/plugins/crewchief/.claude-plugin/icon.png"
svg "$src/icon-extras.svg" 1024 "$root/plugins/crewchief-extras/.claude-plugin/icon.png"
svg "$src/icon-agent-board.svg" 1024 "$root/plugins/agent-board/.claude-plugin/icon.png"
svg "$here/favicon.svg" 32 "$root/docs/assets/favicon-32.png"
svg "$here/favicon.svg" 16 "$root/docs/assets/favicon-16.png"

# the site serves its own copy of the favicon master
cp "$here/favicon.svg" "$root/docs/assets/favicon.svg"
printf '%-62s %s\n' "docs/assets/favicon.svg" "copy"
