"""Acceptance checks, one group per user story in spec.md.

Run: BASE_URL=http://localhost:8080 pytest acceptance -q
"""
from helpers import call, uniq

BASE = {"name": "Scenario A", "vms": 10, "vcpu_per_vm": 4, "ram_gb_per_vm": 16, "storage_gb_per_vm": 100}

def post(**over):
    body = dict(BASE)
    body["name"] = "Scenario " + uniq()
    body.update(over)
    return call("POST", "/estimates", body)

def test_story1_totals_no_headroom():
    status, e = post(headroom_percent=0)
    assert status == 201, (status, e)
    assert e["totals"] == {"vcpu": 40, "ram_gb": 160, "storage_gb": 1000}

def test_story2_headroom_and_rounding_up():
    status, e = post(headroom_percent=20)
    assert status == 201 and e["totals"] == {"vcpu": 48, "ram_gb": 192, "storage_gb": 1200}
    status, e = post(vms=1, vcpu_per_vm=1, ram_gb_per_vm=1, storage_gb_per_vm=1, headroom_percent=10)
    assert status == 201 and e["totals"]["vcpu"] == 2

def test_story3_default_headroom():
    status, e = post()
    assert status == 201 and e["headroom_percent"] == 20
    assert e["totals"]["vcpu"] == 48

def test_story4_validation():
    assert post(vms=0)[0] == 400
    assert post(vcpu_per_vm=-1)[0] == 400
    assert post(headroom_percent=101)[0] == 400
    body = dict(BASE); del body["vms"]
    assert call("POST", "/estimates", body)[0] == 400

def test_story5_save_and_fetch():
    status, e = post(headroom_percent=0)
    assert status == 201
    status, got = call("GET", "/estimates/%s" % e["id"])
    assert status == 200 and got["totals"] == e["totals"]
    status, items = call("GET", "/estimates")
    assert status == 200 and any(i["id"] == e["id"] for i in items)
    assert call("GET", "/estimates/does-not-exist-999999")[0] == 404
