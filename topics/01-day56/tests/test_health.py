import threading
import urllib.request

from app.main import serve


def test_health_and_home():
    server = serve(0)  # port 0 = any free port
    port = server.server_address[1]
    t = threading.Thread(target=server.serve_forever, daemon=True)
    t.start()
    try:
        assert urllib.request.urlopen(f"http://127.0.0.1:{port}/health").read() == b"ok"
        home = urllib.request.urlopen(f"http://127.0.0.1:{port}/").read().decode()
        assert "Day 56" in home
    finally:
        server.shutdown()
