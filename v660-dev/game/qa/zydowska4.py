"""Pedestrian and portal checks for Zydowska 4 and plac Rybny 9."""
import json
import math

ROUTES=[(64,6.826862,6.623662),(64,6.809151,6.606896),(64,6.790755,6.591682),
        (21,6.697177,6.779306),(21,6.678676,6.759479),(21,6.660264,6.738199),
        (64,6.939125,7.035929),(64,6.941937,7.039204),(64,6.944858,7.042565),
        (21,6.979204,6.966468),(21,6.986881,6.974054),(21,6.994555,6.981641)]
STEPS=[(6.900205,6.785758),(6.900205,6.765620),(6.900205,6.745157),
       (7.103122,6.963508),(7.103122,6.971094),(7.103122,6.978607)]


def check(log,local=False,walking=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and (data('TW_ARCH_SLOPES ')!=[{'D76E':9}] or
                  sum(s.startswith('TW_FOUR_WALL ') for s in lines)!=13):
        raise ValueError('missing survey walls or roof')
    probes,=data('TW_D76E_PORTALS ')
    if len(probes)!=6:raise ValueError('missing entrance')
    for sample,(lip,ground) in zip(probes,STEPS):
        if not (math.dist(sample,[lip,ground,.4185,.4185,.4185])<.002 and .09<sample[0]-sample[1]<.18):
            raise ValueError('tread or door collision')
    tracks,=data('TW_D76E_FOOT ')
    if len(tracks)!=len(ROUTES):raise ValueError('missing route')
    maximum=0.
    for values,(n,a,b) in zip(tracks,ROUTES):
        if not (len(values)==n and abs(values[0]-a)<.002 and abs(values[-1]-b)<.002
                and all(math.isfinite(h) for h in values)):
            raise ValueError('route endpoints')
        maximum=max(maximum,max(abs(x-y) for x,y in zip(values,values[1:])))
    if maximum>.007:raise ValueError('paving')
    if walking:
        results,=data('TW_D76E_WALK ')
        if len(results)!=6:raise ValueError('missing controller trial')
        for i,(axis,origin,end,depth,y,count) in enumerate(results):
            if not (axis==(1.091 if i<3 else 1.372) and origin==(-.25,0.,.25)[i%3]
                    and abs(end-origin)<.041 and .705<depth<.761 and abs(y-STEPS[i][0])<.012
                    and type(count) is int and 4<count<=45):
                raise ValueError('controller stopped before tread')
    return dict(capsules=sum(n for n,_,_ in ROUTES),max_step=round(maximum,6),rays=18,
                portals=2,tracks=12,controller_trials=6 if walking else 0)


def survey(folder,log):
    from pathlib import Path
    from test_zydowska_four import planes
    from mesh_audit import surfaces
    path=Path(__file__).resolve().parents[1]/'v660/parcels.json'
    rings={r[0]:r[1] for r in json.loads(path.read_bytes())}
    return planes(surfaces(folder,log),rings)
