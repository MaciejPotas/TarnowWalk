"""Audit the three arches and the two turns from Wekslarska to Bibi Sary."""
import json
import math
from pathlib import Path
import sys

UPPER=[1.918,5.044,8.225,11.476,14.555]
LOWER=[1.774,4.608,7.981,11.574,14.286]
STARA=[1.964,5.249,8.899,12.285,15.683,19.274]
REAR=[2.211,4.739,7.912,10.947,14.032]
GRILLES=[(7.033683,1.194,2.714634),(7.071343,1.194,2.639313)]
AXES={(0,0):LOWER,(0,1):UPPER,(4,0):STARA,(4,1):STARA,(2,0):REAR,(2,1):REAR}
DOORS={(0,1):(337.37735,-85.50737,7.128465,2.859069),
       (0,2):(340.59613,-86.515594,7.321964,3.324071),
       (0,3):(344.024872,-87.589577,7.123754,3.018492),
       (2,2):(332.776886,-113.83152,6.673703,2.398593)}
ARCHES=[[1,4.608,.7435,7.8145,8.558],[2,7.981,1.383,7.601,8.984],[3,11.574,.758,7.875,8.633]]
DROP={(0,1):(-.00116,.0188,.04241),(0,2):(-.00123,.01661,.03842),
      (0,3):(-.00052,.01265,.03396),(2,2):(.00963,.03044,.04975)}
STOPS=[(5.15659,5.67778),(5.67778,5.71127),(5.71127,5.68884),(5.68884,5.68509),
       (5.68509,5.51828),(5.70325,5.64428),(5.6999,5.63538),(5.69655,5.63099),
       (5.66433,5.60397),(5.66097,5.59884),(5.65758,5.59425),(5.62039,5.56234),
       (5.61495,5.55519),(5.60808,5.54803),(5.45464,5.41368),(5.46628,5.42362),(5.47266,5.43328)]
COUNTS=[117,25,207,31,129]+[19]*12

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'DCF5':30}]:raise ValueError('roof')
    (bays,doors,arches),=data('TW_W4 ')
    tracks,=data('TW_W4_FOOT ')
    if len(doors)!=4 or len(bays)!=32 or list(map(len,tracks))!=COUNTS:raise ValueError('count')
    if len(arches)!=3 or any(len(row)!=5 or not math.dist(row,ref)<.001
                            for row,ref in zip(arches,ARCHES)):raise ValueError('arch')
    expected={(s,k,i):x for (s,k),row in AXES.items() for i,x in enumerate(row)}
    for s,k,i,x,y,w,h,door in bays:
        if (not abs(expected.pop((s,k,i),-999)-x)<.002 or door!=(not k and (s,i) in DOORS)
                or not (1.09<w<2.77 and 1.8<h<3.33)):
            raise ValueError('axis')
        if door:
            if not math.dist((y,h),DOORS[s,i][2:])<.001:raise ValueError('door height')
            if not s and abs(w-ARCHES[i-1][2]*2)>.001:raise ValueError('arch width')
        elif s==2 and k==0 and i in (0,1):
            if not math.dist((y,w,h),GRILLES[i])<.001:raise ValueError('grille')
        elif not (11.4<y<11.61 if k else 7.1<y<7.36):raise ValueError('storey')
    paths=[v for v in data('TW660 access path ') if v[0]=='DCF5']
    paving=[v for v in data('TW660 door paving ') if v[0]=='DCF5']
    if len(paths)!=4 or len(paving)!=4:raise ValueError('probes')
    remaining=DOORS.copy()
    for s,i,x,z,y,h in doors:
        if (s,i) not in remaining or not math.dist(remaining.pop((s,i)),[x,z,y,h])<.001:
            raise ValueError('door position')
        path,=[v for v in paths if math.dist(v[1:5],[x,z,y,h])<.001]
        if len(path[-1])!=3:raise ValueError('path')
        for j,(a,node,miss,wall) in enumerate(path[-1]):
            if not (a is not None and abs(a-y+h*.5+DROP[s,i][j])<.003 and node and miss is not None
                    and 0<=miss<.001 and wall.endswith('/Lot_DCF5')):raise ValueError('approach')
        edge,=[v for v in paving if v[1:3]==[s,i]]
        if len(edge[4])!=5 or not all(t and abs(t[0])<.024 and t[1]>.99 and t[3]==[]
                and 0<=t[2]<len(edge[3]) for t in edge[4]):raise ValueError('threshold')
    if any(not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.006
           for t,(a,b) in zip(tracks,STOPS)):raise ValueError('route')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.01:raise ValueError('step')
    return dict(bays=len(bays),doors=len(doors),approaches=12,thresholds=20,arches=3,
                capsules=sum(map(len,tracks)),max_step=round(step,6))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
