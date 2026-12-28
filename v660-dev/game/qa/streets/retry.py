"""Recheck failed cases against changed code. Keep all failed runs as evidence."""
import argparse,json,subprocess,sys,time
from pathlib import Path
from evidence import snapshot,base,write
parser=argparse.ArgumentParser()
parser.add_argument('--seconds',type=int,default=0,help='Monitor in seconds, default processes the queue once')
parser.add_argument('--lane',type=int,default=12)
args=parser.parse_args()
stop=time.monotonic()+args.seconds
here=Path(__file__).parent
tried=set()
while True:
    state=snapshot()
    pending={}
    failures=[]
    for category in ('routes','passages','menu','parking'):
        for row in state[category]:
            if row['status']=='PASS':continue
            failures.append({k:row[k] for k in ('id','mode','direction','issue','current','current_test','revision','run')})
            # Retry a negative case once even if the actor timing was the
            # only variable. A repeated negative requires an implementation
            # change. Leave it in pending.json until a new trial succeeds.
            case=(state['revision'],state['test_revision'],category,row['direction'],row['id'],row['mode'])
            if case in tried:continue
            pending.setdefault((category,row['direction']),[]).append(case)
    write(base/'pending.json',{'revision':state['revision'],'negative':failures,
          'ready':sum(map(len,pending.values())),
          'awaiting_change':len(failures)-sum(map(len,pending.values()))})
    if pending:
        for (category,direction),cases in pending.items():
            cmd=[sys.executable,str(here/'run.py'),'--lane',str(args.lane)]
            if category in ('routes','passages'):
                if category=='passages':cmd.append('--passages')
                cmd+=['--ids',*sorted(set(case[4] for case in cases)),'--modes','walk','board','car']
                if direction=='reverse':cmd.append('--reverse')
            else:cmd.append('--'+category)
            step=dict(start_ns=time.time_ns(),revision=state['revision'],cases=cases,command=cmd[2:])
            print('REPLAY',cmd[2:],flush=True)
            step['exit']=subprocess.run(cmd).returncode
            step['finish_ns']=time.time_ns()
            with (base/'replays.jsonl').open('a',encoding='utf-8') as stream:
                stream.write(json.dumps(step)+'\n')
            tried.update(cases)
        continue
    if time.monotonic()>=stop:break
    print('Monitoring',state['revision'],len(failures),'unresolved',flush=True)
    time.sleep(min(20,max(0,stop-time.monotonic())))
raise SystemExit(int(bool(failures)))
