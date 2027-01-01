"""Wekslarska 5. The rightmost bay is on the second survey segment."""
import json
import math

STOPS=[(5.800444,5.802788),(5.777992,5.794284),(5.751697,5.782539),
       (5.821668,5.788717),(5.823472,5.791932),(5.821873,5.791636)]
COUNTS=[116]*3+[17]*3
AXES=[(328.052246,-73.753738),(325.135284,-72.86274),(322.696533,-72.117805),(320.908081,-71.571526)]
LEVELS=[(7.623,1.077,1.746),(10.802,1.103,1.957),(13.881,1.103,1.791)]
DOOR=[7.185,1.374,2.68]
GROUND=[5.841117,5.822,5.804868]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'DCF0':14}]:raise ValueError('roof')
    bays=[v for v in data('TW660 bay ') if v[0]=='DCF0']
    if any(v[1] in (1,3,5,6) for v in bays):raise ValueError('shared wall')
    front=[v for v in bays if v[1] in (0,7)]
    if len(front)!=12:raise ValueError('front')
    for i,axis in enumerate(AXES):
        for k,level in enumerate(LEVELS):
            entry=k==0 and i==1
            bay,=[v for v in front if v[1:5]==[7 if i==3 else 0,k,i,entry]]
            if not math.dist(bay[5:],[*axis,*(DOOR if entry else level)])<.001:raise ValueError('bay')
    edge,=[v for v in data('TW660 door paving ') if v[0]=='DCF0' and v[1] in (0,7)]
    if edge[1:3]!=[0,1] or len(edge[4])!=5 or not all(p and abs(p[0])<.009 and p[1]>.99 and
            0<=p[2]<len(edge[3]) and not p[3] for p in edge[4]):raise ValueError('threshold')
    path,=[v for v in data('TW660 access path ') if v[0]=='DCF0' and v[2]<-70.]
    if not math.dist(path[1:5],[*AXES[1],DOOR[0],DOOR[2]])<.001 or len(path[-1])!=3:raise ValueError('path')
    for (height,node,miss,wall),expected in zip(path[-1],GROUND):
        if not (height is not None and abs(height-expected)<.004 and node and miss is not None
                and 0<=miss<.002 and wall.endswith('/Lot_DCF0')):raise ValueError('landing')
    tracks,=data('TW_W5_FOOT ')
    if list(map(len,tracks))!=COUNTS or any(not all(map(math.isfinite,t)) or
            abs(t[0]-a)+abs(t[-1]-b)>.006 for t,(a,b) in zip(tracks,STOPS)):raise ValueError('route')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.009:raise ValueError('step')
    return dict(front=12,approaches=3,thresholds=5,capsules=sum(COUNTS),max_step=round(step,6))
