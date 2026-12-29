"""Derive repeatable street-side camera candidates. Visibility checked in game."""
import math,json,csv,random
from pathlib import Path
src=Path(__file__).parent
segments=[]
for name,kind,p,surf in json.loads((src/'v660/ways.json').read_bytes()).values():
 for a,b in zip(p,p[1:]):
  if math.dist(a,b)>.1:segments.append((a,b,name))
def closest(pt,a,b):
 u,v=b[0]-a[0],b[1]-a[1]
 t=min(1.,max(0.,((pt[0]-a[0])*u+(pt[1]-a[1])*v)/(u*u+v*v)))
 return a[0]+t*u,a[1]+t*v
district=[]
def clear(start,end):
 a,b=start
 dx,dz=end[0]-a,end[1]-b
 distance=math.hypot(dx,dz)
 for x,z,w,h,segments in district:
  if x>max(a,end[0])+1 or z>max(b,end[1])+1 or w<min(a,end[0])-1 or h<min(b,end[1])-1:continue
  for (u,v),(r,t) in segments:
   d=dx*(t-v)-dz*(r-u)
   if abs(d)<.00001:continue
   p=((u-a)*(t-v)-(v-b)*(r-u))/d
   q=((u-a)*dz-(v-b)*dx)/d
   if 0<=q<=1 and .001<p<1:distance=min(distance,p*math.hypot(dx,dz)-.95)
 return distance
inventory=list(csv.DictReader((src/'docs/v660/building_inventory.csv').open(encoding='utf-8-sig')))
for r in inventory:
 ring=json.loads(r['footprint_xz']);xs,zs=zip(*ring)
 if '-D647-' in r['id']:continue
 district.append((min(xs),min(zs),max(xs),max(zs),list(zip(ring,ring[1:]+ring[:1]))))
def make(row):
 ring=json.loads(row['footprint_xz'])
 x,z=float(row['x_east']),float(row['z_south'])
 near=[r for r in segments if math.dist(r[0],(x,z))<130 or math.dist(r[1],(x,z))<130]
 candidates=[]
 for (a,b),(c,d) in zip(ring,ring[1:]+ring[:1]):
  l=math.hypot(a-c,b-d)
  if l<1:continue
  mid=((a+c)/2,(b+d)/2)
  for u,v,name in near:
   q=closest(mid,u,v)
   dist=math.dist(q,mid)
   if not 1.6<dist<65:continue
   dot=((q[0]-mid[0])*(c-a)+(q[1]-mid[1])*(d-b))/l/dist
   if ((q[0]-mid[0])*(x-mid[0])+(q[1]-mid[1])*(z-mid[1]))>0:continue
   penalty=8 if (name and row['address'] and name not in row['address']) else 0
   candidates.append((dist+abs(dot)*10-min(12.,l)*.53+penalty,mid,q,l))
 if candidates:
  ranked=[]
  for cost,m,q,l in sorted(candidates)[:8]:
   length=math.dist(m,q)
   desired=max(8.,min(38.,max(float(row['height_m'] or 10)*.94,l*.65)))
   end=tuple(a+(b-a)*desired/length for a,b in zip(m,q))
   span=clear(m,end)
   if span<1.6:continue
   ranked.append((cost-.64*span,m,tuple(a+(b-a)*span/length for a,b in zip(m,q)),l))
  _,mid,q,l=min(ranked or candidates)
 else:mid,q,l=(x,z),(x,z+18),12.
 key=row['id']
 code=key.split('-')[3] if key.startswith("ID-") else key
 if code=='DE03':mid,q,l=(-541.515,236.555),(-541.515,263.),30.
 if code=='D7D1':mid,q,l=(238.,-70.),(239.,-48.),27.
 if code=='D719':mid,q,l=(143.,-125.),(155.,-105.),35.
 if code=='D658':mid,q,l=(16.77,-1.75),(7.,-20.),38.
 if code=='E3B4':mid,q,l=(182.,108.),(187.,116.),15.
 if code=='E3B3':mid,q,l=(196.,102.),(200.,110.),15.
 if code=='DDC3':mid,q,l=(196.,120.),(192.,111.),18.
 if code=='E424':mid,q,l=(173.,112.),(177.,120.),13.
 if code=='E2B5':mid,q,l=(178.,127.),(174.,118.),17.
 if row['address'] in market:
  a,b=market[row['address']]
  mid=((a[0]+b[0])/2,-(a[1]+b[1])/2)
  l=math.dist(a,b)
  d=math.dist(mid,(239,-81))
  q=tuple(u+(v-u)*min(.67,19./d) for u,v in zip(mid,(239,-81)))
 if code=='D647':mid,q,l=(206.,-223.),(204.,-241.),20.
 if code=='osm-910126414':mid,q,l=(207.9,-217.6),(208.,-231.),10.
 if code=='osm-913610792':mid,q,l=(202.32,-226.),(213.44,-228.),14.
 h=float(row['height_m'] or 10)
 return [code,*[round(v,3) for v in [*mid,*q,l,h]]]
market=json.loads((src/'v660/frontages.json').read_bytes())
cameras=[make(row) for row in inventory]
priority=['DE03','D658','DC6D','D7D1','D719','DDE6','D828','DCF7','DDB2','E3B3','E3B4','DDC3','E424','E2B5','DB77','DB78','DB79','DC31','DC32']
priority.extend(['D647','osm-910126414','osm-913610792','E1CB'])
priority.extend(r[0] for r,row in zip(cameras,inventory) if row['address'] in market)
cameras.sort(key=lambda c:priority.index(c[0]) if c[0] in priority else 100)
assert len({r[0] for r in cameras})==len(cameras)
import sys
if '--extend' in sys.argv:
 original=json.loads((src/'v660/views.json').read_bytes())
 if "--update-east" in sys.argv:original=[r for r in original if not r[0].startswith("tw")]
 ids={v[0] for v in original}
 cameras=original+[r for r in cameras if r[0] not in ids]
 assert len(cameras)==len(inventory)
(src/'v660/views.json').write_text(json.dumps(cameras),encoding='utf8')
print(len(cameras),cameras[:3])
