"""Synthetic Archive retrieval, support and refusal evidence."""
import argparse,csv,hashlib,json,os,sys
from pathlib import Path
from contextlib import closing
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT))
GOLD=ROOT/'evals/gold.csv'
def stamp():
 h=hashlib.sha256()
 for p in [GOLD,ROOT/'data/archive.json',*sorted((ROOT/'app').glob('*.py'))]:
  h.update(p.name.encode()+b'\0'+p.read_bytes()+b'\0')
 return h.hexdigest()
def labels():
 with GOLD.open() as f:return list(csv.DictReader(f))
def run(mode):
 from app.main import connect,retrieve,select,cite
 rows=[]
 with closing(connect()) as db:
  for i,row in enumerate(labels(),1):
   ids=[];chosen='';supported=False;error=False
   try:
    ranked=retrieve(db,row['question'],row['role']);ids=[r['id'] for r in ranked]
    item=select(row['question'],ranked,mode)
    if item:
     chosen=item['id'];exact=cite(db,row['role'],chosen,item['section'],item['version'])
     supported=bool(exact and exact['body']==item['body'] and item['date'])
   except (ValueError,KeyError,OSError,TypeError):
    error=True
   rows.append({'id':i,'expected':row['expected'],'candidates':ids,'chosen':chosen,'supported':supported,'error':error})
 return {'version':1,'mode':mode,'stamp':stamp(),'model':os.getenv('NAI_MODEL','') if mode=='nai' else 'deterministic extractive fixture','rows':rows}
def main():
 p=argparse.ArgumentParser();p.add_argument('--mode',choices=('mock','nai'),default='mock');p.add_argument('--output',required=True,type=Path);a=p.parse_args()
 if a.mode=='nai' and not all(os.getenv(k) for k in ('NAI_BASE_URL','NAI_API_KEY','NAI_MODEL')):p.error('NAI endpoint, model and credential are required')
 r=run(a.mode);a.output.parent.mkdir(exist_ok=True,parents=True);a.output.write_text(json.dumps(r,indent=2)+'\n')
 y=[x for x in r['rows'] if x['expected']];n=[x for x in r['rows'] if not x['expected']]
 print(f"{a.mode}: recall@3 {sum(x['expected'] in x['candidates'] for x in y)}/{len(y)}, correct supported answers {sum(x['chosen']==x['expected'] and x['supported'] for x in y)}/{len(y)}, neutral refusals {sum(not x['chosen'] and not x['candidates'] and not x['error'] for x in n)}/{len(n)}")
if __name__=='__main__':main()
