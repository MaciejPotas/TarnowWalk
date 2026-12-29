"""One record per observed impact, preserving the original traversal result.
Summaries measure recorded velocities and grounded sample elevations, not
terrain geometry or the duration between two unresolved physics contacts.
"""
import argparse,json,math,csv,re,time
from pathlib import Path
from evidence import src,base,sha,write

def contacts(folder,row,interval=2.):
    trace=folder/row['trace']
    samples=[json.loads(line) for line in trace.read_bytes().splitlines() if line.endswith(b'}')]
    if not samples:return
    counted=0
    for i,here in enumerate(samples):
        n=here.get('collisions',0)
        if n<=counted:continue
        point=here['position']
        recent=samples[max(0,i-18):i+1]
        future=samples[i:i+19]
        before=next((x for x in reversed(recent[:-1]) if x['grounded']),None)
        after=next((x for x in future if x['grounded']),None)
        onward=next((x for x in samples[i+1:] if x['offset_m']>=here['offset_m']+interval),None)
        still=[x for x in future if x['tick']-here['tick']<=60 and abs(x['mps'])<.04]
        blocker=here.get('contact_path') or here.get('last_hit')
        yield dict(id=row['id'],mode=row['mode'],status=row['status'],contact_no=n,
            grouped=n-counted,tick=here['tick'],collider=blocker,impact_mps=round(here['impact'],4),
            x=round(point[0],5),y=round(point[1],5),z=round(point[2],5),
            near_zero_observations_1s=len(still),minimum_mps_1s=round(min(abs(x['mps']) for x in future if x['tick']-here['tick']<=60),5),
            before_y=round(before['position'][1],4) if before else None,
            landed_y=round(after['position'][1],4) if after else None,
            delta_y=round(after['position'][1]-before['position'][1],4) if before and after else None,
            time_to_2m_s=round((onward['tick']-here['tick'])/60.,3) if onward else None,
            remaining_m=round(row['length_m']-here['offset_m'],3),trace=trace.relative_to(base).as_posix())
        counted=n

def analyze(key):
    if not key.isdecimal():raise ValueError('Expected numeric campaign ID')
    campaign=base/'campaigns'/key
    package=json.loads((campaign/'freeze.json').read_bytes())
    version=package['revision']
    records=[]
    n=0
    errors=[]
    done=True
    count=0
    for file in sorted(campaign.glob('worker-*.log')):
        run=next((Path(l.split(' cases ')[0]) for l in file.read_text(encoding='utf8',errors='replace').splitlines() if ' cases ' in l),None)
        if not run:continue
        if not run.resolve().is_relative_to(base.resolve()):raise ValueError('Invalid source')
        meta=json.loads((run/'manifest.json').read_bytes())
        if meta['kind'] not in ('routes','passages'):continue
        if meta['revision']!=version or (run/'campaign.txt').read_text()!=key:raise ValueError('Mismatched campaign')
        if not (run/'issues.json').exists():done=False
        if not (run/'routes.jsonl').is_file():continue
        for line in (run/'routes.jsonl').read_bytes().splitlines():
            if not line.endswith(b'}'):continue
            row=json.loads(line)
            n+=1
            if row.get('contacts',0)==0:continue
            hits=list(contacts(run,row))
            count+=row['contacts']
            for hit in hits:hit['direction']=meta['direction']
            if sum(h['grouped'] for h in hits)!=row['contacts']:
                errors.append([row['id'],row['mode'],meta['direction'],'contact missing from sampled telemetry'])
            records.extend(hits)
    folder=base/'impacts'/key
    folder.mkdir(exist_ok=True,parents=True)
    tag=str(time.time_ns())
    csvpath=folder/(tag+'.csv')
    with csvpath.open('w',encoding='utf-8-sig',newline='') as stream:
        if records:
            table=csv.DictWriter(stream,fieldnames=records[0])
            table.writeheader()
            table.writerows(records)
    partial=not done or not (campaign/'results.json').exists()
    info=dict(campaign=key,revision=version,partial=partial,rows=n,contacts=count,
        sampled=sum(h['grouped'] for h in records),observations=len(records),csv_sha256=sha(csvpath),
        near_stop=sum(h['near_zero_observations_1s']>0 for h in records),
        unresolved=errors)
    write(folder/(tag+'.json'),info)
    print(csvpath)
    print(json.dumps(info,ensure_ascii=True))

if __name__=='__main__':
    args=argparse.ArgumentParser()
    args.add_argument('campaign')
    analyze(args.parse_args().campaign)
