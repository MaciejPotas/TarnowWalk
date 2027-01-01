"""Pedestrian passage between Wekslarska 15 and the hotel on Zakatna."""
from pathlib import Path
import math
import sys
import json

SIDE=[18.843315,7.014,5.629,3.603347,5.092347]
BAY=[386.602631,-77.212669,5.092347,.967,2.554]
COUNTS=[191]*3+[9]*3
STOPS=[(3.317063,3.660964),(3.296395,3.641392),(3.276447,3.622671),
       (3.67587,3.715524),(3.681239,3.721566),(3.685403,3.724746)]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'DC37':24},{'E6DF':6}]:raise ValueError('roofs')
    clearance,=data('TW_W15_SILL ')
    if not .061<clearance<.064:raise ValueError('hotel parapet')
    side,=data('TW_W15_SIDE ')
    if not math.dist(side,SIDE)<.001:raise ValueError('wall')
    bay,=[r for r in data('TW660 bay ') if r[0]=='DC37' and r[1] in (0,8)]
    if bay[1:5]!=[8,0,0,False] or not math.dist(bay[5:],BAY)<.001:raise ValueError('grille')
    if any(v[0]=='DC37' and v[1] in (0,8) for v in data('TW660 door paving ')):
        raise ValueError('unexpected side entrance')
    tracks,=data('TW_W15_LANE ')
    if list(map(len,tracks))!=COUNTS or any(
            not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.006
            for t,(a,b) in zip(tracks,STOPS)):raise ValueError('routes')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.009:raise ValueError('step')
    return dict(openings=1,hotel_approaches=3,
                capsules=sum(map(len,tracks)),max_step=round(step,6))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
