"""Rebuild estimated public grove coordinates against the current route and footprint meshes.
Tree groups digitised by hand against east.md aerials (Targeo Lwowska 14 and
Franciszkanska 6). Banks follow the two surveyed paths and river envelope.
No third-party imagery ships in game. Sizes and river groups are estimates.
"""
import json, math, struct, random
from pathlib import Path
src=Path(__file__).resolve().parents[2]/'v660'
if not src.is_dir():src=Path('../../game/v660')
load=lambda name:json.loads((src/(name+'.json')).read_bytes())
roads=load("ways")
terrain=(src/'terrain.bin').read_bytes()
X,Z,W,H=struct.unpack_from('<4i',terrain)
def ground(x,z):
 return struct.unpack_from('<3f',terrain,16+12*((round(z)-Z)*W+round(x)-X))
def dist(x,z,a,b):
 u,v=b[0]-a[0],b[1]-a[1]
 t=min(1.,max(.0,((x-a[0])*u+(z-a[1])*v)/max(1e-8,u*u+v*v)))
 return math.hypot(x-a[0]-u*t,z-a[1]-v*t)
def sep(x,z,p):
 return min(dist(x,z,a,b) for a,b in zip(p,p[1:]))
def close(x,z,p,r):
 if min(t[0] for t in p)-r>x or max(t[0] for t in p)+r<x or min(t[1] for t in p)-r>z or max(t[1] for t in p)+r<z:return False
 return True
def occupied(x,z,p):
 side=False
 for (a,b),(c,d) in zip(p,p[1:]+p[:1]):
  if (b>z)!=(d>z) and x<a+(c-a)*(z-b)/(d-b):side=not side
 return side or sep(x,z,p+[p[0]])<2.75
rng=random.Random(74101)
buildings=[p for name in ['blocks','parcels','extended','eastern','infill'] for row in load(name)
 for p in [row[0][1] if name=='infill' else row[1]] if p and max(t[0] for t in p)>250]
lines=[(key,p) for key,(_,_,p,*rest) in roads.items() if len(p)>1 and max(t[0] for t in p)>250]
bank=load('river')
trees=[]
def add(x,z,size,group):
 x,z=round(x),round(z)
 # Coast boundary uses six-metre terrain triangulation here.
 if (x,z)==(581,-75):x,z=582,-78
 h,lane,k=ground(x,z)
 if any(math.hypot(x-a,z-b)<max(4.05,(size+s)*1.69) for a,b,s,g in trees):return False
 if max(abs(ground(x+u,z+v)[0]-h) for u,v in [(1,0),(-1,0),(0,1),(0,-1)]) > .724:return False
 if k<0 or lane> -1.32 or (abs(x-446)<5.5 and 155<=z<=195):return False
 if any(close(x,z,p,7) and sep(x,z,p)<(5.4 if roads[key][1] not in ['footway','path','pedestrian','steps'] else 3.25) for key,p in lines):return False
 if any(close(x,z,p,4) and occupied(x,z,p) for p in buildings):return False
 if group in ['R','S'] and (sep(x,z,bank)<5.9 or (group=='S' and x<562 and 8.1<sep(x,z,bank)<13.9)):return False
 trees.append([x,z,round(size,3),group])
 return True
# North parcel and courtyard trees. Approx. 0.39 m/px, affine fit on common corners.
for group,tf,dots in [
 ('L',lambda u,v:(411.4+.394*(u-215)-.006*(v-396),-118.7+.006*(u-215)+.394*(v-396)),
 [(385,188),(385,240),(390,268),(482,241),(548,35),(542,82),(541,124),(540,152),(588,405),(619,395),(636,351),(684,465),(647,501),(608,513),(449,453),(457,503),(437,530)]),
 ('F',lambda u,v:(432.4+.396*(u-269)-.006*(v-190),-22+.006*(u-269)+.403*(v-190)),
 [(318,112),(312,72),(120,107),(96,139),(171,111),(195,298),(181,321),(171,345),(153,363),(110,365),(61,390),(42,405),(62,431),(84,432),(101,432),(148,414),(178,404),(207,393),(229,441),(224,475),(251,459),(270,424),(361,422),(409,440),(435,401),(467,391),(466,358),(417,338),(362,356),(522,388),(530,405),(552,348),(527,321),(572,385),(587,307),(560,465),(533,471),(541,505),(510,521),(610,469),(655,472),(617,277),(641,259),(717,231),(750,214),(694,244),(489,120),(467,104),(456,69),(480,48),(454,22)])]:
 for u,v in dots:
  a,b=tf(u,v)
  size=rng.uniform(1.05,1.76)
  for n in range(12):
   if add(a+rng.uniform(-1,1)*n*.39,b+rng.uniform(-1,1)*n*.39,size,group):break
for a,b,s in [(439,-33,1.41),(444,-28,1.23),(440,-53,1.52),(446,-43,1.32),(448,89,1.34),(434,98,1.66),(450,120,1.7),(433,130,1.35),(451,131,1.32),(431,211,1.51),(441,241,1.28),(427,247,1.39),(421,257,1.48),(424,275,1.39),(407,300,1.41),(428,-23,1.21),(438,58,1.24),(450,67,1.39),(431,104,1.45),(433,127,1.21),(451,141,1.66),(439,158,1.56),(454,155,1.75),(441,177,1.28),(453,178,1.36),(437,187,1.25),(454,188,1.11),(449,207,1.12),(430,219,1.33),(425,246,1.41),(410,255,1.55),(418,283,1.16),(421,290,1.38)]:
 add(a,b,s,'A')
# Riparian groups vary in age and leave openings to the water.
for side in [-1,1]:
 for (a,b),(c,d) in zip(bank[13:],bank[14:]):
  length=math.hypot(c-a,d-b)
  for _ in range(math.ceil(length*.37)):
   t=rng.random()
   offset=side*(rng.uniform(10.3,22) if side<0 else rng.choice([rng.uniform(6.6,8.2),rng.uniform(14.,21.7)]))
   x=a+(c-a)*t-(d-b)/length*offset
   z=b+(d-b)*t+(c-a)/length*offset
   if x<265 or x>614:continue
   add(x,z,rng.uniform(1.05,2.14),'R' if side<0 else 'S')
for group in 'LFARS':
 print(group,len([t for t in trees if t[-1]==group]))
for key in ['P'+str(i) for i in range(1,11)]:
 p=roads[key][2]
 print(key, min((round(sep(x,z,p),2),x,z) for x,z,s,g in trees))
if __name__=='__main__':
 path=src/'groves.json' if (Path(__file__).resolve().parents[2]/'v660').is_dir() else Path('groves.json')
 path.write_text(json.dumps(trees,separators=(',',':'))+'\n')

