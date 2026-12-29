"""Retry obstructed cameras from the independent geometry audit, without modifying its judgments."""
import math,json,csv
from pathlib import Path
src=Path(__file__).parent
records=list(csv.DictReader((src/'docs/v660/building_inventory.csv').open(encoding='utf-8-sig')))
flags={r['id']:r for r in csv.DictReader((src.parent/'ref/audit/camera_queue.csv').open(encoding='utf-8-sig'))}
def code(key):return key.split('-')[3] if key.startswith("ID-") else key
rings={code(row['id']):json.loads(row['footprint_xz']) for row in records}
def edges(r):return list(zip(r,r[1:]+r[:1]))
def inside(q,segments):
 x,y=q
 return sum((b>y)!=(d>y) and x<(c-a)*(y-b)/(d-b)+a for (a,b),(c,d) in segments)%2
def ray(a,b,t,cap):
 ux,uz=math.cos(t),math.sin(t)
 for seg in nearby:
  if inside((a+ux*.4,b+uz*.4),seg):return 0
  for (x,y),(u,v) in seg:
   ex,ey=u-x,v-y
   det=ux*ey-uz*ex
   if abs(det)<.00001:continue
   p=((x-a)*ey-(y-b)*ex)/det
   q=((x-a)*uz-(y-b)*ux)/det
   if 0<=q<=1 and .001<p<cap:cap=p-.92
 return cap
cameras=json.loads((src/'v660/views.json').read_bytes())
res=[];adjusted=[];others=[];positions={}
import sys
retry='--retry' in sys.argv
if retry:
 positions=json.loads((src/'v660/view_offsets.json').read_bytes())
 a=src.parent/'ref/audit'
 delta={r['id']:int(r['latest_flat']) for r in csv.DictReader((a/'camera_delta_v3.csv').open(encoding='utf-8-sig'))}
 flags={r['id']:r for r in csv.DictReader((a/'camera_queue_v3.csv').open(encoding='utf-8-sig'))}
 if '--extended' in sys.argv:
  delta={r['id']:1 for r in csv.DictReader((a/'center_probe_v8.csv').open(encoding='utf-8-sig')) if int(r['flat'])}
  flags={r['id']:r for r in csv.DictReader((a/'camera_queue_v8.csv').open(encoding='utf-8-sig'))}
 if '--eastern' in sys.argv:
  flags={r['id']:r for r in csv.DictReader((a/'camera_queue_v13.csv').open(encoding='utf-8-sig')) if r['id'].startswith('tw') or r['id']=='E093'}
  delta={r['id']:1 for r in flags.values() if int(r['unflagged'])<5}
  delta.update({k:1 for k in ['twPR2','twL02','twL02w','twSZ42','twSZ54','twF08w','twL01e','twL03e','E093']})
 obstacles=set()
 for line in (src.parent/'qa/structuresM/silhouettes.jsonl').read_text(encoding="utf-8").splitlines():
  for x,z,u,v in json.loads(line)[1]:
   if abs(x-u)+abs(z-v)>.25:obstacles.add(tuple(sorted(((x,z),(u,v)))))
 neighbors=[]
 for a,b in obstacles:
  neighbors.append((min(a[0],b[0]),min(a[1],b[1]),max(a[0],b[0]),max(a[1],b[1]),[(a,b),(b,a)]))
 print(len(obstacles),'occluders')

bounds=[]
for key,ring in rings.items():
 if key=='D647':continue
 xs,zs=zip(*ring)
 bounds.append((min(xs),min(zs),max(xs),max(zs),edges(ring)))
for i,r in enumerate(cameras):
 key,x,z,qx,qz,l,h=r
 flag=flags.get(key,{})
 if (i<45 and not retry) or (retry and (key in ["E1CB","D719","D7D1","D647"] or not (delta.get(key,0) or flag.get("blocker_2d","0")!="0" or "VERTICAL" in str(flag)))):
  res.append(r)
  continue
 if not retry and int(flag.get('unflagged',5))>=5:
  others.append(r)
  continue
 nearby=[edge for a,b,c,d,edge in bounds if a<x+70 and b<z+70 and c>x-70 and d>z-70]
 if retry:nearby.extend(edge for a,b,c,d,edge in neighbors if a<x+70 and b<z+70 and c>x-70 and d>z-70)
 t=math.atan2(qz-z,qx-x)
 best=ray(x,z,t,math.dist((x,z),(qx,qz)))
 if retry or best<2.2 or flag.get('front'):
  choices=[]
  for (a,b),(c,d) in edges(rings[key]):
   length=math.hypot(c-a,d-b)
   if length<1.6:continue
   for fraction in [.5,.32,.68]:
    mx,mz=a+(c-a)*fraction,b+(d-b)*fraction
    for theta in [math.atan2(d-b,c-a)+sign*math.pi*.5 for sign in (-1,1)]:
     for dt in [0,-.32,.32,-.64,.64]:
      dist=ray(mx,mz,theta+dt,min(23,max(8,h,length*.53)))
      if dist<1.76:continue
      cost=dist+.42*min(11,length)-.38*math.hypot(x-mx,z-mz)-abs(dt)*3
      if retry:cost=dist*1.24+.32*min(24,length)-.78*math.hypot(x-mx,z-mz)-abs(dt)*3.
      choices.append((cost,dist,theta+dt,mx,mz,length))
  if choices:
   _,best,t,x,z,l=max(choices)
 if best<1.76:
  others.append(r)
  continue
 poses=[]
 for idx,offset in enumerate([0.,-.56,.56,0.,.273]):
  scale=best*(.59 if idx==3 else 1.15 if idx in [1,2] else .93 if idx==4 else 1.)
  choices=[]
  for dt in (0.,.15,-.15,.28,-.28,.38,-.38):
   a=t+offset+dt
   dist=ray(x,z,a,scale)
   if dist>=1.32:choices.append((dist-abs(dt)*scale*.53,dist,a))
  _,dist,angle=max(choices,default=(0.,best*.86,t))
  poses.append([round(x+math.cos(angle)*dist,3),round(z+math.sin(angle)*dist,3)])
 positions[key]=poses
 adjusted.append([key,round(x,3),round(z,3),*poses[0],round(l,3),h])
print('Repair batch',len(res),len(adjusted),'unmodified',len(others))
if retry:
 updates={r[0]:r for r in adjusted}
 (src/'v660/views.json').write_text(json.dumps([updates.get(r[0],r) for r in cameras]))
 ids=list(dict.fromkeys(['D7D1','D719','D650','D651','D706','D709','osm-213811614','D8E7','E00F','DDFD','D647','osm-913610792','osm-910126414','E1CB',*updates.keys()]))
 if '--extended' in sys.argv:
  ids=list(dict.fromkeys(["DE0A","DE09","DDBA","DD43","DCEF","D6AF","DAD2","E09D","D64D","DA5F","12DB","12DC","D669","DDB8","osm-1009182516","osm-1009182539","osm-1009182514","osm-1009182532","osm-1009182533","osm-1225949162",*updates.keys()]))
 if '--eastern' in sys.argv:ids=list(dict.fromkeys(['DB75','DB76','E14A','E149','E148','E094',*updates.keys()]))
 (src/'v660/revisit.json').write_text(json.dumps(ids))
 print(len(ids),'to recapture')
else:(src/'v660/views.json').write_text(json.dumps(res+adjusted+others))
(src/'v660/view_offsets.json').write_text(json.dumps(positions))
