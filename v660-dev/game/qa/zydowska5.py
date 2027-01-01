"""Frontage of Zydowska 5 and two stepped approaches."""
import json
import math

RECESS=[[1.193,1.366,6.370294,9.189],[4.086,1.063,7.124,9.233],
        [6.359,1.063,7.124,9.233],[8.522,1.073,6.590455,9.189]]
STEPS=[[6.370294,6.230879,.18],[6.370294,6.235563,.18],[6.370294,6.240170,.18],
       [6.590455,6.412425,.18],[6.590455,6.420539,.18],[6.590455,6.428652,.18]]
TRACKS=[(146,6.191634,6.433437),(146,6.178960,6.419278),(146,6.17141,6.419322),
        (23,6.203675,6.222204),(23,6.210095,6.228933),(23,6.216462,6.234518),
        (23,6.393286,6.394040),(23,6.398383,6.402154),(23,6.403480,6.410268)]

def check(log,local=False,walking=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'DD17':7,'DDE6':7}]:raise ValueError('roofs')
    if any(v[0]=='DDE6' and v[1] in (1,6) for v in data('TW660 bay ')):raise ValueError('party wall')
    for row,ref in zip(data('TW_DDE6_RECESS '),RECESS,strict=True):
        if not math.dist(row,ref)<.002:raise ValueError('opening')
    steps,=data('TW_DDE6_STEPS ')
    for row,ref in zip(steps,STEPS,strict=True):
        if not math.dist(row,ref)<.002 or not 0<row[0]-row[1]<.19:raise ValueError('step')
    if walking:
        walks,=data('TW_DDE6_WALK ')
        expected=[(x,side,h) for x,h in [(1.193,6.370294),(8.522,6.590455)] for side in (-.223,0.,.223)]
        for row,(x,side,h) in zip(walks,expected,strict=True):
            target,offset,u,z,y,count=row
            if not (target==x and offset==side and abs(u-side)<.041 and abs(z-.49)<.025 and
                    abs(y-h)<.012 and 0<count<49):raise ValueError('walk')
    edge,=[v for v in data('TW660 door paving ') if v[0]=='DDE6']
    if edge[1:3]!=[4,2] or len(edge[4])!=5 or not all(p and abs(p[0])<.016 and p[1]>.99 and
            0<=p[2]<len(edge[3]) and not p[3] for p in edge[4]):raise ValueError('rear threshold')
    path,=[v for v in data('TW660 access path ') if v[0]=='DDE6']
    if not math.dist(path[1:7],[303.821655,-125.111336,7.661494,2.52,.254829,.966986])<.001:
        raise ValueError('rear door')
    for (h,node,miss,wall),ground in zip(path[-1],[6.401661,6.399975,6.397832],strict=True):
        if not (h and abs(h-ground)<.003 and node and miss is not None and 0<=miss<.002
                and wall.endswith('/Lot_DDE6')):raise ValueError('rear approach')
    tracks,=data('TW_DDE6_FOOT ')
    for t,(count,a,b) in zip(tracks,TRACKS,strict=True):
        if len(t)!=count or not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.004:
            raise ValueError('approach')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.007:raise ValueError('paving')
    return dict(capsules=sum(map(len,tracks)),max_step=round(step,6),rise=[round(a-b,6) for a,b,_ in steps])
