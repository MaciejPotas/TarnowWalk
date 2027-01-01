"""Kapitulna 12, street-facing bays and level approach."""
import json
import math

AXES=(1.611,3.966,7.175,10.367,12.761)
GATE=(254.329117,-182.200104,9.692695,1.531,3.136609)


def check(log,local=False,walking=False):
    lines=log.splitlines()
    def rows(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    def face(prefix):
        return [r[2:] for r in rows('TW660 '+prefix+' ') if r[:2]==['E0B3',0]]
    if local and rows('TW660 access totals ')!=[[25,162,14]]:
        raise ValueError('incomplete corner')
    windows=face('bay')
    if len(windows)!=10 or {(r[0],r[1]) for r in windows}!={(k,i) for i in range(5) for k in (0,1)}:
        raise ValueError('ten openings required')
    for level,i,door,*values in windows:
        u=AXES[i]
        dims=[247.22+u*.990818+.213*.135206,-181.23-u*.135206+.213*.990818,
              14.226 if level else 10.061,1.169,2.369 if level else 2.094]
        if door!=(not level and i==2) or not math.dist(values,GATE if door else dims)<.002:
            raise ValueError('opening at wrong height or axis')
    x,z,y,w,h=GATE
    path,=[r for r in rows('TW660 access path ') if r[0]=='E0B3' and
           math.dist(r[1:7],[x,z,y,h,.135206,.990818])<.002]
    if len(path[-1])!=3 or not all(grade and abs(grade-(y-h*.5-(.1275 if j else 0)))<.009 and support and
            miss is not None and 0<=miss<.002 and wall.endswith('/Lot_E0B3')
            for j,(grade,support,miss,wall) in enumerate(path[-1])):
        raise ValueError('gate approach')
    if not path[-1][0][1].endswith('/E0B3_Tread'):raise ValueError('step missing')
    (i,owners,grid),=face('door grid')
    if not (i==2 and len(grid)==9 and all(v is None or
            (j%3==0 and 0<=v[0]<len(owners) and owners[v[0]].endswith('/E0B3_Tread') and abs(v[1])<.001)
            for j,v in enumerate(grid))):raise ValueError('unexpected door contact')
    for key,target in [('clearance',[None]*15),('stance',[[]]*5)]:
        if face('door '+key)!=[[2,[],target]]:raise ValueError('blocked door')
    (index,owners,landing),=face('door paving')
    if index!=2 or len(landing)!=5 or not all(v and abs(v[0])<.002 and
            .99<v[1]<=1.001 and 0<=v[2]<len(owners) and owners[v[2]].endswith('/E0B3_Tread') and v[3]==[] for v in landing):
        raise ValueError('landing')
    if walking:
        moves,=rows('TW_K12_WALK ')
        if len(moves)!=3:raise ValueError('missing walk')
        for trial,dx in zip(moves,(-.25,0.,.25)):
            u,start,end,depth,height,count=trial
            if not (abs(u-7.175)<.001 and start==dx and abs(end-dx)<.02 and
                    abs(depth-.313)<.015 and abs(height-8.12439)<.005 and type(count) is int and 5<=count<=45):
                raise ValueError('controller missed step')
    return dict(walks=3 if walking else 0,openings=10,entries=1,clearance=15,stations=5,approaches=3)
