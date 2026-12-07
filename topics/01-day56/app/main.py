"""Day 56 - Lab 0 hello app (standard library only).

Lab 2 replaces this with the FastAPI app. Keep the contract:
  * `python -m app.main` starts the server on 0.0.0.0:8000
  * GET /health returns 200 "ok"
"""
import html
import os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

TEAM = "__GRP__"
GREETING = "Hello from Day 56"  # Lab 0 smoke test: change this line, push, watch it go live.


def page() -> str:
    env = html.escape(os.getenv("APP_ENV", "local"))
    version = html.escape(os.getenv("APP_VERSION", "dev"))
    return (
        "<!doctype html><html><head><meta charset='utf-8'><title>Day 56</title></head>"
        "<body style='font-family:sans-serif;margin:3rem'>"
        f"<h1>{html.escape(GREETING)}</h1>"
        f"<p>Team: <b>{TEAM}</b> &middot; Environment: <b>{env}</b> &middot; Version: <code>{version}</code></p>"
        "<p><i>Fictional workshop app. Synthetic data only.</i></p>"
        "</body></html>"
    )


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):  # noqa: N802
        if self.path == "/health":
            body, ctype, code = b"ok", "text/plain", 200
        elif self.path in ("/", "/index.html"):
            body, ctype, code = page().encode(), "text/html; charset=utf-8", 200
        else:
            body, ctype, code = b"not found", "text/plain", 404
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, fmt, *args):
        print("%s %s" % (self.address_string(), fmt % args), flush=True)


def serve(port: int = 8000) -> ThreadingHTTPServer:
    return ThreadingHTTPServer(("0.0.0.0", port), Handler)


if __name__ == "__main__":
    port = int(os.getenv("PORT", "8000"))
    print(f"Day 56 ({TEAM}) listening on :{port}", flush=True)
    serve(port).serve_forever()
