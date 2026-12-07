"""Run the eval cases in eval_cases.json against BASE_URL. Standard library only.

Usage: BASE_URL=http://localhost:8080 python evals/run_cases.py [--threshold 100]

Case format:
  {"name": "...", "method": "POST", "path": "/x", "body": {...},
   "expect_status": 201, "expect_json": {"a.b": 1, "list.#len": 5, "n#type": "int", "list.0.name": "x"}}
expect_json keys are dotted paths. "#len" is the length of a list or string.
"key#type" checks the type (int, str, bool, list, dict).
"""
import argparse
import json
import os
import sys
import urllib.error
import urllib.request

BASE_URL = os.environ.get("BASE_URL", "").rstrip("/")
TYPES = {"int": int, "str": str, "bool": bool, "list": list, "dict": dict}


def request(case):
    body = case.get("body")
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(BASE_URL + case["path"], data=data, method=case.get("method", "GET"),
                                 headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            raw, status = resp.read().decode(), resp.status
    except urllib.error.HTTPError as err:
        raw, status = err.read().decode(), err.code
    try:
        return status, json.loads(raw) if raw else None
    except ValueError:
        return status, raw


def dig(obj, path):
    for part in path.split("."):
        if part == "#len":
            return len(obj)
        if isinstance(obj, list):
            obj = obj[int(part)]
        else:
            obj = obj[part]
    return obj


def check(case):
    status, payload = request(case)
    problems = []
    if status != case["expect_status"]:
        problems.append("status %s != expected %s" % (status, case["expect_status"]))
    for key, want in case.get("expect_json", {}).items():
        try:
            if key.endswith("#type"):
                got = dig(payload, key[: -len("#type")].rstrip("."))
                ok = isinstance(got, TYPES[want]) and not (want == "int" and isinstance(got, bool))
            else:
                got = dig(payload, key)
                ok = got == want
        except (KeyError, IndexError, TypeError, ValueError):
            got, ok = "<missing>", False
        if not ok:
            problems.append("%s: got %r, expected %r" % (key, got, want))
    return problems


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--cases", default=os.path.join(os.path.dirname(__file__), "eval_cases.json"))
    ap.add_argument("--threshold", type=float, default=100.0, help="minimum pass percentage")
    args = ap.parse_args()
    if not BASE_URL:
        sys.exit("Set BASE_URL first, e.g. BASE_URL=http://localhost:8080")
    cases = json.load(open(args.cases))
    passed = 0
    for case in cases:
        problems = check(case)
        if problems:
            print("FAIL  %s -> %s" % (case["name"], "; ".join(problems)))
        else:
            passed += 1
            print("PASS  %s" % case["name"])
    score = 100.0 * passed / len(cases) if cases else 0.0
    print("SCORE %.0f%% (%d/%d), threshold %.0f%%" % (score, passed, len(cases), args.threshold))
    sys.exit(0 if score >= args.threshold else 1)


if __name__ == "__main__":
    main()
