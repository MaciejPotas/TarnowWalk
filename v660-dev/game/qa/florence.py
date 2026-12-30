"""Cross-street checks at the former PTTK entrance, Zydowska 18-20."""
import json
from pathlib import Path
import sys

DOORS=[('DD16',5,371.271,-147.686),('E091',3,367.769,-151.557),('E091',0,368.643,-153.410)]
ARC=[.557,1.168,1.779,2.39,3.001,3.612,4.223]
AXES={('DD16',1):[.867],('DD16',3):[1.456,3.204],('DD16',5):[1.245],
      ('E091',3):[.866,2.497,4.128],('E091',0):[1.572,4.716,7.861,11.005,14.149,17.293]}

def check(log,area=None):
    rows=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in rows if v.startswith(prefix)]
    if area:
        if data("TW_ARCH_SLOPES ")!=[dict(DD16=67,E091=6)]:
            raise ValueError("roof samples")
        if area!="florence":
            (front,groups),=data("TW_22_JOIN ")
            if len(front)!=7 or groups!=[[2.0715,3.5],[7.4615,5.496],[12.82,3.453]]:
                raise ValueError("missing adjoining frontage")
    if any(v[:2]==["E092",3] for v in data("TW660 bay ")):
        raise ValueError("shared wall openings")
    (bays,doors,arc),=data("TW_FLORENCE ")
    (tracks,headroom),=data("TW_ARCH_WALK ")
    if len(bays)!=26 or len(doors)!=3 or arc!=ARC:
        raise ValueError("geometry, doors or arcades")
    for (lot,side),axes in AXES.items():
        upper=sorted(round(v[4],3) for v in bays if v[:3]==[lot,side,1])
        if upper!=axes:
            raise ValueError("upper bays")
    paths=data("TW660 access path ")
    landings=data("TW660 door paving ")
    for (lot,side,x,z),(key,face,px,pz,y) in zip(DOORS,doors):
        if (key,face)!=(lot,side) or abs(px-x)+abs(pz-z)>.002 or not 3.13<y<3.41:
            raise ValueError("entry position")
        door,=[v for v in bays if v[:2]==[key,side] and v[8]]
        path,=[v for v in paths if v[0]==key and abs(v[1]-px)+abs(v[2]-pz)<.002]
        if (abs(path[3]-door[5])>.001 or abs(path[4]-door[7])>.001 or abs(path[3]-path[4]/2-y)>.001
            or len(path[7])!=3 or not all(h is not None and abs(h-y)<.09 and name and miss is not None
            and 0<=miss<.002 and wall.endswith('/Lot_'+key) for h,name,miss,wall in path[7])):
            raise ValueError("door centre or approach")
        landing,=[v for v in landings if v[:3]==[key,side,0]]
        if len(landing[4])!=5 or not all(v and abs(v[0])<.04 and v[1]>.99 and
                0<=v[2]<len(landing[3]) and v[3]==[] for v in landing[4]):
            raise ValueError("threshold")
    if len(headroom)!=3 or not all(4.08<v<4.18 for v in headroom):
        raise ValueError("soffit clearance")
    if len(tracks)!=3 or not all(len(row)==75 and all(2.7<h<3.6 for h in row) for row in tracks):
        raise ValueError("passage samples")
    step=max(abs(a-b) for row in tracks for a,b in zip(row,row[1:]))
    if step>.035:
        raise ValueError("passage step")
    return dict(bays=len(bays),arcades=len(arc),entries=3,thresholds=15,approaches=9,
                capsules=225,clearance=round(min(headroom),4),max_step=round(step,6))

if __name__=="__main__":
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
