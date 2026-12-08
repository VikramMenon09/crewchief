#!/usr/bin/env python3
"""Scrapling-powered research helper with a live, step-by-step log.

Usage:
  scrape.py search "query" [-n 10] [--engine ddg|brave|bing]
  scrape.py fetch URL [URL ...] [--mode auto|http|browser]
                  [--show-browser] [--selector CSS] [--max-chars 8000]
                  [--grep word1,word2] [--links] [--allow-private]

Every step prints a timestamped log line as it happens, so the scrape can be
followed live. Page content is printed between ===== PAGE ===== markers.

fetch only requests http(s) URLs on public addresses. localhost, private and
link-local ranges (including the 169.254.169.254 cloud metadata address) are
refused, for the first URL, every redirect hop and, in browser mode, every
request the page makes. --allow-private lifts the address check (never the
scheme check). Exit 4 means at least one URL was refused.
"""
import argparse
import base64
import functools
import ipaddress
import logging
import os
import re
import socket
import sys
import time
from urllib.parse import parse_qs, quote_plus, unquote, urljoin, urlparse, urlsplit

logging.disable(logging.CRITICAL)  # silence Scrapling's own INFO chatter



def _ensure_deps() -> None:
    """Make sure Scrapling and friends import; re-exec under the uv tool Python if not."""
    try:
        import bs4  # noqa: F401
        import markdownify  # noqa: F401
        import scrapling.fetchers  # noqa: F401
        return
    except ImportError:
        pass
    if not os.environ.get("CREWCHIEF_SCRAPE_REEXEC"):
        candidates = [os.environ.get("CREWCHIEF_SCRAPLING_PYTHON", ""),
                      os.path.expanduser("~/.local/share/uv/tools/scrapling/bin/python")]
        for py in candidates:
            if (py and os.path.isfile(py) and os.access(py, os.X_OK)
                    and os.path.realpath(py) != os.path.realpath(sys.executable)):
                os.environ["CREWCHIEF_SCRAPE_REEXEC"] = "1"
                os.execv(py, [py, "-I", os.path.abspath(__file__), *sys.argv[1:]])
    print("web-research: Scrapling is not installed.\n"
          "Install it with:  uv tool install \"scrapling[ai]\"  then  scrapling install\n"
          "Fall back to the built-in WebSearch and WebFetch tools.", file=sys.stderr)
    sys.exit(3)

# Filled in by _load_deps(), which runs only once a command needs the network, so the
# URL checks below work (and can be tested) without Scrapling installed.
BeautifulSoup = markdownify = DynamicFetcher = Fetcher = None


def _load_deps():
    global BeautifulSoup, markdownify, DynamicFetcher, Fetcher
    _ensure_deps()
    from bs4 import BeautifulSoup
    from markdownify import markdownify
    from scrapling.fetchers import DynamicFetcher, Fetcher


# ---- URL safety --------------------------------------------------------------------------
# The model chooses what to fetch, and pages it reads can try to steer it, so fetch refuses
# anything that is not a plain web page on the public internet.

ALLOWED_SCHEMES = ("http", "https")
REDIRECT_CODES = (301, 302, 303, 307, 308)
MAX_REDIRECTS = 10
EXIT_BLOCKED = 4


class BlockedURL(Exception):
    pass


def normalize_url(url):
    """Add https:// to a bare host ("example.com/x", "localhost:8080"); keep real schemes."""
    url = url.strip()
    if re.match(r"^[A-Za-z][A-Za-z0-9+.-]*:", url) and not re.match(r"^[^:/?#]+:\d+(?:[/?#]|$)", url):
        return url
    return "https://" + url


def _ip_is_public(ip):
    if ip.version == 6 and ip.ipv4_mapped:
        ip = ip.ipv4_mapped
    return ip.is_global and not ip.is_multicast


@functools.lru_cache(maxsize=512)
def _host_problem(host):
    """None when every address `host` resolves to is public, else why it is refused."""
    if host == "localhost" or host.endswith(".localhost"):
        return f"{host} is a local address"
    try:
        literal = ipaddress.ip_address(host)
    except ValueError:
        literal = None
    if literal is not None:
        return None if _ip_is_public(literal) else \
            f"{host} is a local, private, link-local or reserved address"
    try:
        infos = socket.getaddrinfo(host, None)
    except (OSError, UnicodeError):
        return f"could not resolve {host}"
    for info in infos:
        ip = ipaddress.ip_address(info[4][0].split("%")[0])
        if not _ip_is_public(ip):
            return f"{host} resolves to {ip}, a local, private, link-local or reserved address"
    return None


