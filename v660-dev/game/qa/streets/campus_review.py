"""Audit western supplementary tracks. Never replace the canonical campaign."""
import argparse,json,time,csv,math
from pathlib import Path
from campus import source,network,FOOT,ROADS
from evidence import sha,base,write

def report(opts):
    if not opts.frozen.isdecimal():raise ValueError('Expected campaign number')
    root=base/'campaigns'/opts.frozen
    lock=json.loads((root/'freeze.json').read_bytes())
    original=sha(root/'src'/'qa'/'streets'/'pilot.gd')
    ways=network({},True)
    result=base/'campus'/opts.frozen/str(time.time_ns())
    result.mkdir(parents=True)
    records={}
    tasks={(k,m,d) for k in ways for d in ('forward','reverse') for m in (['walk','board','car'] if k in ROADS else ['walk','board'])}
    for path in opts.runs:
        folder=(base/path).resolve(strict=True)
        if not folder.is_relative_to(base.resolve()):raise ValueError('Not a streets trial')
        def read(name):return json.loads((folder/name).read_bytes())
        if (folder/'source_campaign.txt').read_text(encoding='ascii')!=opts.frozen:raise ValueError('Frozen package differs')
        meta=read('manifest.json')
        issues=read('issues.json')
        src=read('source.json')
        if not src['source_zip_sha256']==sha(folder/'source.zip'):raise ValueError('Changed source bundle')
        if meta['revision']!=lock['revision'] or any(lock['files'].get(f)!=h for f,h in meta['files'].items()):
            raise ValueError('Different game sources at '+path)
        driver=sha(folder/'pilot.gd')
        if meta['test_revision']!=driver[:16]:raise ValueError('Driver mismatch')
        if not opts.allow_driver and not driver==original:raise ValueError('Use --allow-driver for supplemental steering changes')
        rows=list(map(json.loads,(folder/'routes.jsonl').read_bytes().splitlines()))
        pilot=read('pilot.json')
        if not len(rows)==len(pilot)==meta['expected'] or issues['errors']:raise ValueError('Incomplete run')
        for r,(k,name,mode,line,kind,terminal) in zip(rows,pilot):
            direction=meta['direction']
            key=(k,mode,direction)
            if key in records or key not in tasks:raise ValueError('Unexpected trial '+str(key))
            if (r['id'],r['mode'])!=(k,mode):raise ValueError('Trial order')
            shape=ways[k][2] if direction=='forward' else ways[k][2][::-1]
            if shape!=line or kind!=ways[k][1]:raise ValueError('OSM axis changed')
            trace=folder/r['trace']
            samples=list(map(json.loads,trace.read_bytes().splitlines())) if trace.exists() else []
            positions=[(v['position'][0],v['position'][2]) for v in samples]
            if any(not all(math.isfinite(f) for f in p) for p in positions):raise ValueError('Invalid position')
            dist=sum(math.dist(a,b) for a,b in zip(positions,positions[1:]))
            if r['status']=='PASS':
                if not samples or samples[0]['tick']!=0 or any(b['tick']-a['tick']>10 for a,b in zip(samples,samples[1:])):raise ValueError('Trace gap')
                if any(v['recoveries'] for v in samples):raise ValueError('Recovered on a test street')
            records[key]=dict(id=k,street=name,kind=kind,mode=mode,direction=direction,
                one_way_probe=k in ('1443037299','1524548541') and direction=='reverse' and mode=='car',
                outcome=r['status'],issue=r['issue'],samples=len(samples),ticks=r['ticks'],contacts=r['contacts'],
                distance=round(r['distance_m'],5),sampled_chords_m=round(dist,5),lateral=round(r['max_lateral_m'],5),
                gap_end=round(math.dist(r['end'],shape[-1]),5),driver=driver,original_driver=driver==original,
                trace=path+'/'+r['trace'],trace_sha=sha(trace) if trace.exists() else '',stats_sha=sha(folder/'routes.jsonl'))
    with (result/'checks.csv').open('w',encoding='utf-8-sig',newline='') as f:
        writer=csv.DictWriter(f,fieldnames=next(iter(records.values())).keys())
        writer.writeheader()
        writer.writerows(records[k] for k in sorted(records))
    same=all(r['original_driver'] for r in records.values())
    summary=dict(revision=lock['revision'],frozen=opts.frozen,source=source()[1],expected=len(tasks),checks=len(records),
        passed=sum(r['outcome']=='PASS' for r in records.values()),contacts=sum(r['contacts'] for r in records.values()),
        samples=sum(r['samples'] for r in records.values()),distance_m=sum(r['distance'] for r in records.values()),
        original_driver=same,checks_sha=sha(result/'checks.csv'),missing=sorted(tasks-records.keys()))
    write(result/'result.json',summary)
    print(result,summary['passed'],summary['checks'],summary['samples'],summary['contacts'],'driver unchanged',same)
    return int(summary['passed']!=summary['expected'])

if __name__=='__main__':
    a=argparse.ArgumentParser()
    a.add_argument('frozen')
    a.add_argument('runs',nargs='+')
    a.add_argument('--allow-driver',action='store_true')
    raise SystemExit(report(a.parse_args()))