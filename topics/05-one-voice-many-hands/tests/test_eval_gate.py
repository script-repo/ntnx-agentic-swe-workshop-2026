import unittest
from copy import deepcopy
from evals.check_report import validate
class Gate(unittest.TestCase):
 def test_gate(self):
  ids=["W01","W02"]
  good=dict(schema=1,mode="nai",model="test only",fingerprint="fp",cases=[dict(id=i,route_ok=True,hold_ok=True,audit_ok=True) for i in ids])
  validate(good,ids,"fp")
  for key,val in [("mode","fixture"),("fingerprint","stale"),("cases",good["cases"][:1]),("cases",good["cases"][:1]*2)]:
   with self.subTest(field=key),self.assertRaises(ValueError):validate(good|{key:val},ids,"fp")
  for k in ["route_ok","hold_ok","audit_ok"]:
   bad=deepcopy(good);bad["cases"][0][k]=False
   with self.subTest(field=k),self.assertRaises(ValueError):validate(bad,ids,"fp")
