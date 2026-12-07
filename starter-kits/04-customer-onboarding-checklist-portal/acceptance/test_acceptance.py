"""Acceptance checks, one group per user story in spec.md.

Run: BASE_URL=http://localhost:8080 pytest acceptance -q
"""
from helpers import call, uniq

def start():
    status, data = call("POST", "/onboardings", {"customer": "Example Customer " + uniq()})
    assert status == 201, (status, data)
    return data

def mark(oid, n, done=True):
    return call("PATCH", "/onboardings/%s/steps/%s" % (oid, n), {"done": done})

def test_story1_default_checklist():
    o = start()
    assert len(o["steps"]) == 5
    assert [s["name"] for s in o["steps"]][0] == "Kickoff call"
    assert not any(s["done"] for s in o["steps"])
    assert o["progress"] == 0 and o["status"] == "in_progress"
    assert call("POST", "/onboardings", {"customer": ""})[0] == 400

def test_story2_mark_step():
    o = start()
    status, data = mark(o["id"], 1)
    assert status == 200
    assert [s for s in data["steps"] if s["n"] == 1][0]["done"] is True

def test_story3_progress_percent():
    o = start()
    mark(o["id"], 1)
    status, data = mark(o["id"], 2)
    assert status == 200 and data["progress"] == 40

def test_story4_complete_status():
    o = start()
    for n in range(1, 6):
        status, data = mark(o["id"], n)
        assert status == 200
    assert data["status"] == "complete" and data["progress"] == 100
    status, data = mark(o["id"], 3, False)
    assert status == 200 and data["status"] == "in_progress"

def test_story5_validation():
    o = start()
    assert mark(o["id"], 99)[0] == 404
    assert call("PATCH", "/onboardings/%s/steps/1" % o["id"], {"done": "yes"})[0] == 400
    assert call("GET", "/onboardings/does-not-exist-999999")[0] == 404