def check_url(url, allow_private=False):
    """None when `url` may be fetched, else a one-line reason it is refused."""
    try:
        parts = urlsplit(url)
        host = parts.hostname
        parts.port  # noqa: B018  (raises ValueError on a malformed port)
    except ValueError:
        return "not a valid URL"
    scheme = parts.scheme.lower()
    if scheme not in ALLOWED_SCHEMES:
        return f"only http and https URLs can be fetched, not {scheme or 'this'}:"
    if not host:
        return "the URL has no host"
    if allow_private:
        return None
    problem = _host_problem(host.rstrip(".").lower())
    if problem:
        return problem + " (pass --allow-private only if the user asked to read it)"
    return None


def _header(headers, name):
    for k, v in (headers or {}).items():
        if k.lower() == name:
            return v
    return None


def _route_guard(allow_private, refused):
    """A Playwright route handler that aborts any request check_url refuses."""
    def handler(route):
        req_url = route.request.url
        problem = check_url(req_url, allow_private)
        if problem:
            refused.append((req_url, problem))
            route.abort("blockedbyclient")
        else:
            route.continue_()
    return handler

BLOCK_MARKERS = (
    "just a moment", "attention required", "verify you are human", "captcha",
    "enable javascript", "access denied", "are you a robot",
)
JUNK_TAGS = ["script", "style", "noscript", "svg", "nav", "footer", "header",
             "aside", "form", "iframe", "button", "img", "picture", "video"]


JUNK_SELECTORS = (".ambox, .navbox, .sidebar, .vertical-navbox, .metadata, .mw-editsection, sup.reference, .hatnote, "
                  ".cookie, .cookies, #cookie-banner, .advert, .ad, .ads, .newsletter, "
                  ".share, .social, .related, .comments")


def log(icon, msg):
    print(f"[{time.strftime('%H:%M:%S')}] {icon} {msg}", flush=True)


def fetch_page(url, mode, show_browser, allow_private=False):
    if mode == "http":
        # Follow redirects by hand so every hop goes through check_url.
        for _ in range(MAX_REDIRECTS + 1):
            page = Fetcher.get(url, stealthy_headers=True, follow_redirects=False, timeout=25)
            location = _header(page.headers, "location")
            if page.status not in REDIRECT_CODES or not location:
                return page
            nxt = urljoin(url, location)
            problem = check_url(nxt, allow_private)
            if problem:
                raise BlockedURL(f"redirect to {nxt} refused: {problem}")
            log("↪️", f"HTTP {page.status} redirect to {nxt}")
            url = nxt
        raise RuntimeError(f"more than {MAX_REDIRECTS} redirects")
    refused = []
    page = DynamicFetcher.fetch(url, headless=not show_browser, network_idle=True,
                                timeout=60000,
                                page_setup=lambda p: p.route("**/*", _route_guard(allow_private, refused)))
    for req_url, problem in refused[:5]:
        log("🛡️", f"blocked a request from the page to {req_url[:120]}: {problem}")
    final = getattr(page, "url", None) or url
    problem = check_url(final, allow_private)
    if problem:
        raise BlockedURL(f"page ended up at {final}: {problem}")
    return page


def classify(page):
    """'ok', 'blocked' (bot wall / CAPTCHA - we skip these), or 'thin' (likely JS-rendered)."""
    text = str(page.get_all_text(strip=True))
    head = text[:3000].lower()
    if page.status in (401, 403, 429, 503) or any(m in head for m in BLOCK_MARKERS):
        return "blocked"
    return "thin" if len(text) < 400 else "ok"


