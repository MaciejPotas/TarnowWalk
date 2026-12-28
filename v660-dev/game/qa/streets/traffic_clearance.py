"""Broad-phase check on the primary 6.4.1 traffic centreline.
Separate from the live encounter tests and road traversal.
"""
import argparse, ast, json, math
from pathlib import Path
from evidence import src,base,sha,write

def project(v,n):return sum(c*d for c,d in zip(v,n))
def right(n):return (-n[1],n[0])
def unit(a,b):
    d=math.dist(a,b)
    return ((b[0]-a[0])/d,(b[1]-a[1])/d)
def radius(heading,hw,hl,n):
    return abs(project(n,heading))*hl+abs(project(n,right(heading)))*hw

def check(road,park,profiles):
    stations=[(p[0],p[2]) for p in road['stations']]
    results=[]
    for i,(x,y,z,phi,model) in enumerate(park):
        dims=profiles[model]
        orientation=(-math.sin(phi),-math.cos(phi))
        best=float('inf')
        for k,pos in enumerate(stations):
            direction=unit(stations[max(0,k-1)],stations[min(k+1,len(stations)-1)])
            offset=(x-pos[0],z-pos[1])
            gap=max(abs(project(offset,n))-radius(orientation,dims[0]/2,dims[2]/2,n)
                    -radius(direction,road['half_width'],road['half_length'],n)
                    for n in (direction,right(direction),orientation,right(orientation)))
            if gap<best:best=gap;near=pos
        results.append(dict(index=i,model=model,center=[x,z],nearest=near,clearance_m=round(best,4),
                            measured='outside corridor' if best>10 else 'primary corridor',
                            status='PASS' if best>0 else 'CONFLICT'))
    return results

if __name__=='__main__':
    arg=argparse.ArgumentParser()
    arg.add_argument('--road',type=Path,default=src.parent/'base_src'/'citylife'/'road641.json')
    arg.add_argument('--network',type=Path,help='actors.jsonl from clearance.py --actors, all live splines')
    args=arg.parse_args()
    start=src/'v660'/'start.gd'
    models=src/'v660'/'models.gd'
    fleet=ast.literal_eval(start.read_text(encoding='utf-8').split('const PARK=')[1].split('\nvar ')[0].strip())
    profiles=[]
    for line in models.read_text(encoding='utf-8').split('const PROFILES = [')[1].splitlines():
        if line.startswith(']'):break
        if line.strip().startswith('['):profiles.append(ast.literal_eval(line.strip().rstrip(',')))
    if args.network:
        path=args.network
        source=json.loads(path.with_name('manifest.json').read_bytes())
        if source['files']['v660/start.gd']!=sha(start) or source['files']['v660/models.gd']!=sha(models):
            raise SystemExit('Fleet changed since instrumented traffic profile')
        roads=[r for r in map(json.loads,path.read_bytes().splitlines()) if 'controller' in r]
        if len(roads)!=4:raise SystemExit('Missing native CityLife road splines')
        issues=[]
        entries=[]
        for i,road in enumerate(roads):
            if len(road['stations'])<2:raise SystemExit('Empty traffic route')
            result=check(road,fleet,profiles)
            for record in result:
                if record['status']!='PASS':issues.append([i,record['index'],record['clearance_m']])
                gap=record['clearance_m']
                record['passing_space']=('collision' if gap<=0. else 'yield' if gap<2.36 else 'clear')
                if gap<10:print(i,record['index'],gap,record['passing_space'])
            entries.append(dict(controller=road['controller'],samples=len(road['stations']),records=result))
        write(path.with_name('parking_traffic.json'),dict(revision=source['revision'],measurements=sha(path),
                widths=[road['half_width'],road['half_length']],results=entries,issues=issues))
        raise SystemExit(int(bool(issues)))
    result=check(json.loads(args.road.read_bytes()),fleet,profiles)
    write(base/'parking_traffic.json',dict(road=sha(args.road),start=sha(start),models=sha(models),results=result))
    for sample in result:print(sample['index'],sample['clearance_m'],sample['measured'],sample['status'])
    raise SystemExit(int(any(r['status']!='PASS' for r in result)))
