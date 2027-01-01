"""Kapitulna 11, measured roof, street wall and raised entrance."""
import json
import math

PATHS=[(93,8.561810,8.949911),(93,8.559134,8.947346),(93,8.556728,8.947372),
       (23,8.618846,8.636274),(23,8.748053,8.770782),(23,8.880116,8.881041)]
ARCH=[.3205,.133,.3205]*2+[.3205,.159,.3205]
AXIS=7.204906
TREAD=9.038978


def check(log,local=False,walking=False):
    lines=log.splitlines()
    def data(prefix):
        row,=[json.loads(line[len(prefix):]) for line in lines if line.startswith(prefix)]
        return row
    if local and data('TW660 access totals ')!=[11,42,4]:raise ValueError('entry registry')
    if lines.count('TW_K11 clay 36/36')!=1:raise ValueError('survey slopes')
    if not math.dist(data('TW_K11_ARCH '),ARCH)<.001:raise ValueError('arch depth')
    if not math.dist(data('TW_K11_STEP '),[AXIS,TREAD])<.001:raise ValueError('west step')
    tracks=data('TW_K11_FOOT ')
    if len(tracks)!=len(PATHS):raise ValueError('missing walk')
    maximum=0.
    for values,(n,a,b) in zip(tracks,PATHS):
        if not (len(values)==n and abs(values[0]-a)<.002 and abs(values[-1]-b)<.002
                and all(math.isfinite(h) for h in values)):
            raise ValueError('walk endpoints')
        maximum=max(maximum,max(abs(x-y) for x,y in zip(values,values[1:])))
    if maximum>.006:raise ValueError('Kapitulna paving')
    if walking:
        results=data('TW_K11_WALK ')
        if len(results)!=3:raise ValueError('controller trials')
        for (axis,origin,end,depth,y,count),dx in zip(results,(-.25,0.,.25)):
            if not (abs(axis-AXIS)<.001 and origin==dx and abs(end-dx)<.02
                    and abs(depth-.469)<.012 and abs(y-TREAD)<.005
                    and type(count) is int and 8<=count<=45):
                raise ValueError('controller stopped before tread')
    return dict(capsules=sum(n for n,_,_ in PATHS),max_step=round(maximum,6),rays=9,
                tracks=len(PATHS),controller_trials=3 if walking else 0)
