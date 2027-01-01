"""Żydowska 9. Two entrances, the lane beside Stara and the yard."""
import json
import math

WINDOWS=[[0,1,0,321.961823,-139.683228,10.89,1.08,1.81],
        [0,1,1,319.911682,-139.228363,10.89,1.08,1.81],
        [5,1,2,317.861542,-138.773499,10.89,1.08,1.81],
        [0,2,0,321.961823,-139.683228,13.92,1.08,1.81],
        [0,2,1,319.911682,-139.228363,13.92,1.08,1.81],
        [5,2,2,317.861542,-138.773499,13.92,1.08,1.81],
        [0,0,0,321.815399,-139.650742,7.53,1.687,1.78],
        [5,0,0,319.463501,-139.124786,7.095,1.387,2.45],
        [2,0,0,321.639771,-128.787552,6.894,0.432,0.627],
        [2,0,1,324.425751,-129.434143,6.784,1.01,2.14],
        [2,1,0,321.639771,-128.787552,10.42,1.047,1.605],
        [2,1,1,324.424927,-129.437576,10.588,0.369,0.539],
        [2,2,0,321.639771,-128.787552,13.55,1.047,1.605],
        [2,2,1,324.424927,-129.437576,13.718,0.369,0.539]]
TRACKS=[[69,5.696053,5.912066],
        [69,5.684618,5.914494],
        [69,5.67859,5.91737],
        [110,5.936145,5.849485],
        [110,5.947192,5.860394],
        [110,5.960198,5.873313],
        [67,5.814202,5.660157],
        [67,5.812421,5.658499],
        [67,5.810277,5.656521],
        [16,5.716584,5.723964],
        [16,5.705507,5.712871],
        [16,5.694398,5.701778],
        [16,5.804184,5.855731],
        [16,5.815931,5.864686],
        [16,5.829071,5.877724]]
GROUND=[[5.866096,5.861384,5.84683],
        [5.713218,5.711174,5.70923]]
ENTRIES=[(5,0,0),(2,0,1)]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'D828':7}]:raise ValueError('roof')
    bays=[v for v in data('TW660 bay ') if v[0]=='D828']
    if len(bays)!=14:raise ValueError('openings')
    for s,k,i,*ref in WINDOWS:
        bay,=[v for v in bays if v[1:4]==[s,k,i]]
        if bay[4] is not ((s,k,i) in ENTRIES) or not math.dist(ref,bay[5:])<.001:
            raise ValueError('opening geometry')
    paths=[v for v in data('TW660 access path ') if v[0]=='D828']
    edges=[v for v in data('TW660 door paving ') if v[0]=='D828']
    if len(paths)!=2 or len(edges)!=2:raise ValueError('entrances')
    for (s,k,i),ground in zip(ENTRIES,GROUND,strict=True):
        edge,=[v for v in edges if v[1:3]==[s,i]]
        if len(edge[4])!=5 or not all(p and abs(p[0])<.016 and p[1]>.99 and
                0<=p[2]<len(edge[3]) and not p[3] for p in edge[4]):raise ValueError('threshold')
        ref,=[w for w in WINDOWS if w[:3]==[s,k,i]]
        path,=[v for v in paths if math.dist(v[1:5],ref[3:6]+ref[-1:])<.001]
        for (h,node,miss,wall),expected in zip(path[-1],ground,strict=True):
            if not (h and abs(h-expected)<.003 and node and miss is not None
                    and 0<=miss<.002 and wall.endswith('/Lot_D828')):raise ValueError('approach')
    routes,=data('TW_D828_FOOT ')
    for t,(count,a,b) in zip(routes,TRACKS,strict=True):
        if len(t)!=count or not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.004:
            raise ValueError('alley route')
    step=max(abs(a-b) for t in routes for a,b in zip(t,t[1:]))
    if step>.007:raise ValueError('paving')
    return dict(windows=len(bays)-2,doors=2,approaches=6,thresholds=10,capsules=sum(map(len,routes)),max_step=round(step,6))
