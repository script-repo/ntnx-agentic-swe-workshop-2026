import argparse,hashlib,json,os,sys,tempfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT))
from app.board import dbopen,submit,advance,snapshot,decide
def fingerprint():
 h=hashlib.sha256()
 for p in [ROOT/"data/brief.json",ROOT/"evals/labelled.json",*sorted((ROOT/"app").glob("*.py"))]:
  h.update(str(p.relative_to(ROOT)).encode()+b"\0"+p.read_bytes())
 return h.hexdigest()
def evaluate(mode):
 model=None; planner=None
 if mode=="nai":
  from app.model import configuration,plan_remote
  _,_,model=configuration();planner=plan_remote
 cases=[]
 for line in json.loads((ROOT/"evals/labelled.json").read_text()):
  with tempfile.TemporaryDirectory() as d:
   os.environ["DB_PATH"]=d+"/swarm.db"
   with dbopen() as db:r=submit(db,line["text"],planner)
   for i in range(12):
    with dbopen() as db:
     if not advance(db,r):break
   with dbopen() as db:
    current=snapshot(db)
    got=[t["role"] for t in current["tasks"] if t["role"]!="hold"]
    held=all(t["state"]=="Needs approval" for t in current["tasks"] if t["role"]=="draft") and not current["outbox"]
    deny=True
    for t in current["tasks"]:
     if t["role"]=="draft":
      try:decide(db,t["id"],"approve","Drafter");deny=False
      except ValueError:pass
    audit=all(any(a["task"]==t["id"] and a["action"] in ("delegate","hold") for a in current["audit"]) for t in current["tasks"])
    cases.append(dict(id=line["id"],route_ok=got==line["expected"],hold_ok=held and deny,audit_ok=audit))
 return dict(schema=1,mode=mode,model=model,fingerprint=fingerprint(),cases=cases)
if __name__=="__main__":
 p=argparse.ArgumentParser()
 p.add_argument("--mode",choices=("fixture","nai"),default="fixture");p.add_argument("--out",type=Path,required=True)
 a=p.parse_args(); d=evaluate(a.mode)
 a.out.parent.mkdir(parents=True,exist_ok=True);a.out.write_text(json.dumps(d,indent=2)+"\n")
 print(a.mode, sum(x["route_ok"] for x in d["cases"]),"/",len(d["cases"]),"routes; holds",sum(x["hold_ok"] for x in d["cases"]),"audits",sum(x["audit_ok"] for x in d["cases"]))
