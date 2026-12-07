"""Acceptance checks, one group per user story in spec.md.

Run: BASE_URL=http://localhost:8080 pytest acceptance -q
"""
from helpers import call, uniq

def new_deal(**over):
    body = {"partner": "Example Partner " + uniq(), "title": "Fake deal " + uniq(), "value": 1000}
    body.update(over)
    return body

def create(**over):
    status, data = call("POST", "/deals", new_deal(**over))
    assert status == 201, (status, data)
    return data

def test_story1_submit_deal():
    d = create()
    assert d["status"] == "submitted"
    assert "id" in d
    status, items = call("GET", "/deals")
    assert status == 200
    assert any(i["id"] == d["id"] for i in items)

def test_story2_filter_by_status():
    d = create()
    status, items = call("GET", "/deals?status=submitted")
    assert status == 200 and all(i["status"] == "submitted" for i in items)
    assert any(i["id"] == d["id"] for i in items)
    status, _ = call("PATCH", "/deals/%s" % d["id"], {"status": "in_review"})
    assert status == 200
    status, items = call("GET", "/deals?status=submitted")
    assert not any(i["id"] == d["id"] for i in items)

def test_story3_review_path():
    d = create()
    status, data = call("PATCH", "/deals/%s" % d["id"], {"status": "in_review"})
    assert status == 200 and data["status"] == "in_review"
    status, data = call("PATCH", "/deals/%s" % d["id"], {"status": "approved"})
    assert status == 200 and data["status"] == "approved"
    d2 = create()
    status, _ = call("PATCH", "/deals/%s" % d2["id"], {"status": "approved"})
    assert status == 409
    status, _ = call("PATCH", "/deals/does-not-exist-999999", {"status": "in_review"})
    assert status == 404

def test_story4_bad_input():
    assert call("POST", "/deals", {"title": "x", "value": 1})[0] == 400
    assert call("POST", "/deals", new_deal(title=""))[0] == 400
    assert call("POST", "/deals", new_deal(value=-5))[0] == 400

def test_story5_summary_counts():
    status, before = call("GET", "/deals/summary")
    assert status == 200
    for k in ("submitted", "in_review", "approved", "rejected"):
        assert isinstance(before[k], int)
    create()
    status, after = call("GET", "/deals/summary")
    assert after["submitted"] == before["submitted"] + 1
