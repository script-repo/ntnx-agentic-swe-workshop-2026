"""Acceptance checks, one group per user story in spec.md.

Run: BASE_URL=http://localhost:8080 pytest acceptance -q
"""
from helpers import call, uniq

def new_item():
    status, data = call("POST", "/items", {"name": "Example Item " + uniq()})
    assert status == 201, (status, data)
    return data

def test_story1_add_item():
    it = new_item()
    assert it["status"] == "available"
    assert call("POST", "/items", {"name": ""})[0] == 400

def test_story2_checkout():
    it = new_item()
    status, data = call("POST", "/items/%s/checkout" % it["id"], {"borrower": "Alex"})
    assert status == 200 and data["status"] == "checked_out" and data["borrower"] == "Alex"
    it2 = new_item()
    assert call("POST", "/items/%s/checkout" % it2["id"], {})[0] == 400

def test_story3_no_double_booking():
    it = new_item()
    assert call("POST", "/items/%s/checkout" % it["id"], {"borrower": "Alex"})[0] == 200
    assert call("POST", "/items/%s/checkout" % it["id"], {"borrower": "Sam"})[0] == 409
    status, items = call("GET", "/items")
    mine = [i for i in items if i["id"] == it["id"]][0]
    assert mine["borrower"] == "Alex"

def test_story4_return():
    it = new_item()
    assert call("POST", "/items/%s/return" % it["id"])[0] == 409
    call("POST", "/items/%s/checkout" % it["id"], {"borrower": "Alex"})
    status, data = call("POST", "/items/%s/return" % it["id"])
    assert status == 200 and data["status"] == "available"

def test_story5_history():
    it = new_item()
    call("POST", "/items/%s/checkout" % it["id"], {"borrower": "Alex"})
    call("POST", "/items/%s/return" % it["id"])
    status, events = call("GET", "/items/%s/history" % it["id"])
    assert status == 200 and len(events) == 2
    assert [e["action"] for e in events] == ["checkout", "return"]
    assert events[0]["who"] == "Alex"
