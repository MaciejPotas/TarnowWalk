"""Zakątna 2. Survey mesh and clear pavement around the chamfered corner."""
import json
import math

WINDOWS=[
    [2,1,0,309.337341,-47.532734,10.572,1.159,1.997],
    [2,1,1,311.507385,-48.156898,10.572,1.159,1.997],
    [2,1,2,313.588989,-48.755630,10.572,1.159,1.997],
    [2,0,0,309.337341,-47.532734,6.614,1.407,1.941]]
TRACKS=[(73,4.834074,5.085521),(73,4.807396,5.053634),(73,4.777135,5.016391),
        (14,4.801349,4.810964),(14,4.777368,4.785283)]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and sum(v.startswith('TW_W1_SURVEY 123 ') for v in lines)!=1:raise ValueError('survey')
    bays=[v for v in data('TW660 bay ') if v[0]=='DCF2' and v[1] in (2,3)]
    if len(bays)!=4 or any(v[4] for v in bays):raise ValueError('rear openings')
    for s,k,i,*ref in WINDOWS:
        bay,=[v for v in bays if v[1:4]==[s,k,i]]
        if not math.dist(ref,bay[5:])<.001:raise ValueError('window geometry')
    if any(v[0]=='DCF2' and v[2]>-50 for v in data('TW660 access path ')):
        raise ValueError('phantom rear entry')
    grades,=data('TW_Z2_GRADES ')
    if not math.dist(grades,[5.009764,5.023096,5.038139,5.090371,5.101881,5.110178])<.003:
        raise ValueError('vent clearance')
    routes,=data('TW_Z2_FOOT ')
    for t,(count,a,b) in zip(routes,TRACKS,strict=True):
        if len(t)!=count or not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.004:
            raise ValueError('alley route')
    step=max(abs(a-b) for t in routes for a,b in zip(t,t[1:]))
    if step>.008:raise ValueError('paving')
    return dict(vent_margin=min(5.084-max(grades[:3]),5.156-max(grades[3:])),windows=len(bays),capsules=sum(map(len,routes)),max_step=round(step,6))
