"""Additional estimated tree groups around three urban gateways.
Use the same rejection mask as groves.py, preserving all earlier trees."""
from pathlib import Path
import json, random, math
from groves import ground, occupied, sep, close, load, roads, src
def spread():
    old=[r for r in load("groves") if r[3]!="V"]
    buildings=[p for name in ['blocks','parcels','extended','eastern','infill'] for row in load(name)
     for p in [row[0][1] if name=='infill' else row[1]] if p and max(t[0] for t in p)>-15]
    additions=Path(__file__).with_name("east_lots.json")
    if additions.exists():
        buildings.extend(row[1] for row in json.loads(additions.read_bytes()))
    buildings.append([[52.02,-430.99],[58.13,-430.56],[58.62,-435.90],[52.72,-436.37]])
    paths=[v[2] for v in roads.values() if len(v[2])>1 and max(t[0] for t in v[2])>-15]
    rng=random.Random(58273)
    areas=[(34,124,-444,-386,24),(561,646,-208,-116,18),(362,466,318,339,10)]
    for x1,x2,z1,z2,count in areas:
        for i in range(1200):
            if count<=0:break
            x=round(rng.randint(x1,x2)/6)*6
            z=round(rng.randint(z1,z2)/6)*6
            if x1>=561 and abs(z+153+.223*(x-550))<8:continue
            if z1<-360 and abs(x-73+.18*(z+430))<8:continue
            if z1>313 and abs(z-318+.161*(x-408))<5:continue
            if any(math.hypot(x-a,z-b)<6.7 for a,b,*_ in old):continue
            if ground(x,z)[2]<0 or ground(x,z)[1]>-2.:continue
            if any(close(x,z,p,9) and sep(x,z,p)<8 for p in paths):continue
            if any(close(x,z,p,4) and occupied(x,z,p) for p in buildings):continue
            count-=1
            old.append([x,z,round(rng.uniform(1.09,2.1),3),"V"])
    print("GROVE_TOTAL",len(old))
    return old
if __name__=="__main__":
    import sys
    out=Path(sys.argv[1]) if len(sys.argv)>1 else src/'groves.json'
    out.write_text(json.dumps(spread(),separators=(',',':'))+'\n',encoding='utf-8')

