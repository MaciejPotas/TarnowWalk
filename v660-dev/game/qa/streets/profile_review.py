"""Assess static clearances measured in the production scene.
Each sample is a point observation, not an assertion that a whole sidewalk exists.
"""
import argparse, csv, json, math, sys
from pathlib import Path
from collections import defaultdict, Counter

def table(path,rows):
    if not rows:return
    with path.open('w',encoding='utf-8-sig',newline='') as stream:
        writer=csv.DictWriter(stream,fieldnames=rows[0].keys())
        writer.writeheader()
        writer.writerows(rows)

def site_grid(path):
    points={}
    meshes=[]
    for raw in path.read_bytes().splitlines():
        record=json.loads(raw)
        if 'q' in record:points[tuple(round(v,3) for v in record['q'])]=record['physical']
        elif 'mesh' in record:meshes.append(record)
    if not points or not meshes:return
    bins=defaultdict(list)
    for x,z in points:bins[math.floor(x),math.floor(z)].append((x,z))
    hits=defaultdict(list)
    for record in meshes:
        for x0,y0,z0,x1,y1,z1,x2,y2,z2 in record['triangles']:
            d=(z1-z2)*(x0-x2)+(x2-x1)*(z0-z2)
            if abs(d)<1e-8:continue
            xmin,xmax=min(x0,x1,x2)-.0001,max(x0,x1,x2)+.0001
            zmin,zmax=min(z0,z1,z2)-.0001,max(z0,z1,z2)+.0001
            bucket_count=(int(xmax-xmin)+2)*(int(zmax-zmin)+2)
            candidates=points if bucket_count>len(bins) else (p for i in range(math.floor(xmin),math.floor(xmax)+1)
                       for k in range(math.floor(zmin),math.floor(zmax)+1) for p in bins.get((i,k),()))
            for x,z in candidates:
                if x<xmin or x>xmax or z<zmin or z>zmax:continue
                a=((z1-z2)*(x-x2)+(x2-x1)*(z-z2))/d
                b=((z2-z0)*(x-x2)+(x0-x2)*(z-z2))/d
                c=1-a-b
                if min(a,b,c)<-1e-5:continue
                y=y0*a+y1*b+y2*c
                hits[x,z].append((round(y,3),record['mesh'],record['mat']))
    rows=[]
    for (x,z),floor in points.items():
        if not floor:continue
        for y,owner,material in sorted(set(hits[x,z])):
            rows.append(dict(x=x,z=z,physical=floor[0],source=floor[2],obstacle=floor[3],mesh_y=y,delta=round(y-floor[0],3),mesh=owner,material=material))
    table(path.with_suffix('.csv'),rows)
    print(path.name,len(points),'floor samples',len(rows),'mesh intersections')

def review(folder):
    config=json.loads((folder/'tasks.json').read_bytes())
    records={r['id']:r for r in map(json.loads,(folder/'profile.jsonl').read_bytes().splitlines())}
    if set(records)!=set(config['ways']):raise ValueError('incomplete set of ways')
    shared=defaultdict(set)
    samples={}
    rows=[]
    anomalies=[]
    junctions=[]
    for key,(name,kind,line,surf) in config['ways'].items():
        for point in line:shared[tuple(point)].add(key)
        record=records[key]
        sections=record['samples']
        step=record['length']/(len(sections)-1)
        if step>.901:raise ValueError('profile spacing')
        offsets=record['offsets']
        # A lateral measurement on a motor road is at least 2 m off-axis.
        # It may fall on a footpath, the verge or the edge of a carriageway.
        threshold=2 if len(offsets)>5 else .75
        counts=Counter()
        previous=None
        samples[key]=[]
        peak=0.
        for index,(x,z,lanes) in enumerate(sections):
            centre=lanes[0]
            options={d:y[0] for d,y in zip(offsets,lanes) if y and y[1]>=.78 and not y[3]}
            left=any(d<=-threshold for d in options)
            right=any(d>=threshold for d in options)
            counts['axis_floor']+=bool(centre)
            counts['axis_clear']+=0 in options
            counts['left_clear']+=left
            counts['right_clear']+=right
            counts['either']+=left or right
            counts['cross_section_clear']+=bool(options)
            problems=[]
            delta=None
            if not centre:problems.append('NO_AXIS_FLOOR')
            elif centre[3]:problems.append('AXIS_OBSTACLE')
            if not options:problems.append('NO_CLEAR_STANCE')
            if centre and previous:
                delta=abs(previous[0]-centre[0])
                peak=max(peak,delta)
                if delta>.30:
                    counts['axis_steps']+=1
                    problems.append('HEIGHT_CHANGE')
            if problems:
                anomalies.append(dict(id=key,street=name,x=x,z=z,offset_m=round(index*step,3),problem=','.join(problems),
                    center=centre[2] if centre else '',obstacle=centre[3] if centre else '',delta_m=round(delta,3) if delta is not None else '',
                    left=left,right=right))
            samples[key].append((x,z,centre,options))
            previous=centre
        fields=('axis_floor','axis_clear','left_clear','right_clear','either','cross_section_clear','axis_steps')
        rows.append(dict(id=key,street=name,type=kind,surface=surf,length_m=round(record['length'],3),spacing_m=round(step,3),
                         samples=len(sections),lateral_start_m=threshold,max_side_m=max(offsets),peak_change_m=round(peak,3),**{f:counts[f] for f in fields}))
    for (x,z),keys in shared.items():
        if len(keys)<2:continue
        supported=0
        clear=0
        elevation=[]
        for key in keys:
            point=min(samples[key],key=lambda p:math.hypot(p[0]-x,p[1]-z))
            supported+=bool(point[2])
            clear+=bool(point[3])
            if point[2]:elevation.append(point[2][0])
        junctions.append(dict(x=x,z=z,ways=' '.join(sorted(keys)),branches=len(keys),with_floor=supported,with_stance=clear,
                              height_range_m=round(max(elevation)-min(elevation),3) if elevation else ''))
    for site in folder.glob('site*.jsonl'):site_grid(site)
    if rows:
        table(folder/'summary.csv',rows)
        table(folder/'observations.csv',anomalies)
        table(folder/'junctions.csv',junctions)
        total=dict(ways=len(rows),measurements=sum(r['samples'] for r in rows),junctions=len(junctions),**{f:sum(r[f] for r in rows) for f in fields})
        total['junctions_with_stance']=sum(r['with_stance']==r['branches'] for r in junctions)
        (folder/'coverage.json').write_text(json.dumps(total,indent=2),encoding='utf-8')
        print(total)
if __name__=='__main__':review(Path(sys.argv[1]))
