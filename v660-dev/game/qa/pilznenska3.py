"""Ticket office on Brama Pilznenska. Check the three individual approaches."""
import json
from pathlib import Path
import sys

AXES={2:[1.193,3.221,5.386],0:[1.542,4.203]}
DOORS={(2,0):(394.60156,-115.93907,5.10628,2.84944),
       (2,2):(390.49496,-115.09228,5.03891,3.12818),
       (0,1):(396.72897,-100.60374,4.46496,2.75409)}
DROP={(2,0):(.0146,.1681,.3138),(2,2):(.0149,.1428,.1436),(0,1):(.0016,.0075,.0134)}
STOPS=[(3.2341,3.3488),(3.6816,3.249),(3.6816,3.2558),(3.6816,3.2629),
       (3.4748,3.324),(3.4748,3.3299),(3.4748,3.3359),(3.1019,3.0804),(3.0869,3.0648),(3.0723,3.0489)]
COUNTS=[56]+[18]*9
TREADS=[[0,0,.369,3.68156],[0,1,.733,3.53956],[0,2,1.097,3.39756],[2,0,.369,3.47482]]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'DC94':5}]:raise ValueError('roof')
    (bays,doors,treads),=data('TW_BP3 ')
    tracks,=data('TW_BP3_FOOT ')
    hits,=data('TW_BP3_RAIL ')
    if len(doors)!=3 or len(bays)!=15 or list(map(len,tracks))!=COUNTS:raise ValueError('count')
    if len(hits)!=2 or any(abs(v-.766)>.001 for v in hits):raise ValueError('rails')
    if len(treads)!=4 or any(len(row)!=4 or sum(abs(a-b) for a,b in zip(row,ref))>.001
                            for row,ref in zip(treads,TREADS)):raise ValueError('tread')
    expected={(s,k,i):x for s,row in AXES.items() for i,x in enumerate(row) for k in range(3)}
    for s,k,i,x,y,w,h,door in bays:
        if (abs(expected.pop((s,k,i),-999)-x)>.002 or door!=(not k and (s,i) in DOORS)
                or not (1.16<w<1.46 and 1.88<h<3.13)):
            raise ValueError('axis')
        level=DOORS[s,i][2] if door else ([5.336,8.897,12.048][k] if s==2 else 4.582+3.702*k)
        if abs(y-level)>.002 or (door and abs(h-DOORS[s,i][3])>.002):raise ValueError('height')
    paths=[v for v in data('TW660 access path ') if v[0]=='DC94']
    paving=[v for v in data('TW660 door paving ') if v[0]=='DC94']
    if len(paths)!=3 or len(paving)!=3:raise ValueError('probes')
    remaining=DOORS.copy()
    for s,i,x,z,y,h in doors:
        if (s,i) not in remaining or sum(abs(a-b) for a,b in zip(remaining.pop((s,i)),[x,z,y,h]))>.001:
            raise ValueError('door position')
        path,=[v for v in paths if sum(abs(a-b) for a,b in zip(v[1:5],[x,z,y,h]))<.001]
        if len(path[-1])!=3:raise ValueError('path')
        for j,(a,node,miss,wall) in enumerate(path[-1]):
            if not (a is not None and abs(a-y+h*.5+DROP[s,i][j])<.003 and node and miss is not None
                    and 0<=miss<.001 and wall.endswith('/Lot_DC94')):raise ValueError('approach')
            if s==2 and (i==0 or j==0) and not node.endswith('/BP3Stair'+str(i)):
                raise ValueError('stair collider')
        edge,=[v for v in paving if v[1:3]==[s,i]]
        if len(edge[4])!=5 or not all(t and abs(t[0])<.018 and t[1]>.99 and t[3]==[]
                and 0<=t[2]<len(edge[3]) and (s!=2 or edge[3][t[2]].endswith('/BP3Landing'+str(i)))
                for t in edge[4]):raise ValueError('threshold')
    if any(abs(t[0]-a)+abs(t[-1]-b)>.006 for t,(a,b) in zip(tracks,STOPS)):raise ValueError('route')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.035:raise ValueError('step')
    return dict(bays=len(bays),doors=len(doors),approaches=9,thresholds=15,treads=4,rails=2,
                capsules=sum(map(len,tracks)),max_step=round(step,6))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
