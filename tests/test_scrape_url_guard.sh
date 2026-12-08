#!/usr/bin/env bash
# The web-research skill's URL guard (scrape.py): `fetch` must refuse non-http(s) schemes
# and, unless --allow-private is given, localhost, private, link-local (cloud metadata) and
# other non-public addresses, for the first URL, every redirect hop and browser sub-requests.
# Nothing here touches the network: refused URLs are rejected before Scrapling loads, and
# the redirect and browser paths run against fakes. Only IP literals and *.localhost names
# are used, so no DNS lookup leaves the machine.

need_python() {
  require_tool python3
  PY3=$(command -v python3)
}

# guard URL [allow]: prints "OK" or the refusal reason from check_url(normalize_url(URL)).
guard() {
  "$PY3" -I - "$SCRAPE_PY" "$@" <<'EOF'
import importlib.util, sys
spec = importlib.util.spec_from_file_location("scrape", sys.argv[1])
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
allow = len(sys.argv) > 3 and sys.argv[3] == "allow"
print(m.check_url(m.normalize_url(sys.argv[2]), allow) or "OK")
EOF
}

# fetch_cli ARGS...: run `scrape.py fetch ARGS` with a clean environment (no Scrapling
# needed: every URL these tests pass is refused before the dependencies load).
fetch_cli() {
  run env -i PATH=/usr/bin:/bin HOME="$TEST_TMP/home" "$PY3" -I "$SCRAPE_PY" fetch "$@"
}

assert_blocked() { # URL
  local r
  r=$(guard "$1")
  assert_not_contains "$r" "OK" "$1 must be refused"
  assert_contains "$r" "--allow-private" "$1: the reason should name the opt-in flag"
}

assert_allowed() { # URL [allow]
  assert_eq "OK" "$(guard "$@")" "$1 must be allowed"
}

test_guard_refuses_loopback_and_localhost() {
  need_python
  for u in http://127.0.0.1/ 127.0.0.1:8080 http://127.8.9.10/ http://localhost/ \
           localhost:3000 http://LOCALHOST./ http://app.localhost/ http://[::1]/ \
           http://0.0.0.0/ http://2130706433/; do
    assert_blocked "$u"
  done
}

test_guard_refuses_private_ranges() {
  need_python
  for u in http://10.0.0.1/ http://10.255.255.255/ http://172.16.0.1/ http://172.31.255.254/ \
           http://192.168.1.1/ http://100.64.0.1/ http://[fd00::1]/ http://[fe80::1]/; do
    assert_blocked "$u"
  done
}

test_guard_refuses_cloud_metadata_address() {
  need_python
  assert_blocked http://169.254.169.254/latest/meta-data/
  assert_blocked http://[::ffff:169.254.169.254]/
  assert_blocked http://[::ffff:127.0.0.1]/
}

test_guard_refuses_non_http_schemes_even_with_allow_private() {
  need_python
  local u r
  for u in file:///etc/passwd FILE:///etc/passwd file:/etc/passwd ftp://1.1.1.1/ \
           gopher://1.1.1.1/ 'javascript:alert(1)' data:text/html,hi; do
    r=$(guard "$u" allow)
    assert_contains "$r" "only http and https" "$u must be refused even with --allow-private"
  done
}

test_guard_allows_public_addresses() {
  need_python
  assert_allowed https://1.1.1.1/
  assert_allowed http://8.8.8.8/path?q=1
  assert_allowed 9.9.9.9
  assert_allowed https://172.32.0.1/ # just outside 172.16.0.0/12
  assert_allowed "https://[2606:4700:4700::1111]/"
}

test_guard_allow_private_lifts_only_the_address_check() {
  need_python
  assert_allowed http://127.0.0.1:8080/ allow
  assert_allowed http://169.254.169.254/ allow
  assert_allowed localhost:3000 allow
}

test_normalize_adds_https_to_bare_hosts_only() {
  need_python
  local out
  out=$("$PY3" -I - "$SCRAPE_PY" <<'EOF'
import importlib.util, sys
spec = importlib.util.spec_from_file_location("scrape", sys.argv[1])
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
for u in ["example.com/a", "httpbin.org/get", "localhost:8080/x", "https://a.b/", "file:///x"]:
    print(m.normalize_url(u))
EOF
)
  assert_eq "https://example.com/a
https://httpbin.org/get
https://localhost:8080/x
https://a.b/
file:///x" "$out" "normalize_url"
}

test_cli_refuses_metadata_url_with_exit_4_and_no_page() {
  need_python
  fetch_cli http://169.254.169.254/latest/meta-data/
  assert_rc 4 "$RC" "a refused URL"
  assert_contains "$OUT" "blocked http://169.254.169.254/latest/meta-data/"
  assert_not_contains "$OUT" "===== PAGE" "nothing may be fetched"
}

test_cli_refuses_file_scheme_before_needing_scrapling() {
  # Exit 4, not 3: the guard runs before the "Scrapling is not installed" check.
  need_python
  fetch_cli file:///etc/passwd
  assert_rc 4 "$RC" "file:// URL"
  assert_contains "$OUT" "only http and https URLs can be fetched, not file:"
  assert_not_contains "$OUT" "root:" "file contents must never be printed"
}

