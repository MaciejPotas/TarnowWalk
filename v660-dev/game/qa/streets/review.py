"""Verify trace integrity offline. This is a developer check, not visual acceptance."""
import argparse,collections,csv,json,math,hashlib,zipfile
from pathlib import Path
from evidence import snapshot,src,base,sha,write,rows
from passages import linked
arg=argparse.ArgumentParser()
arg.add_argument('--run',help='Inspect only this relative run ID (e.g. 10/bin/0123456789abcd).')
arg.add_argument('--reverse',action='store_true',help='Use reverse traces when no single run was requested.')
arg.add_argument('--revision',help='Limit results to a single runtime revision and current pilot.')
opts=arg.parse_args()
state=snapshot(opts.run)
network=src/'v660'/'ways.json'
ways=json.loads(network.read_bytes())
network_hash=sha(network)
modes={'walk':0,'car':1,'board':2}
motor={'residential','service','tertiary','living_street','unclassified'}
expected={(k,m) for k,(n,kind,line,surf) in ways.items() for m in modes if m!='car' or kind in motor}
direction='reverse' if opts.reverse else 'forward'
latest=[r for r in state['routes'] if r['direction']==direction]
output=base
if opts.revision:
    selected={}
    for run in state['runs']:
        if run['kind']!='routes' or run['revision']!=opts.revision or not run['current_test'] or run['direction']!=direction:continue
        for row in rows(base/run['run']/'routes.jsonl'):
            selected[(row['id'],row['mode'])]={**row,**{k:run[k] for k in ('revision','current','current_test','direction','engine','run')}}
    if not selected:raise SystemExit('No matching revision')
    latest=list(selected.values())
    output=base/opts.revision/direction
    output.mkdir(parents=True,exist_ok=True)
elif opts.reverse:
    output=base/'reverse'
    output.mkdir(parents=True,exist_ok=True)
if opts.run:
    run=next(r for r in state['runs'] if r['run']==opts.run)
    # A network edit cannot be silently used to score an older trace.
    # An explicit archival review loads the matching frozen way geometry.
    archive=base/run['run']/'source.zip'
    if archive.is_file():
        source=json.loads(archive.with_name('source.json').read_bytes())
        if sha(archive)!=source['source_zip_sha256']:raise SystemExit('Archive hash failed')
        with zipfile.ZipFile(archive) as z:blob=z.read('v660/ways.json')
        network_hash=hashlib.sha256(blob).hexdigest()
        if network_hash!=json.loads(archive.with_name('manifest.json').read_bytes())['files']['v660/ways.json']:raise SystemExit('Archive network hash failed')
        ways=json.loads(blob)
    if run['kind']=='passages':
        ways=linked(ways)
    elif run['kind'] not in ('routes','paired'):raise SystemExit('Not a street trace run')
    expected={(k,m) for k,(n,kind,line,surf) in ways.items() for m in modes if m!='car' or kind in motor}
    output=base/run['run']
    latest=[{**r,**{k:run[k] for k in ('revision','current','current_test','direction','engine','run')}} for r in rows(output/'routes.jsonl')]
    if archive.is_file():
        from paired import directions,exact_order,prefix
        if run['engine']!='complete':raise SystemExit('Incomplete archived run')
        stored=json.loads((output/'manifest.json').read_bytes())
        with zipfile.ZipFile(archive) as z:
            tasks=z.read('v660/pilot.json')
            if tasks!=(output/'pilot.json').read_bytes() or z.read('v660/probe.gd')!=(output/'pilot.gd').read_bytes():
                raise SystemExit('Archived pilot or route list differs')
        if sha(output/'pilot.gd')[:16]!=run['test_revision']:raise SystemExit('Pilot mismatch')
        if run['kind']=='paired':
            expected=directions(latest,stored,json.loads(tasks),ways,expected)
        else:
            exact_order(latest,stored,json.loads(tasks))
        origin=output/'prefix_source.json'
        if origin.exists():
            info=json.loads(origin.read_bytes())
            prev=(base/info['run']).resolve()
            if not prev.is_relative_to(base.resolve()):raise ValueError('Invalid prefix origin')
            old=json.loads((prev/'source.json').read_bytes())
            if (sha(prev/'source.zip')!=old['source_zip_sha256'] or source['revision']!=old['revision']
                    or source['executable_sha256']!=old['executable_sha256'] or sha(output/'pilot.gd')!=info['driver']
                    or len(latest)!=info['cases'] or stored['direction']!=json.loads((prev/'manifest.json').read_bytes())['direction']):
                raise ValueError('Different starting conditions')
            with zipfile.ZipFile(prev/'source.zip') as a,zipfile.ZipFile(archive) as b:
                prefix(json.loads(tasks),json.loads(a.read('v660/pilot.json')),info['through'])
                if (hashlib.sha256(a.read('v660/probe.gd')).hexdigest()[:16]!=info['original_pilot']
                        or sorted(a.namelist())!=sorted(b.namelist())
                        or any(a.read(k)!=b.read(k) for k in set(a.namelist())-{'v660/probe.gd','v660/pilot.json'})):
                    raise ValueError('Changed prefix sources')
    elif run['kind']=='paired' or (output/'prefix_source.json').exists():
        raise SystemExit('Missing archived run')
