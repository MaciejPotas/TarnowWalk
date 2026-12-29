"""Join missing collision lots to real archived GML envelopes, retaining public routes."""
import csv,math,json,gzip,sys
from pathlib import Path
src=Path(__file__).parent
assets=src/'v660'
gis=src.parent/'ref/TarnowWalk/geodata'
capture=Path(sys.argv[1])
rows=[json.loads(r) for r in capture.read_text(encoding="utf-8").splitlines()]
parcels={k:(p,n,h) for k,p,n,h in json.loads((assets/'parcels.json').read_bytes())}
buffer={r[0] for r in json.loads((assets/'extended.json').read_bytes())}
estimated={r[0] for r in json.loads((assets/'eastern.json').read_bytes())}
assert set(parcels)-buffer-estimated<={r['id'] for r in rows}<=set(parcels)
keys={r['id'] for r in rows if not r['contacts'] and not r['exists'] and not any(not path.startswith('City/Survey backdrop') for path,score in r['bbox_candidates'])}
# Surveyed cafe dome and kiosk are authored in swit.gd, not tenements.
keys.difference_update({'osm-1036649350','osm-1036649354'})
# Hits on a shared party wall alone don't imply a building exists on this parcel.
keys.update({'DA02','DAC2','DD1D','0D78','DBDF','DE01','D8E7'})
keys.difference_update(json.loads((assets/'aliases.json').read_bytes()))
rebase='--rebase' in sys.argv
if rebase:
 keys={'0CBB','D710','D6AF','DAD2','D669','D64D','D668','D7D9','11AE','DDBA'}
 # Full collision review structuresZB: the original eave is at or below
 # pedestrian height. Restore measured envelopes at their new local grade.
 keys.update('D70F D4CF DACA DACC DC49 DEAA E4B8 DBC1 DC74 DBC2 DBC3 DECA E80E 1161 12DD'.split())
def code(k):return k.split('-')[3] if k.startswith('ID-') else k
if '--repair' in sys.argv:
 # Low horizon grades and detached blocks with facades but no supporting
 # mesh. Build from the original measured rings, not nearby ray hits.
 keys=set('D71A DAC9 E9F7 D724 DA15 DA19 E023 E20C 11AF 0F77 D70B D677 E022 E19A DF7D DF7E DD66 0F7F'.split())
west='--west' in sys.argv
if west:
 # Keep existing occupied and fitted envelopes (notably Strusinska 6).
 # The other yard footprints were missing or below the walkable grade.
 keys=set("1129 CEA6 E198 DEC9 E747 E9B5".split())
 keys.update("D74F 11FC 11FD 0EFF E0D7 DC6F DA5D".split())
 keys.update("osm-"+n for n in "221182804 221182839 1034601496 1034601498 1034601499 1034601521 1036392811 1036649359 1037212970 1445886827 221182696 221182899 221182951 221182959 221183016 1034298916 1034298918 1034298929 1034601497".split())
details={}
for k,xyz,surfaces in json.load(gzip.open(gis/'horizon.json.gz'))['buildings']:
 if code(k) in keys:details[code(k)]=(xyz[2],surfaces)
for k,poly,xyz,surfaces in json.loads((gis/'kr650.json').read_bytes()):
 if code(k) in keys:details[code(k)]=(xyz[2],surfaces)
for f in ['walowa/district.json','rynek/district.json','district.json']:
 for r in json.loads((gis/f).read_bytes())['buildings']:
  k=code(r['id'])
  if k not in keys:continue
  surfaces=[(q['kind'],q['rings']) for q in r['surfaces']]
  details[k]=(min(v[2] for t,p in surfaces for v in p[0]),surfaces)
def inside(q,poly):
 x,y=q;return sum((b>y)!=(d>y) and x<(c-a)*(y-b)/(d-b)+a for (a,b),(c,d) in zip(poly,poly[1:]+poly[:1]))%2
