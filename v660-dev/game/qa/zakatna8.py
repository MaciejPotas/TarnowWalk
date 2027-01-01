"""Zakątna 8. Surveyed wall, six window positions and a free walk past the buttress."""
import json
import math

WINDOWS=[
    [6,0,0,335.66394,-55.69212,7.445,1.087,1.706],
    [6,1,0,335.66394,-55.69212,10.798,1.087,1.706],
    [10,0,0,338.953,-56.66178,7.445,1.128,1.719],
    [10,1,0,338.953,-56.66178,10.798,1.128,1.719],
    [10,1,1,340.324,-57.066,10.798,.76,1.681],
    [10,0,1,342.06363,-57.57885,7.453,1.278,1.747]]
TRACKS=[(99,5.585136,5.628967),(99,5.571993,5.609405),(99,5.545150,5.581564),
        (37,5.622553,5.613524),(37,5.610020,5.603559)]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'DCEF':19}]:raise ValueError('roof')
    bays=[v for v in data('TW660 bay ') if v[0]=='DCEF' and 6<=v[1]<=10]
    if len(bays)!=6 or any(v[4] for v in bays):raise ValueError('rear openings')
    for s,k,i,*ref in WINDOWS:
        bay,=[v for v in bays if v[1:4]==[s,k,i]]
        if not math.dist(ref,bay[5:])<.001:raise ValueError('window geometry')
    if any(v[0]=='DCEF' and v[2]>-60 for v in data('TW660 access path ')):
        raise ValueError('phantom rear entry')
    if __package__:
        from . import routes8
    else:
        import routes8
    routes=routes8.paths(data('TW_Z8_FOOT '),routes8.ZAK,local)
    for t,(count,a,b) in zip(routes,TRACKS,strict=True):
        if len(t)!=count or not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.004:
            raise ValueError('alley route')
    step=max(abs(a-b) for t in routes for a,b in zip(t,t[1:]))
    if step>.005:raise ValueError('paving')
    return dict(windows=len(bays),capsules=sum(map(len,routes)),max_step=round(step,6))