test_cli_refuses_every_blocked_url_in_a_batch() {
  need_python
  fetch_cli http://10.0.0.1/ localhost:8080 http://[::1]/
  assert_rc 4 "$RC"
  assert_contains "$OUT" "[1/3] blocked"
  assert_contains "$OUT" "[2/3] blocked"
  assert_contains "$OUT" "[3/3] blocked"
}

test_cli_help_documents_allow_private() {
  need_python
  run env -i PATH=/usr/bin:/bin HOME="$TEST_TMP/home" "$PY3" -I "$SCRAPE_PY" fetch --help
  assert_rc 0 "$RC"
  assert_contains "$OUT" "--allow-private"
}

# http mode follows redirects itself; a public page redirecting to a private address
# must be refused before the second request is made.
test_http_redirect_to_metadata_is_refused() {
  need_python
  local out
  out=$("$PY3" -I - "$SCRAPE_PY" <<'EOF'
import importlib.util, sys
spec = importlib.util.spec_from_file_location("scrape", sys.argv[1])
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
calls = []
class Resp:
    def __init__(self, status, headers): self.status, self.headers = status, headers
class FakeFetcher:
    @staticmethod
    def get(url, **kw):
        calls.append((url, kw.get("follow_redirects")))
        if url == "https://1.1.1.1/start":
            return Resp(302, {"Location": "/hop"})
        if url == "https://1.1.1.1/hop":
            return Resp(301, {"location": "http://169.254.169.254/latest/meta-data/"})
        raise AssertionError("unexpected request to " + url)
m.Fetcher = FakeFetcher
try:
    m.fetch_page("https://1.1.1.1/start", "http", False)
    print("NOT BLOCKED")
except m.BlockedURL as e:
    print("BLOCKED:", e)
print("CALLS:", calls)
EOF
)
  assert_contains "$out" "BLOCKED: redirect to http://169.254.169.254/latest/meta-data/ refused"
  assert_contains "$out" "CALLS: [('https://1.1.1.1/start', False), ('https://1.1.1.1/hop', False)]" \
    "auto-redirects must be off and the private hop never requested"
}

test_http_redirect_between_public_hosts_is_followed() {
  need_python
  local out
  out=$("$PY3" -I - "$SCRAPE_PY" <<'EOF'
import importlib.util, sys
spec = importlib.util.spec_from_file_location("scrape", sys.argv[1])
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
class Resp:
    def __init__(self, status, headers): self.status, self.headers = status, headers
class FakeFetcher:
    @staticmethod
    def get(url, **kw):
        if url == "http://1.1.1.1/":
            return Resp(301, {"Location": "https://8.8.8.8/final"})
        return Resp(200, {})
m.Fetcher = FakeFetcher
print(m.fetch_page("http://1.1.1.1/", "http", False).status)
EOF
)
  assert_contains "$out" "200" "a public-to-public redirect must still work"
}

# Browser mode: the route guard aborts sub-requests to blocked hosts and lets public ones through.
test_browser_route_guard_aborts_private_requests() {
  need_python
  local out
  out=$("$PY3" -I - "$SCRAPE_PY" <<'EOF'
import importlib.util, sys
spec = importlib.util.spec_from_file_location("scrape", sys.argv[1])
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
class Req:
    def __init__(self, url): self.url = url
class Route:
    def __init__(self, url): self.request, self.result = Req(url), None
    def abort(self, code="failed"): self.result = "abort:" + code
    def continue_(self): self.result = "continue"
refused = []
h = m._route_guard(False, refused)
for u in ["https://1.1.1.1/app.js", "http://192.168.0.1/admin", "http://169.254.169.254/x"]:
    r = Route(u); h(r); print(u, r.result)
print("REFUSED", len(refused))
EOF
)
  assert_contains "$out" "https://1.1.1.1/app.js continue"
  assert_contains "$out" "http://192.168.0.1/admin abort:blockedbyclient"
  assert_contains "$out" "http://169.254.169.254/x abort:blockedbyclient"
  assert_contains "$out" "REFUSED 2"
}

test_browser_final_url_on_private_host_is_refused() {
  need_python
  local out
  out=$("$PY3" -I - "$SCRAPE_PY" <<'EOF'
import importlib.util, sys
spec = importlib.util.spec_from_file_location("scrape", sys.argv[1])
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
seen = {}
class Page:
    url = "http://10.1.2.3/after-redirect"
class FakeDynamic:
    @staticmethod
    def fetch(url, **kw):
        seen["page_setup"] = callable(kw.get("page_setup"))
        return Page()
m.DynamicFetcher = FakeDynamic
try:
    m.fetch_page("https://1.1.1.1/", "browser", False)
    print("NOT BLOCKED")
except m.BlockedURL as e:
    print("BLOCKED:", e)
print("SETUP", seen.get("page_setup"))
EOF
)
  assert_contains "$out" "BLOCKED: page ended up at http://10.1.2.3/after-redirect"
  assert_contains "$out" "SETUP True" "browser fetches must install the route guard"
}
