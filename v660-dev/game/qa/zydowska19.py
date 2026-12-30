"""Facade and walk checks shared by the small scene and Windows survey."""
import json
from pathlib import Path
import sys

UPPER=[1.29,3.588,5.936,8.243,11.771,14.093]
DOORS=[1.747,11.238,14.014]
STEPS=[2,0,1]

def check(log):
    lines=log.splitlines()
    def values(tag):
        return [json.loads(v[len(tag):]) for v in lines if v.startswith(tag)]
    (bays,sills),=values("TW_Z19 ")
    (tracks,walk),=values("TW_Z19_TRACES ")
    if len(bays)!=17 or len(sills)!=3 or len(tracks)!=9 or len(walk)!=78:
        raise ValueError("incomplete Zydowska 19")
    for level,y in [(1,9.244),(2,12.417)]:
        row=sorted(v for v in bays if v[0]==level)
        if [v[2] for v in row]!=UPPER or any(v[3]!=y or v[6] for v in row):
            raise ValueError("upper bays")
    ground=sorted(v for v in bays if v[0]==0)
    if [v[2] for v in ground]!=DOORS+[3.444,8.959] or [v[6] for v in ground]!=[True]*3+[False]*2:
        raise ValueError("shop window or entrance")
    delta=max(abs(a-b) for a,b in zip(walk,walk[1:]))
    if delta>.04 or not all(3.3<h<4.2 for h in walk):
        raise ValueError("uneven footway")
    for i,x in enumerate(DOORS):
        k,center,width,count,start,top=sills[i]
        if (k!=i or count!=STEPS[i] or abs(top-start-count*.139)>.001 or
                abs(center-x)+ground[i][4]*.5>width*.5 or abs(top-ground[i][3]+ground[i][5]*.5)>.001):
            raise ValueError("step alignment")
        for j,dx in enumerate([-.364,0.,.364]):
            door,offset,heights=tracks[i*3+j]
            if (i!=door or dx!=offset or len(heights)!=count+1 or abs(top-heights[-1])>.032
                    or any(not .095<b-a<.19 for a,b in zip(heights,heights[1:]))):
                raise ValueError("step or clearance")
    paths=[v for v in values("TW660 access path ") if v[0]=="DCF6"]
    if len(paths)!=3:
        raise ValueError("duplicate or missing entry")
    for v,bay in zip(sorted(paths,key=lambda v:-v[2]),ground):
        if abs(v[1]-369.05+.235377*bay[2])>.002 or abs(v[2]+130.38+.971904*bay[2])>.002:
            raise ValueError("door does not line up with the opening")
        if abs(v[3]-bay[3])>.001 or abs(v[4]-bay[5])>.001 or len(v[-1])!=3 or not all(
                h is not None and name and miss is not None and 0<=miss<.002 and wall.endswith('/Lot_DCF6')
                for h,name,miss,wall in v[-1]):
            raise ValueError("door centre or approach")
    paving=[v for v in values("TW660 door paving ") if v[0]=="DCF6"]
    if sorted((v[1],v[2]) for v in paving)!=[(7,i) for i in range(3)] or not all(
            len(v[-1])==5 and all(hit and abs(hit[0])<.04 and hit[1]>.99 and hit[3]==[]
            and 0<=hit[2]<len(v[3]) for hit in v[-1]) for v in paving):
        raise ValueError("missing floor or blocked threshold")
    return dict(front_bays=17,doors=3,traces=sum(len(t[2]) for t in tracks),street=78,
                max_step=round(delta,5),rays=9,thresholds=15)

if __name__=="__main__":
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
