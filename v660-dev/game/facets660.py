"""Identify blank exposed wall planes of the legacy district using its actual triangles."""
import math,json,collections,csv,sys
from pathlib import Path
src=Path(__file__).parent
records=json.loads((src/'v660/parcels.json').read_bytes())
scene=collections.defaultdict(list)
for line in Path(sys.argv[1]).read_text(encoding="utf-8").splitlines():
 n,code,faces=json.loads(line)
 scene[n].extend((code,t) for t in faces)
def edges(r):return list(zip(r[-1:]+r[:-1],r))
def inside(x,y,seg):
 return sum((b>y)!=(d>y) and x<(c-a)*(y-b)/(d-b)+a for (a,b),(c,d) in seg)%2
def styles(k):
 if k in ['1294','1295','1296']:return 'yard'
 if k in ['E175','D1C2','D407']:return 'service'
 if k in ['D653','E431','E162']:return 'house'
 return 'regular'
bounds=[]
for k,p,n,h in records:
 xs,zs=zip(*p)
 if k!='D647':bounds.append((k,min(xs),min(zs),max(xs),max(zs),edges(p)))
rows=[]
for k,p,n,h in records:
 if not n.startswith('City/') or n not in scene or not h:continue
 if 'Survey backdrop' in n or k in ['D647','DE03']:continue
 signed=sum(a*d-c*b for (a,b),(c,d) in edges(p))
 for (a,b),(c,d) in edges(p):
  dx=c-a;dz=d-b
  l=math.hypot(dx,dz)
  if l<3.19:continue
  dx/=l;dz/=l
  nx,nz=(dz,-dx) if signed>0 else (-dz,dx)
  cx=(a+c)*.5;cz=(b+d)*.5
  def clear(x,y):
   for name,i,j,u,v,ring in bounds:
    if name==k or not (i<x<u and j<y<v):continue
    if inside(x,y,ring):return False
   return True
  if not all(clear(cx+nx*1.72+q*dx*l,cz+nz*1.72+q*dz*l) for q in (-.35,0,.35)):continue
  plain=[];decorated=False
  for mat,t in scene[n]:
   use=mat.startswith('render #')
   depth=[nx*(x-a)+nz*(z-b) for x,z,y in t]
   if max(map(abs,depth))>(.14 if use else .82):continue
   proj=[dx*(x-a)+dz*(z-b) for x,z,y in t]
   if max(proj)<(.15 if use else .82) or min(proj)>l-(.15 if use else .82):continue
   if use:plain.extend(t)
   elif not mat.startswith('roof') and mat not in ['stone','plain sill']:decorated=True;break
  if decorated or not plain:continue
  edge1=[v[2] for v in plain if math.hypot(v[0]-a,v[1]-b)<.32]
  edge2=[v[2] for v in plain if math.hypot(v[0]-c,v[1]-d)<.32]
  if not edge1 or not edge2:continue
  top=min(max(edge1),max(edge2))
  bottom=max(min(edge1),min(edge2))
  if top-bottom<2.77:continue
  rows.append([k,a,b,c,d,round(nx,5),round(nz,5),bottom,top,styles(k)])
import struct
terrain=(src/'v660/terrain.bin').read_bytes()
# The cathedral square building is shared by two imported scene groups.
# Its eastern courtyard and the service wing are not separate mesh nodes.
for key,a,b,c,d,top,kind in [
 ('D7C9',191.275,-132.258,200.335,-133.828,18.112,'house'),
 ('1296',-44.745,73.172,-52.095,77.032,2.38,'yard'),
 ('D1C2',-49.105,50.212,-42.945,63.872,2.668,'service'),
 ('osm-213811649',14.449,-131.991,19.299,-131.709,8.589,'service'),
 ('0F02',-269.43,230.91,-281.67,232.72,-1.62,'yard')]:
 if any(r[0]==key and math.dist((r[1],r[2]),(a,b))<.1 for r in rows):continue
 nx,nz=d-b,a-c
 size=math.hypot(nx,nz)
 y=struct.unpack_from('<f',terrain,16+((round(.5*(a+c))+880)+1440*(round(.5*(b+d))+450))*12)[0]
 rows.append([key,a,b,c,d,nx/size,nz/size,y,top,kind])
# Captured tile wall planes. Heights use world-space eaves, not GML peaks.
# Use the actual survey ring for the two duplicated OSM footprints.
for key,idx,top,kind in [
 ("DECB",7,5.084,"apartment"),("DF7D",20,-1.036,"house"),
 ("DB2A",2,3.044,"estate"),("D7DB",1,10.314,"house"),
 ("CD2E",3,6.894,"apartment"),("CD2E",1,6.924,"house"),
 ("DE02",0,2.234,"estate"),("E0D9",3,.174,"house"),
 ("E92C",6,5.189,"shop"),("D70A",0,19.333,"yard")]:
 poly=next(p for k,p,n,h in records if k==key)
 if key=="D70A":idx=len(poly)-1
 if key=="DF7D":idx=poly.index([-396.65,63.37])
 a,b=poly[idx-1];c,d=poly[idx]
 if key=="DF7D":assert a==-407.4
 if key=="D70A":assert a==103.385
 signed=sum(x*v-z*u for (x,z),(u,v) in edges(poly))
 size=math.hypot(c-a,d-b)
 sign=1 if signed>0 else -1
 nx,nz=sign*(d-b)/size,sign*(a-c)/size
 y=struct.unpack_from('<f',terrain,16+((round(.5*(a+c))+880)+1440*(round(.5*(b+d))+450))*12)[0]
 rows.append([key,a,b,c,d,round(nx,6),round(nz,6),y,top,kind])
(src/'v660/facets.json').write_text(json.dumps(rows))
print(len(rows),'exposed planes on',len(set(r[0] for r in rows)),'parcels')
print(collections.Counter(r[0] for r in rows).most_common(40))
