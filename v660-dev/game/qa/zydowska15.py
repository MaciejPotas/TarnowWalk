"""Żydowska 15 between 13 and 17, including the two steps on Kręta."""
import json
import math

PROFILES={
    "MAT":[4.913206,4.928403,4.945744,4.895995,4.909865,4.922692],
    "FRONT":[4.898415,11.21,3.038683,7.589415,4.391161],
    "JOIN":[9.947342,20.944,20.098614],
}
TRACKS=[(4.783434,4.977342),(4.779924,4.97481),(4.775965,4.971904),
        (5.00049,4.870373),(4.994062,4.864642),(4.986808,4.858175)]

def check(log,local=False,gate=False,walking=False):
    lines=log.splitlines()
    def read(prefix):
        item,=[json.loads(line[len(prefix):]) for line in lines if line.startswith(prefix)]
        return item
    roofs={'DCF7':20,'DCF8':15}
    if not gate:roofs['DCF9']=13
    if local and read('TW_ARCH_SLOPES ')!=roofs:raise ValueError('roofs')
    if walking:
        for record,side in zip(read("TW_DCF8_WALK "),[-.223,0.,.223],strict=True):
            lane,x,z,h,first,second=record
            if lane!=side or not (abs(x-side)<.041 and abs(z-.421)<.025 and abs(h-5.244)<.012 and
                                  0<first<49 and 0<second<49 and first+second<=49):
                raise ValueError('approach on foot')
    scans=read('TW_DCF8_STEP ')
    for row,ground in zip(scans,[4.94655,4.929,4.908025],strict=True):
        if not math.dist(row,[5.244,5.067,ground,.110501])<.002:raise ValueError('Kreta 6 entry')
    for key,ref in PROFILES.items():
        if not math.dist(read('TW_DCF8_'+key+' '),ref)<.002:raise ValueError(key)
    routes=read('TW_DCF8_FOOT ')
    for t,(a,b) in zip(routes,TRACKS,strict=True):
        if len(t)!=48 or not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.004:
            raise ValueError('street or return')
    step=max(abs(a-b) for t in routes for a,b in zip(t,t[1:]))
    if step>.007:raise ValueError('paving')
    return dict(capsules=sum(map(len,routes)),max_step=round(step,6),entrance=scans)
