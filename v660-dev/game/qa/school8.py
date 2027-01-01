"""Plac Rybny 8 school entrance, pavement and player trials."""
import json
import math

ROUTES=[(76,7.165804,6.753066),(67,6.753066,6.943117),(76,7.16123,6.755633),
        (67,6.755633,6.946981),(76,7.157741,6.757757),(67,6.757757,6.950162),
        (21,6.727871,6.719546),(21,6.738034,6.72933),(21,6.747972,6.739161)]
STEPS=[(6.837748,h) for h in (6.717196,6.726912,6.736663)]


def check(log,local=False,walking=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'E08E':7}]:
        raise ValueError('missing school roof')
    if local and sum(s.startswith('TW_E08E_BACKING ') for s in lines)!=3:
        raise ValueError('missing survey wall behind lights')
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
    for i,(values,(n,a,b)) in enumerate(zip(tracks,ROUTES)):
        if not (len(values)==n and abs(values[0]-a)<.002 and abs(values[-1]-b)<.002
                and all(math.isfinite(h) for h in values)):
            raise ValueError('route endpoints')
        for j,(x,y) in enumerate(zip(values,values[1:])):
            taper=i in (0,2,4) and j<36
            if abs(x-y)>(.0205 if taper else .007):raise ValueError('paving')
            maximum=max(maximum,abs(x-y))
    if local and data('TW_E08E_TAPER ')!=[720]:
        raise ValueError('missing Rybny walk taper')
    if walking:
        crossings,=data('TW_E08E_CROSS ')
        if len(crossings)!=6:raise ValueError('missing taper crossing')
        for i,(lateral,sign,travel,drift,airborne) in enumerate(crossings):
            if not (lateral==(1.419,1.641,1.841)[i//2] and sign==(-1,1)[i%2]
                    and 4.65<travel<4.96 and abs(drift)<.03 and airborne==0):
                raise ValueError('taper movement')
        results,=data('TW_E08E_WALK ')
        if len(results)!=3:raise ValueError('missing controller trial')
        for i,(axis,origin,end,depth,y,count) in enumerate(results):
            if not (abs(axis-6.858417)<.001 and origin==(-.25,0.,.25)[i%3]
                    and abs(end-origin)<.041 and .705<depth<.761 and abs(y-STEPS[i][0])<.012
                    and type(count) is int and 4<count<=45):
                raise ValueError('controller stopped before tread')
    return dict(capsules=sum(n for n,_,_ in ROUTES),max_step=round(maximum,6),rays=9,
                portals=1,tracks=9,crossings=6 if walking else 0,controller_trials=3 if walking else 0)
