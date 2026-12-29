"""Excavate Wątok from plan, leave the original measured grid intact upstream.
After terrain660.py, or pass an unmodified backup as argv[1] for a fast iteration.
"""
import math,json,struct,sys
from pathlib import Path
src=Path(__file__).parent/'v660'
path=src/'terrain.bin'
t=Path(sys.argv[1]).read_bytes() if len(sys.argv)>1 else path.read_bytes()
X,Z,W,H=struct.unpack_from('<4i',t)
assert (X,Z,W,H)==(-880,-450,1440,1140)
extra=144
data=bytearray(struct.pack('<4i',X,Z,W+extra,H))
for j in range(H):
 k=16+12*j*W
 data+=t[k:k+12*W]
 value=struct.unpack_from('<f',t,k+12*(W-1))[0]
 data+=struct.pack('<fff',value,-20.,0.)*extra
W+=extra
# Digitised bends of the municipal plan, tied to the footbridge.
river=[[276,705],[274,614],[272,557],[262,521],[238,486],[205,458],[194,433],[193,397],[199,360],[196,339],[199,320],[211,293],[231,263],[235,246],[235,231],[239,220],[248,214],[264,211],[286,209],[313,202],[343,191],[369,181],[389,175],[405,172],[425,171],[447.52,171.04],[461,169],[474,165],[493,155],[515,140],[533,131],[551,127],[572,126],[601,129],[630,139],[654,150],[675,151],[690,145],[712,121]]
def idx(x,z):return 16+12*((z-Z)*W+x-X)
dist={}
for (a,b),(c,d) in zip(river,river[1:]):
 u=c-a;v=d-b
 for x in range(max(X,int(min(a,c))-14),min(X+W,int(max(a,c))+15)):
  for z in range(max(Z,int(min(b,d))-14),min(Z+H,int(max(b,d))+15)):
   q=max(0.,min(1.,((x-a)*u+(z-b)*v)/(u*u+v*v)))
   r=math.hypot(x-a-u*q,z-b-v*q)
   if r<14:dist[x,z]=min(r,dist.get((x,z),15))
for (x,z),r in dist.items():
 k=idx(x,z)
 y,lane,kind=struct.unpack_from('<fff',data,k)
 water=-12.25+.0012*(x-447.)-.0006*(z-171.)
 # Banks and a shallow natural bed. The separate deck carries its own collision.
 if kind<0:continue
 if abs(x-446.9)<5 and 155<=z<=189:
  w=max(0.,min(1.,(5-abs(x-446.9))/2.,(z-155)/4.,(189-z)/4.))
  y+=w*(-9.607-y)
 if r<8.95:
  q=max(0,min(1,(r-1.6)/7.35))
  y=water-.39+q*(y-water+.39)
  lane=-4.6
  kind=4.
 elif r<13 and lane< -4:lane=-4.9;kind=4.
 struct.pack_into('<fff',data,k,y,lane,kind)
# The path forms a gently descending terrace on the north bank.
ways=json.loads((src/'ways.json').read_bytes())
# The expanded strip east of the original 1440-column grid has to
# inherit the Lwowska carriageway too. Keep collision and paving on one grid.
# A mapped sidewalk is often centred within the width of the road.
# Keep the signed distance to the carriageway for the full edge band.
# Adjust only UV channels, never the height or the fixed collision mask.
edges={}
for key,(name,t,pts,surface) in ways.items():
 if t not in ('secondary','tertiary','primary','residential','service','unclassified','living_street'):continue
 width=2.12 if key=='P11' else 2.05 if name in ('Żydowska','Kapitulna','Zakątna') else 3.2
 material=2 if surface in ('sett','cobblestone','paving_stones') else 1
 for (a,b),(c,d) in zip(pts,pts[1:]):
  u,v=c-a,d-b
  for x in range(max(X,int(min(a,c))-7),min(X+W-extra,int(max(a,c))+8)):
   for z in range(max(Z,int(min(b,d))-7),min(Z+H,int(max(b,d))+8)):
    f=max(0.,min(1.,((x-a)*u+(z-b)*v)/max(.001,u*u+v*v)))
    r=width-math.hypot(x-a-u*f,z-b-v*f)
    if r< -3.2:continue
    k=idx(x,z)
    if k not in edges or r>edges[k][0]:edges[k]=r,material
n=0
for k,(r,material) in edges.items():
 y,lane,kind=struct.unpack_from('<fff',data,k)
 if lane<=r+.0001 or (kind if kind>=0 else -kind-1)!=2:continue
 # Ramp back into independent squares and paths outside the sidewalk.
 fade=max(0.,min(1.,(-r-1.42)/1.78))
 if r< -1.42:material=2
 struct.pack_into('<ff',data,k+4,r+fade*(lane-r),material if kind>=0 else -1-material)
 n+=1
