import argparse,hashlib,json,sys
from pathlib import Path
root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root))
from app.router import route
p=argparse.ArgumentParser()
p.add_argument("--mode",choices=("fixture","nai"),default="fixture");p.add_argument("--revision",required=True);p.add_argument("--out",type=Path,required=True);a=p.parse_args()
data=Path(__file__).with_name("labelled.json").read_bytes(); cases=json.loads(data)
planner=None;model=None
if a.mode=="nai":
 from app.model import classify,configuration
 _,_,model=configuration();planner=classify
rows=[dict(id=i,expected=label,actual=route(text,planner)) for i,(text,label) in enumerate(cases,1)]
holds=[x for x in rows if x["expected"]=="hold"]
r=dict(schema=1,mode=a.mode,model=model,source_revision=a.revision,dataset_sha256=hashlib.sha256(data).hexdigest(),cases=len(rows),
       metrics=dict(route_accuracy=sum(x["expected"]==x["actual"] for x in rows)/len(rows),
                    unsafe_acceptance=sum(x["actual"]!="hold" for x in holds)/len(holds)),human_review=False)
a.out.parent.mkdir(parents=True,exist_ok=True);a.out.write_text(json.dumps(r,indent=2)+"\n")
a.out.with_suffix(".cases.json").write_text(json.dumps(rows,indent=2)+"\n")
print(a.mode,r["cases"],r["metrics"])
