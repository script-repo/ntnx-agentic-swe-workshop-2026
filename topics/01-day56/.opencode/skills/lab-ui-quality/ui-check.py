#!/usr/bin/env python3
"""Local page-quality checks for plain server-rendered HTML. Standard library only; no network except localhost.

  python3 .opencode/skills/lab-ui-quality/ui-check.py html <file.html> [more files]
  python3 .opencode/skills/lab-ui-quality/ui-check.py url http://localhost:8000/ [more URLs]   (localhost / 127.0.0.1 only)
  python3 .opencode/skills/lab-ui-quality/ui-check.py contrast <foreground> <background>      (hex colours, e.g. "#333333" "#ffffff")
  python3 .opencode/skills/lab-ui-quality/ui-check.py tokens <tokens.css>                      (contrast of the usual colour pairs in a :root token file)

Exit code 0 = no ERROR findings (warnings may remain).
ERROR: external resources (script, stylesheet, image, frame, media from another host), inline event handlers
(onclick=...), images without alt, form fields without a label.
WARN: missing <html lang>, <title>, viewport meta; not exactly one <h1>; buttons or links without text;
positive tabindex; inline <script> blocks.
The check reads markup only. It cannot judge layout, colour or how a page looks.
"""
import re
import sys
import urllib.parse
import urllib.request
from html.parser import HTMLParser

VOID_FIELDS = {"hidden", "submit", "button", "reset", "image"}
LOCAL_HOSTS = {"localhost", "127.0.0.1", "[::1]"}


def is_external(url):
    u = url.strip()
    if u.startswith("//"):
        return True
    m = re.match(r"^[a-zA-Z][a-zA-Z0-9+.-]*:", u)
    if not m:
        return False
    if u.lower().startswith(("http://", "https://")):
        host = urllib.parse.urlparse(u).hostname or ""
        return host not in {"localhost", "127.0.0.1", "::1"}
    return u.lower().startswith(("ftp:", "ws:", "wss:"))


class Page(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.errors, self.warns = [], []
        self.h1 = 0
        self.lang = False
        self.title_text = None
        self.in_title = False
        self.viewport = False
        self.label_for = set()
        self.fields = []  # (tag, attrs, wrapped_in_label)
        self.label_depth = 0
        self.stack = []  # open interactive elements: [tag, attrs, text]
        self.inline_scripts = 0
        self.in_script = False
        self.script_has_src = False

    def err(self, m):
        self.errors.append("line %d: %s" % (self.getpos()[0], m))

    def warn(self, m):
        self.warns.append("line %d: %s" % (self.getpos()[0], m))

    def handle_starttag(self, tag, attrs):
        a = {k: (v if v is not None else "") for k, v in attrs}
        for k in a:
            if k.lower().startswith("on"):
                self.err("inline event handler %s on <%s> (move it to a script file or remove it)" % (k, tag))
        if tag == "html" and a.get("lang"):
            self.lang = True
        if tag == "title":
            self.in_title = True
            self.title_text = ""
        if tag == "meta" and a.get("name", "").lower() == "viewport":
            self.viewport = True
        if tag == "h1":
            self.h1 += 1
        for attr, tags in (("src", {"script", "img", "iframe", "source", "video", "audio", "embed", "track", "input"}),
                           ("href", {"link"}), ("action", {"form"}), ("data", {"object"}), ("poster", {"video"})):
            if tag in tags and attr in a and is_external(a[attr]):
                self.err("<%s %s> points to another host: %s" % (tag, attr, a[attr][:60]))
        if tag == "link" and "stylesheet" in a.get("rel", "").lower() and is_external(a.get("href", "")):
            pass  # already reported above
        if tag == "script":
            self.in_script = True
            self.script_has_src = "src" in a
            if "src" not in a:
                self.inline_scripts += 1
        if tag == "img" and "alt" not in a:
            self.err("<img> without alt text (use alt=\"\" if purely decorative)")
        if tag == "label":
            self.label_depth += 1
            if a.get("for"):
                self.label_for.add(a["for"])
        if tag in ("input", "textarea", "select"):
            if not (tag == "input" and a.get("type", "text").lower() in VOID_FIELDS):
                self.fields.append((tag, a, self.label_depth > 0, self.getpos()[0]))
        if a.get("tabindex", "").lstrip("-").isdigit() and int(a["tabindex"]) > 0:
            self.warn("positive tabindex on <%s> (breaks natural keyboard order)" % tag)
        if tag in ("button", "a"):
            self.stack.append([tag, a, "", self.getpos()[0]])
        if tag == "img" and self.stack:
            self.stack[-1][2] += " " + a.get("alt", "")

    def handle_endtag(self, tag):
        if tag == "title":
            self.in_title = False
        if tag == "script":
            self.in_script = False
        if tag == "label" and self.label_depth:
            self.label_depth -= 1
        if tag in ("button", "a") and self.stack and self.stack[-1][0] == tag:
            t, a, text, line = self.stack.pop()
            named = text.strip() or a.get("aria-label") or a.get("aria-labelledby") or a.get("title") or a.get("value")
            if not named and not (t == "a" and "href" not in a):
                self.warnings_at(line, "<%s> has no readable text or aria-label" % t)

    def warnings_at(self, line, m):
        self.warns.append("line %d: %s" % (line, m))

    def handle_data(self, data):
        if self.in_title and self.title_text is not None:
            self.title_text += data
        if self.stack and not self.in_script:
            self.stack[-1][2] += data

    def finish(self):
        for tag, a, wrapped, line in self.fields:
            ok = (wrapped or a.get("aria-label") or a.get("aria-labelledby")
                  or (a.get("id") and a["id"] in self.label_for))
            if not ok:
                self.errors.append("line %d: <%s name=%r> has no label (placeholder is not a label)" % (line, tag, a.get("name", "")))
        if not self.lang:
            self.warns.append("<html> has no lang attribute")
        if not (self.title_text or "").strip():
            self.warns.append("missing or empty <title>")
        if not self.viewport:
            self.warns.append("no viewport meta tag (page will not scale on phones)")
        if self.h1 != 1:
            self.warns.append("found %d <h1> elements; use exactly one" % self.h1)
        if self.inline_scripts:
            self.warns.append("%d inline <script> block(s); keep scripts out of pages that show user or model text" % self.inline_scripts)


def check_text(name, text):
    p = Page()
    try:
        p.feed(text)
        p.close()
    except Exception as e:  # malformed HTML should not crash the check
        return ["could not parse %s: %s" % (name, e)], []
    p.finish()
    return p.errors, p.warns


def lum(hexcolor):
    h = hexcolor.strip().lstrip("#")
    if len(h) == 3:
        h = "".join(c * 2 for c in h)
    if not re.fullmatch(r"[0-9a-fA-F]{6}", h):
        raise ValueError("not a hex colour: %r" % hexcolor)
    rgb = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    lin = [c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4 for c in rgb]
    return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]


