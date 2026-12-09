"""Evaluate fictional labelled examples; never change the answer key."""
import argparse, csv, json, os, sys, hashlib
from datetime import date,timedelta
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from evals.check_report import app_hash
from app.inference import classify
from app.deadline import deadline_for
from app.letter import draft_for,valid_draft

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--mock",action="store_true")
    p.add_argument("--output",default="evals/reports/latest")
    args=p.parse_args()
    if args.mock: os.environ["MOCK_LLM"]="1"
    else:
        if os.environ.get("MOCK_LLM")=="1" or not all(os.environ.get(k) for k in ("NAI_BASE_URL","NAI_API_KEY","NAI_MODEL")):
            p.error("Real eval needs NAI settings and MOCK_LLM disabled; use --mock for rehearsal")
    source=Path("evals/labelled-complaints.csv")
    rows=list(csv.DictReader(source.open()))
    if len(rows)!=30 or len({r["id"] for r in rows})!=30:
        p.error("Expected 30 unique labelled examples")
    counts=dict(product=0,issue_type=0,urgency=0,deadline=0,tone=0,pending=0,flags=0)
    cases=[]
    for row in rows:
        result=classify(row["text"])
        received=date.fromisoformat(row["received_date"])
        correct={k:result.get(k)==row["expected_"+k] for k in ("product","issue_type","urgency")}
        for k,v in correct.items(): counts[k]+=v
        deadline_ok=deadline_for(received)==received+timedelta(days=56)
        tone_ok=valid_draft(draft_for(row),received)
        expected_flags=set(row["expected_flags"].split("|"))-{"none"}
        actual_flags={k for k,v in result.get("flags",{}).items() if v}
        counts["flags"]+=expected_flags==actual_flags
        counts["deadline"]+=deadline_ok
        counts["tone"]+=not tone_ok
        counts["pending"]+=bool(result.get("pending"))
        cases.append(dict(id=row["id"],**correct,deadline=deadline_ok,tone=tone_ok,flags=expected_flags==actual_flags,pending=bool(result.get("pending"))))
    n=len(rows)
    report={"n":n,"mode":"mock" if args.mock else "real","model":"deterministic-mock" if args.mock else os.environ["NAI_MODEL"],"app_sha256":app_hash(),"dataset_sha256":hashlib.sha256(source.read_bytes()).hexdigest(),"product_accuracy":counts["product"]/n,"issue_type_accuracy":counts["issue_type"]/n,"urgency_accuracy":counts["urgency"]/n,"flags_accuracy":counts["flags"]/n,"deadline_correct":counts["deadline"],"deadline_cases":n,"tone_violations":counts["tone"],"pending_cases":counts["pending"],"cases":cases}
    prefix=Path(args.output);prefix.parent.mkdir(parents=True,exist_ok=True)
    prefix.with_suffix(".json").write_text(json.dumps(report,indent=2)+"\n")
    summary="# Evaluation report ("+report["mode"]+")\n\n"+"\n".join(f"- {k}: {v}" for k,v in report.items() if k!="cases")+"\n"
    prefix.with_suffix(".md").write_text(summary)
    print(summary)
if __name__=="__main__": main()
