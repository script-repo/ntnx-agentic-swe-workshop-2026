from fastapi.testclient import TestClient
from app.main import app

def test_fictional_identifiers_hidden_in_detail_and_queue(tmp_path,monkeypatch):
    monkeypatch.setenv("DB_PATH",str(tmp_path/"privacy.db"))
    monkeypatch.setenv("MOCK_LLM","1")
    c=TestClient(app)
    markers=("ACCT-0000-4821","000012345678","000-000-000")
    r=c.post("/complaints",data={"text":"SYNTHETIC. Account reference "+" ".join(markers),"received_date":"2026-01-01","channel":"web"})
    assert r.status_code==200
    for view in (r,c.get("/"),c.get("/api/complaints")):
        assert all(m not in view.text for m in markers)
