"""Check both streets, rear entries and surveyed openings at Brama Pilznenska 5."""
import json
from pathlib import Path
import sys

AXES={1:[2.783,6.263,9.744,13.224],22:[1.886,5.257],23:[1.368],
      0:[1.877,5.257,8.637,12.017,15.397],3:[1.529,4.586],5:[2.099],7:[1.831],
      10:[1.825],15:[1.471,4.412],18:[1.308,3.925],20:[1.437,4.312]}
DOORS={(1,2):(402.10196,-117.21371,4.62282,3.02035),
       (1,3):(398.58847,-116.64012,4.40096,2.45007),
       (22,1):(414.81122,-95.20195,4.08,3.112),
       (0,1):(413.3815,-105.07199,4.19335,2.8853),
       (3,1):(402.89252,-101.36501,4.27238,2.77324),
       (20,1):(404.4725,-88.1425,4.10349,3.11102)}
STOPS=[(3.2317,2.9459),(2.9459,2.3568),(3.109,3.1137),(3.1153,3.12),(3.1216,3.1264),
       (3.1712,3.1749),(3.1777,3.1813),(3.1845,3.1876),(2.5101,2.5024),(2.5196,2.5121),
       (2.5291,2.5219),(2.7397,2.7335),(2.7471,2.7409),(2.7546,2.7483),(2.8865,2.8707),
       (2.8771,2.8611),(2.8675,2.8515),(2.5428,2.5087),(2.5287,2.4947),(2.516,2.4805)]
COUNTS=[139,245]+[11]*18

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'E094':41}]:raise ValueError('roof')
    (bays,doors),=data('TW_BP5 ')
    tracks,=data('TW_BP5_FOOT ')
    if len(doors)!=6 or len(bays)!=69 or list(map(len,tracks))!=COUNTS:raise ValueError('count')
    expected={(s,k,i):x for s,row in AXES.items() for i,x in enumerate(row) for k in range(3)}
    expected.update({(1,0,2):9.411,(1,0,3):12.971})
    for s,k,i,x,y,w,h,door in bays:
        if (abs(expected.pop((s,k,i),-999)-x)>.002 or door!=(not k and (s,i) in DOORS)
                or not (1.12<w<2.36 and 1.91<h<3.12)):
            raise ValueError('axis')
        if k:
            level=[0,8.492,12.027][k] if s in (0,1,22,23) else 4.639+3.713*k
            if abs(y-level)>.002:raise ValueError('upper')
        elif not 4.07<y<4.65:raise ValueError('ground')
        if door and sum(abs(a-b) for a,b in zip([y,h],DOORS[s,i][2:]))>.002:raise ValueError('opening')
    paths=[v for v in data('TW660 access path ') if v[0]=='E094']
    paving=[v for v in data('TW660 door paving ') if v[0]=='E094']
    if len(paths)!=6 or len(paving)!=6:raise ValueError('probes')
    remaining=DOORS.copy()
    for s,i,x,z,y,h in doors:
        if (s,i) not in remaining or sum(abs(a-b) for a,b in zip(remaining.pop((s,i)),[x,z,y,h]))>.001:
            raise ValueError('door position')
        path,=[v for v in paths if sum(abs(a-b) for a,b in zip(v[1:5],[x,z,y,h]))<.001]
        if len(path[-1])!=3 or not all(a is not None and abs(a-y+h*.5)<.055 and node and miss is not None
                and 0<=miss<.001 and wall.endswith('/Lot_E094') for a,node,miss,wall in path[-1]):
            raise ValueError('approach')
        edge,=[v for v in paving if v[1:3]==[s,i]]
        if len(edge[4])!=5 or not all(t and abs(t[0])<.018 and t[1]>.99 and
                0<=t[2]<len(edge[3]) and t[3]==[] for t in edge[4]):raise ValueError('threshold')
    if any(abs(t[0]-a)+abs(t[-1]-b)>.006 for t,(a,b) in zip(tracks,STOPS)):raise ValueError('route')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.007:raise ValueError('step')
    return dict(bays=len(bays),doors=len(doors),approaches=18,thresholds=30,
                capsules=sum(map(len,tracks)),max_step=round(step,6))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
