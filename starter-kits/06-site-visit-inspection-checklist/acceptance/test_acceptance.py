"""Acceptance checks, one group per user story in spec.md.

Run: BASE_URL=http://localhost:8080 pytest acceptance -q
"""
from helpers import call, uniq

def start():
    status, data = call("POST", "/visits", {"site": "Example Site " + uniq(), "inspector": "Sam"})
    assert status == 201, (status, data)
    return data

def answer(vid, n, result, note=""):
    return call("PATCH", "/visits/%s/items/%s" % (vid, n), {"result": result, "note": note})

def test_story1_start_visit():
    v = start()
    assert len(v["items"]) == 6 and v["status"] == "open"
    assert all(i["result"] is None for i in v["items"])
    assert call("POST", "/visits", {"site": "", "inspector": "Sam"})[0] == 400
    assert call("POST", "/visits", {"site": "Example Site", "inspector": ""})[0] == 400

def test_story2_answer_item():
    v = start()
    status, data = answer(v["id"], 1, "pass")
    assert status == 200
    assert [i for i in data["items"] if i["n"] == 1][0]["result"] == "pass"
    assert answer(v["id"], 1, "maybe")[0] == 400
    assert answer(v["id"], 99, "pass")[0] == 404

def test_story3_fail_needs_note():
    v = start()
    assert answer(v["id"], 2, "fail", "")[0] == 400
    assert answer(v["id"], 2, "fail", "Sign is missing")[0] == 200

def test_story4_complete_rule():
    v = start()
    assert call("POST", "/visits/%s/complete" % v["id"])[0] == 409
    for n in range(1, 7):
        assert answer(v["id"], n, "pass")[0] == 200
    status, data = call("POST", "/visits/%s/complete" % v["id"])
    assert status == 200 and data["status"] == "complete"

def test_story5_report():
    v = start()
    answer(v["id"], 1, "pass"); answer(v["id"], 2, "fail", "Sign is missing"); answer(v["id"], 3, "na")
    status, r = call("GET", "/visits/%s/report" % v["id"])
    assert status == 200
    assert r["counts"] == {"pass": 1, "fail": 1, "na": 1}
    assert [f["n"] for f in r["failed"]] == [2] and r["failed"][0]["note"] == "Sign is missing"
