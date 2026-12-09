"""Opt-in /lab7 surface. Preserves the app Handler for all other paths."""
import argparse,html,json,os,re,secrets,threading,time
from collections import deque
from http.cookies import SimpleCookie
from http.server import BaseHTTPRequestHandler,ThreadingHTTPServer
from urllib.parse import parse_qs
from lab7.clients import Settings,Blocked,allow,generate
from lab7.storage import Store,CAT

CSS="""
:root{color-scheme:dark;--bg:#111927;--card:#1a293d;--text:#e9f3ff;--muted:#b6cae2;--accent:#a6eced}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--text);font:1rem/1.5 system-ui}
main{max-width:62rem;margin:auto;padding:1.4rem}header{background:#223b54;padding:1.7rem;border-radius:1rem}
header p:first-child{color:var(--accent);font-weight:bold;letter-spacing:.09em}h1{font-size:clamp(1.9rem,7vw,3.5rem);line-height:1.05}
section{border:1px solid #425875;border-radius:1rem;background:var(--card);padding:1.2rem;margin:1rem 0}
label{display:block;margin:.6rem 0 .3rem;font-weight:bold}input,button,textarea,select{font:inherit;max-width:100%;padding:.55rem;border-radius:.45rem}
textarea,input,select{background:#101d2c;border:1px solid #5d7892;color:var(--text);width:100%}textarea{min-height:4.8rem}
button{margin:.75rem .4rem 0 0;background:var(--accent);border:0;font-weight:bold;color:#112b35;cursor:pointer}
:focus-visible{outline:3px solid #ffca78;outline-offset:2px}.status,p.note,li{color:var(--muted)}code{overflow-wrap:anywhere}
article{white-space:pre-wrap}h2{line-height:1.1}li{margin:.35rem 0}section:last-child{margin-bottom:3rem}
"""
def scrub(q):
    q=re.sub(r"(?i)\b[\w.+-]+@[\w.-]+\.\w+\b","[email redacted]",q)
    q=re.sub(r"(?<!\w)\+?\d(?:[ ().-]*\d){6,14}(?!\w)","[number redacted]",q)
    return q
def esc(x):
    return html.escape(str(x))
def options(values,chosen):
    out=['<option value="">Choose a facilitator-approved value</option>']
    for v in values:
        selected=" selected" if v==chosen else ""
        out.append(f'<option value="{esc(v)}"{selected}>{esc(v)}</option>')
    return "".join(out)
