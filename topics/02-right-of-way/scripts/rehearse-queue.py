#!/usr/bin/env python3
"""Deterministic, local-only Lab 6 rehearsal. Not the live agent runner."""
import json,re,subprocess,tempfile,time
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
MAX_ATTEMPTS=3
TIME_LIMIT=90

def git(cwd,*args):
    return subprocess.run(["git","-C",str(cwd),*args],check=True,text=True,capture_output=True).stdout.strip()

def run():
    with tempfile.TemporaryDirectory(prefix="vegetation-queue-") as tmp:
        base=Path(tmp)
        origin=base/"candidate.git"; origin.mkdir()
        local=base/"work"; local.mkdir()
        git(origin,"init","--bare","--initial-branch=main")
        git(local,"init","--initial-branch=main")
        git(local,"config","user.name","Workshop simulation")
        git(local,"config","user.email","rehearsal@example.invalid")
        git(local,"commit","--allow-empty","-m","Synthetic starting point")
        git(local,"remote","add","origin",str(origin))
        git(local,"push","origin","main")
        start=git(local,"rev-parse","main")
        deadline=time.monotonic()+TIME_LIMIT
        attempts=blocked=0
        events=[]
        for ticket in json.loads((ROOT/"queue/tickets.json").read_text()):
            if blocked>=2 or attempts>=MAX_ATTEMPTS or time.monotonic()>=deadline:
                events.append({"outcome":"STOP","reason":"two blocked tickets" if blocked>=2 else "budget"})
                break
            attempts+=1
            branch="candidate/"+ticket["id"].lower()
            allowed=ticket["path"]
            if not re.fullmatch(r"docs/[a-z-]+\.md",allowed):
                raise RuntimeError("fixture path outside approved docs")
            git(local,"switch","-c",branch,"main")
            # An explicitly simulated model produces fixture edits with no credentials.
            actual=allowed if ticket["id"]!="T03" else "outside-review.md"
            where=local/actual; where.parent.mkdir(exist_ok=True)
            where.write_text(f"# {ticket['title']}\n\nSynthetic demo checklist only. Human reviews all proposed work.\n")
            changed=git(local,"ls-files","--others","--exclude-standard").splitlines()
            reason=("scope check failed" if changed!=[allowed] else
                    "fixture acceptance failed" if ticket["id"]=="T02" else "")
            if reason or time.monotonic()>=deadline:
                blocked+=1
                where.unlink()
                git(local,"switch","main")
                git(local,"branch","-D",branch)
                events.append({"id":ticket["id"],"outcome":"BLOCK","reason":reason or "time limit"})
                continue
            blocked=0
            git(local,"add",allowed)
            git(local,"diff","--cached","--check")
            git(local,"commit","-m",ticket["title"])
            git(local,"push","origin",branch)
            git(local,"switch","main")
            events.append({"id":ticket["id"],"outcome":"CANDIDATE","review":"simulated local PR handoff"})
        refs=git(origin,"for-each-ref","--format=%(refname)").splitlines()
        assert refs==["refs/heads/candidate/t01","refs/heads/main"],refs
        assert git(origin,"rev-parse","main")==start
        assert attempts==3 and blocked==2 and events[-1]["outcome"]=="STOP"
        print(json.dumps({"mode":"simulated agent, actual disposable Git",
          "attempts":attempts,"events":events,"remote_refs":refs,"main_unchanged":True},indent=2))

if __name__=="__main__":run()
