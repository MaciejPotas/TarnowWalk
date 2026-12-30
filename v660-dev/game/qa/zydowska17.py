"""Audit Zydowska 17 at the seven street axes and the arch on Kreta."""
from pathlib import Path
import sys
import json

UPPER=[1.061,3.376,5.935,8.314,10.711,13.286,15.542]
LOWER=[1.061,3.376,5.935,8.314,10.931,13.251,15.287]
DOORS={(2,1):(356.46069,-144.88629,4.18958,7.084),(3,4):(348.92993,-144.31570,4.55316,7.189),
       (4,5):(346.6178,-144.13319,4.66481,7.127),(6,0):(349.06,-124.49,4.85599,7.72799)}
ROUTES=[(35,3.952,4.256),(35,3.936,4.224),(52,4.262,4.590),(52,4.227,4.579),
        (31,4.599,4.809),(31,4.588,4.779),(56,4.881,4.808),(56,4.869,4.823)]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if [v for v in lines if v.startswith('TW_Z17_CORNER ')]!=['TW_Z17_CORNER Lot_DCF3']:
        raise ValueError('missing return wall')
    if local and data('TW_ARCH_SLOPES ')!=[{'DCF7':20}]:
        raise ValueError('roof planes')
    (bays,doors,vents),=data('TW_Z17 ')
    tracks,=data('TW_Z17_FOOT ')
    if len(bays)!=39 or len(tracks)!=8 or vents!=[[1.117,15.743],[8.202,15.721]]:
        raise ValueError('clerestory, count or path')
    seen=set()
    for s,k,i,x,y,w,h,door in bays:
        if ((s,k,i) in seen or not (.92<w<2.24 and 1.51<h<2.94 and 5.4<y<15.26)
                or door!=(k==0 and (s,i) in DOORS)):
            raise ValueError('opening')
        seen.add((s,k,i))
        if door and abs(y-h*.5-DOORS[s,i][2])>.002:
            raise ValueError('cut level')
        if s in (2,3,4):
            if (k not in range(3) or i not in range(7) or [2,2,3,3,3,4,4][i]!=s
                    or abs(x-(UPPER if k else LOWER)[i])>.002):
                raise ValueError('seven axes')
            if k and abs(y-[0.,9.395,12.837][k])>.002:
                raise ValueError('floor')
        elif s==6:
            if k not in (0,1) or i or abs(x-1.7539)>.001 or (not k and abs(w-2.228)>.001):
                raise ValueError('Kreta')
        elif s not in (10,12) or k not in range(4) or i not in range(2):
            raise ValueError('party wall')
    paths=[v for v in data('TW660 access path ') if v[0]=='DCF7']
    paving=[v for v in data('TW660 door paving ') if v[0]=='DCF7']
    if (len(doors)!=4 or {(v[0],v[1]) for v in doors}!=DOORS.keys() or len(paths)!=4
            or len(paving)!=4 or {(v[1],v[2]) for v in paving}!=DOORS.keys()):
        raise ValueError('door count')
    for s,i,x,z,y,h in doors:
        a,b,lo,hi=DOORS[s,i]
        if abs(a-x)+abs(b-z)+abs(y-h*.5-lo)+abs(y+h*.5-hi)>.002:
            raise ValueError('door')
        path,=[v for v in paths if abs(x-v[1])+abs(z-v[2])+abs(y-v[3])+abs(h-v[4])<.002]
        if len(path[-1])!=3 or not all(f is not None and abs(f-lo)<.066 and name and miss is not None
                and 0<=miss<.002 and wall.endswith('/Lot_DCF7') for f,name,miss,wall in path[-1]):
            raise ValueError('path')
    for _,s,i,nodes,points in paving:
        if len(points)!=5 or not all(v and abs(v[0])<.035 and v[1]>.99 and
                0<=v[2]<len(nodes) and v[3]==[] for v in points):
            raise ValueError('threshold')
    for track,(n,a,b) in zip(tracks,ROUTES):
        if len(track)!=n or abs(track[0]-a)+abs(track[-1]-b)>.008:
            raise ValueError('path ends')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.016:
        raise ValueError('paving')
    return dict(bays=len(bays),doors=4,approaches=12,thresholds=20,vents=2,
                capsules=sum(map(len,tracks)),bend=62,wall='Lot_DCF3',max_step=round(step,6))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
