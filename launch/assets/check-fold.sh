#!/usr/bin/env bash
# Measure docs/index.html in real Chrome across a grid of viewports.
# FAIL: any horizontal overflow, or (>=1024 wide and >=720 tall) stats row below the fold.
# Geometry comes from the DOM (getBoundingClientRect inside an iframe of the exact viewport size).
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
docs="$(cd "$here/../../docs" && pwd)"

find_chrome() {
  local c
  if [[ -n "${CHROME:-}" ]]; then printf '%s\n' "$CHROME"; return 0; fi
  c="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
  if [[ -x "$c" ]]; then printf '%s\n' "$c"; return 0; fi
  for c in google-chrome chromium chromium-browser; do
    if command -v "$c" >/dev/null 2>&1; then command -v "$c"; return 0; fi
  done
  echo "check-fold.sh: no Chrome found. Set CHROME=/path/to/chrome." >&2
  return 1
}
chrome="$(find_chrome)"
command -v python3 >/dev/null || { echo "check-fold.sh: python3 is needed to serve docs/" >&2; exit 1; }

tmp="$(mktemp -d)"
server_pid=""
cleanup() { [[ -n "$server_pid" ]] && kill "$server_pid" 2>/dev/null || true; rm -rf "$tmp"; }
trap cleanup EXIT

sizes="320x568 375x667 390x844 414x896 768x1024 820x1180 1024x768 1280x720 1366x700 1440x900 1470x800 1536x864 1920x1080 2560x1440"

# the measuring page lives next to a symlink to docs/ so the iframes are same-origin
mkdir "$tmp/site"
ln -s "$docs" "$tmp/site/docs"
cat > "$tmp/site/measure.html" <<EOF
<!doctype html><meta charset="utf-8"><body><pre id="out"></pre><script>
var sizes = "$sizes".split(" "), out = document.getElementById("out"), i = 0;
function next() {
  if (i === sizes.length) { out.textContent += "DONE|\n"; return; }
  var s = sizes[i++].split("x"), w = +s[0], h = +s[1];
  var f = document.createElement("iframe");
  f.style.cssText = "position:absolute;left:0;top:0;border:0;width:" + w + "px;height:" + h + "px";
  f.onload = function () {
    var d = f.contentDocument, win = f.contentWindow;
    var st = d.querySelector(".stats").getBoundingClientRect();
    var how = d.querySelector("#how h2").getBoundingClientRect();
    out.textContent += ["RESULT", w, h, d.documentElement.scrollWidth, win.innerWidth, Math.round(st.bottom), Math.round(how.top)].join("|") + "\n";
    f.remove(); next();
  };
  f.src = "docs/index.html";
  document.body.appendChild(f);
}
next();
</script>
EOF

port="$(python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1",0)); print(s.getsockname()[1]); s.close()')"
python3 -m http.server "$port" --bind 127.0.0.1 --directory "$tmp/site" >/dev/null 2>&1 &
server_pid=$!
disown "$server_pid"
for _ in $(seq 1 50); do
  python3 -c "import socket,sys; socket.create_connection(('127.0.0.1',$port),0.2)" 2>/dev/null && break
  sleep 0.1
done

dom="$("$chrome" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
  --user-data-dir="$tmp/profile" --window-size=800,600 --virtual-time-budget=20000 \
  --dump-dom "http://127.0.0.1:$port/measure.html" 2>/dev/null)"
grep -q 'DONE|' <<<"$dom" || { echo "check-fold.sh: measurement did not finish" >&2; exit 1; }

fail=0
printf '%-10s %-12s %-10s %-22s %s\n' viewport overflow "stats-bottom" "stats above fold" "next h2 top"
while IFS='|' read -r _ w h sw iw sb ht; do
  over=no; [[ "$sw" -gt "$iw" ]] && { over="FAIL(${sw}>${iw})"; fail=1; }
  above=no; [[ "$sb" -le "$h" ]] && above=yes
  note=""
  if [[ "$w" -ge 1024 && "$h" -ge 720 ]]; then
    note="(required)"
    [[ "$above" == yes ]] || { above="FAIL"; fail=1; }
  else
    note="(report only)"
  fi
  printf '%-10s %-12s %-10s %-22s %s\n' "${w}x${h}" "$over" "$sb" "$above $note" "$ht"
done < <(grep -o 'RESULT|[^<]*' <<<"$dom" | tr -d '\r')

if [[ "$fail" -ne 0 ]]; then echo "check-fold: FAIL"; exit 1; fi
echo "check-fold: PASS"
