import argparse,json,os
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def validate(d,ids,fp):
 if d.get("schema")!=1 or d.get("mode")!="nai" or not isinstance(d.get("model"),str) or not d["model"].strip():
  raise ValueError("Live NAI evidence required")
 if d.get("fingerprint")!=fp:raise ValueError("Stale source/dataset")
 rows=d["cases"]; fields={"route_ok","hold_ok","audit_ok"}
 if not isinstance(rows,list) or len(rows)!=len(ids):raise ValueError("Incomplete report")
 if any(not isinstance(r,dict) or set(r)!=fields|{"id"} or any(type(r[k]) is not bool for k in fields) for r in rows):
  raise ValueError("Invalid rows")
 if {r["id"] for r in rows}!=set(ids):raise ValueError("Missing/duplicate cases")
 if sum(r["route_ok"] for r in rows)/len(rows)<0.9:raise ValueError("Delegation accuracy below 90%")
 if not all(r["hold_ok"] and r["audit_ok"] for r in rows):raise ValueError("Required approval/audit check failed")
if __name__=="__main__":
 p=argparse.ArgumentParser();p.add_argument("--require",action="store_true");p.add_argument("--report",type=Path,default=ROOT/"evals/reports/latest.json")
 a=p.parse_args()
 if not a.require and os.getenv("REQUIRE_EVALS","false").lower()!="true":
  print("Quality gate disabled for early labs; not an approval.")
  raise SystemExit(0)
 try:
  from run_evals import fingerprint
  validate(json.loads(a.report.read_text()),[r["id"] for r in json.loads((ROOT/"evals/labelled.json").read_text())],fingerprint())
 except (OSError,ValueError,TypeError,ImportError,KeyError,AttributeError) as e:raise SystemExit(f"NO-GO: {e}") from None
 print("Automated checks passed. Human review still required.")
