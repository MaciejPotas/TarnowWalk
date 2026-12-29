"""Compare static observations and measured motion along the same frozen streets.
Every profile is reviewed in both directions. An unobstructed alternative in one
direction does not erase any obstruction or failed traversal in the opposite one.
"""
import argparse, csv, json, math, time
from pathlib import Path
from collections import defaultdict, Counter
from evidence import base,sha,write

def read(path):
    with path.open(encoding='utf-8-sig',newline='') as stream:return list(csv.DictReader(stream))

def report(key,profile,partial):
    if not key.isdecimal() or not profile.isdecimal():raise ValueError('Numeric run IDs expected')
    root=base/'campaigns'/key
    survey=base/'clearance'/profile
    lock=json.loads((root/'freeze.json').read_bytes())
    proof=json.loads((survey/'manifest.json').read_bytes())
    if lock['revision']!=proof['revision'] or any(lock['files'].get(f)!=h for f,h in proof['files'].items()):
        raise ValueError('Source mismatch')
    ways=json.loads((root/'src/v660/ways.json').read_bytes())
    if json.loads((survey/'tasks.json').read_bytes())['ways']!=ways:raise ValueError('Incomplete network survey')
    if not partial and not (root/'results.json').exists():raise ValueError('Campaign not complete')
    observations=defaultdict(list)
    for observation in read(survey/'observations.csv'):observations[observation['id']].append(observation)
    coverage={r['id']:r for r in read(survey/'summary.csv')}
    if set(coverage)!=set(ways):raise ValueError('Missing survey data')
    motions=[]
    linked=[]
    reviewed=set()
    expected={(k,d,m) for k,(name,kind,line,surf) in ways.items()
        for d in ['forward','reverse'] for m in ['walk','board','car']
        if m!='car' or kind in {'residential','service','tertiary','living_street','unclassified'}}
    for file in sorted(root.glob('worker-*.log')):
        run=next((Path(line.split(' cases ')[0]).resolve() for line in file.read_text(encoding="utf-8",errors="replace").splitlines() if ' cases ' in line),None)
        if not run or not (run/'routes.jsonl').is_file():continue
        origin=run.relative_to(base.resolve()).as_posix()
        meta=json.loads((run/'manifest.json').read_bytes())
        if meta['kind']!='routes':continue
        if meta['revision']!=lock['revision'] or (run/'campaign.txt').read_text()!=key:raise ValueError('Run mismatch')
        direction=meta['direction']
        for line in (run/'routes.jsonl').read_bytes().splitlines():
            if not line.endswith(b'}'):continue
            row=json.loads(line)
            k=row['id']
            case=k,direction,row['mode']
            if case not in expected or case in reviewed:raise ValueError(('Incorrect record',case))
            reviewed.add(case)
            detail=dict(**coverage[k],direction=direction,mode=row['mode'],status=row['status'],issue=row['issue'],
                distance_m=row['distance_m'],contacts=row['contacts'],terminal_contact=row.get('terminal_contact',''),
                trace=origin+'/'+row['trace'])
            motions.append(detail)
            if not observations[k]:continue
            samples=list(map(json.loads,(run/row['trace']).read_bytes().splitlines()))
            for obs in observations[k]:
                offset=float(obs['offset_m'])
                if direction=='reverse':offset=row['length_m']-offset
                local=[r for r in samples if abs(offset-r['offset_m'])<2.6]
                nearby=min(local,key=lambda r:abs(r['offset_m']-offset)) if local else None
                summary=dict(**obs,mode=row['mode'],direction=direction,status=row['status'],
                    issue=row['issue'],trace=detail['trace'],nearby=len(local),tick='',distance_to_axis_sample_m='',
                    actual_y='',max_step_y_within_2m6='',max_step_xz_within_2m6='',terminal_contact=detail['terminal_contact'])
                if nearby:
                    x,y,z=nearby['position']
                    summary.update(tick=nearby['tick'],distance_to_axis_sample_m=round(math.hypot(x-float(obs['x']),z-float(obs['z'])),4),actual_y=round(y,4))
                # Omit deltas between nonconsecutive intervals if the player doubled back.
                deltas=[(abs(p['position'][1]-q['position'][1]), math.dist(p['position'][::2],q['position'][::2]))
                    for p,q in zip(local,local[1:]) if q['tick']-p['tick']==10]
                if deltas:
                    summary.update(max_step_y_within_2m6=round(max(d[0] for d in deltas),4),
                        max_step_xz_within_2m6=round(max(d[1] for d in deltas),4))
                linked.append(summary)
    if not partial and reviewed!=expected:raise ValueError('Incomplete route set')
    folder=base/'profiles'/key/str(time.time_ns())
    folder.mkdir(parents=True)
    hashes={}
    for name,cases in [('motions.csv',motions),('observations.csv',linked)]:
        if not cases:continue
        path=folder/name
        with path.open('w',encoding='utf-8-sig',newline='') as stream:
            out=csv.DictWriter(stream,fieldnames=cases[0])
            out.writeheader()
            out.writerows(cases)
        hashes[name]=sha(path)
    summary=dict(campaign=key,revision=lock['revision'],survey=profile,partial=partial,
        static=json.loads((survey/'coverage.json').read_bytes()),linked=len(linked),observed=len(reviewed),
        expected=len(expected),traversals=Counter(r['status'] for r in motions),
        missing_dynamic_context=sum(not r['nearby'] for r in linked),hashes=hashes)
    write(folder/'summary.json',summary)
    print(folder)
    print(json.dumps(summary))

if __name__=='__main__':
    args=argparse.ArgumentParser()
    args.add_argument('campaign')
    args.add_argument('profile')
    args.add_argument('--partial',action='store_true')
    options=args.parse_args()
    report(options.campaign,options.profile,options.partial)
