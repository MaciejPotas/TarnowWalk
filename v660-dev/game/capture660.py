"""Capture specific lots in an immutable export, grouping adjacent indices.
Never rewrite the package to insert a different camera list. A missing frame,
engine error, changed package or render profile puts the batch back in review.
"""
from pathlib import Path
import argparse, csv, hashlib, json, os, shutil, subprocess
home=Path(__file__).resolve().parent.parent
qa=home/'qa'
def sha(p):
 with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def render(source, dest, first, end, rows, proof):
 manifest=json.loads((source/'manifest.json').read_bytes())
 dest.mkdir(exist_ok=False)
 for name in ['TarnowWalk.exe','TarnowWalk.pck']:
  shutil.copyfile(source/'unpacked'/name,dest/name)
  if sha(dest/name)!=manifest['files'][name]:raise ValueError(name)
 picks=rows[first:end]
 record={'first':first,'end':end,'status':'NOT VERIFIED','sha256':manifest['files']['TarnowWalk.pck'],'objects':picks}
 save=lambda:(dest/'capture.json').write_text(json.dumps(record,indent=2),encoding='utf8')
 save()
 cmd=[str(dest/'TarnowWalk.exe'),'--fullscreen','--log-file','survey.log','--quit-after',str(840+32*len(picks)),'--','--qa660','--views='+str(first),'--count='+str(len(picks))]
 if proof:cmd.append('--crosscheck')
 proc=subprocess.run(cmd,cwd=dest,env=dict(os.environ,APPDATA=str(qa/'userdata')),timeout=250+len(picks)*7)
 log=(dest/'survey.log').read_text(encoding='utf8',errors='replace')
 issues=[s for s in log.splitlines() if 'ERROR:' in s or 'WARNING:' in s or 'NO FLOOR' in s]
 if proc.returncode:issues.append('exit '+str(proc.returncode))
 captures=dest/'captures'
 telemetry=captures/('view-%04d.jsonl'%first)
 seen=set()
 if telemetry.exists():
  for line in telemetry.read_text(encoding='utf8').splitlines():
   r=json.loads(line)
   if r['renderer']!='forward_plus' or (r['fullscreen'],r['profile'],r['quality'])!=(3,2,2):issues.append('display '+r['id'])
   seen.add(r['id'])
 for key in picks:
  for side in ('front','left','right','detail','control'):
   label='views/'+key+'-'+side
   image=captures/(label+'.jpg')
   if label not in seen or not image.exists() or image.stat().st_size<10000:issues.append(label)
 record.update(issues=issues,status='RETRY' if issues else 'AWAITING INDEPENDENT REVIEW')
 save()
 print(dest.name,record['status'],len(picks),'objects',len(issues),'issues',flush=True)
 if issues:raise SystemExit(1)
def main():
 ap=argparse.ArgumentParser()
 ap.add_argument('export')
 ap.add_argument('prefix')
 ap.add_argument('ids',nargs='+')
 ap.add_argument('--gap',type=int,default=10)
 ap.add_argument('--proof',action='store_true')
 a=ap.parse_args()
 if not a.export.isalnum() or not a.prefix.isalnum() or a.gap<0:raise ValueError('Batch name or gap')
 source=qa/a.export
 rows=[r[0] for r in json.loads((source/'snapshot/game/v660/views.json').read_bytes())]
 groups=[]
 for index in sorted({rows.index(key) for key in a.ids}):
  if not groups or index-groups[-1][-1]>a.gap:groups.append([index])
  else:groups[-1].append(index)
 for i,group in enumerate(groups):
  name=a.prefix if len(groups)==1 else a.prefix+str(i+1)
  render(source,qa/name,group[0],group[-1]+1,rows,a.proof and i==0)
if __name__=='__main__':main()
