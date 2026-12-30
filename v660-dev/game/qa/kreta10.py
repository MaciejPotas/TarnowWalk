"""Cross-check Kreta 10 door positions, steps and attic vents."""
from pathlib import Path
import json
import sys

AXES=[[2.464,6.774,10.608],[2.19,6.21,8.398,11.891,14.206]]
STEPS={(0,0):2,(1,0):2,(1,1):1,(1,3):2}
VENTS=[[3.118,12.866],[10.579,12.866],[2.19,13.139]]+[
    [round(x+off,3),13.066] for x in AXES[1][1:] for off in (-.327,.327)]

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
    return dict(capsules=sum(len(v[3]) for v in lanes),max_lateral=round(max(checks),4),bays=len(bays),attic=len(vents),steps=len(rises),doors=len(samples),max_rise=round(max(rises),4))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
