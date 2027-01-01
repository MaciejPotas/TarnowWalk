"""Street frontage, three approaches and the open part of the folding grille."""
import json
import math

AXES=(2.534,6.195,9.968,13.574,17.392)
OPENINGS=((11.411,2.179,2.164),(10.792176,1.229,3.401648),(10.439914,2.674,3.109),
          (11.4865,1.125,2.013),(9.968466,.916,2.298))
DOORS=(1,2,4)


def expected(level,i):
    u=AXES[i]+(.917 if level==0 and i==4 else 0)
    x,z=227.34+u*.9909029,-178.53-u*.13457918
    dimensions=(15.446,2.357 if i in (0,4) else 1.174,2.428) if level else OPENINGS[i]
    return [x,z,*dimensions]


def check(log,local=False,walking=False):
    lines=log.splitlines()
    def rows(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    def face(prefix):
        return [r[2:] for r in rows('TW660 '+prefix+' ') if r[:2]==['DC66',12]]
    if local and rows('TW660 access totals ')!=[[31,137,12]]:
        raise ValueError('incomplete corner')
    if rows('TW_DC66_STREET ')!=[[0,960]]:
        raise ValueError('museum decor overlaps DC66 or pavement bin missing')
    windows=face('bay')
    if len(windows)!=10 or {(r[0],r[1]) for r in windows}!={(k,i) for i in range(5) for k in (0,1)}:
        raise ValueError('ten openings required')
    for level,i,door,*values in windows:
        if door!=(not level and i in DOORS) or not math.dist(values,expected(level,i))<.002:
            raise ValueError('wrong opening')
    paths=[v[1:] for v in rows('TW660 access path ') if v[0]=='DC66']
    for i in DOORS:
        x,z,y,w,h=expected(0,i)
        path,=[r for r in paths if math.dist(r[:6],[x,z,y,h,.134579,.990903])<.002]
        if len(path[-1])!=3:raise ValueError('missing approach')
        for j,(grade,support,miss,wall) in enumerate(path[-1]):
            offset=(0.,-.234,-.403)[j] if i==4 else 0.
            if not (support and grade and abs(grade-(y-h*.5+offset))<.031 and
                    miss is not None and 0<=miss<.002 and wall.endswith('/Lot_DC66')):
                raise ValueError('unsupported entrance')
            if i==4 and j<2 and not support.endswith('/DC66_Step_'+str(2-2*j)):
                raise ValueError('missing stair')
        for key,target in [('clearance',[None]*15),('stance',[[]]*5)]:
            if [r[2] for r in face('door '+key) if r[0]==i]!=[target]:
                raise ValueError('blocked approach')
        (owners,landing),=[r[1:] for r in face('door paving') if r[0]==i]
        if len(landing)!=5 or not all(v and abs(v[0])<(.002 if i==4 else .07) and
                .99<v[1]<=1.001 and 0<=v[2]<len(owners) and v[3]==[] and
                (i!=4 or owners[v[2]].endswith('/DC66_Step_2')) for v in landing):
            raise ValueError('landing')
    if walking:
        moves,=rows('TW_K10_WALK ')
        if len(moves)!=3:raise ValueError('missing crossing')
        for trial,dx in zip(moves,(-.25,0.,.25)):
            u,start,end,depth,height,count=trial
            if not (abs(u-18.309)<.001 and start==dx and abs(end-dx)<.02 and
                    abs(depth-.313)<.015 and abs(height-8.819466)<.005 and type(count) is int and 5<=count<=45):
                raise ValueError('controller missed upper step')
    return dict(openings=10,entries=3,clearance=45,stations=15,approaches=9,walks=3 if walking else 0)
