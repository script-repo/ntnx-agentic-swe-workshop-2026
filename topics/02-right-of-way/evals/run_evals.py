#!/usr/bin/env python3
"""Measure synthetic urgency extraction; reports are evidence, not attestations."""
import argparse, csv, hashlib, json, os, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

ROOT=Path(__file__).resolve().parents[1]
DATA=ROOT/"evals/patrol-labels.csv"

def hashes():
    h=hashlib.sha256()
    for f in sorted((ROOT/"app").glob("*")):
        if f.is_file():
            h.update(f.name.encode()+b"\0"+f.read_bytes()+b"\0")
    return hashlib.sha256(DATA.read_bytes()).hexdigest(),h.hexdigest()

def score(mode):
    from app.main import extract
    rows=[]
    for item in csv.DictReader(DATA.open()):
        try:
            _,_,prediction=extract(item["note"],mode)
        except (ValueError,KeyError,OSError,TypeError):
            prediction="error"
        rows.append({"id":item["segment"],"expected":item["expected"],"prediction":prediction})
    data_sha,app_sha=hashes()
    return {"version":1,"mode":mode,"dataset_sha256":data_sha,"app_sha256":app_sha,
            "model":os.getenv("NAI_MODEL","") if mode=="nai" else "local deterministic fixture",
            "rows":rows}

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--mode",choices=("mock","nai"),default="mock")
    p.add_argument("--output",type=Path,required=True)
    a=p.parse_args()
    if a.mode=="nai" and not all(os.getenv(k) for k in ("NAI_MODEL","NAI_BASE_URL","NAI_API_KEY")):
        p.error("Set facilitator-provided NAI_MODEL, NAI_BASE_URL and NAI_API_KEY")
    report=score(a.mode)
    a.output.parent.mkdir(parents=True,exist_ok=True)
    a.output.write_text(json.dumps(report,indent=2)+"\n")
    rows=report["rows"]
    urgent=[r for r in rows if r["expected"]=="urgent"]
    print(f"{a.mode} accuracy: {sum(r['prediction']==r['expected'] for r in rows)}/{len(rows)}; urgent recall: {sum(r['prediction']=='urgent' for r in urgent)}/{len(urgent)}")
if __name__=="__main__":main()
