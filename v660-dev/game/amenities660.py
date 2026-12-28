"""Spatial register of observed OSM fixtures near the expanded road network."""
from pathlib import Path
import math,xml.etree.ElementTree as ET,json,csv,struct
root=Path(__file__).parent
assets=root/'v660'
roads=json.loads((assets/'ways.json').read_bytes())
terrain=(assets/'terrain.bin').read_bytes()
X,Z,W,H=struct.unpack_from('<4i',terrain)
def station(q,a,b):
 u,v=b[0]-a[0],b[1]-a[1]
 t=max(0.,min(1.,((q[0]-a[0])*u+(q[1]-a[1])*v)/max(.001,u*u+v*v)))
 return math.hypot(q[0]-a[0]-t*u,q[1]-a[1]-t*v),math.atan2(-v,u)
lines=[(k,name,a,b) for k,(name,typ,path,surface) in roads.items() if typ in ['residential','secondary','tertiary','service','unclassified','living_street'] for a,b in zip(path,path[1:]) if math.dist(a,b)>.1]
records={}
for src in sorted((root.parent/'ref/TarnowWalk/geodata').rglob('*.osm')):
 for node in ET.parse(src).iterfind('node'):
  tags={t.get("k"):t.get("v") for t in node.iterfind("tag")}
  kind=tags.get('amenity') or tags.get('highway') or tags.get('man_made')
  if kind not in ['bench','street_lamp','waste_basket','manhole','crossing','bicycle_parking','drain','traffic_signals']:continue
  x=(float(node.get('lon'))-20.985)*71648.9;y=(float(node.get('lat'))-50.0118)*111175
  x,z=round(.9992*x-.02653*y,3),round(-.9992*y-.02653*x,3)
  if not X+4<x<X+W-4 or not Z+4<z<Z+H-4:continue
  (dist,angle),k,name=min((station((x,z),a,b),i,n) for i,n,a,b in lines)
  if dist>30:continue
  key=node.get('id')
  height,gap,layer=struct.unpack_from('<fff',terrain,16+((round(z)-Z)*W+round(x)-X)*12)
  records[key]=dict(id=key,x=x,z=z,kind=kind,street=name,road=k,dist=round(dist,3),yaw=round(angle,5),layer=round(layer),road_edge=round(gap,2),marking=tags.get('crossing:markings',''),type=tags.get('crossing',''),source='https://www.openstreetmap.org/node/'+key)
with (root/'docs/v660/furniture.csv').open('w',encoding='utf-8-sig',newline='') as f:
 w=csv.DictWriter(f,fieldnames=next(iter(records.values())).keys());w.writeheader();w.writerows(records.values())
print(len(records))
for k,r in records.items():
 if (r['kind']=='crossing' and r['dist']<.31 and r['layer']>=0) or (r['kind']!='crossing' and r['layer']>=0):print(k,r['kind'],r['street'],r['x'],r['z'],r['type'],r['marking'],r['dist'])
