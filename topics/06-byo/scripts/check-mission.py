"""Validate a BYO pitch structure; never substitutes for facilitator approval."""
import argparse,json
from pathlib import Path
JOBS={"classify","extract","summarize","translate","retrieve-and-answer","bounded orchestration"}

def check(p):
 missing=[]
 for k in ("user_and_decision","human_decision","data_source","smallest_useful_slice","failure_mode"):
  if not isinstance(p.get(k),str) or not p[k].strip():missing.append(k)
 if p.get("model_job") not in JOBS:missing.append("one supported core model job")
 if p.get("data_kind") not in {"synthetic","approved public"}: missing.append("synthetic or approved public data")
 for k in ("single_app","private_inference","no_external_side_effects"):
  if p.get(k) is not True:missing.append(k)
 for key,low,high in [("stories",1,5),("evaluations",2,20),("follow_on_tickets",3,20)]:
  x=p.get(key)
  if not isinstance(x,list) or not low<=len(x)<=high or any(not isinstance(z,str) or not z.strip() for z in x) or len(set(x))!=len(x):
   missing.append(key)
 return missing

if __name__=="__main__":
 p=argparse.ArgumentParser(description=__doc__);p.add_argument("pitch",type=Path);a=p.parse_args()
 try:
  d=json.loads(a.pitch.read_text())
  if not isinstance(d,dict):raise ValueError("Pitch must be an object")
  problems=check(d)
 except (OSError,ValueError,TypeError) as e:raise SystemExit(f"NO-GO: {e}") from None
 if problems:raise SystemExit("NO-GO: fill or narrow "+", ".join(problems))
 print("Structure complete. Facilitator must still choose PASS, NARROW, or SWITCH before build.")
