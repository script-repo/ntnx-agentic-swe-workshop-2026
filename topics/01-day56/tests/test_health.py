import threading
import urllib.request

from app.main import page, serve


def test_health_and_home(monkeypatch):
    tag = "main-a1b2c3d-1796739515"
    monkeypatch.setenv("APP_VERSION", tag)
    monkeypatch.setenv("APP_ENV", "dev")
    monkeypatch.setenv("APP_BUILD_NUMBER", "42")
    monkeypatch.setenv("APP_BUILD_ATTEMPT", "1")
    server = serve(0)  # port 0 = any free port
    port = server.server_address[1]
    t = threading.Thread(target=server.serve_forever, daemon=True)
    t.start()
    try:
        assert urllib.request.urlopen(f"http://127.0.0.1:{port}/health").read() == b"ok"
        for route in ("/", "/index.html"):
            with urllib.request.urlopen(f"http://127.0.0.1:{port}{route}") as response:
                home = response.read().decode()
                assert response.headers["Cache-Control"] == "no-store"
            assert "Day 56" in home
            assert "aria-label='Running build'" in home
            assert "<code>Build 42</code>" in home
            assert f"title='Image tag: {tag}'" in home
            assert "<b>dev</b>" in home
    finally:
        server.shutdown()


def test_build_attempt_and_local_fallback(monkeypatch):
    monkeypatch.setenv("APP_BUILD_NUMBER", "42")
    monkeypatch.setenv("APP_BUILD_ATTEMPT", "2")
    assert "<code>Build 42.2</code>" in page()
    monkeypatch.delenv("APP_BUILD_NUMBER")
    assert "<code>Local build</code>" in page()