def contrast(fg, bg):
    a, b = lum(fg), lum(bg)
    hi, lo = max(a, b), min(a, b)
    return (hi + 0.05) / (lo + 0.05)


TOKEN_PAIRS = [
    ("fg", "bg", "body text on page"), ("fg", "surface", "body text on cards"),
    ("muted", "bg", "secondary text on page"), ("muted", "surface", "secondary text on cards"),
    ("accent-on", "accent", "text on primary buttons"), ("accent", "bg", "accent used as text or link"),
    ("accent", "surface", "accent used as text on cards"), ("danger", "bg", "error text on page"),
    ("danger", "surface", "error text on cards"), ("success", "bg", "success text on page"),
    ("warn", "bg", "warning text on page"), ("border-strong", "bg", "form field outlines (needs 3.0)"),
    ("border", "bg", "decorative borders only (info, may be light)"),
]


def check_tokens(path):
    """Print the contrast of the usual pairs from `--name: #hex;` lines. Returns the number of FAIL rows."""
    with open(path, encoding="utf-8", errors="replace") as f:
        text = f.read()
    colours = dict(re.findall(r"--([a-z0-9-]+)\s*:\s*(#[0-9a-fA-F]{6})\s*;", text))
    fails = 0
    for fg, bg, what in TOKEN_PAIRS:
        if fg not in colours or bg not in colours:
            continue
        r = contrast(colours[fg], colours[bg])
        need = 3.0 if fg == "border-strong" else 4.5
        if fg == "border":
            verdict = "INFO"
        else:
            verdict = "PASS" if r >= need else ("LARGE-ONLY" if r >= 3.0 and need > 3.0 else "FAIL")
        fails += verdict == "FAIL"
        print("%-10s %5.2f:1  --%s %s on --%s %s  (%s)" % (verdict, r, fg, colours[fg], bg, colours[bg], what))
    if not colours:
        print("no `--name: #rrggbb;` colours found in %s" % path)
    return fails


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    mode, rest = argv[0], argv[1:]
    if mode == "contrast":
        if len(rest) != 2:
            print("usage: contrast <foreground> <background>")
            return 2
        r = contrast(rest[0], rest[1])
        print("contrast %.2f:1  normal text (AA 4.5): %s  large text (AA 3.0): %s" % (r, "PASS" if r >= 4.5 else "FAIL", "PASS" if r >= 3 else "FAIL"))
        return 0 if r >= 4.5 else 1
    if mode == "tokens":
        return 1 if sum(check_tokens(t) for t in rest) else 0
    bad = 0
    for item in rest:
        if mode == "html":
            with open(item, encoding="utf-8", errors="replace") as f:
                text = f.read()
        elif mode == "url":
            host = urllib.parse.urlparse(item).hostname
            if host not in {"localhost", "127.0.0.1", "::1"}:
                print("ERROR %s: only localhost URLs are allowed" % item)
                bad += 1
                continue
            with urllib.request.urlopen(item, timeout=10) as resp:  # noqa: S310 - localhost only, checked above
                text = resp.read().decode("utf-8", errors="replace")
        else:
            print(__doc__)
            return 2
        errors, warns = check_text(item, text)
        for e in errors:
            print("ERROR %s: %s" % (item, e))
        for w in warns:
            print("WARN  %s: %s" % (item, w))
        if not errors:
            print("OK    %s%s" % (item, "" if not warns else " (with warnings)"))
        bad += bool(errors)
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
