"""Fornax facade, adjoining lots, footways and threshold at Wekslarska 9."""
import json
import math
from pathlib import Path
import sys

AXES=((3.107,6.016,8.615,.934,10.969),(1.66,4.11,6.76,9.21,11.02))
STOPS=((5.585773,5.710247),(5.55928,5.6965),(5.533497,5.677462),
       (5.655901,5.611453),(5.662845,5.610117),(5.670414,5.611173))
LABELS=[(word,x,8.862,z,w,h) for word,x,w,h in (
    ('FORNAX',5.038,1.40412,.26403),('PIZZA',6.976,.94241,.25659)) for z in (.291,.346,.367)]
LABELS += [('ITALIAN',4.736,8.619,.274,.31645,.06253),('CUISINE',5.412,8.619,.274,.32724,.06434)]
ENTRY=[344.68137,-78.58265,7.02356,2.70087]

STOPS+=((5.607567,5.545572),(5.606303,5.550297),(5.610776,5.557581),
        (5.72329,5.647816),(5.721154,5.655538),(5.718387,5.663652),
        (5.629657,5.598659),(5.603557,5.56886),(5.572145,5.536002))
COUNTS=[123]*3+[17]*9+[97]*3
LABELS=[('11',.632,8.681,.346,.13296,.10853),('9',.955,8.681,.346,.07336,.11168)]+LABELS
DOORS={1:(ENTRY,(5.67149,5.64945,5.63048)),
       3:([349.55441,-80.02493,6.887526,2.550949],(5.60938,5.60409,5.58948)),
       4:([339.93204,-77.17698,6.943433,2.439135],(5.72260,5.71891,5.69772))}
REAR=[(k,i,x,10.351 if k else 7.379,1.112 if k else 1.134,2.495 if k else 1.969)
      for i,x in enumerate((1.863,5.619,7.931)) for k in (0,1)]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'D9A4':22}]:raise ValueError('roof')
    (bays,labels),=data('TW_W9 ')
    if len(labels)!=len(LABELS):raise ValueError('missing lettering')
    for item,spec in zip(labels,LABELS):
        if item[0]!=spec[0] or not math.dist(item[1:],spec[1:])<.002:raise ValueError('sign')
    required={(k,i):x for k,xs in enumerate(AXES) for i,x in enumerate(xs)}
    for k,i,x,y,w,h,door in bays:
        if required.pop((k,i),None)!=x or door!=(not k and i in DOORS):raise ValueError('opening')
        ref=(11.102,1.069,1.951) if k else ((7.02356,1.168,2.70087) if door else (7.4115,1.415,1.925))
        if door and i!=1:ref=(DOORS[i][0][2],1.177,DOORS[i][0][3])
        if not math.dist((y,w,h),ref)<.001:raise ValueError('dimensions')
    if required:raise ValueError('missing openings')
    (bracket,gap,planters),=data('TW_W9_CLEAR ')
    if not (.09<bracket<.13 and .015<gap<.05 and 0<=planters<.001):
        raise ValueError('balcony support or shutters')
    rear,=data('TW_W9_REAR ')
    if len(rear)!=6 or any(not math.dist(a,b)<.001 for a,b in zip(rear,REAR)):
        raise ValueError('rear openings')
    for row in data('TW660 bay '):
        if row[0]=='D9A4' and (row[1] not in (2,7) or row[1]==7 and row[4]):raise ValueError('party wall or rear entrance')
    edges=[r for r in data('TW660 door paving ') if r[0]=='D9A4']
    paths=[v for v in data('TW660 access path ') if v[0]=='D9A4']
    if len(edges)!=3 or len(paths)!=3:raise ValueError('door count')
    for i,(entry,heights) in DOORS.items():
        edge,=[r for r in edges if r[1:3]==[2,i]]
        if len(edge[4])!=5 or not all(
                t and abs(t[0])<.007 and t[1]>.99 and t[3]==[] and 0<=t[2]<len(edge[3]) for t in edge[4]):
            raise ValueError('threshold')
        path,=[v for v in paths if math.dist(v[1:5],entry)<.001]
        if len(path[-1])!=3:raise ValueError('approach')
        for (height,node,miss,wall),ref in zip(path[-1],heights):
            if not (height is not None and abs(height-ref)<.004 and node and miss is not None
                    and 0<=miss<.002 and wall.endswith('/Lot_D9A4')):raise ValueError('paving')
    tracks,=data('TW_W9_FOOT ')
    if list(map(len,tracks))!=COUNTS or any(
            not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.006
            for t,(a,b) in zip(tracks,STOPS)):raise ValueError('routes')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.009:raise ValueError('step')
    return dict(front=len(bays),labels=len(labels),rear=len(rear),approaches=9,thresholds=15,
                capsules=sum(map(len,tracks)),max_step=round(step,6))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
