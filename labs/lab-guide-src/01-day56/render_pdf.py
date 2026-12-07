import markdown, subprocess, pathlib
root = pathlib.Path(__file__).parent.parent.parent
md = (root / "lab-guide-01-day56.md").read_text()
import re
def fix_lists(text):
    out, fence, prev, ind = [], False, "", 0
    for line in text.split("\n"):
        st = line.lstrip()
        if st.startswith("```"):
            if not fence:
                ind = len(line) - len(st); fence = True
                if prev.strip(): out.append("")
                out.append(st); prev = st; continue
            else:
                fence = False; out.append(st); out.append(""); prev = ""; continue
        if fence:
            out.append(line[ind:] if line[:ind].strip() == "" else line); prev = line; continue
        if prev.strip() and (re.match(r"^(\s*)([-*]|\d+\.) ", line) and not re.match(r"^(\s*)([-*]|\d+\.) |^\s+", prev) and not prev.startswith("|")
                             or st.startswith(("**If not", "**You should see", "**Why pull", "**Review checklist", "**Practice"))):
            out.append("")
        out.append(line); prev = line
    return "\n".join(out)
md = fix_lists(md)
html_body = markdown.markdown(md, extensions=["tables", "fenced_code", "toc", "sane_lists", "md_in_html"])
css = """
@page { size: Letter; margin: 0.6in 0.6in 0.7in 0.6in; }
body { font-family: 'Public Sans','DejaVu Sans',Arial,sans-serif; font-size: 10pt; line-height: 1.4; color:#1d1d1f; }
h1 { font-size: 19pt; color:#3b1f8f; border-bottom: 3px solid #7855FA; padding-bottom:4px; page-break-before: always; margin-top:0; }
h1:first-of-type { page-break-before: avoid; font-size: 24pt; }
h2 { font-size: 14pt; color:#3b1f8f; margin-top: 18px; }
h3 { font-size: 11.5pt; color:#222; margin: 14px 0 4px; page-break-after: avoid; }
h4 { font-size: 10.5pt; margin: 12px 0 4px; }
pre { background:#f4f2fb; border:1px solid #ddd6f5; border-radius:4px; padding:6px 8px; font-size:8pt; line-height:1.3;
      white-space: pre-wrap; word-break: break-word; page-break-inside: auto; }
code { font-family: 'DejaVu Sans Mono', Consolas, monospace; font-size: 8.6pt; }
p code, li code, td code { background:#f1eefb; padding:0 2px; border-radius:2px; }
table { border-collapse: collapse; width:100%; margin: 6px 0 10px; font-size: 8.8pt; page-break-inside: auto; }
th, td { border:1px solid #cfc8ea; padding:3px 5px; vertical-align: top; }
th { background:#ece8fb; }
tr { page-break-inside: avoid; }
blockquote { border-left: 4px solid #7855FA; margin: 8px 0; padding: 4px 10px; background:#faf9ff; }
hr { display:none; }
"""
html = f"<!doctype html><html><head><meta charset='utf-8'><title>Lab Guide 01 · Day 56</title><style>{css}</style></head><body>{html_body}</body></html>"
tmp = root / "lab-guide-src" / "01-day56" / "lab-guide-01-day56.html"
tmp.write_text(html)
out = root / "lab-guide-01-day56.pdf"
subprocess.run(["google-chrome", "--headless=new", "--no-sandbox", "--disable-gpu", "--no-pdf-header-footer",
                f"--print-to-pdf={out}", tmp.as_uri()], check=True, capture_output=True)
print(out)
