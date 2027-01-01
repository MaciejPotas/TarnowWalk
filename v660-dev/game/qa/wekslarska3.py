"""Wekslarska 3. Check the three street doors independently of Zakatna."""
import json
import math

STOPS=[(5.80258,5.661207),(5.793962,5.654474),(5.78267,5.648188),
       (5.80017,5.767359),(5.800838,5.759494),(5.803124,5.754624),
       (5.765944,5.722883),(5.7667,5.717615),(5.762358,5.712346),
       (5.732766,5.708059),(5.727038,5.703231),(5.724268,5.701871)]
COUNTS=[105]*3+[17]*9
BAYS=[[317.65921,-70.563484,7.0865,1.055,2.521],[314.056396,-69.419785,7.0715,1.191,2.593],
      [312.436066,-68.905426,6.987,.991,2.496],[316.118958,-70.074539,7.467,1.064,1.746],
      [310.6604,-68.341743,7.342,2.366,1.693]]
BAYS.extend([[x,z,11.318,1.057,2.438] for x,z in [(317.638245,-70.556824),(316.118958,-70.074539),
             (314.056396,-69.419785),(311.900421,-68.735382),(310.336334,-68.238876)]])
GROUND=[[5.824005,5.798907,5.775374],[5.777019,5.764914,5.742883],[5.737408,5.726174,5.717317]]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'DCF1':6}]:raise ValueError('roof')
    bays=[v for v in data('TW660 bay ') if v[0]=='DCF1']
    if any(v[1] in (1,2,5) for v in bays):raise ValueError('shared wall')
    front=[v for v in bays if v[1]==0]
    edges=[v for v in data('TW660 door paving ') if v[:2]==['DCF1',0]]
    paths=[v for v in data('TW660 access path ') if v[0]=='DCF1' and v[2]<-67.]
    if (len(front),len(edges),len(paths))!=(10,3,3):raise ValueError('front')
    for i,ref in enumerate(BAYS):
        bay,=[v for v in front if v[2:5]==[i//5,i%5,i<3]]
        if not math.dist(bay[5:],ref)<.001:raise ValueError('window or door')
        if i>=3:continue
        edge,=[v for v in edges if v[2]==i]
        if len(edge[4])!=5 or not all(p and abs(p[0])<.009 and p[1]>.99 and
                0<=p[2]<len(edge[3]) and not p[3] for p in edge[4]):raise ValueError('threshold')
        path,=[v for v in paths if math.dist(v[1:5],ref[:3]+[ref[-1]])<.001]
        if len(path[-1])!=3:raise ValueError('path')
        for (height,node,miss,wall),expected in zip(path[-1],GROUND[i]):
            if not (height is not None and abs(height-expected)<.004 and node and miss is not None
                    and 0<=miss<.002 and wall.endswith('/Lot_DCF1')):raise ValueError('landing')
    tracks,=data('TW_W3_FOOT ')
    if list(map(len,tracks))!=COUNTS or any(not all(map(math.isfinite,t)) or
            abs(t[0]-a)+abs(t[-1]-b)>.006 for t,(a,b) in zip(tracks,STOPS)):raise ValueError('route')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.009:raise ValueError('step')
    return dict(front=10,approaches=9,thresholds=15,capsules=sum(COUNTS),max_step=round(step,6))
