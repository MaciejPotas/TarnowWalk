"""Courtyard and wing at Zakatna 16, including access around the hedge."""
import math
import sys
import json
from pathlib import Path

DOORS={3:([370.6922,-72.026314,6.408869,2.411],(5.19906,5.186541,5.174564)),
       7:([380.880554,-69.732323,5.435618,2.385],(4.235595,4.207903,4.170131))}
ENDS={3:(5.240445,5.164937),7:(4.307435,4.177075)}
DECK=[12.0925,-.087,1.777]
GLASS=[7.628,9.49,2.042]
COUNTS=[95,95,48,48,48,91,91,95,95,95,17,17,17]
STOPS=[(5.271329,4.813738),(5.255274,4.788961),(5.204845,5.08605),
       (5.188241,5.067977),(5.170852,5.048158),(5.18042,4.545473),
       (5.166217,4.523099),(4.338995,3.34454),(4.315218,3.319366),
       (4.267781,3.290683),(4.231621,4.143279),(4.201992,4.109838),(4.176816,4.076157)]
BAYS=[]
for side,xs,ground in [(3,[1.592,3.669,6.526],[0.,6.537899,6.336386]),
                       (7,[1.394,4.528,7.281],[0.,5.379694,5.066878])]:
    for i,x in enumerate(xs):
        y,h=DOORS[side][0][2:] if not i else (ground[i],2.131)
        BAYS.append([side,0,i,x,y,1.284 if not i else 1.226,h,not i])
        BAYS.append([side,1,i,x,9.247 if side==3 else 8.946,1.249,1.927,False])
        balcony=side==3 and i==1
        y,w,h=(13.305,1.367,2.426) if balcony else (13.086 if side==3 else 12.948,1.243,1.846)
        BAYS.append([side,2,i,x,y,w,h,False])
        if side==3:BAYS.append([side,3,i,x,15.763,.916,.574,False])

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'DC37':24},{'DC38':4}]:raise ValueError('roofs')
    clear,=data('TW_Z16_CLEAR ')
    if not math.dist(clear,[.0995,.0665,.165])<.001:raise ValueError('handles or rails')
    (bays,steps,deck,glass),=data('TW_Z16 ')
    if len(bays)!=21 or not math.dist(deck+glass,DECK+GLASS)<.001:raise ValueError('balcony or glazing')
    for b,a in zip(bays,BAYS):
        if b[:3]!=a[:3] or b[-1]!=a[-1] or not math.dist(b[3:-1],a[3:-1])<.001:
            raise ValueError('bay')
    if [v[0] for v in steps]!=list(DOORS):raise ValueError('step count')
    for i,parts in steps:
        if len(parts)!=8 or not math.dist([parts[0][0],parts[-1][1]],ENDS[i])<.001:
            raise ValueError('step endpoints')
        if any(not (0<a-b<.021 and .025<h<.027) for a,b,h in parts) or any(
                not abs(a[1]-b[0])<.0001 for a,b in zip(parts,parts[1:])):
            raise ValueError('grade')
    edges=[r for r in data('TW660 door paving ') if r[0]=='DC37' and r[1] in (3,7)]
    paths=[v for v in data('TW660 access path ') if v[0]=='DC37' and v[6]>.9]
    if len(edges)!=2 or len(paths)!=2:raise ValueError('street entrances')
    for i,(entry,heights) in DOORS.items():
        edge,=[r for r in edges if r[1:3]==[i,0]]
        if len(edge[4])!=5 or not all(
                t and abs(t[0])<.035 and t[1]>.99 and t[3]==[] and 0<=t[2]<len(edge[3]) for t in edge[4]):
            raise ValueError('threshold')
        # Reconstruct the step surface at the same five lateral positions as the engine.
        parts=dict(steps)[i]
        for j,t in enumerate(edge[4]):
            u=4+2*(j-2)*(1-.62/1.284)
            a,b,_=parts[int(u)]
            clearance=a+(b-a)*(u-int(u))+.026-(entry[2]-entry[3]*.5+t[0])
            if not .024<clearance<.028:raise ValueError('step above paving')
        path,=[v for v in paths if math.dist(v[1:5],entry)<.001]
        if len(path[-1])!=3:raise ValueError('approach')
        for (height,node,miss,wall),ref in zip(path[-1],heights):
            if not (height is not None and abs(height-ref)<.004 and node and miss is not None
                    and 0<=miss<.002 and wall.endswith('/Lot_DC37')):raise ValueError('paving')
    tracks,=data('TW_Z16_FOOT ')
    if list(map(len,tracks))!=COUNTS or any(
            not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.006
            for t,(a,b) in zip(tracks,STOPS)):raise ValueError('routes')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.017:raise ValueError('step')
    return dict(rear=21,approaches=6,thresholds=10,sections=16,
                capsules=sum(map(len,tracks)),max_step=round(step,6))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
