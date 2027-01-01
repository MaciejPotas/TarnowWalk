"""Kapitulna 8. Check both portals, the covered route and local walks."""
import json
import math
from edge_report import verify_passage

DEPTHS=[-.15,4.11,8.2,12.29,16.470312]
ENTRIES=[[11,1,218.705017,-177.281311,9.667839,1.208],
         [12,0,223.841171,-177.991318,9.538602,1.105]]
ROUTES=[(s,x) for s in (-1,1) for x in (-.62,0.,.62)]


def check(log,local=False,walking=False):
    lines=log.splitlines()
    def data(prefix):
        row,=[json.loads(line[len(prefix):]) for line in lines if line.startswith(prefix)]
        return row
    if local and data('TW660 access totals ')!=[27,97,10]:raise ValueError('Kapitulna scope')
    if local and data('TW_K8_BARS ')!=[30,30]:raise ValueError('loose upper balusters')
    if local and data('TW_K8_PORTALS ')!=[4,5,11,12]:raise ValueError('portal faces')
    def many(prefix):
        return [json.loads(line[len(prefix):]) for line in lines if line.startswith(prefix)]
    def lot(prefix):
        return [r[1:] for r in many('TW660 '+prefix+' ') if r[0]=='E0B4']
    windows=lot('bay')
    slots={(e,k,i) for e,k,i,*_ in windows}
    expected_slots={(8,2,0)}|{(e,0,i) for e in [11,12] for i in [0,1]}
    for level in (1,2):
        expected_slots.update((edge,level,i) for edge,indices in
                              [(2,[0,1]),(4,[0]),(11,[0,1]),(12,[2,3,4])] for i in indices)
    if len(windows)!=21 or slots!=expected_slots or {(r[0],r[2]) for r in windows if r[3]}!={(11,1),(12,0)}:
        raise ValueError('Kapitulna bays')
    for edge,k,i,_,x,z,y,w,h in windows:
        if edge==8 and not math.dist([x,z,y,w,h],[215.7043,-195.42218,19.067,1.398,1.797])<.002:
            raise ValueError('glass blocks')
        if edge==4 or (edge==2 and i==1):
            if not math.dist([y-h*.5,h],[13.6145+(k-1)*4.23,2.487])<.004:
                raise ValueError('balcony threshold')
    entries=many('TW_K8_ENTRY ')
    paths=lot('access path')
    if len(paths)!=2 or len(entries)!=2:raise ValueError('missing Kapitulna doors')
    for expected,record,route in zip(ENTRIES,entries,paths):
        edge,index,x,z,grade,w=expected
        if not math.dist(expected,record)<.001:raise ValueError('shop dimensions')
        if not math.dist(route[:6],[x,z,grade+1.3155,2.631,.136935,.99058])<.001:
            raise ValueError('Kapitulna entrance')
        if len(route[-1])!=3 or not all(ground and abs(y-grade)<.021 and 0<=delta<.002 and
             f'/Basztowa_{edge}_jamb' in name for y,ground,delta,name in route[-1]):
            raise ValueError('entrance surface')
        for label,target in [('grid',[None]*9),('clearance',[None]*15),('stance',[[]]*5)]:
            if [r[3] for r in lot('door '+label) if r[:2]==[edge,index]]!=[target]:
                raise ValueError('door '+label)
        paving,=[r[3] for r in lot('door paving') if r[:2]==[edge,index]]
        if len(paving)!=5 or not all(v and abs(v[0])<.012 and .99<v[1]<=1.001 and v[3]==[] for v in paving):
            raise ValueError('shop paving')
    zs,vertices,lamp=data('TW_K8_RIBS ')
    if not (math.dist(zs,DEPTHS)<.001 and vertices==2160 and abs(lamp-12.018)<.001):
        raise ValueError('Basztowa arches')
    result=verify_passage(data('TW660 basztowa '))
    if walking:
        moves=data('TW_K8_WALK ')
        if len(moves)!=6:raise ValueError('missing walk')
        for (s,x),(direction,lane,across,finish,grounded) in zip(ROUTES,moves):
            if not ((s,x)==(direction,lane) and abs(across-x)<.08
                    and 9.01< -finish*s<9.5 and grounded==440):
                raise ValueError('Basztowa controller')
        result.update(crossings=len(moves))
    return result
