"""Cross-check Kreta 10 door positions, steps and attic vents."""
from pathlib import Path
import json
import sys
import math

AXES=[[2.464,6.774,10.608],[2.19,6.21,8.398,11.891,14.206]]
STEPS={(0,0):2,(1,0):2,(1,1):1,(1,3):2}
VENTS=[[3.118,12.866],[10.579,12.866],[2.19,13.139]]+[
    [round(x+off,3),13.066] for x in AXES[1][1:] for off in (-.327,.327)]

WEST_AXES={
    7:((.691,2.15,4.118),(.721,2.456,4.174),(.456,1.112,2.129,2.785)),
    8:((1.89,4.013,6.598,10.115),)*2+((1.822,4.081,6.594,9.808,10.443),)}
WEST_TYPES={7:(('niche','door','niche'),('window',)*3,('vent',)*4),
            8:(('niche',)*4,('window','window','niche','niche'),('vent','vent','niche','vent','vent'))}

def check_west(log):
    def rows(prefix):
        for line in log.splitlines():
            if line.startswith(prefix):yield json.loads(line[len(prefix):])
    detail,=rows('TW_K10_WEST ')
    (pipe,clip),=rows('TW_K10_PIPE ')
    if not (.025<pipe<.04 and .022<clip<.04):raise ValueError('drain clearance')
    expected={(s,k,i):(x,WEST_TYPES[s][k][i]) for s,levels in WEST_AXES.items()
              for k,xs in enumerate(levels) for i,x in enumerate(xs)}
    actual={}
    for s,k,i,x,y,w,h,kind in detail:
        if expected.pop((s,k,i),None)!=(x,kind):raise ValueError('west axis')
        small=s==8 and i>=2
        dims=(6.18746,1.287,2.75108) if kind=='door' else (
            (13.043,.849 if kind=='niche' else .323,.454) if k==2 else (
            10.13 if k else (6.773 if small else 6.561),.761 if small else .965,.911 if small else 1.912))
        if not math.dist((y,w,h),dims)<.002:raise ValueError('west dimensions')
        if kind in ('door','window'):
            a,b,u,v=(350.77,-124.88,.68,5.25) if s==7 else (351.45,-119.63,9.12,8.75)
            t=x/math.hypot(u,v)
            actual[s,k,i]=[kind=='door',a+t*u,b+t*v,y,w,h]
    for row in rows('TW660 bay '):
        if row[0]!='DCF3' or row[1] not in (7,8):continue
        _,s,k,i,entry,*point=row
        ref=actual.pop((s,k,i),None)
        if not ref or entry!=ref[0] or not math.dist(point,ref[1:])<.002:raise ValueError('unexpected west opening')
    if actual or expected:raise ValueError('incomplete west elevation')
    edge,=[row for row in rows('TW660 door paving ') if row[0]=='DCF3' and row[1] in (7,8)]
    if edge[1:3]!=[7,1] or len(edge[4])!=5 or not all(
            t and abs(t[0])<.012 and t[1]>.99 and 0<=t[2]<len(edge[3]) and t[3]==[] for t in edge[4]):
        raise ValueError('alley threshold')
    path,=[row for row in rows('TW660 access path ') if row[0]=='DCF3' and
           math.dist(row[1:5],[351.04617,-122.74781,6.18746,2.75108])<.002]
    if len(path[-1])!=3 or not all(y is not None and abs(y-4.812)<.012 and node and miss is not None
            and 0<=miss<.002 and wall.endswith('/Lot_DCF3') for y,node,miss,wall in path[-1]):
        raise ValueError('alley approach')
    return len(detail)

def check(log):
    def one(name):
        item,=[json.loads(line[len(name):]) for line in log.splitlines() if line.startswith(name)]
        return item
    bays,steps,vents=one('TW_K10 ')
    samples=one('TW_K10_ACCESS ')
    keys={(s,k,i) for s,xs in enumerate(AXES) for k in (0,1) for i in range(len(xs))}
    if vents!=VENTS or len(bays)!=16 or len(steps)!=4 or len(samples)!=4:
        raise ValueError('elevations and attic')
    doors={}
    for s,k,i,door,x,y in bays:
        if (s,k,i) not in keys or x!=AXES[s][i] or door!=(k==0 and (s,i) in STEPS):
            raise ValueError('incorrect bay')
        keys.remove((s,k,i))
        if door:doors[s,i]=y
        elif y!=(10.386 if k else 6.036):raise ValueError('window height')
    if keys or set(doors)!=set(STEPS):raise ValueError('missing opening')
    rises=[]
    for step,probe in zip(steps,samples):
        s,i,x,start,top,n=step
        edge,bay,heights,miss=probe
        if (s,i)!=(edge,bay) or (s,i) not in doors or STEPS[s,i]!=n or x!=AXES[s][i]:
            raise ValueError('step location')
        if not (len(heights)==n+1 and 0<=miss<.002 and 3.8<start<4.7 and
                abs(heights[0]-start)<.025 and abs(heights[-1]-top)<.002 and
                abs((top+7.319)*.5-doors.pop((s,i)))<.001):
            raise ValueError('missing support')
        rises.extend(b-a for a,b in zip(heights,heights[1:]))
    if doors or not all(.121<rise<.177 for rise in rises):
        raise ValueError('uneven steps')
    lanes=one('TW_K10_LANES ')
    offsets={(s,i,t) for s,i in STEPS for t in (-.39,0.,.39)}
    checks=[]
    for s,i,t,points in lanes:
        if (s,i,t) not in offsets or len(points)!=STEPS[s,i]+1:
            raise ValueError('incomplete capsule path')
        offsets.remove((s,i,t))
        base=next(q[2] for q in samples if q[:2]==[s,i])
        if not (abs(base[0]-points[0])<.055 and all(abs(x-y)<.002 for x,y in zip(points[1:],base[1:]))):
            raise ValueError('lateral step position')
        checks.extend(y-x for x,y in zip(points,points[1:]))
    if offsets or not all(.098<r<.198 for r in checks):
        raise ValueError('unverified step clearance')
    return dict(west=check_west(log),capsules=sum(len(v[3]) for v in lanes),max_lateral=round(max(checks),4),bays=len(bays),attic=len(vents),steps=len(rises),doors=len(samples),max_rise=round(max(rises),4))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
