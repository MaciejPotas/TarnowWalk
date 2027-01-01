"""Kapitulna 9 and the adjacent museum entrance."""
import json
import math

PATHS=[(56,8.959085,9.183664),(79,9.183664,9.513034),
       (56,8.947831,9.184559),(79,9.184559,9.496795),
       (56,8.947985,9.186115),(79,9.186115,9.490730),
       (46,9.521181,9.562506),(46,9.543900,9.586315),(46,9.564758,9.608337)]
GATE=[.147,.023,.023,.023,.147]
CROSSINGS=[(s,x) for s in (-1,1) for x in (-.76,0.,.76)]


def check(log,local=False,walking=False):
    lines=log.splitlines()
    def data(prefix):
        row,=[json.loads(line[len(prefix):]) for line in lines if line.startswith(prefix)]
        return row
    if local and data('TW660 access totals ')!=[0,0,0]:raise ValueError('unexpected neighbour')
    if lines.count('TW_ANNEX_D7CD planes=6 walls=9')!=1:raise ValueError('survey wing')
    if not math.dist(data('TW_K9_GATE '),GATE)<.001:raise ValueError('wicket or wall')
    tracks=data('TW_K9_FOOT ')
    if len(tracks)!=len(PATHS):raise ValueError('missing walk')
    maximum=0.
    for values,(n,a,b) in zip(tracks,PATHS):
        if not (len(values)==n and abs(values[0]-a)<.002 and abs(values[-1]-b)<.002
                and all(math.isfinite(h) for h in values)):
            raise ValueError('walk endpoints')
        maximum=max(maximum,max(abs(x-y) for x,y in zip(values,values[1:])))
    if maximum>.006:raise ValueError('Kapitulna paving')
    if walking:
        results=data('TW_K9_WALK ')
        if len(results)!=6:raise ValueError('controller trials')
        for (sign,origin,end,depth,count),(s,dx) in zip(results,CROSSINGS):
            if not (sign==s and origin==dx and abs(end-dx)<.02
                    and abs(depth*s+1.96)<.04 and type(count) is int and count==98):
                raise ValueError('museum gateway')
    return dict(capsules=sum(n for n,_,_ in PATHS),max_step=round(maximum,6),rays=5,
                tracks=len(PATHS),controller_trials=6 if walking else 0)
