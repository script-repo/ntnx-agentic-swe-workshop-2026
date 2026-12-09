"""Check a team's declared quality criteria; not an attestation or production approval."""
import argparse,json,math,re
from pathlib import Path
def validate(report,policy,expected_revision,require_human=True):
 if report.get("schema")!=1 or report.get("mode")!="nai" or not isinstance(report.get("model"),str) or not report["model"].strip():
  raise ValueError("Live NAI evidence required")
 if not isinstance(expected_revision,str) or not re.fullmatch(r"[0-9a-f]{7,64}",expected_revision) or report["source_revision"]!=expected_revision:
  raise ValueError("Revision mismatch")
 if report.get("dataset_sha256")!=policy.get("dataset_sha256") or not re.fullmatch(r"[0-9a-f]{64}",str(report.get("dataset_sha256",""))):
  raise ValueError("Dataset mismatch")
 min_cases=policy["minimum_cases"]
 if type(min_cases) is not int or min_cases<2 or type(report.get("cases")) is not int or report["cases"]<min_cases:
  raise ValueError("Missing cases")
 metrics=policy["metrics"];actual=report["metrics"]
 if not isinstance(metrics,dict) or len(metrics)<2 or not isinstance(actual,dict) or set(metrics)!=set(actual):
  raise ValueError("At least two exact declared metrics required")
 for name,rule in metrics.items():
  op,limit=rule["rule"], rule["threshold"]; got=actual[name]
  if op not in ("gte","lte") or any(type(x) not in (float,int) or not math.isfinite(x) for x in (limit,got)):
   raise ValueError("Invalid metric")
  if (op=="gte" and got<limit) or (op=="lte" and got>limit):
   raise ValueError(f"Metric {name} missed its threshold")
 if require_human and report.get("human_review") is not True:
  raise ValueError("Human review not recorded")
if __name__=="__main__":
 p=argparse.ArgumentParser(description=__doc__)
 p.add_argument("--report",type=Path,required=True);p.add_argument("--policy",type=Path,required=True);p.add_argument("--revision",required=True);p.add_argument("--automated-only",action="store_true");a=p.parse_args()
 try:validate(json.loads(a.report.read_text()),json.loads(a.policy.read_text()),a.revision,not a.automated_only)
 except (ValueError,OSError,TypeError,KeyError,AttributeError) as e:raise SystemExit(f"NO-GO: {e}") from None
 print("Declared automated criteria met. Verify evidence and still review promotion.")
