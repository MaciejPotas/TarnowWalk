"""Extract LoD2 surfaces beyond the imported Rynek 14, 15 and 19 models.

Run with the archived geodata/rynek directory. Heights use the same local
ground datum as market_build60.py. X is east, Z south, Y vertical in Godot.
"""
import hashlib
import json
import math
from pathlib import Path
import sys

ASSETS=Path(__file__).resolve().parent/"v660"
HOUSES={"E154":(14,6.111517,5,4),"DDB4":(15,6.40396,0,5),"D7CC":(19,7.283637,1,0)}


def section(points,a,b):
    """Keep the right side in survey axes, east on 14/15, north on 19."""
    dx,dz=b[0]-a[0],b[1]-a[1]
    if math.hypot(dx,dz)<1:
        raise ValueError("degenerate return")
    def distance(p):
        return (p[0]-a[0])*dz-(p[1]-a[1])*dx
    result=[]
    for i,v in enumerate(points):
        u=points[i-1]
        lo,hi=distance(u),distance(v)
        if (lo<0)!=(hi<0):
            result.append([x+(y-x)*lo/(lo-hi) for x,y in zip(u,v)])
        if hi>=0:
            result.append(list(v))
    return [[round(x,6) for x in pt] for j,pt in enumerate(result)
            if math.dist(pt,result[j-1])>.0001]


def area(ring):
    return abs(sum(a[0]*b[1]-a[1]*b[0] for a,b in zip(ring,ring[1:]+ring[:1])))*.5


def extract(gis):
    city=(gis/"district.json").read_bytes()
    site=(gis/"market.json").read_bytes()
    originals=json.loads(site)["rows"]
    buildings=json.loads(city)["buildings"]
    lots={k:ring for k,ring,*_ in json.loads((ASSETS/"parcels.json").read_bytes())}
    out={"city_sha256":hashlib.sha256(city).hexdigest(),"market_sha256":hashlib.sha256(site).hexdigest(),"wings":{}}
    for key,(number,level,i,j) in HOUSES.items():
        old,=[r for r in originals if r["number"]==number]
        building,=[r for r in buildings if r["id"]==old["gml"] and r["id"].split("-")[3]==key]
        a,b=([old["ring"][n][0],-old["ring"][n][1]] for n in (i,j))
        surfaces=building["surfaces"]
        datum=min(pt[2] for s in surfaces for pt in s["rings"][0])
        wing=dict(source=building["id"],level=level,seam=[a,b],walls=[],roofs=[])
        for s in surfaces:
            raw,=s["rings"]
            points=[[x,-y,h-datum+level] for x,y,h in raw]
            if points[-1]==points[0]:
                points.pop()
            clipped=section(points,a,b)
            if len(clipped)<3:
                continue
            kind=s["kind"]
            if kind=="Ground":
                if [v[:2] for v in points]!=lots[key]:
                    raise ValueError((key,"different ground ring"))
                wing["ground"]=[v[:2] for v in clipped]
            elif kind=="Roof":
                if area(clipped)>.0001:
                    wing["roofs"].append(clipped)
            elif kind=="Wall":
                # Preserve the survey edge index even when clipped. The
                # model also contains vertical steps between roof planes.
                edge=None
                for n,q in enumerate(lots[key]):
                    if points[0][:2]==q and points[1][:2]==lots[key][n-1]:
                        edge=n
                if max(math.dist(v[:2],clipped[0][:2]) for v in clipped)>.01:
                    wing["walls"].append([edge,clipped])
            else:
                raise ValueError(kind)
        footprint=area(wing["ground"])
        coverage=sum(map(area,wing["roofs"]))
        if footprint<(70 if number==19 else 100) or abs(coverage-footprint)>.12:
            raise ValueError((key,footprint,coverage))
        out["wings"][key]=wing
    return out


if __name__=="__main__":
    data=extract(Path(sys.argv[1]))
    (ASSETS/"market_wings.json").write_text(json.dumps(data,indent=1)+"\n",encoding="utf-8")
    for key,wing in data["wings"].items():
        print(key,area(wing["ground"]),len(wing["roofs"]),[i for i,_ in wing["walls"]])
