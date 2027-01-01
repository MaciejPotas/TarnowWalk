"""Fornax facade, adjoining lots, footways and threshold at Wekslarska 9."""
import json
import math
from pathlib import Path
import sys

AXES=((3.107,6.016,8.615),(1.66,4.11,6.76,9.21,11.02))
STOPS=((5.585773,5.710247),(5.55928,5.6965),(5.533497,5.677462),
       (5.655901,5.611453),(5.662845,5.610117),(5.670414,5.611173))
LABELS=[(word,x,8.862,z,w,h) for word,x,w,h in (
    ('FORNAX',5.038,1.40412,.26403),('PIZZA',6.976,.94241,.25659)) for z in (.291,.346,.367)]
LABELS += [('ITALIAN',4.736,8.619,.274,.31645,.06253),('CUISINE',5.412,8.619,.274,.32724,.06434)]
ENTRY=[344.68137,-78.58265,7.02356,2.70087]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'D9A4':22}]:raise ValueError('roof')
    (bays,labels),=data('TW_W9 ')
    if len(labels)!=8:raise ValueError('missing lettering')
    for item,spec in zip(labels,LABELS):
        if item[0]!=spec[0] or not math.dist(item[1:],spec[1:])<.002:raise ValueError('sign')
    required={(k,i):x for k,xs in enumerate(AXES) for i,x in enumerate(xs)}
    for k,i,x,y,w,h,door in bays:
        if required.pop((k,i),None)!=x or door!=((k,i)==(0,1)):raise ValueError('opening')
        ref=(11.102,1.069,1.951) if k else ((7.02356,1.168,2.70087) if door else (7.4115,1.415,1.925))
        if not math.dist((y,w,h),ref)<.001:raise ValueError('dimensions')
    if required:raise ValueError('missing openings')
    for row in data('TW660 bay '):
        if row[0]=='D9A4' and row[1] not in (2,7):raise ValueError('party wall')
    edge,=[r for r in data('TW660 door paving ') if r[0]=='D9A4' and r[1]!=7]
    if edge[1:3]!=[2,1] or len(edge[4])!=5 or not all(
            t and abs(t[0])<.007 and t[1]>.99 and t[3]==[] and 0<=t[2]<len(edge[3]) for t in edge[4]):
        raise ValueError('threshold')
    path,=[v for v in data('TW660 access path ') if v[0]=='D9A4' and math.dist(v[1:5],ENTRY)<.001]
    if len(path[-1])!=3:raise ValueError('approach')
    for (height,node,miss,wall),ref in zip(path[-1],(5.67149,5.64945,5.63048)):
        if not (height is not None and abs(height-ref)<.004 and node and miss is not None
                and 0<=miss<.002 and wall.endswith('/Lot_D9A4')):raise ValueError('paving')
    tracks,=data('TW_W9_FOOT ')
    if list(map(len,tracks))!=[123]*3+[17]*3 or any(
            not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.006
            for t,(a,b) in zip(tracks,STOPS)):raise ValueError('routes')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.009:raise ValueError('step')
    return dict(front=len(bays),labels=len(labels),approaches=3,thresholds=5,
                capsules=sum(map(len,tracks)),max_step=round(step,6))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
