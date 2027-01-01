"""Plac Rybny 8 school entrance, pavement and player trials."""
import json
import math

ROUTES=[(76,6.428905,6.753066),(67,6.753066,6.943117),(76,6.431843,6.755633),
        (67,6.755633,6.946981),(76,6.434297,6.757757),(67,6.757757,6.950162),
        (21,6.727871,6.719546),(21,6.738034,6.72933),(21,6.747972,6.739161)]
STEPS=[(6.837748,h) for h in (6.717196,6.726912,6.736663)]


def check(log,local=False,walking=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'E08E':7}]:
        raise ValueError('missing school roof')
    tread,=data('TW_E08E_STEP ')
    if math.dist(tread,[6.858417,6.837748])>.001:raise ValueError('school entrance')
    probes,=data('TW_E08E_PORTALS ')
    if len(probes)!=3:raise ValueError('missing entrance')
    for sample,(lip,ground) in zip(probes,STEPS):
        if not (math.dist(sample,[lip,ground,.4185,.4185,.4185])<.002 and .09<sample[0]-sample[1]<.18):
            raise ValueError('tread or door collision')
    tracks,=data('TW_E08E_FOOT ')
    if len(tracks)!=len(ROUTES):raise ValueError('missing route')
    maximum=0.
    for values,(n,a,b) in zip(tracks,ROUTES):
        if not (len(values)==n and abs(values[0]-a)<.002 and abs(values[-1]-b)<.002
                and all(math.isfinite(h) for h in values)):
            raise ValueError('route endpoints')
        maximum=max(maximum,max(abs(x-y) for x,y in zip(values,values[1:])))
    if maximum>.007:raise ValueError('paving')
    if walking:
        results,=data('TW_E08E_WALK ')
        if len(results)!=3:raise ValueError('missing controller trial')
        for i,(axis,origin,end,depth,y,count) in enumerate(results):
            if not (abs(axis-6.858417)<.001 and origin==(-.25,0.,.25)[i%3]
                    and abs(end-origin)<.041 and .705<depth<.761 and abs(y-STEPS[i][0])<.012
                    and type(count) is int and 4<count<=45):
                raise ValueError('controller stopped before tread')
    return dict(capsules=sum(n for n,_,_ in ROUTES),max_step=round(maximum,6),rays=9,
                portals=1,tracks=9,controller_trials=3 if walking else 0)