def position_on_map(line,offset):
    for (x,y),(xx,yy) in zip(line,line[1:]):
        length=math.hypot(xx-x,yy-y)
        if length>0 and offset<=length:
            ratio=offset/length
            return x+ratio*(xx-x),y+ratio*(yy-y)
        offset-=length
    return line[-1]
def verify_bumper(result,key,line,reverse,expect):
    from dropoff import stop_for
    info=stop_for(key,line[::-1] if reverse else line,'car',reverse)
    expect(bool(info) and result.get('marker')==info,'unknown stop or source changed')
    if not info or not result.get('verified'):return False
    target=info['map_position']
    origin=result['center']
    axis=result['axis']
    side=[-axis[1],axis[0]]
    if 'rest_samples' in result:
        stable=result['rest_samples']
        expect(len(stable)==result['rest_frames'] and len(stable)>=15,'stop sample count')
        for index,(tick,x,y,z,speed,grounded,contacts,gap) in enumerate(stable):
            expect(tick==stable[0][0]+index and math.dist([x,z],origin)<.025 and math.isfinite(y),'stop continuity')
            expect(abs(speed)<.04 and grounded and contacts==0 and gap>.01,'body moved through stop')
    if info['owner']=='Kladka':
        expect(key=='P3' and info['bridge']=='P8' and result['owner'].split('/')[-1]=='Kladka','unknown bridge')
        expect(math.dist(result['rails_x'],[445.1515,447.1885])<.01 and abs(result['deck_y']+9.579)<.01,'deck or rails')
        delta=[p-q for p,q in zip(target,origin)]
        expect(abs(math.hypot(*axis)-1)<.001 and math.dist(result['half_size'],[.770,1.625])<.001,'vehicle geometry')
        forward=delta[0]*axis[0]+delta[1]*axis[1]-1.625
        margin=target[1]-origin[1]-axis[1]*1.625-abs(axis[0])*.770
        expect(.05<forward<.39 and abs(forward-result['bumper_delta_m'])<.001 and abs(delta[1]*axis[0]-delta[0]*axis[1])<.12,'stop alignment')
        expect(margin>.01 and abs(margin-result['clearance_m'])<.001 and abs(math.dist(origin,target)-result['center_gap_m'])<.001,'vehicle over crossing')
        expect(not result['overlap'] and not result['collisions'] and abs(result['speed'])<.04 and result['grounded'],'unsafe stop')
        if not reverse:expect(result.get('rest_frames',0)>=15,'unstable stop')
        return True
    normal=result['normal']
    q=result['wall']
    half=result['half_size']
    def dot(u,v):return sum(x*y for x,y in zip(u,v))
    def diff(u,v):return [x-y for x,y in zip(u,v)]
    delta=diff(target,origin)
    expect(abs(math.hypot(*axis)-1)<.001 and abs(math.hypot(*normal)-1)<.001,'directions')
    expect(result['owner'].split('/')[-1]==info['owner'] and math.dist(q,target)<.12,'wall identity or offset')
    expect(math.dist(half,[.770,1.625])<.001,'vehicle dimensions')
    expect(abs(dot(delta,side))<half[0]-.08 and abs(dot(delta,axis)-half[1])<.39,'bumper alignment')
    gap=dot(diff(origin,q),normal)-abs(dot(axis,normal))*half[1]-abs(dot(side,normal))*half[0]
    expect(.012<gap<.32 and abs(gap-result['clearance_m'])<.001,'wall clearance')
    expect(abs(math.dist(origin,target)-result['center_gap_m'])<.001,'stop centre')
    expect(not result['overlap'] and not result['collisions'] and abs(result['speed'])<.04 and result['grounded'],'unsafe stop')
    if not reverse:expect(result.get('rest_frames',0)>=15,'unstable stop')
    return True
