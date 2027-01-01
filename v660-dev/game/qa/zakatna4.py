"""Zakątna 4. Retained alley entrance and two segments of sloping pavement."""
import json
import math

WINDOWS=[
    [4,1,0,315.861023,-49.426350,11.632,1.112,1.896],
    [4,0,2,315.861023,-49.426350,7.254,1.117,1.765],
    [4,1,1,318.400635,-50.193665,11.632,1.112,1.896],
    [4,0,1,318.400635,-50.193665,7.299,1.117,1.765],
    [4,1,2,320.926849,-50.956932,11.632,1.112,1.896],
    [4,0,0,320.908325,-50.951332,6.589,1.51,2.52],
    [3,1,0,323.382294,-51.701942,11.637,1.085,1.864],
    [3,0,0,323.410034,-51.710396,7.363,1.095,1.845]]
TRACKS=[(108,5.087328,5.395917),(108,5.055905,5.366576),(108,5.024509,5.338119),
        (18,5.294321,5.197629),(18,5.301721,5.214064),(18,5.305914,5.227287)]
GROUND=[5.322571,5.296417,5.266148]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'DCF1':6}]:raise ValueError('roof')
    bays=[v for v in data('TW660 bay ') if v[0]=='DCF1' and v[1] in (3,4)]
    if len(bays)!=8 or [v[1:4] for v in bays if v[4]]!=[[4,0,0]]:raise ValueError('rear openings')
    for s,k,i,*ref in WINDOWS:
        bay,=[v for v in bays if v[1:4]==[s,k,i]]
        if not math.dist(ref,bay[5:])<.001:raise ValueError('window geometry')
    edge,=[v for v in data('TW660 door paving ') if v[:3]==['DCF1',4,0]]
    if len(edge[4])!=5 or not all(p and abs(p[0])<.013 and p[1]>.99 and
            0<=p[2]<len(edge[3]) and not p[3] for p in edge[4]):raise ValueError('threshold')
    path,=[v for v in data('TW660 access path ') if v[0]=='DCF1' and v[2]>-60]
    if not math.dist(path[1:5],[320.908325,-50.951332,6.589,2.52])<.001:raise ValueError('entry')
    for (h,node,miss,wall),expected in zip(path[-1],GROUND,strict=True):
        if not (h and abs(h-expected)<.003 and node and miss is not None
                and 0<=miss<.002 and wall.endswith('/Lot_DCF1')):raise ValueError('approach')
    routes,=data('TW_Z4_FOOT ')
    for t,(count,a,b) in zip(routes,TRACKS,strict=True):
        if len(t)!=count or not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.004:
            raise ValueError('alley route')
    step=max(abs(a-b) for t in routes for a,b in zip(t,t[1:]))
    if step>.007:raise ValueError('paving')
    return dict(windows=len(bays)-1,doors=1,approaches=3,thresholds=5,capsules=sum(map(len,routes)),max_step=round(step,6))
