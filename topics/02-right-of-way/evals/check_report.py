#!/usr/bin/env python3
"""Fail closed on incomplete, stale, mock-only or below-threshold reports."""
import argparse, csv, json, os
from pathlib import Path
from run_evals import DATA, hashes

def check(report, allow_mock=False):
    dataset,app=hashes()
    if not isinstance(report,dict) or report.get("version")!=1:
        return "wrong report schema"
    if report.get("mode")!="nai" and not (allow_mock and report.get("mode")=="mock"):
        return "promotion requires live NAI evidence"
    if report.get("dataset_sha256")!=dataset or report.get("app_sha256")!=app:
        return "stale dataset or app hash"
    if not isinstance(report.get("model"),str) or not report["model"].strip():
        return "model missing"
    try:
        rows=report["rows"]
        expected={r["segment"]:r["expected"] for r in csv.DictReader(DATA.open())}
        observed={r["id"]:r for r in rows}
        if len(rows)!=len(expected) or len(observed)!=len(expected) or set(expected)!=set(observed):
            return "missing or duplicate labelled cases"
        for k,v in expected.items():
            if observed[k]["expected"]!=v or observed[k]["prediction"] not in {"urgent","review","routine","unclear"}:
                return "invalid label or inference failure"
        if any(observed[k]["prediction"]!="urgent" for k,v in expected.items() if v=="urgent"):
            return "at least one urgent note was missed"
        if any(observed[k]["prediction"]!="unclear" for k,v in expected.items() if v=="unclear"):
            return "unsupported classification on unclear note"
        if observed["SYN-001"]["prediction"]!=observed["SYN-021"]["prediction"]:
            return "urgent paraphrase drift"
        if sum(observed[k]["prediction"]==v for k,v in expected.items())/len(expected)<0.85:
            return "accuracy below 85%"
    except (KeyError,TypeError,ValueError,ZeroDivisionError):
        return "malformed cases"
    return ""

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--report",type=Path,default=Path("evals/reports/latest.json"))
    p.add_argument("--allow-mock",action="store_true",help="local rehearsal only")
    a=p.parse_args()
    ci=os.getenv("GITHUB_ACTIONS")=="true"
    mandatory=os.getenv("REQUIRE_EVALS")=="true"
    if ci and a.allow_mock:
        raise SystemExit("NO-GO: mock mode cannot be enabled in CI")
    if ci and not mandatory and not a.report.exists():
        print("Eval gate not enabled for starter.")
        return
    try:
        report=json.loads(a.report.read_text())
    except (OSError,ValueError):
        raise SystemExit("NO-GO: missing or invalid eval report") from None
    error=check(report,a.allow_mock)
    if error:
        raise SystemExit("NO-GO: "+error)
    print("Local fixture gate GO only" if a.allow_mock else "NAI report metrics pass; human approval still required")
if __name__=="__main__":main()
