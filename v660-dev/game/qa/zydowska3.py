"""Zydowska 3 and the four-step entrance beside the post box."""
import json
import math

STEPS=[[6.88925,6.79,6.69075,6.5915,h,.18] for h in (6.49348,6.495759,6.499944)]
STEPS.extend([[6.732501,h,.18] for h in (6.567641,6.569506,6.571372)])
TRACKS=[(146,6.421879,6.607669),(146,6.423474,6.611622),(146,6.425332,6.61593),
        (23,6.500312,6.494109),(23,6.504512,6.497732),(23,6.508714,6.501917),
        (23,6.552539,6.561434),(23,6.556753,6.564203),(23,6.561,6.566068)]
LANES=[(x,side,h) for x,h in [(3.578,6.88925),(6.426,6.732501)] for side in (-.201,0.,.201)]

def check(log,local=False,walking=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'DDB2':6,'DDE6':7}]:raise ValueError('roofs')
    if any(v[0]=='DDB2' and v[1] in (1,5) for v in data('TW660 bay ')):raise ValueError('party wall')
    entry,=data('TW_DDB2_ENTRY ')
    if not math.dist(entry,[6.88925,6.732501,7.903194])<.002:raise ValueError('entry')
    steps,=data('TW_DDB2_STEPS ')
    for row,ref in zip(steps,STEPS,strict=True):
        if not math.dist(row,ref)<.002:raise ValueError('step')
    if walking:
        walks,=data('TW_DDB2_WALK ')
        for row,(x,side,h) in zip(walks,LANES,strict=True):
            target,offset,u,z,y,count,*extra=row
            four=x==3.578
            if not (target==x and offset==side and abs(u-side)<.041 and abs(z-.49)<.025 and
                    abs(y-h)<.012 and 0<count<(73 if four else 49)):raise ValueError('walk')
            if four:
                treads,=extra
                if len(treads)!=3 or min(treads)<1 or sum(treads)+count>73:raise ValueError('skipped tread')
            elif extra:raise ValueError('unexpected tread')
    edge,=[v for v in data('TW660 door paving ') if v[0]=='DDB2']
    if edge[1:3]!=[4,1] or len(edge[4])!=5 or not all(p and abs(p[0])<.016 and p[1]>.99 and
            0<=p[2]<len(edge[3]) and not p[3] for p in edge[4]):raise ValueError('threshold')
    path,=[v for v in data('TW660 access path ') if v[0]=='DDB2']
    if not math.dist(path[1:7],[296.335022,-123.062996,7.75633,2.52,.259209,.965821])<.001:
        raise ValueError('rear door')
    for (h,node,miss,wall),ground in zip(path[-1],[6.496928,6.492909,6.489045],strict=True):
        if not (h and abs(h-ground)<.003 and node and miss is not None and 0<=miss<.002
                and wall.endswith('/Lot_DDB2')):raise ValueError('rear approach')
    tracks,=data('TW_DDB2_FOOT ')
    for t,(count,a,b) in zip(tracks,TRACKS,strict=True):
        if len(t)!=count or not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.004:
            raise ValueError('approach')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.007:raise ValueError('paving')
    return dict(capsules=sum(map(len,tracks)),max_step=round(step,6))