class Base(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path=="/health":
            self.send_response(200);self.end_headers();self.wfile.write(b"ok")
        else:
            self.send_response(404);self.end_headers()
    do_POST=do_GET
def make_handler(base,store):
    token=secrets.token_urlsafe(32)
    quota_lock=threading.Lock(); times=deque()
    def quota():
        now=time.monotonic()
        with quota_lock:
            while times and now-times[0]>60:times.popleft()
            if len(times)>=20:return False
            times.append(now)
            return True
    class Lab7Handler(base):
        def log_message(self,fmt,*args):
            if getattr(self,"path","").startswith("/lab7"):return
            return super().log_message(fmt,*args)
        def _render7(self,code=200,notice="",result=None):
            chosen=store.settings()
            try:
                valid=chosen.validate()
                status="Loopback mock configured" if valid.mock() else "Approved HTTPS endpoints configured; verify before use"
            except Blocked:
                status="Not configured; the facilitator selects an approved connection"
            idx=store.index()
            catalog=(" · ".join((idx["channel"],idx["version"])))
            sources="".join(f'<li><code>{esc(d["id"])}</code> {esc(d["title"])}</li>' for d in idx["documents"])
            creds=('Provider/MCP tokens configured (not shown)' if all(os.getenv(k) for k in ("NAI_API_KEY","MCP_API_TOKEN"))
                   else 'Provider/MCP tokens are not both configured')
            settings=f'''<form method="post" action="/lab7/settings"><input type="hidden" name="csrf" value="{token}">
<label for="inference">Approved inference base URL</label><select id="inference" name="inference" required>{options(allow("LAB7_INFERENCE_ALLOWLIST"),chosen.inference)}</select>
<label for="model">Approved model</label><select id="model" name="model" required>{options([x.strip() for x in os.getenv("LAB7_MODEL_ALLOWLIST","").split(",") if x.strip()],chosen.model)}</select>
<label for="mcp">Approved MCP endpoint</label><select id="mcp" name="mcp" required>{options(allow("LAB7_MCP_ALLOWLIST"),chosen.mcp)}</select>
<label for="operator">Facilitator settings passphrase (not a provider credential)</label><input id="operator" type="password" name="operator" autocomplete="off" required>
<button name="action" value="save">Save settings</button><button name="action" value="sync">Discover and refresh catalog</button></form>'''
            if not os.getenv("LAB7_SETTINGS_ADMIN_TOKEN"):
                settings="<p>Settings locked. Configure this topic's endpoints with the facilitator's environment.</p>"
            proposal=""
            if result is not None:
                text=result.get("proposal","")
                if text:
                    proposal=(f'<section><h2>Proposed text · requires human review</h2><article>{esc(text)}</article>'
                              f'<p>Source IDs: {esc(", ".join(result["source_ids"]))}</p>'
                              '<p class="note">Suggestions are not actions. Verify each statement against the source before reuse.</p></section>')
                else:
                    proposal="<section><h2>Held for a human</h2><p>No sufficiently supported proposal was generated.</p></section>"
            page=f'''<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Lab 7 • {esc(store.cat["name"])}</title><style>{CSS}</style></head>
<body><main><header><p>LAB 7 · APPROVED CONNECTIONS</p><h1>{esc(store.cat["name"])}</h1><p>{esc(store.cat["purpose"])}</p></header>
<section><h2>Connection settings</h2><p class="status">{esc(status)}. {esc(creds)}.</p>{settings}<p class="status" role="status">{esc(notice)}</p></section>
<section><h2>Read-only sources</h2><p>Index: {esc(catalog)}. {esc(idx["method"])}.</p><ul>{sources}</ul>
<p class="note">The application searches its approved topic index; the model cannot pick a URL or invoke a tool.</p></section>
<section><h2>Ask using a synthetic question</h2><form method="post" action="/lab7/ask"><input type="hidden" name="csrf" value="{token}">
<label for="question">Synthetic question</label><textarea name="question" id="question" maxlength="500" required placeholder="{esc(store.cat["example"])}"></textarea>
<button>Draft with cited sources</button></form></section>{proposal}</main></body></html>'''
            content=page.encode()
            self.send_response(code)
            self.send_header("Content-Type","text/html; charset=utf-8")
            self.send_header("Content-Length",str(len(content)))
            self.send_header("Cache-Control","no-store")
            self.send_header("X-Content-Type-Options","nosniff")
            self.send_header("Referrer-Policy","no-referrer")
            self.send_header("Content-Security-Policy","default-src 'none'; style-src 'unsafe-inline'; form-action 'self'; frame-ancestors 'none'; base-uri 'none'")
            secure="; Secure" if os.getenv("LAB7_SECURE_COOKIE")=="1" else ""
            self.send_header("Set-Cookie",f"lab7_csrf={token}; Path=/lab7; HttpOnly; SameSite=Strict"+secure)
            self.end_headers()
            self.wfile.write(content)
        def do_GET(self):
            if self.path=="/lab7":
                return self._render7()
            return super().do_GET()
        def do_POST(self):
            if self.path not in ("/lab7/settings","/lab7/ask"):
                return super().do_POST()
            try:
                n=int(self.headers.get("Content-Length","0"))
                if self.headers.get_content_type()!="application/x-www-form-urlencoded" or not 1<=n<=4096:
                    raise Blocked("Invalid workshop form")
                f={k:v[0] for k,v in parse_qs(self.rfile.read(n).decode(),max_num_fields=8).items()}
                cookie=SimpleCookie(self.headers.get("Cookie",""))
                if "lab7_csrf" not in cookie or not secrets.compare_digest(cookie["lab7_csrf"].value,token) or not secrets.compare_digest(f.get("csrf",""),token):
                    return self._render7(403,"Use the assigned workshop browser")
                if self.path=="/lab7/settings":
                    secret=os.getenv("LAB7_SETTINGS_ADMIN_TOKEN","")
                    if not secret or not secrets.compare_digest(secret,f.get("operator","")):
                        return self._render7(403,"Settings require a facilitator")
                    s=Settings(f.get("inference",""),f.get("model",""),f.get("mcp","")).validate()
                    if f.get("action")=="sync":
                        if store.settings().validate()!=s:raise Blocked("Save the connection before refreshing sources")
                        found,n=store.sync(s)
                        return self._render7(notice=f"Read-only MCP discovery verified: {', '.join(found)} · {n} approved sources indexed")
                    if f.get("action")!="save":raise Blocked("Unknown settings action")
                    store.set(s)
                    return self._render7(notice="Settings saved; provider tokens were not changed")
                q=scrub(f.get("question","").strip())
                if not 1<=len(q)<=500:raise Blocked("Enter a short synthetic question")
                if any((x:=os.getenv(k)) and x in q for k in ("NAI_API_KEY","MCP_API_TOKEN","LAB7_SETTINGS_ADMIN_TOKEN")):
                    raise Blocked("Do not submit secrets")
                rows=store.retrieve(q)
                if not rows:return self._render7(notice="No approved source matched; provider not called",result={})
                s=store.settings().validate()
                if not quota():return self._render7(429,"Workshop generation limit reached; try again later")
                return self._render7(notice="Loopback mock inference" if s.mock() else "Approved private inference response; verify against sources",result=generate(s,q,rows))
            except (Blocked,ValueError,KeyError,TypeError,UnicodeError):
                return self._render7(400,"Request blocked by the workshop connection, input or source guard")
    return Lab7Handler
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--topic",choices=CAT,default=os.getenv("LAB7_TOPIC"))
    p.add_argument("--port",type=int,default=8000)
    p.add_argument("--bind",default="127.0.0.1")
    p.add_argument("--standalone",action="store_true")
    a=p.parse_args()
    if a.topic not in CAT:p.error("Set a supported topic")
    if a.standalone:
        base=Base
    else:
        from app.main import Handler
        base=Handler
    s=Store(a.topic)
    ThreadingHTTPServer((a.bind,a.port),make_handler(base,s)).serve_forever()
if __name__=="__main__":main()
