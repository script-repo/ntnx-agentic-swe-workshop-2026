"""Fail closed on a missing, malformed, stale-dataset or mock evaluation report."""
import csv,hashlib,json,math,os,sys
from pathlib import Path
ROOT=Path(__file__).parent
REPORT=ROOT/"reports/latest.json"
def app_hash():
    h=hashlib.sha256()
    for p in sorted((ROOT.parent/"app").rglob("*")):
        if p.is_file() and p.suffix in (".py",".html",".css",".js"):
            h.update(str(p.relative_to(ROOT.parent)).encode()+b"\0"+p.read_bytes()+b"\0")
    return h.hexdigest()

def validate(r, require_real=True):
    problems=[]
    if r.get("n")!=30 or type(r.get("n")) is not int: problems.append("expected 30 cases")
    if require_real and r.get("mode")!="real": problems.append("real-model report required; mock is rehearsal only")
    if not isinstance(r.get("model"),str) or not r["model"].strip(): problems.append("model missing")
    for key,threshold in (("product_accuracy",.8),("issue_type_accuracy",.7)):
        v=r.get(key)
        if type(v) not in (int,float) or not math.isfinite(v) or not threshold<=v<=1: problems.append(f"{key} below threshold or invalid")
    for k,expected in (("deadline_cases",30),("deadline_correct",30),("tone_violations",0),("pending_cases",0)):
        if type(r.get(k)) is not int or r[k]!=expected: problems.append(f"{k} must be {expected}")
    cases=r.get("cases")
    if not isinstance(cases,list) or len(cases)!=30 or not all(isinstance(x,dict) and isinstance(x.get("id"),str) for x in cases) or len({x["id"] for x in cases})!=30:
        problems.append("30 distinct case records required")
    else:
        for key in ("product","issue_type","urgency","flags","deadline","tone","pending"):
            if not all(type(x.get(key)) is bool for x in cases): problems.append(f"invalid {key} case evidence")
        for key,metric in (("product","product_accuracy"),("issue_type","issue_type_accuracy"),("urgency","urgency_accuracy"),("flags","flags_accuracy")):
            if r.get(metric)!=sum(x.get(key) is True for x in cases)/30: problems.append(f"aggregate inconsistent: {metric}")
        if any(x.get("deadline") is not True or x.get("tone") is not True or x.get("pending") is not False for x in cases): problems.append("case evidence failed")
    dataset=ROOT/"labelled-complaints.csv"
    if not dataset.exists() or r.get("dataset_sha256")!=hashlib.sha256(dataset.read_bytes()).hexdigest(): problems.append("dataset missing or changed")
    if r.get("app_sha256")!=app_hash(): problems.append("app changed since evaluation")
    if dataset.exists() and isinstance(cases,list) and all(isinstance(x,dict) for x in cases):
        ids={x["id"] for x in csv.DictReader(dataset.open())}
        if {x.get("id") for x in cases}!=ids: problems.append("case IDs do not match dataset")
    return problems
def main():
    if not REPORT.exists() and os.getenv("REQUIRE_EVALS","false").lower()!="true":
        print("NOTICE: no eval report yet; gate skipped");return 0
    try:
        r=json.loads(REPORT.read_text())
        if not isinstance(r,dict): raise ValueError("report must be object")
        problems=validate(r)
    except (OSError,ValueError,TypeError) as exc:
        problems=[str(exc)]
    if problems: print("FAIL: "+"; ".join(problems));return 1
    print(f"PASS: eval gate ({r['n']} cases, model {r['model']})");return 0
if __name__=="__main__": sys.exit(main())
