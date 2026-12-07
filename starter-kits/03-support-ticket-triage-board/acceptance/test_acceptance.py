"""Acceptance checks, one group per user story in spec.md.

Run: BASE_URL=http://localhost:8080 pytest acceptance -q
"""
from helpers import call, uniq

def create(title, body=""):
    status, data = call("POST", "/tickets", {"title": title, "body": body})
    assert status == 201, (status, data)
    return data

def test_story1_p1_rule():
    t = create("Service is down " + uniq())
    assert t["priority"] == "P1" and t["priority_source"] == "rule"
    assert create("Total OUTAGE " + uniq())["priority"] == "P1"

def test_story2_p2_and_p3():
    assert create("Checkout error " + uniq())["priority"] == "P2"
    assert create("Cannot download report " + uniq())["priority"] == "P3"
    assert create("How do I change my avatar " + uniq())["priority"] == "P3"

def test_story3_sorted_list():
    u = uniq()
    p3 = create("Routine question " + u)
    p1 = create("Service is down " + u)
    p2 = create("Payment fail " + u)
    status, items = call("GET", "/tickets")
    assert status == 200
    ids = [i["id"] for i in items if i["id"] in (p1["id"], p2["id"], p3["id"])]
    assert ids == [p1["id"], p2["id"], p3["id"]]

def test_story4_override():
    t = create("Routine question " + uniq())
    status, data = call("PATCH", "/tickets/%s" % t["id"], {"priority": "P1"})
    assert status == 200 and data["priority"] == "P1" and data["priority_source"] == "manual"
    assert call("PATCH", "/tickets/%s" % t["id"], {"priority": "P9"})[0] == 400

def test_story5_validation():
    assert call("POST", "/tickets", {"title": "", "body": "x"})[0] == 400
    assert call("POST", "/tickets", {"body": "x"})[0] == 400