manifest={}
issues=[]
summary=[]
for case in latest:
    key=case.get('paired_way',case['id'])
    mode=case['mode']
    folder=base/case['run']
    if folder not in manifest:
        manifest[folder]=json.loads((folder/'manifest.json').read_bytes())
    problem=[]
    def expect(ok,reason):
        if not ok and reason not in problem:problem.append(reason)
    expect(case['status']=='PASS',case['issue'] or 'engine rejection')
    expect(case['engine']=='complete',case['engine'])
    expect(manifest[folder]['files']['v660/ways.json']==network_hash,'way revision changed')
    expect((case['id'],mode) in expected,'unlisted mode')
    expect(case.get('quality')==2,'quality')
    trace=folder/case['trace']
    samples=rows(trace)
    expect(len(samples)==case['ticks']//10+1,'trace length')
    # Frames, poses and odometer come from the same world body.
    line=ways[key][2] if key in ways else []
    if case['direction']=='reverse':line=line[::-1]
    bumper=case.get('bumper',{})
    reverse=case['direction']=='reverse'
    special=False
    if bumper:
        expect(mode=='car' and bool(line),'unexpected stop')
        special=bool(mode=='car' and line and verify_bumper(bumper,key,line,reverse,expect))
        expect(special,'unverified stop')
        if special:
            sample=samples[0 if reverse else -1]['position']
            expect(math.dist([sample[0],sample[2]],bumper['center'])<.02,'stop trace')
            expect(case['distance_m']>=.95*case['length_m'],'short service approach')
    distance=0.
    previous=None
    for i,rec in enumerate(samples):
        expect(rec['tick']==10*i,'missing sample')
        expect(rec['mode']==modes[mode],'mode change')
        expect(rec['recoveries']==0,'recovery')
        p=rec['position']
        expect(len(p)==3 and all(math.isfinite(x) for x in p) and p[1]>=-28,'outside terrain')
        expect(rec['lateral_m']<=3.1,'off route')
        if line:
            xy=(p[0],p[2])
            at=position_on_map(line,rec['offset_m'])
            expect(abs(math.dist(xy,at)-rec['lateral_m'])<.055,'projection')
            if not i and not (special and reverse):expect(math.dist(xy,line[0])<1.46,'start')
        if previous is not None:
            step=math.dist((previous[0],previous[2]),(p[0],p[2]))
            distance+=step
            expect(step<{'walk':1.32,'board':2.10,'car':4.20}[mode],'sample discontinuity')
        previous=p
    if key in ways:
        length=sum(math.dist(a,b) for a,b in zip(line,line[1:]))
        expect(abs(length-case['length_m'])<max(.04,length*.001),'map length')
        expect(case['distance_m']>=.9*length,'short traversal')
        expect(case['furthest_m']>=.9*length,'short progress')
        expect(distance<=case['distance_m']+.04,'odometer')
        end=line[-1]
        if not (special and not reverse):expect(math.dist(case['end'],end)<1.31,'endpoint')
        if case.get('terminal_contact'):
            expect(math.dist(case['end'],end)<(.319 if mode=='walk' else .274),'door contact')
    result=dict(stop='bumper' if special else 'center',center_gap_m=bumper.get('center_gap_m',''),wall_clearance_m=bumper.get('clearance_m',''),mapped_m=case['length_m'],travelled_m=case['distance_m'],sampled_m=distance,max_lateral_m=case['max_lateral_m'],id=key,mode=mode,direction=case['direction'],run=case['run'],revision=case['revision'],
                current=case['current'],current_test=case['current_test'],ticks=case['ticks'],samples=len(samples),
                trace_sha256=sha(trace) if trace.is_file() else '',reason=', '.join(problem))
    if 'paired_way' in case:result['id']=case['id']
    summary.append(result)
    if problem:issues.append(result)
complete={(r['id'],r['mode']) for r in summary if not r['reason']}
meta=dict(runtime=run['revision'] if opts.run else state['revision'],pilot=run['test_revision'] if opts.run else state['test_revision'],scope='selected' if opts.run else direction,
          passed_metres=round(sum(r['travelled_m'] for r in summary if not r['reason']),1),samples=sum(r['samples'] for r in summary),
          by_mode=dict(collections.Counter(r['mode'] for r in summary if not r['reason'])),
          checks=len(summary),passed=len(complete),failed=len(issues),expected=len(expected),unseen=len(expected-{(r['id'],r['mode']) for r in summary}),
          current_passed=sum(r['current'] and r['current_test'] and not r['reason'] for r in summary),revisions=dict(collections.Counter(r['revision'] for r in summary)))
print(meta)
write(output/'trace_review.json',{**meta,'issues':issues})
if summary:
    with (output/'trace_review.csv').open('w',newline='',encoding='utf-8-sig') as file:
        csvout=csv.DictWriter(file,fieldnames=summary[0].keys())
        csvout.writeheader()
        csvout.writerows(summary)
raise SystemExit(int(bool(issues) or not opts.run and meta['current_passed']!=len(expected)))
