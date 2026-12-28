"""Locate plain visible elevations on tiled legacy meshes using captured geometry."""
import sys,json,collections,struct,math
from pathlib import Path
src=Path(__file__).parent/'v660'
load=lambda n:json.loads((src/(n+'.json')).read_bytes())
terrain=(src/'terrain.bin').read_bytes()
def height(x,y):return struct.unpack_from('<f',terrain,16+((round(x)+880)+1440*(round(y)+450))*12)[0]
existing={r[0] for r in load("blocks")}|{r[0][0] for r in load("infill")}|set(load("aliases"))
existing.update(['DE03','D647','D7C9','D7CA','D719','D7D1','D7CD','D7CE','D7CF','D7D0','E1CB','D658','1294','1295','1296','1291','12D7','12D5','CEA3','E1CA'])
manual=load('facets')
coords=collections.defaultdict(list)
def tile(x,y):return math.floor(x/16),math.floor(y/16)
def zone(a,b,c,d):
 u,v=tile(min(a,c),min(b,d))
 e,f=tile(max(a,c),max(b,d))
 for i in range(u,e+1):
  for j in range(v,f+1):yield i,j
for line in Path(sys.argv[1]).open(encoding='utf-8'):
 k,m,faces=json.loads(line)
 wall='wall650_' in k or 'backdrop' in k and m.startswith('far render')
 if not wall and not 'render650_' in k:continue
 for face in faces:
  xs,ys,zs=zip(*face)
  lo=min(zs);hi=max(zs)
  if wall and hi-lo<1.6:continue
  for t in zone(min(xs)-.7,min(ys)-.7,max(xs)+.7,max(ys)+.7):coords[t].append((wall,face,lo,hi))
def edges(p):return list(zip(p[-1:]+p[:-1],p))
def inside(x,y,seg):
 return sum((b>y)!=(d>y) and x<(c-a)*(y-b)/(d-b)+a for (a,b),(c,d) in seg)%2
parcels=load('parcels')
lots=collections.defaultdict(list)
for key,p,n,h in parcels:
 if key in load('aliases') or key=='D647':continue
 xs,ys=zip(*p)
 for t in zone(min(xs),min(ys),max(xs),max(ys)):lots[t].append((key,edges(p)))
def visible(key,x,y):
 return not any(inside(x,y,data) for owner,data in lots[tile(x,y)] if owner!=key)
counts=collections.Counter()
results=[]
for key,p,n,h in parcels:
 if key in existing or n or not h:continue
 sign=1 if sum(a*d-c*b for (a,b),(c,d) in edges(p))>0 else -1
 for (a,b),(c,d) in edges(p):
  l=math.dist((a,b),(c,d))
  if l<3.36 or any(row[0]==key and math.dist(row[1:3],(a,b))<.24 for row in manual):continue
  dx=(c-a)/l;dy=(d-b)/l
  nx,ny=sign*dy,-sign*dx
  x,y=(a+c)*.5,(b+d)*.5
  def clear(q):return visible(key,x+1.275*nx+dx*l*q,y+1.275*ny+dy*l*q)
  if not all(map(clear,[-.3,0.,.3])):continue
  base=height(x,y)
  candidates=[];decorated=False
  for wall,face,lo,hi in coords[tile(x,y)]:
   if hi<base+.69:continue
   depth=[nx*(u-a)+ny*(v-b) for u,v,w in face]
   if max(map(abs,depth))>(.109 if wall else .72):continue
   start,mid,end=sorted(dx*(u-a)+dy*(v-b) for u,v,w in face)
   if end<.5 or start>l-.5:continue
   if not wall:decorated=True;break
   if min(end,l)-max(0.,start)<.89:continue
   candidates.append((hi,lo,start,end))
  if decorated:counts['decorated']+=1;continue
  if not candidates:counts['other']+=1;continue
  heights=sorted([hi for hi,lo,q,t in candidates if hi>base+2.398 and lo<base+2.2])
  if not heights:continue
  top=heights[(len(heights)-1)//2]
  if top-base>24 or max(c[1] for c in candidates)<base-8.:continue
  kind='estate' if l>28 and top-base>11.5 else 'apartment' if l>17.5 and top-base>8. else 'yard' if top-base<5.4 else 'house'
  results.append([key,a,b,c,d,round(nx,6),round(ny,6),round(base,3),top,kind])
print(counts,len(results),'exposed planes on',len({r[0] for r in results}),'buildings')
print(collections.Counter(r[-1] for r in results))
(src/'elevations.json').write_text(json.dumps(results,separators=(',',':')))
