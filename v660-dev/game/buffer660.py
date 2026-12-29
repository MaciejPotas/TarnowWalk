"""Audit building shells along the full length of included OSM ways."""
import json, csv, gzip, math, sys, collections
from pathlib import Path
src=Path(__file__).parent
assets=src/'v660'
gis=src.parent/'ref/TarnowWalk/geodata'
output=src/'docs/v660'
parcels=json.loads((assets/'parcels.json').read_bytes())
inventory=list(csv.DictReader((output/'building_inventory.csv').open(encoding='utf-8-sig')))
known={r[0] for r in parcels}
ways=json.loads((assets/'ways.json').read_bytes())
pts=[]
for way,(name,t,p,surf) in ways.items():
 for a,b in zip(p,p[1:]):
  steps=math.ceil(math.dist(a,b)/3)
  for j in range(steps+1):
   if steps:pts.append((name,(a[0]+(b[0]-a[0])*j/steps,a[1]+(b[1]-a[1])*j/steps)))
def edges(p):return list(zip(p[-1:]+p[:-1],p))
def area(r):return abs(sum(a*d-b*c for (a,b),(c,d) in edges(r)))*.5
def inside(pt,p):
 x,y=pt
 return sum((b>y)!=(d>y) and x<(c-a)*(y-b)/(d-b)+a for (a,b),(c,d) in edges(p))%2
added=[]
for key,(x,y,z),s in json.load(gzip.open(gis/'horizon.json.gz'))['buildings']:
 code=key.split('-')[3]
 if code in known:continue
 if not -835<x<535 or not -442<-y<630:continue
 dist,st=min((math.dist(q,(x,-y)),name) for name,q in pts)
 if dist>48 and code not in ("D9C6","DBAC","E813","DDC1","D72A"):continue
 pieces=[([r[0][0][0],-r[0][0][1]],[r[0][1][0],-r[0][1][1]]) for k,r in s if k=='Wall']
 loops=[]
 while pieces:
  a,b=pieces.pop(0)
  loop=[a]
  while b!=a:
   loop.append(b)
   index=next((i for i,(c,d) in enumerate(pieces) if c==b),None)
   if index is None:break
   c,b=pieces.pop(index)
  if b==a:loops.append(loop)
 p=max(loops,key=area,default=[])
 if len(p)<3:continue
 heights=[v[2] for k,r in s if k=='Roof' for v in r[0]]
 if not heights:continue
 other=[k for k,q,n,h in parcels if k.startswith('osm-') and math.dist(q[0],(x,-y))<95 and inside((x,-y),q)]
 covered=[name for name,pt in pts if math.dist((x,-y),pt)<64 and inside(pt,p)]
 a,b=max(edges(p),key=lambda q:math.dist(*q))
 height=round(max(heights)-z,3)
 yaw=round(math.degrees(math.atan2(b[1]-a[1],b[0]-a[0]))%180,1)
 flag=' '.join(other) if other else ('check OSM centreline' if covered else '')
 added.append([code,st,round(dist,2),flag])
 if '--apply' not in sys.argv:continue
 row={k:'' for k in inventory[0]}
 row.update(id=key,x_east=x,z_south=-y,footprint_xz=json.dumps(p),orientation_deg=yaw,height_m=height,roof='inclined' if max(heights)-min(heights)>.75 else 'unknown',source='horizon',implementation='RESEARCH',validation='NOT VERIFIED',issues=flag or 'Verify facade on extended street segment')
 if code=="DBAC":
  row.update(address="Legionów 7a",floors=7,facade="centrala telefoniczna",reference="https://www.nieruchomosci.orange.pl/szczegoly_ogloszenia/2028/0/T01804",implementation="PARTIAL",issues="Confirm southern window bands, rooftop equipment and ground-floor entrance")
 if code=="E813":
  row.update(address="Legionów 7a",floors=1,facade="budynek pomocniczy",reference="https://www.nieruchomosci.orange.pl/szczegoly_ogloszenia/2028/0/T01804",implementation="PARTIAL",issues="Confirm use, colours and placement of service doors against photos")
 inventory.append(row)
 parcels.append([code,p,'',height])
print(len(added),'on archived GML',collections.Counter(r[3] for r in added))
if '--apply' in sys.argv and added:
 with (output/'building_inventory.csv').open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.DictWriter(f,fieldnames=inventory[0].keys());w.writeheader();w.writerows(inventory)
 extended=output/'extended_streets.csv'
 existing=list(csv.reader(extended.open(encoding='utf-8-sig')))[1:] if extended.exists() else []
 with extended.open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.writer(f);w.writerow(['id','nearest_way_name','distance','flag']);w.writerows(existing+added)
 (assets/'parcels.json').write_text(json.dumps(parcels,separators=(',',':'),ensure_ascii=False),encoding='utf-8')

# Rebuild even after a previous inventory run.
if '--apply' in sys.argv:
 keys={r['id'] for r in csv.DictReader((output/'extended_streets.csv').open(encoding='utf-8-sig'))}
 values={k:p for k,p,n,h in parcels}
 data=[]
 for key,(x,y,z),surfaces in json.load(gzip.open(gis/'horizon.json.gz'))['buildings']:
  code=key.split('-')[3]
  if code not in keys:continue
  top=min(v[2] for kind,r in surfaces if kind=='Roof' for v in r[0])
  data.append([code,values[code],round(z-214.6759,3),round(top-214.6759,3)])
 assert len(data)==len(keys)
 (assets/'extended.json').write_text(json.dumps(data,separators=(',',':')))
