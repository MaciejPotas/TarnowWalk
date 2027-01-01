"""Rear wing of Rynek 15, approached from Stara."""
import json
import math

ROUTES=[(116,5.674810,5.768752),(116,5.669335,5.760589),(116,5.663815,5.752540),
        (23,5.720402,5.754995),(23,5.722791,5.757761),(23,5.725273,5.760500)]
LANE=[(125,5.759541,5.856163),(49,5.781669,5.691797),
      (125,5.745858,5.840190),(49,5.767147,5.680552),
      (125,5.718817,5.808810),(49,5.738554,5.639562),
      (39,5.814857,5.978456)]
GROUND=(5.763437,5.766249,5.769061)
AXIS=9.487357
TREAD=5.886047
DEPTH=.047


def check(log,local=False,walking=False):
    lines=log.splitlines()
    def data(prefix):
        row,=[json.loads(line[len(prefix):]) for line in lines if line.startswith(prefix)]
        return row
    if local:
        wings=data('TW660 market wings ')
        if set(wings)!={'DDB4'}:raise ValueError('unexpected wings')
        wing=wings['DDB4']
        if not (abs(wing['coverage']-161.935)<.03 and wing['roof_planes']==5 and wing['wall_panels']==11
                and wing['openings']==26 and wing['edges']==list(range(1,9))):
            raise ValueError('wing geometry')
    if not math.dist(data('TW_DDB4_STEP '),[AXIS,TREAD])<.001:raise ValueError('door position')
    probes=data('TW_DDB4_PORTALS ')
    if len(probes)!=3:raise ValueError('threshold probes')
    for values,ground in zip(probes,GROUND):
        if not math.dist(values,[TREAD,ground,DEPTH,DEPTH,DEPTH])<.002:raise ValueError('threshold or leaf')
    tracks=data('TW_DDB4_FOOT ')
    if len(tracks)!=len(ROUTES):raise ValueError('missing walk')
    maximum=0.
    for values,(n,a,b) in zip(tracks,ROUTES):
        if not (len(values)==n and abs(values[0]-a)<.002 and abs(values[-1]-b)<.002
                and all(math.isfinite(h) for h in values)):
            raise ValueError('walk endpoints')
        maximum=max(maximum,max(abs(x-y) for x,y in zip(values,values[1:])))
    if maximum>.003:raise ValueError('Stara paving')
    if not math.dist(data('TW_STARA_RAIL '),[.048]*5)<.001:raise ValueError('western rail')
    lane=data('TW_STARA_FOOT ')
    if len(lane)!=len(LANE):raise ValueError('missing Stara crossing')
    for values,(n,a,b) in zip(lane,LANE):
        if not (len(values)==n and abs(values[0]-a)<.002 and abs(values[-1]-b)<.002
                and all(math.isfinite(h) for h in values)):
            raise ValueError('Stara endpoints')
        maximum=max(maximum,max(abs(x-y) for x,y in zip(values,values[1:])))
    if max(abs(x-y) for r in lane[:-1] for x,y in zip(r,r[1:]))>.006:raise ValueError('Stara paving')
    if maximum>.007:raise ValueError('Stara junction')
    if walking:
        results=data('TW_DDB4_WALK ')
        if len(results)!=3:raise ValueError('controller trials')
        for (axis,origin,end,depth,y,count),dx in zip(results,(-.25,0.,.25)):
            if not (abs(axis-AXIS)<.001 and origin==dx and abs(end-dx)<.02
                    and abs(depth-DEPTH-.31)<.012 and abs(y-TREAD)<.005
                    and type(count) is int and 8<=count<=45):
                raise ValueError('controller stopped before tread')
    return dict(capsules=sum(n for n,_,_ in ROUTES+LANE),max_step=round(maximum,6),rays=14,
                tracks=len(ROUTES+LANE),controller_trials=3 if walking else 0)
