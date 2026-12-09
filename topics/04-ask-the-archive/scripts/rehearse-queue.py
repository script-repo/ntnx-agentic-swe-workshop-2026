"""Controlled fixture queue on a disposable local Git remote."""
import json, subprocess, tempfile, time
from pathlib import Path
R=Path(__file__).resolve().parents[1]
def git(c,*args):
 return subprocess.run(['git','-C',str(c),*args],capture_output=True,check=True,text=True).stdout.strip()
def main():
 with tempfile.TemporaryDirectory() as temp:
  root=Path(temp);w=root/'candidate';b=root/'remote';w.mkdir();b.mkdir()
  git(b,'init','--bare','-b','main');git(w,'init','-b','main')
  git(w,'config','user.name','Archive fixture');git(w,'config','user.email','archive@example.invalid')
  git(w,'commit','--allow-empty','-m','initial');git(w,'remote','add','origin',str(b));git(w,'push','origin','main')
  initial=git(b,'rev-parse','main')
  blocked=0;events=[];stop=time.monotonic()+90
  for t in json.loads((R/'queue/tickets.json').read_text()):
   if blocked==2 or len(events)==3 or time.monotonic()>=stop:
    events.append(['STOP','two consecutive blocks' if blocked==2 else 'attempt/time budget'])
    break
   branch='candidate/'+t['id'].lower();git(w,'switch','-c',branch,'main')
   p=w/(t['path'] if t['case']!='scope' else 'outside.txt');p.parent.mkdir(exist_ok=True)
   p.write_text('# '+t['title']+'\nSynthetic training only.\n')
   actual=git(w,'ls-files','--others','--exclude-standard').splitlines()
   reason='scope validation failed' if actual!=[t['path']] else 'citation-date fixture failed' if t['case']=='failed' else ''
   if reason:
    blocked+=1;p.unlink();git(w,'switch','main');git(w,'branch','-D',branch);events.append([t['id'],'BLOCK',reason]);continue
   git(w,'add',t['path']);git(w,'diff','--cached','--check');git(w,'commit','-m',t['title']);git(w,'push','origin',branch)
   git(w,'switch','main');blocked=0;events.append([t['id'],'CANDIDATE','human review required'])
  refs=git(b,'for-each-ref','--format=%(refname)').splitlines()
  assert refs==['refs/heads/candidate/t01','refs/heads/main'] and initial==git(b,'rev-parse','main')
  assert len(events)==4 and events[-1]==['STOP','two consecutive blocks']
  print(json.dumps({'mode':'simulated model, actual disposable Git','events':events,'refs':refs,'main_unchanged':True},indent=2))
if __name__=='__main__':main()
