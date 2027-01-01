"""Wekslarska 7. Check the three street doors independently of Zakatna."""
import json
import math

STOPS=[(5.710876,5.800297),(5.699023,5.777088),(5.680919,5.75139),
       (5.731527,5.685173),(5.739436,5.684519),(5.746809,5.686173),
       (5.754837,5.722178),(5.756184,5.720124),(5.763447,5.719248),
       (5.782689,5.747064),(5.781881,5.751159),(5.782231,5.749202)]
COUNTS=[98]*3+[17]*9
BAYS=[[337.413757,-76.451538,6.7865,1.248,2.059],[334.691193,-75.679237,6.984,1.82,2.41],
      [331.843536,-74.87146,6.8335,1.248,2.059],[337.240601,-76.402412,10.924,1.125,1.827],
      [334.739288,-75.692879,10.924,1.125,1.827],[332.045563,-74.928764,10.924,1.125,1.827]]
GROUND=[[5.756505,5.737415,5.712492],[5.778582,5.754316,5.73594],[5.796818,5.780637,5.765989]]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'DCEF':19}]:raise ValueError('roof')
    bays=[v for v in data('TW660 bay ') if v[0]=='DCEF']
    if any(v[1] in (0,1,3,5,11) for v in bays):raise ValueError('shared wall')
    front=[v for v in bays if v[1]==2]
    edges=[v for v in data('TW660 door paving ') if v[:2]==['DCEF',2]]
    paths=[v for v in data('TW660 access path ') if v[0]=='DCEF' and v[2]<-74.]
    if (len(front),len(edges),len(paths))!=(6,3,3):raise ValueError('front')
    for i,ref in enumerate(BAYS):
        bay,=[v for v in front if v[2:5]==[i//3,i%3,i<3]]
        if not math.dist(bay[5:],ref)<.001:raise ValueError('window or door')
        if i>=3:continue
        edge,=[v for v in edges if v[2]==i]
        if len(edge[4])!=5 or not all(p and abs(p[0])<.016 and p[1]>.99 and
                0<=p[2]<len(edge[3]) and not p[3] for p in edge[4]):raise ValueError('threshold')
        path,=[v for v in paths if math.dist(v[1:5],ref[:3]+[ref[-1]])<.001]
        if len(path[-1])!=3:raise ValueError('path')
        for (height,node,miss,wall),expected in zip(path[-1],GROUND[i]):
            if not (height is not None and abs(height-expected)<.004 and node and miss is not None
                    and 0<=miss<.002 and wall.endswith('/Lot_DCEF')):raise ValueError('landing')
    tracks,=data('TW_W7_FOOT ')
    if list(map(len,tracks))!=COUNTS or any(not all(map(math.isfinite,t)) or
            abs(t[0]-a)+abs(t[-1]-b)>.006 for t,(a,b) in zip(tracks,STOPS)):raise ValueError('route')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.009:raise ValueError('step')
    return dict(front=6,approaches=9,thresholds=15,capsules=sum(COUNTS),max_step=round(step,6))
