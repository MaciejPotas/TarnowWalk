"""Survey the Wekslarska 6 street wall, steps at both ends and alley entrance."""
import json
from pathlib import Path
import sys

AXES={3:[1.701,4.384,6.263,8.817,11.538,14.194,16.848,19.472],5:[2.431,7.691],
      6:[1.267,3.817,6.367],0:[1.636,4.647,7.658,10.669],1:[1.255,3.687]}
UPPER={3:11.169,5:11.119,6:10.971,0:10.991,1:11.077}
DOORS={(3,2):(354.38025,-90.82053,6.72579,2.32042),
       (3,3):(356.81897,-91.57924,6.83683,2.95434),
       (3,4):(359.41714,-92.38756,6.58164,2.65072),
       (5,0):(368.19458,-98.12376,6.29396,2.72208),
       (6,0):(364.13199,-108.10784,5.97307,2.83185)}
DROP={(3,2):(.0137,.1381,.1562),(3,3):(-.0024,.0091,.0289),(3,4):(.0004,.0172,.0332),
      (5,0):(.0139,.1695,.3171),(6,0):(.0001,.0007,.0012)}
STOPS=[(5.5149,4.6326),(4.6326,4.4877),(4.4877,4.3639),(5.5656,5.3827),(5.5656,5.3761),
       (5.5656,5.3729),(5.3707,5.3192),(5.3617,5.3091),(5.3493,5.2963),(5.2648,5.2273),
       (5.2574,5.2111),(5.2463,5.1998),(4.9329,4.4776),(4.9329,4.4748),(4.9329,4.472),
       (4.54,4.5396),(4.557,4.5554),(4.5732,4.5711)]
COUNTS=[171,27,109]+[19]*15
TREADS=[[3,2,0,.369,5.56558],[5,0,0,.369,4.93292],[5,0,1,.733,4.79392],[5,0,2,1.097,4.65492]]
STAIRS={(3,2),(5,0)}

def joint(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'DCF4':31,'DCF5':30}]:
        raise ValueError('joint roofs')
    for lot,party in [('DCF4',2),('DCF5',1)]:
        bays=[b for b in data('TW660 bay ') if b[0]==lot]
        if not bays or any(b[1]==party for b in bays+data('TW660 door paving ') if b[0]==lot):
            raise ValueError('party wall '+lot)
    return True

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'DCF4':31}]:raise ValueError('roof')
    (bays,doors,treads),=data('TW_W6 ')
    tracks,=data('TW_W6_FOOT ')
    if len(doors)!=5 or len(bays)!=37 or list(map(len,tracks))!=COUNTS:raise ValueError('count')
    if len(treads)!=4 or any(len(row)!=5 or sum(abs(a-b) for a,b in zip(row,ref))>.001
                            for row,ref in zip(treads,TREADS)):raise ValueError('tread')
    expected={(s,k,i):x for s,row in AXES.items() for i,x in enumerate(row) for k in range(2) if (s,k,i)!=(5,1,0)}
    for s,k,i,x,y,w,h,door in bays:
        if (abs(expected.pop((s,k,i),-999)-x)>.002 or door!=(not k and (s,i) in DOORS)
                or not (1.03<w<1.48 and 1.74<h<2.96)):
            raise ValueError('axis')
        level=DOORS[s,i][2] if door else (UPPER[s] if k else y)
        if not 5.94<y<11.18 or abs(y-level)>.002 or (door and abs(h-DOORS[s,i][3])>.002):raise ValueError('height')
    paths=[v for v in data('TW660 access path ') if v[0]=='DCF4']
    paving=[v for v in data('TW660 door paving ') if v[0]=='DCF4']
    if len(paths)!=5 or len(paving)!=5:raise ValueError('probes')
    remaining=DOORS.copy()
    for s,i,x,z,y,h in doors:
        if (s,i) not in remaining or sum(abs(a-b) for a,b in zip(remaining.pop((s,i)),[x,z,y,h]))>.001:
            raise ValueError('door position')
        path,=[v for v in paths if sum(abs(a-b) for a,b in zip(v[1:5],[x,z,y,h]))<.001]
        if len(path[-1])!=3:raise ValueError('path')
        for j,(a,node,miss,wall) in enumerate(path[-1]):
            if not (a is not None and abs(a-y+h*.5+DROP[s,i][j])<.003 and node and miss is not None
                    and 0<=miss<.001 and wall.endswith('/Lot_DCF4')):raise ValueError('approach')
            if (s,i) in STAIRS and (s==5 or j==0) and not node.endswith('/W6Stairs'+str(s)):
                raise ValueError('stair collider')
        edge,=[v for v in paving if v[1:3]==[s,i]]
        if len(edge[4])!=5 or not all(t and abs(t[0])<.024 and t[1]>.99 and t[3]==[]
                and 0<=t[2]<len(edge[3]) and ((s,i) not in STAIRS or edge[3][t[2]].endswith('/W6Landing'+str(s)))
                for t in edge[4]):raise ValueError('threshold')
    if any(abs(t[0]-a)+abs(t[-1]-b)>.006 for t,(a,b) in zip(tracks,STOPS)):raise ValueError('route')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.035:raise ValueError('step')
    return dict(bays=len(bays),doors=len(doors),approaches=15,thresholds=25,treads=4,
                capsules=sum(map(len,tracks)),max_step=round(step,6))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
