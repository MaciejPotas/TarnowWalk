"""Zakątna 6. Four upper axes, a balcony door and no public entrance beneath."""
import json
import math

WINDOWS=[[4,0,0,326.013336,-52.538975,7.199,1.113,1.826]]
for k in (1,2):
    for i,(x,z) in enumerate([(326.005737,-52.536453),(328.261719,-53.285301),
                              (330.567017,-54.050529),(332.815369,-54.796856)]):
        door=k==1 and i==2
        WINDOWS.append([4,k,i,x,z,10.288 if door else (10.566 if k==1 else 13.846),1.127,2.411 if door else 1.851])
TRACKS=[(104,5.395289,5.590755),(104,5.369501,5.574617),(104,5.334748,5.546746),
        (52,5.544602,5.598491),(52,5.521305,5.584236)]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'DCF0':14}]:raise ValueError('roof')
    bays=[v for v in data('TW660 bay ') if v[0]=='DCF0' and v[1]==4]
    if len(bays)!=9 or any(v[4] for v in bays):raise ValueError('rear openings')
    for s,k,i,*ref in WINDOWS:
        bay,=[v for v in bays if v[1:4]==[s,k,i]]
        if not math.dist(ref,bay[5:])<.001:raise ValueError('window geometry')
    if any(v[0]=='DCF0' and v[2]>-60 for v in data('TW660 access path ')):
        raise ValueError('phantom rear entry')
    routes,=data('TW_Z6_FOOT ')
    for t,(count,a,b) in zip(routes,TRACKS,strict=True):
        if len(t)!=count or not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.004:
            raise ValueError('alley route')
    step=max(abs(a-b) for t in routes for a,b in zip(t,t[1:]))
    if step>.005:raise ValueError('paving')
    return dict(windows=len(bays),capsules=sum(map(len,routes)),max_step=round(step,6))
