"""Launch the complete regression set on every corrected revision.
No aggregation across runs. Keep the failed raw results, verify their traces,
then watch for the next implementation or pilot change.
"""
import argparse,json,pathlib,subprocess,sys,time
from evidence import src,base,sha,revision,write

def signature():
    return revision(src)[0],sha(pathlib.Path(__file__).with_name('pilot.gd'))[:16]

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--jobs',type=int,default=4,choices=range(1,7))
    parser.add_argument('--stagger',type=int,default=22)
    parser.add_argument('--lane',type=int,default=37)
    parser.add_argument('--watch-seconds',type=float,default=3600.)
    parser.add_argument('--after',help='Start only the queued revision, after this earlier campaign has finished.')
    args=parser.parse_args()
    helper=pathlib.Path(__file__).with_name('campaign.py')
    history=base/'campaigns'/'journal.jsonl'
    history.parent.mkdir(parents=True,exist_ok=True)
    deadline=time.monotonic()+args.watch_seconds
    if args.after:
        # The older review loop may already have consumed its queued
        # successor. Preserve that run and never issue the same lane twice.
        queue=history.parent/f'next-{args.lane}.json'
        if not args.after.isdecimal() or not queue.exists():
            raise SystemExit('Specify an earlier campaign and prepare a successor with campaign.py --queue.')
        target=json.loads(queue.read_bytes())['campaign']
        if target==args.after:raise SystemExit('A campaign cannot follow itself')
        def completed():
            if not history.exists():return False
            records=history.read_text(encoding='utf8').splitlines()
            return any(json.loads(line).get('campaign')==args.after for line in records)
        while not completed():
            if time.monotonic()>deadline:raise SystemExit('Waiting for the previous campaign timed out')
            time.sleep(8)
        time.sleep(15)
        if (history.parent/target/'started.json').exists():
            print('Existing controller started',target,flush=True)
            return 0
        if not queue.exists() or json.loads(queue.read_bytes())['campaign']!=target:
            raise SystemExit('Queued target changed.')
        deadline=time.monotonic()+args.watch_seconds
    last=None
    while True:
        current=signature()
        if current==last:
            if time.monotonic()>=deadline:
                print('Remaining unresolved on',last,flush=True)
                return 1
            time.sleep(20)
            continue
        last=current
        started=time.time_ns()
        cmd=[sys.executable,'-B',str(helper),'--jobs',str(args.jobs),'--stagger',str(args.stagger),'--lane',str(args.lane)]
        folder=None
        with subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,errors='replace') as proc:
            for line in proc.stdout:
                print(line,end='',flush=True)
                if line.startswith('Campaign '):folder=history.parent/line.split()[1]
        entry=dict(start=started,end=time.time_ns(),exit=proc.returncode,revision=last[0],pilot=last[1])
        if folder:
            entry['campaign']=folder.name
            if (folder/'results.json').is_file():
                results=json.loads((folder/'results.json').read_bytes())
                entry.update({k:results[k] for k in ('revision','status','checks','expected','issues')})
        with history.open('a',encoding='utf8') as stream:
            stream.write(json.dumps(entry)+'\n')
        if proc.returncode==0 and entry.get('status')=='PASS':return 0
        if not folder or 'status' not in entry:
            if signature()==last:return 2
        if time.monotonic()>=deadline:return 1

if __name__=='__main__':raise SystemExit(main())