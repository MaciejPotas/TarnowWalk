"""Position D-6 panels by the kerb on the approach side of surveyed zebra crossings."""
import csv,json,math
from pathlib import Path
src=Path(__file__).parent
base=src/'v660'
roads=json.loads((base/'ways.json').read_bytes())
rings=[[complex(*v) for v in r[1]] for r in json.loads((base/'parcels.json').read_bytes())]
def gap(q,a,b):
 return abs(q-a-(b-a)*max(0,min(((q-a)/(b-a)).real,1))) if b!=a else abs(q-a)
lines=[(complex(*a),complex(*b),t) for _,t,p,_ in roads.values() for a,b in zip(p,p[1:])]
def inside(q,p):
 return sum((a.imag>q.imag)!=(b.imag>q.imag) and q.real<(b-a).real*(q-a).imag/(b-a).imag+a.real for a,b in zip(p,p[1:]+p[:1]))%2
out=[]
for r in csv.DictReader((src/'docs/v660/furniture.csv').open(encoding='utf-8-sig')):
 if r['kind']!='crossing' or r['type']=='unmarked' or float(r['dist'])>.31 or int(r['layer'])<0:continue
 c=complex(float(r['x']),float(r['z']))
 near=[p for p in rings if min(abs(c-v) for v in p)<55]
 paths=[(a,b,t) for a,b,t in lines if gap(c,a,b)<18]
 for k in (1,-1):
  d=k*complex(math.cos(float(r['yaw'])),-math.sin(float(r['yaw'])))
  opt=[]
  for dist in [2.67,3.12,3.63,4.1,4.65]:
   for width in ([3.83,4.12,4.44,4.75,4.99,5.25,5.52] if r['id']=='1838193579' else [3.83,4.12,4.44,4.75]):
    q=c+d*(1j*width-dist)
    if any(inside(q,p) for p in near):continue
    wall=min((gap(q,a,b) for p in near for a,b in zip(p,p[1:]+p[:1])),default=10)
    motor=min(gap(q,a,b) for a,b,t in paths if t in ['primary','secondary','tertiary','residential','service','unclassified','living_street'])
    ped=min((gap(q,a,b) for a,b,t in paths if t in ['footway','path','pedestrian','steps','cycleway']),default=10)
    if motor<3.52 or wall<.55 or ped<.61:continue
    opt.append((min(motor,4.13)+min(ped,1.31)+min(wall,1.25)-.22*dist-.63*width,q))
  if not opt:
   # Three narrow sidewalks use overhanging brackets rather than posts.
   q=c+d*(1j*3.23-(4.08 if r["id"]=="1838193579" else 2.71))
   reach=min((w*.025 for w in range(10,136) if any(inside(q+d*1j*w*.025,p) for p in near)),default=None)
   if reach:
    out.append([r['id'],k,round(q.real,3),round(q.imag,3),round(math.atan2(-d.real,-d.imag),5),reach])
    continue
   print('Manual placement',r['id'],k)
   continue
  q=max(opt,key=lambda p:p[0])[1]
  if r['id']=="9245910703" and k==1:q=complex(-117.02,210.59)
  out.append([r['id'],k,round(q.real,3),round(q.imag,3),round(math.atan2(-d.real,-d.imag),5)])
(base/'signs.json').write_text(json.dumps(out))
print(len(out),out)