def to_markdown(page, selector, keep_links, base_url):
    html = str(page.html_content)
    soup = BeautifulSoup(html, "lxml")
    root = None
    if selector:
        root = soup.select_one(selector)
        if root is None:
            log("⚠️", f"selector {selector!r} matched nothing, using whole page")
    if root is None:
        root = soup.select_one("article") or soup.select_one("main") \
            or soup.select_one("[role=main]") or soup.body or soup
    # Drop page chrome plus hidden elements (a common prompt-injection hiding spot).
    for tag in root.find_all(JUNK_TAGS):
        tag.decompose()
    for tag in root.select(JUNK_SELECTORS):
        tag.decompose()
    for tag in root.find_all(True):
        if tag.attrs is None:
            continue
        style = (tag.get("style") or "").replace(" ", "").lower()
        if tag.has_attr("hidden") or tag.get("aria-hidden") == "true" \
                or "display:none" in style or "visibility:hidden" in style:
            tag.decompose()
    links = []
    if keep_links:
        for a in root.find_all("a", href=True):
            href = urljoin(base_url, a["href"])
            label = a.get_text(" ", strip=True)
            if href.startswith("http") and label:
                links.append((label[:80], href))
    md = markdownify(str(root), heading_style="ATX", strip=["a"])
    md = re.sub(r"\n\s*\n+", "\n\n", md).strip()
    return md, links


def cmd_fetch(args):
    total = len(args.urls)
    queue, blocked = [], 0
    for i, raw in enumerate(args.urls, 1):
        url = normalize_url(raw)
        problem = check_url(url, args.allow_private)
        if problem:
            log("⛔", f"[{i}/{total}] blocked {url[:200]}: {problem}")
            blocked += 1
        else:
            queue.append((i, url))
    if queue:
        _load_deps()
    for i, url in queue:
        modes = ["http", "browser"] if args.mode == "auto" else [args.mode]
        page = None
        for mode in modes:
            label = "fast HTTP" if mode == "http" else "real browser"
            if args.show_browser and mode != "http":
                label += ", visible window"
            log("🌐", f"[{i}/{total}] {url}  ({label})")
            t0 = time.time()
            try:
                page = fetch_page(url, mode, args.show_browser, args.allow_private)
            except BlockedURL as e:
                log("⛔", f"blocked: {e}")
                blocked += 1
                page = None
                break
            except Exception as e:  # network errors, timeouts, browser crashes
                log("❌", f"{type(e).__name__}: {str(e)[:160]}")
                page = None
                continue
            dt = time.time() - t0
            size = len(page.body or b"") / 1024
            title = (page.css("title::text").get() or "").strip()[:90]
            state = classify(page)
            if state == "blocked":
                log("🚫", f"HTTP {page.status} · \"{title}\" - site blocks automated access "
                          f"(bot wall / CAPTCHA), skipping")
                page = None
                break
            if state == "thin" and mode == "http" and args.mode == "auto":
                log("🔁", f"HTTP {page.status} · {size:.0f} KB · {dt:.1f}s - almost no text, "
                          f"probably JavaScript-rendered, retrying in a real browser")
                page = None
                continue
            log("✅", f"HTTP {page.status} · {size:.0f} KB · {dt:.1f}s · \"{title}\"")
            break
        if page is None:
            log("⛔", f"gave up on {url}")
            continue
        md, links = to_markdown(page, args.selector, args.links, url)
        if args.grep:
            words = [w.lower() for w in args.grep.split(",") if w.strip()]
            paras = [p for p in md.split("\n\n") if any(w.strip() in p.lower() for w in words)]
            log("🔍", f"kept {len(paras)} paragraphs mentioning: {', '.join(w.strip() for w in words)}")
            md = "\n\n".join(paras)
        cut = len(md) > args.max_chars
        log("📝", f"extracted {len(md):,} chars of text"
                  + (f" (showing first {args.max_chars:,})" if cut else ""))
        print(f"\n===== PAGE {i}: {url} =====", flush=True)
        print(f"TITLE: {title}\n", flush=True)
        print(md[:args.max_chars] + ("\n[... truncated ...]" if cut else ""), flush=True)
        if links:
            print("\nLINKS:", flush=True)
            seen = set()
            for label, href in links:
                if href not in seen:
                    seen.add(href)
                    print(f"- {label} -> {href}", flush=True)
                if len(seen) >= 40:
                    break
        print(f"===== END PAGE {i} =====\n", flush=True)
    if blocked:
        sys.exit(EXIT_BLOCKED)


def _txt(el):
    return re.sub(r"\s+", " ", str(el.get_all_text(separator=" ", strip=True))).strip()


