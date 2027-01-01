"""Seven entrances, four facades and the existing paving seam at Piekarska."""
import json
import math

STEPS=[(7.38,7.393205,1.102),(11.04,7.186147,1.346),(3.149,7.237448,1.209),
       (1.997,7.80813,1.329),(9.314,7.596637,1.416),(13.149,7.484953,1.416),(5.66,7.47654,1.409)]
DEPTH=[.4185,.4185,.3575,.510,.4185,.4185,.4185]
ROUTES=[182]*3+[17]*6+[182]*3+[17]*3+[182]*3+[17]*9+[96]*3+[17]*3
SEAMS={27:60,28:59,29:57}

def check(log,local=False,walking=False):
    lines=log.splitlines()
    def data(key):
        return [json.loads(v.split(' ',1)[1]) for v in lines if v.startswith('TW_E08B_'+key+' ')]
    if local and (data('RIM')!=[84] or sum(v.startswith('TW_E08B_SURVEY 138 ') for v in lines)!=1 or
                  lines.count('TW_ARCH_SLOPES {"D76E":9}')!=1):
        raise ValueError('incomplete corner survey')
    steps=data('STEP')
    if len(steps)!=7 or not all(math.dist(a[2:],b)<.002 for a,b in zip(steps,STEPS)):
        raise ValueError('changed entry')
    probes,=data('PORTALS')
    if len(probes)!=21:raise ValueError('incomplete threshold checks')
    for i,(top,ground,*hits) in enumerate(probes):
        if not (abs(top-STEPS[i//3][1])<.002 and .035<top-ground<.185 and
                math.dist(hits,[DEPTH[i//3]]*3)<.002):
            raise ValueError('door collision or step height')
    routes,=data('FOOT')
    if list(map(len,routes))!=ROUTES:raise ValueError('incomplete paving')
    maximum=seam=incline=0.
    for i,route in enumerate(routes):
        if not all(6.56<h<8.05 for h in route):raise ValueError('ground height')
        for j,(a,b) in enumerate(zip(route,route[1:])):
            if SEAMS.get(i)==j:seam=max(seam,abs(a-b))
            elif i in SEAMS and 48<=j<SEAMS[i]:incline=max(incline,abs(a-b))
            else:maximum=max(maximum,abs(a-b))
    if maximum>.007 or incline>.0075 or seam>.046:raise ValueError('paving discontinuity')
    if walking:
        trials,=data('WALK')
        cross,=data('CROSS')
        if len(trials)!=21 or len(cross)!=6:raise ValueError('missing walk')
        for i,(x,start,end,gap,y,frames) in enumerate(trials):
            axis,top,_=STEPS[i//3]
            if not (x==axis and start==(-.25,0.,.25)[i%3] and abs(end-start)<.041 and
                    abs(gap-DEPTH[i//3]-.31)<.018 and abs(y-top)<.012 and type(frames) is int and 4<frames<=45):
                raise ValueError('unreachable step')
        for i,(offset,direction,travel,side,airborne) in enumerate(cross):
            if not (offset==(1.419,1.641,1.841)[i//2] and direction==(-1,1)[i%2] and
                    2.54<travel<2.8 and abs(side)<.055 and airborne==0):
                raise ValueError('Piekarska crossing')
    return dict(capsules=sum(ROUTES),tracks=len(ROUTES),rays=63,entries=7,max_step=round(maximum,6),
                approach=round(incline,6),paving_seam=round(seam,6),controller_trials=21 if walking else 0,crossings=6 if walking else 0)
