"""Directional area coverage and vertex distance between independent city surveys."""
from pathlib import Path
import math,csv,json
root=Path(__file__).parent
records=json.loads((root/'v660/parcels.json').read_bytes())
def rect(p):
 xs,zs=zip(*p)
 return min(xs),min(zs),max(xs),max(zs)
def inside(x,y,edges):
 return sum((b>y)!=(d>y) and x<(c-a)*(y-b)/(d-b)+a for (a,b),(c,d) in edges)%2
def segments(p):return list(zip(p,p[1:]+p[:1]))
def coverage(p,q):
 x,z,r,s=rect(p)
 a=segments(p);b=segments(q)
 step=min(.4,max(.072,(r-x+s-z)/115))
 n=both=0
 for i in range(math.ceil((r-x)/step)):
  for j in range(math.ceil((s-z)/step)):
   u,v=x+step*(i+.5),z+step*(j+.5)
   if inside(u,v,a):
    n+=1
    if inside(u,v,b):both+=1
 return round(both/max(n,1),3)
def analyse(records):
 pairs=[]
 for i,(k,p,*_) in enumerate(records):
  x,z,r,s=rect(p)
  for other,q,*_ in records[i+1:]:
   a,b,c,d=rect(q)
   if min(c,r)-max(a,x)<.36 or min(d,s)-max(b,z)<.36:continue
   if len(p)==len(q):
    error=max(min(math.dist(v,w) for w in p) for v in q)
   else:error=1000.
   if not (k.startswith('osm-') or other.startswith('osm-') or error<.5):continue
   v=coverage(p,q)
   w=coverage(q,p)
   if max(v,w)>.12:pairs.append([k,other,v,w,round(error,3) if error<1000 else ''])
 return pairs
if __name__=='__main__':
 pairs=analyse(records)
 for item in pairs:print(item)
 with (root/'docs/v660/spatial_review.csv').open('w',newline='',encoding='utf-8-sig') as f:
  csv.writer(f).writerows([['id','other','covered','other_covered','vertex_mismatch_m']]+pairs)