def ddg_results(page):
    out = []
    links = page.css("a.result-link")
    snippets = page.css("td.result-snippet")
    for n, a in enumerate(links):
        href = a.attrib.get("href", "")
        if "uddg=" in href:
            href = unquote(parse_qs(urlparse(href).query).get("uddg", [href])[0])
        if href.startswith("//"):
            href = "https:" + href
        if "duckduckgo.com/y.js" in href:  # ads
            continue
        out.append((_txt(a), href, _txt(snippets[n]) if n < len(snippets) else ""))
    return out


def brave_results(page):
    out = []
    for d in page.css("div.snippet[data-type=web]"):
        a = d.css("a")
        title = d.css(".title")
        desc = d.css(".content")
        if a:
            out.append((title[0].attrib.get("title") or _txt(title[0]) if title else _txt(a[0]),
                        a[0].attrib.get("href", ""), _txt(desc[0]) if desc else ""))
    return out


def bing_results(page):
    out = []
    for li in page.css("li.b_algo"):
        a = li.css("h2 a")
        if not a:
            continue
        href = a[0].attrib.get("href", "")
        u = parse_qs(urlparse(href).query).get("u", [""])[0]
        if u.startswith("a1"):  # Bing click-tracking wrapper: base64 of the real URL
            try:
                href = base64.urlsafe_b64decode(u[2:] + "=" * (-len(u[2:]) % 4)).decode()
            except Exception:
                pass
        snip = li.css(".b_caption p, .b_lineclamp2, .b_lineclamp3")
        out.append((_txt(a[0]), href, _txt(snip[0]) if snip else ""))
    return out


ENGINES = {
    "ddg": ("https://lite.duckduckgo.com/lite/?q={q}", ddg_results),
    "brave": ("https://search.brave.com/search?q={q}", brave_results),
    "bing": ("https://www.bing.com/search?q={q}&count=20&setlang=en-US&cc=US&mkt=en-US",
             bing_results),
}


def cmd_search(args):
    _load_deps()
    engines = [args.engine] + [e for e in ENGINES if e != args.engine]
    q = quote_plus(args.query)
    for eng in engines:
        url_tmpl, parse = ENGINES[eng]
        log("🔎", f"searching {eng.upper()} for \"{args.query}\"")
        t0 = time.time()
        try:
            page = Fetcher.get(url_tmpl.format(q=q), stealthy_headers=True, timeout=20)
            results = [r for r in parse(page) if r[1].startswith("http")]
        except Exception as e:
            log("❌", f"{eng}: {type(e).__name__}: {str(e)[:160]}")
            continue
        if not results:
            log("⚠️", f"{eng.upper()} returned no parseable results (HTTP {page.status}), "
                      f"trying next engine")
            continue
        results = results[:args.n]
        log("✅", f"{len(results)} results in {time.time() - t0:.1f}s")
        for n, (title, href, snippet) in enumerate(results, 1):
            print(f"{n}. {title}\n   {href}" + (f"\n   {snippet[:220]}" if snippet else ""),
                  flush=True)
        return
    log("⛔", "all search engines failed; fall back to the WebSearch tool for discovery")
    sys.exit(2)


def main():
    p = argparse.ArgumentParser(description=__doc__,
                                formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("search")
    s.add_argument("query")
    s.add_argument("-n", type=int, default=10)
    s.add_argument("--engine", choices=list(ENGINES), default="ddg")
    f = sub.add_parser("fetch")
    f.add_argument("urls", nargs="+")
    f.add_argument("--mode", choices=["auto", "http", "browser"], default="auto")
    f.add_argument("--show-browser", action="store_true",
                   help="open a visible browser window for browser fetches")
    f.add_argument("--selector", help="CSS selector for the part of the page to keep")
    f.add_argument("--max-chars", type=int, default=8000)
    f.add_argument("--grep", help="comma-separated keywords; keep only paragraphs with them")
    f.add_argument("--links", action="store_true", help="also list links found on the page")
    f.add_argument("--allow-private", action="store_true",
                   help="also fetch localhost, private-network and link-local addresses "
                        "(only when the user asks for one)")
    args = p.parse_args()
    cmd_search(args) if args.cmd == "search" else cmd_fetch(args)


if __name__ == "__main__":
    main()