pts=[]
for way,(name,t,p,surf) in json.loads((assets/'ways.json').read_bytes()).items():
 for a,b in zip(p,p[1:]):
  steps=math.ceil(math.dist(a,b))
  for j in range(steps):pts.append((name,(a[0]+(b[0]-a[0])*j/steps,a[1]+(b[1]-a[1])*j/steps)))
inventory=list(csv.DictReader((src/'docs/v660/building_inventory.csv').open(encoding='utf-8-sig')))
additional=[]
for row in inventory:
 k=code(row['id'])
 if k not in keys:continue
 p,n,h=parcels[k]
 if any(math.dist(p[0],pt)<90 and inside(pt,p) for name,pt in pts):raise ValueError(('public route',k))
 poly=[]
 if k in details:
  z,surfaces=details[k]
  for kind,ring in surfaces:
   if kind not in ['Wall','Roof']:continue
   face=[[x,-y,round(v-z,3)] for x,y,v in ring[0]]
   if face[0]==face[-1]:face.pop()
   if len(face)>=3:poly.append([kind,face])
 eave=min((q[2] for t,piece in poly if t=='Roof' for q in piece),default=h or 9.84)
 levels=int(row['floors'] or 0) if row['floors'].isdigit() else 0
 levels={'D8E7':2,'DBDF':1,'DE01':1}.get(k,levels)
 if k.startswith('osm-') and not h:
  area=abs(sum(a*d-b*c for (a,b),(c,d) in zip(p,p[1:]+p[:1])))*.5
  levels=levels or (1 if area<45 else 2 if area<85 else 3)
  h=eave=levels*3.28
 if west:
  if poly:levels=max(1,round(eave/3.5))
  else:
   # Heights are explicitly estimates. The long pair of garage rows and
   # the small outbuildings stay single-storey irrespective of floor area.
   levels={'osm-221182839':3,'osm-221183016':3}.get(k,1)
   h=eave=levels*3.13 if area>16 else 2.67
  if k=='E0D7':levels=2
  if k=='DA5D':levels=0 # two eave heights on the same courtyard wing
 # Use actual measured eaves for each long edge. Avoid propagating a one-storey
 # yard lean-to to the entire street elevation of the same GML object.
 trim=[]
 for (x,y),(u,v) in zip(p[-1:]+p[:-1],p):
  edge=math.hypot(u-x,v-y)
  heights=[]
  for t,f in poly:
   if t!='Wall':continue
   if edge<.2:continue
   if max(abs((a-x)*(v-y)-(b-y)*(u-x))/edge for a,b,z in f)>.18:continue
   projection=[((a-x)*(u-x)+(b-y)*(v-y))/edge for a,b,z in f]
   overlap=min(edge,max(projection))-max(0.,min(projection))
   if overlap<.32:continue
   upper=[z for _,_,z in f if z>1.85]
   if upper:heights.append((overlap,min(upper)))
  trim.append(max(heights)[1] if heights else eave)
 if k=='D8E7':trim=[max(y,5.58) for y in trim]
 if k=='osm-221182870':
  # The old service annex occupies the west wing. Keep only the eastern extension here.
  p=[[-27.87,127.32],[-19.166,124.868],[-17.705,132.945],[-28.77,135.02],[-29.46,131.26],[-27.2,130.84]]
  levels=1
  h=eave=3.51
  trim=[h]*len(p)
 additional.append([[k,p,0,eave,h,levels,'Survey' if poly else 'OSM',row['address'],trim],poly])
print(len(additional),'additional parcels',sum(bool(r[1]) for r in additional),'surveyed envelopes')
if west and {r[0] for r,_ in additional}!=keys:raise ValueError('incomplete western inventory')
(assets/('west_fill.json' if west else 'repairs.json' if '--repair' in sys.argv else 'rebase.json' if rebase else 'infill.json')).write_text(json.dumps(additional,ensure_ascii=False,separators=(',',':')),encoding='utf-8')
