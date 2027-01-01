"""Wekslarska 13 street entrance and display checks."""
import math
import sys
import json
from pathlib import Path

BAYS=[[0,0,1.34,6.398965,.96,2.20807,True],[1,0,1.42,10.382,1.044,1.632,False],
      [0,1,3.68,6.991,1.49,1.572,False],[1,1,3.75,10.382,1.044,1.632,False],
      [0,2,5.87,6.991,1.53,1.572,False],[1,2,5.95,10.382,1.044,1.632,False],
      [0,3,8.26,6.504822,1.25,1.996356,True],[1,3,8.13,10.382,1.044,1.632,False]]
LABELS=[["13",1.97,7.629,.311,.15106,.109458],["odzież włoska",4.702,8.311,.392,1.341816,.156646],
        ["Mon imag'e",4.971,8.093,.393,.787148,.1425]]
DOORS={0:([363.446472,-84.165085,6.398965,2.20807],(5.293267,5.288012,5.261419)),
       3:([356.818115,-82.177307,6.504822,1.996356],(5.505436,5.501909,5.474662))}
COUNTS=[98]*3+[17]*6
STOPS=[(5.206566,5.510271),(5.18778,5.499391),(5.168337,5.474984),
       (5.279269,5.204991),(5.291303,5.218474),(5.302708,5.232779),
       (5.499881,5.429989),(5.504052,5.435048),(5.508224,5.442064)]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'DC38':4}]:raise ValueError('roof')
    fits,=data('TW_W13_FIT ')
    if len(fits)!=4 or not all(abs(seat)<.0001 and .015<gap<.019 for seat,gap in fits):
        raise ValueError('window dressing')
    (bays,labels),=data('TW_W13 ')
    if len(bays)!=8 or len(labels)!=3:raise ValueError('missing facade')
    for b,a in zip(bays,BAYS):
        if b[:2]!=a[:2] or b[-1]!=a[-1] or not math.dist(b[2:-1],a[2:-1])<.001:
            raise ValueError('bay')
    for item,spec in zip(labels,LABELS):
        if item[0]!=spec[0] or not math.dist(item[1:],spec[1:])<.002:raise ValueError('sign')
    for row in data('TW660 bay '):
        if row[:2]==['DC37',2] or row[0]=='DC38' and row[1] in (1,3):
            raise ValueError('party wall')
    edges=[r for r in data('TW660 door paving ') if r[:2]==['DC38',2]]
    paths=[v for v in data('TW660 access path ') if v[0]=='DC38' and v[2]<-81.]
    if len(edges)!=2 or len(paths)!=2:raise ValueError('street entrances')
    for i,(entry,heights) in DOORS.items():
        edge,=[r for r in edges if r[2]==i]
        if len(edge[4])!=5 or not all(
                t and abs(t[0])<.008 and t[1]>.99 and t[3]==[] and 0<=t[2]<len(edge[3]) for t in edge[4]):
            raise ValueError('threshold')
        path,=[v for v in paths if math.dist(v[1:5],entry)<.001]
        if len(path[-1])!=3:raise ValueError('approach')
        for (height,node,miss,wall),ref in zip(path[-1],heights):
            if not (height is not None and abs(height-ref)<.004 and node and miss is not None
                    and 0<=miss<.002 and wall.endswith('/Lot_DC38')):raise ValueError('paving')
    tracks,=data('TW_W13_FOOT ')
    if list(map(len,tracks))!=COUNTS or any(
            not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.006
            for t,(a,b) in zip(tracks,STOPS)):raise ValueError('routes')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.009:raise ValueError('step')
    return dict(front=8,labels=len(labels),approaches=6,thresholds=10,
                capsules=sum(map(len,tracks)),max_step=round(step,6))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
