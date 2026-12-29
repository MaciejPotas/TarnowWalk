"""Link every live CONTACT message with its route and surrounding trace points.
Keep direct contacts distinct from sampled velocities and elevations. Do not
interpolate a missing final position or add any observations to the original.
"""
import argparse, csv, json, math, re, time
from pathlib import Path
from collections import defaultdict, Counter
from evidence import base,sha,write

pattern=re.compile(r'^CONTACT (\S+) (\S+) (\d+) \(([^)]+)\) (.+?)  ?(\S*) ([0-9eE.+-]+)$')

def read_events(run,origin,meta,errors):
    raw=run/'engine.log'
    digest=sha(raw)
    batches=defaultdict(list)
    for line_no,line in enumerate(raw.read_text(encoding="utf-8",errors="replace").splitlines(),1):
        if not line.startswith("CONTACT "):continue
        matched=pattern.match(line)
        if not matched:
            errors.append([origin,line_no,"FORMAT",line])
            continue
        key,mode,tick,xyz,name,path,speed=matched.groups()
        point=[float(c) for c in xyz.split(',')]
        assert len(point)==3
        batches[key,mode].append(dict(run=origin,direction=meta['direction'],id=key,mode=mode,
            tick=int(tick),x=point[0],y=point[1],z=point[2],collider=name,path=path,
            impact_mps=float(speed),log_line=line_no,log_sha256=digest))
    for row in map(json.loads,(run/'routes.jsonl').read_bytes().splitlines()):
        events=batches.pop((row['id'],row['mode']),[])
        if len(events)!=row.get('contacts',0):errors.append([origin,row['id'],row['mode'],"COUNT",len(events),row.get('contacts',0)])
        if not events:continue
        samples=list(map(json.loads,(run/row['trace']).read_bytes().splitlines()))
        previous=-1
        for n,event in enumerate(events,1):
            t=event['tick']
            if t<=previous or t>row['ticks']:errors.append([origin,event['log_line'],"ORDER",t])
            previous=t
            after=next((x for x in samples if x['tick']>=t),None)
            before=next((x for x in reversed(samples) if x['tick']<t),None)
            source="SAMPLED" if after is not None else "ENGINE_ONLY"
            if after is not None and after['collisions']<n:errors.append([origin,event['log_line'],"TRACE_COUNT"])
            if after is not None and t==after['tick'] and math.dist(after['position'],[event['x'],event['y'],event['z']])>.001:
                errors.append([origin,event['log_line'],"POSITION"])
            terminal=(t==row['ticks'])
            if terminal and math.dist(row['end'],[event['x'],event['z']])>.001:errors.append([origin,event['log_line'],"END"])
            event.update(index=n,registered=source,previous_tick=before['tick'] if before else None,
                following_tick=after['tick'] if after else None,terminal=terminal,
                terminal_contact=row.get('terminal_contact','') if terminal else '',
                status=row['status'],trace=row['trace'])
            yield event
    if batches:errors.append([origin,"UNASSIGNED",list(batches)])

def review(key):
    if not key.isdecimal():raise ValueError('Numeric campaign ID expected')
    root=base/'campaigns'/key
    rev=json.loads((root/'freeze.json').read_bytes())['revision']
    if not (root/'results.json').exists():raise ValueError('Wait until campaign is complete.')
    errors=[]
    events=[]
    for worker in sorted(root.glob('worker-*.log')):
        run=next(Path(line.split(' cases ')[0]).resolve() for line in worker.read_text(encoding='utf8',errors='replace').splitlines() if ' cases ' in line)
        origin=run.relative_to(base.resolve()).as_posix()
        meta=json.loads((run/'manifest.json').read_bytes())
        if meta['kind'] not in ('routes','passages'):continue
        assert (run/'campaign.txt').read_text()==key and rev==meta['revision']
        events.extend(read_events(run,origin,meta,errors))
    folder=base/'impacts'/key
    folder.mkdir(exist_ok=True,parents=True)
    tag='engine-'+str(time.time_ns())
    csvpath=folder/(tag+'.csv')
    with csvpath.open('w',encoding='utf-8-sig',newline='') as stream:
        if events:
            table=csv.DictWriter(stream,fieldnames=events[0])
            table.writeheader()
            table.writerows(events)
    summary=dict(revision=rev,campaign=key,events=len(events),sources=Counter(e['registered'] for e in events),
        mode=Counter(e['mode'] for e in events),terminal=sum(e['terminal'] for e in events),
        traversals=len({(e['run'],e['id'],e['mode']) for e in events}),errors=errors,sha256=sha(csvpath))
    write(folder/(tag+'.json'),summary)
    print(csvpath)
    print(json.dumps(summary))
    return int(bool(errors))

if __name__=='__main__':
    args=argparse.ArgumentParser()
    args.add_argument('campaign')
    raise SystemExit(review(args.parse_args().campaign))
