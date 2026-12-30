"""Pedestrian access and measured opening checks at the former Dom Wycieczkowy."""
import json
from pathlib import Path
import sys

AXES=[1.863,4.396,6.879]
GATES=[1.731,5.691]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    (bays,doors),=data('TW_16 ')
    (lanes,checks),=data('TW_16_LANES ')
    if len(bays)!=5 or len(doors)!=2 or [b[1] for b in bays]!=AXES+GATES or [v[-1] for v in bays]!=[False]*3+[True]*2:
        raise ValueError('front axes')
    if local and [row for row in data('TW_ARCH_SLOPES ') if 'E090' in row]!=[{"E090":36}]:
        raise ValueError('roof surface')
    for i,b in enumerate(bays[:3]):
        if b[:5]!=[i,AXES[i],8.688,10.758,1.239]:
            raise ValueError('upper windows')
    if len(lanes)!=2 or not all(len(row)==52 and all(3.2<h<4.2 for h in row) for row in lanes):
        raise ValueError('front walk')
    rise=max(abs(a-b) for row in lanes for a,b in zip(row,row[1:]))
    if rise>.04:
        raise ValueError('paving')
    if len(checks)!=6 or not all(x==GATES[i//3] and dx==[-.394,0.,.394][i%3] and 0<=delta<.002
            for i,(x,dx,delta) in enumerate(checks)):
        raise ValueError('wall contact')
    for i,(x,z,foot) in enumerate(doors):
        k,station,low,top,w,door=bays[i+3]
        if (k!=i or abs(x-355.66-.994397*station)>.002 or abs(z+150.33+.105709*station)>.002 or
                not 3.2<foot<4.2 or abs(w-[1.282,2.586][i])>.002 or abs(foot-low)>.002 or
                abs(top-[6.537,7.739][i])>.002):
            raise ValueError('dimensions')
        path,=[v for v in data("TW660 access path ") if v[0]=="E090" and abs(v[1]-x)+abs(v[2]-z)<.002]
        if (abs(path[4]-(top-foot))>.002 or abs(path[3]-(foot+top)*.5)>.001 or len(path[-1])!=3 or not all(
                h is not None and abs(h-foot)<.1 and name and miss is not None and
                0<=miss<.002 and wall.endswith('/Lot_E090') for h,name,miss,wall in path[-1])):
            raise ValueError('centre or approach')
        landing,=[v for v in data("TW660 door paving ") if v[:3]==["E090",7,i]]
        if len(landing[4])!=5 or not all(v and abs(v[0])<.08 and v[1]>.99 and
                0<=v[2]<len(landing[3]) and v[3]==[] for v in landing[4]):
            raise ValueError('threshold')
    return dict(front_bays=5,gates=2,capsules=104,rays=6,approaches=6,thresholds=10,max_step=round(rise,6))

if __name__=="__main__":
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