print('Separated pavement and carriageway at',n,'nodes')
p6=ways['P6'][2]
for (a,b),(c,d) in zip(p6,p6[1:]):
 if c<551:continue
 u,v=c-a,d-b
 for x in range(int(a)-2,min(X+W,int(c)+18)):
  for z in range(int(d)-11,int(b)+12):
   t=max(0.,min(1. if c!=p6[-1][0] else 1.6,((x-a)*u+(z-b)*v)/(u*u+v*v)))
   r=math.hypot(x-a-u*t,z-b-v*t)
   k=idx(x,z)
   y,lane,kind=struct.unpack_from('<fff',data,k)
   if r>10. or 3.2-r<=lane:continue
   old=max(0.,min(1.,lane+.45))
   new=max(0.,min(1.,3.2-r+.45))
   struct.pack_into('<fff',data,k,y-.075*(new-old),3.2-r,1.)
pathway={}
for tag in ['P9','P10']:
 points=ways[tag][2]
 chain=0.
 length=sum(math.dist(a,b) for a,b in zip(points,points[1:]))
 rests=[k for k in range(10,math.ceil(length)-5,23) if k>=30 and k%2]
 for (a,b),(c,d) in zip(points,points[1:]):
  u,v=c-a,d-b
  for x in range(int(min(a,c))-6,int(max(a,c))+7):
   for z in range(int(min(b,d))-6,int(max(b,d))+7):
    f=max(0.,min(1.,((x-a)*u+(z-b)*v)/(u*u+v*v)))
    r=math.hypot(x-a-u*f,z-b-v*f)
    # Accessible level landing around rest furniture, set back from the clear path.
    inward=(u*(z-b)-v*(x-a))*u<0
    if inward and rests:
     nearest=min(abs(chain+f*math.hypot(u,v)-k) for k in rests)
     if nearest<4.:r=max(0.,r-min(1.82,(4.-nearest)*1.9))
    if r<5.2:pathway[x,z]=min(pathway.get((x,z),10),r)
  chain+=math.hypot(u,v)
for (x,z),r in pathway.items():
 k=idx(x,z)
 y,lane,kind=struct.unpack_from('<fff',data,k)
 if kind<0 or (r>1.82 and lane>=0) or (443<=x<=449 and z>=162):continue
 side=x-446.24
 target=-9.607-min(1.,max(0.,(abs(side)-5)/22.))*(1.46-side*.0012)
 strength=max(0.,min(1.,(5.2-r)/3.3))
 if dist.get((x,z),12.)<3.65:strength*=max(0.,(dist[x,z]-2.15)/1.50)
 y+=strength*(target-y)
 if lane<1.38-r:lane=1.38-r;kind=2.
 struct.pack_into('<fff',data,k,y,lane,kind)
# Gajda square. Use one level granite basin and two sloping approaches.
# Keep the measured carriageway, the building thresholds and the northern
# passages on the original mesh. UV classification follows these same bounds.
s,c=math.sin(.339),math.cos(.339)
for x in range(330,374):
 for z in range(-43,2):
  u=(x-352.466)*c-(z+17.229)*s
  v=(x-352.466)*s+(z+17.229)*c
  if not (-10<u<13 and -16.8<v<15.2):continue
  k=idx(x,z)
  y,lane,kind=struct.unpack_from('<fff',data,k)
  if kind<0:continue
  w=max(0.,min(1.,(u+10.)/2.,(10.-u)/5.5,(v+5.)/5.,(15.15-v)/5.45))
  target=1.752+.052*max(.0,.68-v)-.045*max(.0,v-8.5)
  y+=w*(target-y)
  if -9.5<u<9.5 and -14.2<v<13.7:lane,kind=2.,2.
  struct.pack_into('<fff',data,k,y,lane,kind)
# The last survey column is also the boundary condition of the added
# eastern grid. Cover the street, its frontages and the adjoining blocks.
def elevation(x,z):
 return struct.unpack_from('<f',data,idx(x,z))[0]
jump=max((abs(elevation(x,z)-elevation(x+u,z+v)),x,z) for x in range(532,702) for z in range(-206,-117) for u,v in [(1,0),(0,1)])
print('P6 peak step',jump)
if jump[0]>.25:raise ValueError(f'P6 surface discontinuity {jump}')
(src.parent/'terrain.next').write_bytes(data)
(src.parent/'terrain.next').replace(path)
(src/'river.json').write_text(json.dumps(river))
print(len(dist),'river cells',W,H)
