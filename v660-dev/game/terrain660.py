"""Join street grades to measured support in Godot coordinates. 1 metre lattice."""
import math,json,array,sys,struct
from pathlib import Path
src=Path(__file__).parent/'v660'
base=array.array('f',Path(sys.argv[1]).read_bytes())
ways=json.loads((src/'ways.json').read_bytes())
blocks=json.loads((src/'blocks.json').read_bytes())
X,Z,W,H=-880,-450,1440,1140
assert len(base)==W*H
samples=[]
for key,p,y,e,h,lv,source,name,*eaves in blocks:
 if source=='OSM':continue
 samples.append((sum(x for x,z in p)/len(p),sum(z for x,z in p)/len(p),y+.32))
def old(x,z):
 v=base[(z-Z)*W+x-X]
 # Suppress roof and lintel hits in the western corridor. Even the
 # highest pavement is within 3m of this station-based envelope.
 if -147<x<-80 and -128<z<76 and abs(v-(.01459*x-.026485*z))<.38:return v
 if x<-80 and v>max(-12.4,.030*x)+3:return -99
 return v if -15<v<12 else -99
import heapq
buckets={}
for u,v,h in samples:buckets.setdefault((int(u//64),int(v//64)),[]).append((u,v,h))
def raw(x,z):
 # North-west of the LiDAR subset, extrapolate towards the measured
 # Walowa / Pilsudskiego levels instead of averaging the distant cathedral.

 if x<-80 and abs(z+.61*x)>145:return min(1.,max(-12.9,x*.035))
 i,j=x//64,z//64
 local=[s for a in range(i-1,i+2) for b in range(j-1,j+2) for s in buckets.get((a,b),[])]
 if not local and z<-270:return raw(x,-251)
 if not local and z>184 and x>0:return raw(x,158)
 nearest=heapq.nsmallest(7,(((x-u)**2+(z-v)**2+300,h) for u,v,h in (local or samples)))
 return sum(h/(d*d) for d,h in nearest)/sum(1/(d*d) for d,h in nearest)
def nearby(x,z):
 north=max(0.,min(1.,(-z-100)/74.))
 west=max(0.,min(1.,(194.-x)/120.))
 height=max(-12.9,min(1.4,.019*(x-54)+.039*(z+217)-2.71))
 return height*north*west+raw(x,z)*(1.-north*west)
values={(x,z):nearby(x,z) for x in range(X,X+W+10,8) for z in range(Z,Z+H+10,8)}
def idx(x,z):return (z-Z)*W+x-X
height=[];fixed=set()
for z in range(Z,Z+H):
 for x in range(X,X+W):
  y=old(x,z)
  if y>-90:
   fixed.add(idx(x,z))
   height.append(y-.052)
  else:
   i=(x-X)%8;j=(z-Z)%8
   height.append(sum(values[x-i+a,z-j+b]*(8-abs(i-a))*(8-abs(j-b)) for a in (0,8) for b in (0,8))/64)
# Continuous extension across the narrow perimeter where the two surveys meet.
border=set(k+o for k in fixed for o in (1,-1,W,-W) if k+o not in fixed)
band=set()
for i in range(25):
 band.update(k for k in border if W<k<len(height)-W-1 and 0<k%W<W-1)
 border=set(k+o for k in border for o in (1,-1,W,-W) if k+o not in fixed and k+o not in band and W<k+o<len(height)-W-1 and 0<(k+o)%W<W-1)
for _ in range(90):
 for k in band:height[k]=(height[k+1]+height[k-1]+height[k-W]+height[k+W])*.25
# Weighted distance to public carriageways and alleys drives material and collider.
road=[-20.]*len(height);kind=[0]*len(height)
for key,(name,t,p,surf) in ways.items():
 if t in ('motorway','proposed'):continue
 motor=t in ('secondary','tertiary','primary','residential','service','unclassified','living_street')
 wide=3.2 if motor else (2.5 if t=='pedestrian' else 1.18)
 if key=='P11':wide=2.12
 if name in ('Żydowska','Kapitulna','Zakątna'):wide=2.05
 mat=1 if motor and surf not in ('sett','cobblestone','paving_stones') else 2
 for (a,b),(c,d) in zip(p,p[1:]):
  u,v=c-a,d-b
  for z in range(max(Z,int(min(b,d))-8),min(Z+H,int(max(b,d))+9)):
   for x in range(max(X,int(min(a,c))-8),min(X+W,int(max(a,c))+9)):
    w=max(0,min(1,((x-a)*u+(z-b)*v)/max(.001,u*u+v*v)))
    r=wide-math.hypot(x-a-u*w,z-b-v*w)
    k=idx(x,z)
    if r>road[k]:road[k]=r;kind[k]=mat
# Build a slope-limited envelope outward from surveyed crossings. Never move
# original sidewalks. When two anchors disagree, retain the nearest streets.
from collections import deque
seen=bytearray(len(height))
for k in fixed:seen[k]=1
q=deque(sorted(fixed))
while q:
 k=q.popleft()
 for n in (k+1,k-1,k-W,k+W):
  if n<0 or n>=len(height) or seen[n] or abs(n%W-k%W)>1:continue
  limit=.115 if road[n]>-3 else .235
  v=height[k]
  height[n]=min(v+limit,max(v-limit,height[n]))
  q.append(n);seen[n]=1
# Average discontinuities along the Voronoi bisectors and along curbs.
smooth=[k for k,r in enumerate(road) if r>-8 and k not in fixed and W<k<len(height)-W-1 and 0<k%W<W-1]
for repeat in range(34):
 for k in smooth:
  height[k]=.25*(height[k-1]+height[k+1]+height[k-W]+height[k+W])
# Bound gradients at survey transitions. Keep fixed measurements untouched.
for repeat in range(10):
 for k in (smooth if repeat%2==0 else reversed(smooth)):
  low=max(height[k-1],height[k+1],height[k-W],height[k+W])-.18
  high=min(height[k-1],height[k+1],height[k-W],height[k+W])+.18
  height[k]=max(low,min(high,height[k])) if low<=high else (low+high)*.5
# At an east or west edge k+1 or k-1 belongs to a different row.
# No smoothing pass may sample a wrapped cell. The extension inherits
# the last column, so check both its cross section and the approach.
for z in range(-206,-105):
 k=idx(X+W-1,z)
 if abs(height[k]-height[k-1])>.28 or abs(height[k]-height[k-W])>.28:
  raise ValueError(f'Grid seam at {z}')
with (src.parent/'terrain.next').open('wb') as f:
 f.write(struct.pack('<4i',X,Z,W,H))
 for k,y in enumerate(height):
  r=road[k]
  y-=0 if k in fixed else .075*max(0,min(1,r+.45))
  x=X+k%W;z=Z+k//W
  # Match the switchboard entrance, not the distant Wałowa ramp.
  # The GML baseline here is 0.214 m above the local zero.
  if 129<=x<=233 and -377<=z<=-269 and k not in fixed:
   u=min(1.,(x-129)/25.,(233-x)/33.,(z+377)/47.,(-269-z)/31.)
   apron=.242+.0031*(x-177)-.0026*(z+307)
   y+=u*(apron-y)
   if 143<=x<=203 and -335<=z<=-297:
    border=min(x-143,203-x,z+335,-297-z)
    r=border-.29
    kind[k]=1
  # The market survey terminates in a vertical lip. Carry its exact grade across
  # the entrance of Zydowska, then join the measured downslope over 11 metres.
  if 164<=x<=175 and -65<=z<=-57:
   # The scan inside the covered passage between Kazimierza and Rynek
   # occasionally hit the spring of the arches. Cap those samples at grade.
   y=min(y,6.51+.032*(x-168)-.014*(z+58))
  if 272<=x<=292 and -141<=z<=-125:
   w=max(0.,min(1.,(292-x)/11.,(z+141)/4.,(-125-z)/4.))
   grade=7.27-.011364*(x-275)-.022962*(z+133)+.022
   y=max(y,y+w*(grade-y))
  # Carry the surveyed market grade over the last row of the previous collision mesh.
  if 287<=x<=302 and -75<=z<=-61:
   w=max(0.,min(1.,(302-x)/5.,(x-287)/4.,(z+75)/4.,(-61-z)/4.))
   y=max(y,y+w*(7.30742-.011364*x-.022962*z+.018-y))
  if 199<=x<=218 and -36<=z<=-21:
   w=max(0.,min(1.,(218-x)/4.,(x-199)/4.,(z+36)/4.,(-21-z)/8.))
   y=max(y,y+w*(7.30742-.011364*x-.022962*z+.018-y))
  if 76<=x<=97 and -211<=z<=-189:
   w=max(0.,min(1.,(97-x)/7.,(x-76)/7.,(z+211)/6.,(-189-z)/5.))
   y=max(y,y+w*(3.401+.015*(x-88)+.019*(z+198)+.18*min(0.,(x-88+z+198+2.)*.71)-y))
  if 131<=x<=147 and -94<=z<=-80:
   w=max(0.,min(1.,(147-x)/4.,(x-131)/4.,(z+94)/4.,(-80-z)/4.))
   grade=6.211+.046*(x-138)-.022*(z+87)
   if grade-y>.084 and w>.15:kind[k]=abs(kind[k]) or 2;fixed.discard(k)
   y=max(y,y+w*(grade-y))
  if 164<=x<=184 and -182<=z<=-166:
   w=max(0.,min(1.,(184-x)/4.,(x-164)/4.,(z+182)/10.,(-166-z)/3.))
   grade=9.249-.00229*(x-173)-.02692*(z+170)
   if grade-y>.084 and w>.15:kind[k]=abs(kind[k]) or 2;fixed.discard(k)
   y=max(y,y+w*(grade-y))
  if 119<=x<=134 and 64<=z<=79:
   w=max(0.,min(1.,(134-x)/5.,(x-119)/5.,(z-64)/4.,(79-z)/7.))
   grade=.078+.01459*(x-126)-.02648*(z-70)
   if grade-y>.084 and w>.15:kind[k]=abs(kind[k]) or 2;fixed.discard(k)
   y=max(y,y+w*(grade-y))
  if 177<=x<=194 and -173<=z<=-159:
   w=max(0.,min(1.,(194-x)/9.,(x-177)/4.,(z+173)/4.,(-159-z)/6.))
   grade=9.107-.00229*(x-182.6)-.02692*(z+166.67)
   if grade-y>.084 and w>.15:kind[k]=abs(kind[k]) or 2;fixed.discard(k)
   y=max(y,y+w*(grade-y))
  if 10<=x<=78 and 109<=z<=125:
   w=max(0.,min(1.,(78-x)/10.,(x-10)/8.,(z-109)/3.,(125-z)/11.))
   grade=-2.533+.01459*(x-23.43)-.02648*(z-111.9)
   if grade-y>.084 and w>.15:kind[k]=abs(kind[k]) or 1;fixed.discard(k)
   y=max(y,y+w*(grade-y))
  if -145<=x<=-118 and 140<=z<=159:
   # The sidewalk edge follows a diagonal rather than the sample cell boundary.
   gap=z-146.61+.56*(x+132.32)
   w=max(0.,min(1.,(x+145)/8.,(-118-x)/9.,(z-140)/3.,(159-z)/6.,(9.-gap)/7.))
   grade=-3.833+.0294*(x+132.32)-.145*max(0.,gap-.78)
   if grade-y>.084 and w>.15:kind[k]=abs(kind[k]) or 2;fixed.discard(k)
   y=max(y,y+w*(grade-y))
  if 70<=x<=78 and -185<=z<=-175:
   # Surveyed ramp at the junction with Wałowa, match both the crossfall
   # and the full height of its western edge before the collision seam.
   w=max(0.,min(1.,(x-70)/5.,(78-x)/2.,(z+185)/3.,(-175-z)/3.))
   grade=min(3.553,3.376+.294*(z+180)+.112*(x-76))
   if grade-y>.042 and w>.1:kind[k]=abs(kind[k]) or 2;fixed.discard(k)
   y=max(y,y+w*(grade-y))
  if -522<=x<=-451 and 200<=z<=253 and k not in fixed:
   # The Kościuszki tower ground-floor shopfronts start at -11.78 m.
   # The unmeasured strip was extrapolated from above its entrance.
   w=max(0.,min(1.,(x+522)/17.,(-451-x)/22.,(z-200)/28.,(253-z)/8.))
   grade=-11.842+.0021*(x+488)-.0011*(z-234)
   y=min(y,y+w*(grade-y))
  f.write(struct.pack('<fff',y,r,kind[k] if k not in fixed else -kind[k]-1))
(src.parent/'terrain.next').replace(src/'terrain.bin')
for x,z in [(160,125),(312,-141),(261,36),(231,50),(330,8),(181,116)]:
 print(x,z,round(height[idx(x,z)],3),round(road[idx(x,z)],2))
