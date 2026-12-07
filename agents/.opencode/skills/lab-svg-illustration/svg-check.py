#!/usr/bin/env python3
"""Check hand-written SVG files (or SVG inside HTML snippets) for safety and basics.

Usage: python3 .opencode/skills/lab-svg-illustration/svg-check.py <file.svg> [more files]
Exit code 0 = no ERROR findings. Uses only the Python standard library; reads files, writes nothing, no network.
Checks: well-formed XML; root is <svg>; has viewBox; no <script>, <foreignObject>, <style> with @import,
event-handler attributes (onload=...), external references (http/https/protocol-relative hrefs, url(...) to
other hosts), data: URIs in href; has <title> or aria-hidden; no more than 150 elements (keep it light).
"""
import re
import sys
import xml.etree.ElementTree as ET

NS = "{http://www.w3.org/2000/svg}"


def local(tag):
    return tag.split("}", 1)[1] if "}" in tag else tag


def check(path):
    errors, warns = [], []
    with open(path, encoding="utf-8", errors="replace") as fh:
        raw = fh.read()
    if re.search(r"<!(DOCTYPE|ENTITY)", raw, re.I):
        return ["DOCTYPE/ENTITY declarations are not allowed in lab SVGs"], []
    try:
        root = ET.fromstring(raw)  # noqa: S314 - DOCTYPE/ENTITY rejected above
    except ET.ParseError as e:
        return ["not well-formed XML: %s" % e], []
    if local(root.tag) != "svg":
        errors.append("root element is <%s>, expected <svg>" % local(root.tag))
    if not root.get("viewBox"):
        errors.append("missing viewBox (needed so the SVG scales)")
    n = 0
    has_title = False
    for el in root.iter():
        n += 1
        name = local(el.tag)
        if name in ("script", "foreignObject", "iframe", "image"):
            errors.append("<%s> is not allowed in lab SVGs" % name)
        if name == "title":
            has_title = True
        if name == "style" and el.text and re.search(r"@import|url\(\s*['\"]?\s*(https?:)?//", el.text):
            errors.append("<style> imports or loads something external")
        for k, v in el.attrib.items():
            key = local(k)
            if key.lower().startswith("on"):
                errors.append("event handler attribute %s on <%s>" % (key, name))
            if key == "href" or k.endswith("}href"):
                if re.match(r"\s*(https?:)?//|\s*data:|\s*javascript:", v, re.I):
                    errors.append("external or unsafe href on <%s>: %s" % (name, v[:40]))
            if re.search(r"url\(\s*['\"]?\s*(https?:)?//", v):
                errors.append("external url(...) in attribute %s on <%s>" % (key, name))
    if n > 150:
        warns.append("%d elements; simplify (aim for under 150)" % n)
    if not has_title and root.get("aria-hidden") != "true":
        warns.append("no <title> and not aria-hidden: add a <title> (meaningful) or aria-hidden=\"true\" (decorative)")
    return errors, warns


def main(argv):
    if not argv:
        print(__doc__)
        return 2
    bad = 0
    for p in argv:
        errors, warns = check(p)
        for e in errors:
            print("ERROR %s: %s" % (p, e))
        for w in warns:
            print("WARN  %s: %s" % (p, w))
        if not errors:
            print("OK    %s%s" % (p, "" if not warns else " (with warnings)"))
        bad += bool(errors)
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
