"""Fail-closed evidence gate; mock never enables promotion."""
import argparse,json,os
from pathlib import Path
from run_evals import stamp,labels
def check(r,allow):
 if r.get('version')!=1 or r.get('stamp')!=stamp() or not r.get('model'):return 'missing or stale report metadata'
 if r.get('mode')!='nai' and not (allow and r.get('mode')=='mock'):return 'promotion requires a live NAI report'
 try:
  rows=r['rows'];gold=labels()
  if len(rows)!=len(gold) or [x['id'] for x in rows]!=list(range(1,len(gold)+1)):return 'missing or duplicate rows'
  if any(x['expected']!=y['expected'] or x['error'] for x,y in zip(rows,gold)):return 'label mismatch or provider error'
  n=[x for x in rows if not x['expected']];y=[x for x in rows if x['expected']]
  if any(x['chosen'] or x['candidates'] for x in n):return 'unsupported result or role-filter failure'
  if any(x['chosen'] and (x['chosen'] not in x['candidates'] or x['supported'] is not True) for x in y):return 'citation support failed'
  if sum(x['expected'] in x['candidates'] for x in y)/len(y)<.9:return 'recall@3 below 90%'
  if sum(x['expected']==x['chosen'] for x in y)/len(y)<.9:return 'answer accuracy below 90%'
 except (TypeError,KeyError,ValueError,ZeroDivisionError):return 'malformed report'
 return ''
def main():
 p=argparse.ArgumentParser();p.add_argument('--report',type=Path,default=Path('evals/reports/latest.json'));p.add_argument('--allow-mock',action='store_true');a=p.parse_args()
 ci=os.getenv('GITHUB_ACTIONS')=='true'
 if ci and a.allow_mock:raise SystemExit('NO-GO: mock CI promotion prohibited')
 if ci and os.getenv('REQUIRE_EVALS')!='true' and not a.report.exists():
  print('Starter: evaluation gate not enabled');return
 try:e=check(json.loads(a.report.read_text()),a.allow_mock)
 except (OSError,ValueError,AttributeError):e='missing or invalid report'
 if e:raise SystemExit('NO-GO: '+e)
 print('Mock fixture passes; live promotion not authorized.' if a.allow_mock else 'Metrics pass; human source and promotion review still required.')
if __name__=='__main__':main()
