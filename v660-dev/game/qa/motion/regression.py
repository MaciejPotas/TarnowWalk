"""Audit one developer motion suite without mixing release revisions."""
import argparse,collections,hashlib,json,math,re,time
from pathlib import Path
src=Path(__file__).resolve().parents[2]
arg=argparse.ArgumentParser()
arg.add_argument('campaign')
arg.add_argument('--watch',action='store_true')
arg.add_argument('--meeting',action='store_true',help='Require three real traffic queue and release tests, including relocated posts.')
args=arg.parse_args()
base=src.parent/'qa'/'motion'/'frozen'
folder=(base/args.campaign).resolve()
if folder.parent!=base.resolve():raise ValueError('invalid campaign name')
frozen=src.parent/'qa'/'streets'/'campaigns'/args.campaign
manifest=json.loads((frozen/'freeze.json').read_bytes())
expected={f'motion-{i}-{fps}-setts':38 for i in range(8) for fps in (30,60,120)}
expected.update({f'motion-{i}-60-contacts':12 for i in range(8)})
expected.update({f'motion-{i}-60-routes':16 for i in range(8)})
expected.update({'motion-0-60-bench':6,'motion-0-60-crowd':5,'motion-7-60-crowd':5})
if args.meeting:expected.update({f'motion-{i}-60-meeting':n for i,n in [(0,7),(1,11),(7,11)]})
def sha(path):
    with path.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def scan(folder,prior):
    cases=[]
    issues=[]
    files={p:h for p,h in manifest['files'].items() if p.startswith(('k63/','v660/','citylife/')) and p!='v660/probe.gd'}
    for attempt in sorted(folder.glob('**/attempts/*/results.jsonl')):
        p=attempt.parent
        basis=json.loads((p/'freeze.json').read_bytes())
        sources=json.loads((p/'manifest.json').read_bytes())
        if any(sources.get(name)!=digest for name,digest in files.items()) or basis['revision']!=manifest['revision']:
            issues.append([p.name,'runtime files or freeze changed'])
        if basis['test']!=sha(p/'checks.gd') or sources.get('v660/probe.gd')!=basis['test']:issues.append([p.name,'test source changed'])
        for line in attempt.read_bytes().splitlines():
            item=json.loads(line)
            key=item['id']
            log=p/(key+'.log')
            trace=p/(key+'.jsonl')
            if not (log.exists() and trace.exists()):
                issues.append([p.name,key,'missing evidence'])
                continue
            if (p.name,key) in prior:
                rec=prior[(p.name,key)]
            else:
                status=log.read_text(encoding='utf8',errors='replace').splitlines()
                passes=sum(l.startswith('PASS ') for l in status)
                samples=trace.read_bytes().splitlines()
                checks=[l for l in status if l.startswith(('FAIL ','SCRIPT ERROR','ERROR:'))]
                if not samples or not item['passed'] or item['code'] or passes!=expected.get(key):
                    checks.append('incomplete trial')
                if not {'--fullscreen','--headless','--fixed-fps'}.issubset(item['command']):checks.append('engine switches')
                for i,row in enumerate(map(json.loads,samples)):
                    if row['tick']!=i or not all(math.isfinite(x) for x in row['position']):
                        checks.append('trace integrity')
                        break
                rec=dict(case=key,attempt=p.name,log=sha(log),trace=sha(trace),frames=len(samples),passed=passes,problems=checks)
                prior[p.name,key]=rec
            if rec['problems']:issues.append([p.name,key,*rec['problems'][:4]])
            cases.append(rec)
    seen=collections.Counter(case['case'] for case in cases)
    gaps=sorted(set(expected)-set(seen))
    for k,n in seen.items():
        if n>1:issues.append([k,'multiple attempts, inspect separately'])
    state='FAIL' if issues else 'RUNNING' if gaps else 'PASS'
    data=dict(revision=manifest['revision'],campaign=args.campaign,status=state,frames=sum(c['frames'] for c in cases),
              expected=sum(expected.values()),passed=sum(c['passed'] for c in cases),cases=cases,missing=gaps,issues=issues)
    tmp=folder/'regression.tmp'
    tmp.write_text(json.dumps(data,indent=2),encoding='utf8')
    tmp.replace(folder/'regression.json')
    print(state,len(seen),len(expected),data['passed'],data['expected'],issues[:2],flush=True)
    return state,len(gaps)
folder.mkdir(parents=True,exist_ok=True)
cache={}
while True:
    status,gaps=scan(folder,cache)
    if not gaps or not args.watch:break
    time.sleep(40)
raise SystemExit(int(status!='PASS'))