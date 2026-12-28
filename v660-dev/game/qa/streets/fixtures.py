"""Cross-check transformed road fixtures in the rendered geometry and physics.
Run after clearance.py --site -22 -.75 15 16 --site 10 .25 -2 11 .
No broadphase traffic checks substitute for the live movement tests.
"""
from pathlib import Path
import math,json,argparse
from evidence import src,base,sha,write

def verify(paths):
    data=[]
    for p in paths:
        for line in p.read_bytes().splitlines():
            if b'"triangles"' not in line:continue
            row=json.loads(line)
            if 'physics' in row:surface='collision'
            elif 'Benches planters and lanterns' in row['mesh'] and row['mat'] in ('iron','brass'):surface=row['mat']
            elif 'TW_BinPedestal' in row['mesh']:surface='pedestal'
            elif 'Krakowska_Metalwork' in row['mesh']:surface='fittings'
            elif 'TW_Sobieski_Stonework' in row['mesh']:surface='ribs'
            else:continue
            for tri in row['triangles']:
                for k in (0,3,6):data.append((surface,tuple(tri[k:k+3])))
    # Exterior edge of the bevel on the physical granite kerb mesh, measured
    # directly from site captures, with heights at the east and west ends.
    edges=[((-36.747,-1.092,24.143),(2.082,.037,2.922)),((2.082,.037,2.922),(44.325,1.194,-17.489))]
    road=src.parent/'base_src'/'citylife'/'road641.json'
    traffic=json.loads(road.read_bytes())
    pts=[(x,z) for x,y,z,*_ in traffic['stations']]
    records=[]
    for n in range(14):
        litter=n==13
        ox,oz=(17.162,-5.751) if litter else (-38+4.7*n,22.08-2.2795*n)
        (x,h,z),(X,H,Z)=edges[int(n>=9)]
        distance=math.hypot(X-x,Z-z)
        tx,tz=(X-x)/distance,(Z-z)/distance
        u=((ox-x)*tx+(oz-z)*tz)/distance
        margin=.39 if litter else .31
        target=(x+(X-x)*u-tz*margin,z+(Z-z)*u+tx*margin)
        expected=h+(H-h)*u-.01
        radius=.29 if litter else .12
        def around(p):return [(key,(a,b,c)) for key,(a,b,c) in data if math.dist((a,c),p)<radius]
        parts=around(target)
        mismatches=[]
        bounds={}
        for surface in ['collision','iron','brass','fittings']+(['pedestal','ribs'] if litter else []):
            hits=[xyz for key,xyz in parts if key==surface]
            if not hits:mismatches.append('Missing '+surface);continue
            lo,hi=list(map(min,zip(*hits))),list(map(max,zip(*hits)))
            center=((lo[0]+hi[0])/2,(lo[2]+hi[2])/2)
            bounds[surface]=[lo,hi]
            if math.dist(center,target)>.011:mismatches.append(surface+' alignment')
            if surface in ('collision','iron') and (abs(lo[1]-expected)>.002 or abs(hi[1]-expected-(.637 if litter and surface=='iron' else .76 if litter else .78))>.002):
                mismatches.append(surface+' vertical')
            if surface=='fittings' and abs(hi[1]-expected-(.79 if litter else .804))>.002:
                mismatches.append(surface+' vertical')
        def distance_to_traffic(point):
            gap=float('inf')
            for pos,nextpos in zip(pts,pts[1:]):
                dx,dz=nextpos[0]-pos[0],nextpos[1]-pos[1]
                length=math.hypot(dx,dz)
                if length<.001:continue
                vx,vz=point[0]-pos[0],point[1]-pos[1]
                along=(vx*dx+vz*dz)/length
                lateral=abs((vx*dz-vz*dx)/length)
                gap=min(gap,math.hypot(max(0.,-along-traffic['half_length'],along-length-traffic['half_length']),max(0.,lateral-traffic['half_width'])))
            return gap-(.25 if litter else .109)
        old=around((ox,oz))
        if old:mismatches.append('Original vertices retained')
        gap=distance_to_traffic(target)
        if gap<.20:mismatches.append('Traffic encroachment')
        records.append(dict(kind='bin' if litter else 'post',index=n,source=[ox,oz],target=target,expected_y=expected,bounds=bounds,
                            traffic_m=gap,prior_traffic_m=distance_to_traffic((ox,oz)),original_hits=len(old),errors=mismatches))
    return dict(road=sha(road),results=records,status='FAIL' if any(r['errors'] for r in records) else 'PASS')

if __name__=='__main__':
    arg=argparse.ArgumentParser()
    arg.add_argument('folder',type=Path)
    folder=arg.parse_args().folder
    result=verify(list(folder.glob('site*.jsonl')))
    result['revision']=json.loads((folder/'manifest.json').read_bytes())['revision']
    write(folder/'fixtures.json',result)
    for r in result['results']:print(r['index'],r['kind'],round(r['traffic_m'],3),r['errors'])
    print(result['status'])
    raise SystemExit(int(result['status']!='PASS'))