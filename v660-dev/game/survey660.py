"""Join the archived CityGML surfaces and OSM ways to an actual scene probe."""
import array,math,xml.etree.ElementTree as ET, json,csv,gzip,sys,collections
from pathlib import Path
root=Path(__file__).resolve().parent
out=root/'docs/v660'
assets=root/'v660'
gis=Path(sys.argv[1])
run=Path(sys.argv[2])
def load(f):return json.loads((gis/f).read_bytes())
def write(name,data):
 (assets/name).write_text(json.dumps(data,ensure_ascii=False,separators=(',',':')),encoding='utf8')
def table(name,cols,rows):
 with (out/name).open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.writer(f);w.writerow(cols.split());w.writerows(rows)
def proj(n):
 lat=float(n.get('lat'));lon=float(n.get('lon'))
 x=(lon-20.985)*71648.9;y=(lat-50.0118)*111175
 return [round(.9992*x-.02653*y,3),round(-.9992*y-.02653*x,3)]
def bounds(p):
 x,y=zip(*p);return min(x),min(y),max(x),max(y)
def inside(p,ring):
 x,y=p
 return sum((b>y)!=(d>y) and x<(c-a)*(y-b)/(d-b)+a for (a,b),(c,d) in zip(ring,ring[1:]+ring[:1]))%2
def center(p):
 a,b,c,d=bounds(p);return [round((a+c)/2,2),round((b+d)/2,2)]
def keep(p):
 x,z=p
 return (-90<x<465 and -265<z<180) or (-770<x<-65 and abs(z+.61*x)<85) or (-590<x<-490 and 175<z<310)
ways={}; bld={}; roads={}; locations={}
for f in ['krakowska.osm','east.osm','rynek/market-source.osm']:
 osm=ET.parse(gis/f)
 nodes={n.get('id'):proj(n) for n in osm.findall('node')}
 for w in osm.findall('way'):
  t={n.get('k'):n.get('v') for n in w.findall('tag')}
  pts=[nodes[n.get('ref')] for n in w.findall('nd')]
  if len(pts)<2 or not any(map(keep,pts)):continue
  key=w.get('id');ways[key]=(pts,t)
  if t.get('building') and len(pts)>3:bld[key]=(pts[:-1],t)
  if t.get('highway') and t.get('highway') not in ('street_lamp','traffic_signals','bus_stop','construction','proposed') and t.get('area')!='yes':
   roads[key]=(t.get('name',''),t['highway'],pts,t.get('surface',''))
import east_routes660
east_routes660.update(roads)
sites={}
def add(id,p,base,top,label,src,osm='',eave=None):
 if p and p[-1]==p[0]:p=p[:-1]
 if len(p)<3:return
 short=id.split('-')[3] if id.startswith('ID-') else id
 sites[id]=dict(code=short,p=p,base=round(base,2),h=round(top-base,2),label=label,src=src,osm=osm or '',eave=round((eave or top)-base,2))
for id,(x,y,z),s in json.load(gzip.open(gis/'horizon.json.gz'))['buildings']:
 if not keep([x,-y]):continue
 edges=[([r[0][0][0],-r[0][0][1]],[r[0][1][0],-r[0][1][1]]) for k,r in s if k=='Wall']
 loops=[]
 while edges:
  a,b=edges.pop(0)
  loop=[a]
  while b!=a:
   loop.append(b)
   index=next((i for i,(c,d) in enumerate(edges) if c==b),None)
   if index is None:break
   c,b=edges.pop(index)
  loops.append(loop)
 p=max(loops,key=lambda ring:abs(sum(a*d-b*c for (a,b),(c,d) in zip(ring,ring[1:]+ring[:1]))),default=[])
 heights=[v[2] for k,r in s if k=='Roof' for v in r[0]]
 if heights:add(id,p,z-214.6759,max(heights)-214.6759,'','horizon',eave=min(heights)-214.6759)
for id,p,(x,y,z),s in load('kr650.json'):
 heights=[v[2] for k,r in s if k=='Roof' for v in r[0]]
 if heights:add(id,[[a,-b] for a,b in p],z-214.6759,max(heights)-214.6759,'','kr650',eave=min(heights)-214.6759)
for f in ['district.json','rynek/district.json','walowa/district.json']:
 for row in load(f)['buildings']:
  ground=next((v['rings'][0] for v in row['surfaces'] if v['kind']=='Ground'),[])
  if not ground:continue
  heights=[v[2] for k in row['surfaces'] if k['kind']=='Roof' for v in k['rings'][0]]
  if heights:add(row['id'],[[a,-b] for a,b,c in ground],ground[0][2]-214.6759,max(heights)-214.6759,row['address'] or row['name'],f,row.get('osm_way'),min(heights)-214.6759)
for r in load("rynek/market.json")["rows"]:
 if r['gml'] in sites:sites[r['gml']].update(label='Rynek '+str(r['number']),osm=r['osm'])
for r in load('approaches/survey.json')['rows']:
 for k in r['gml']:
  if k in sites:sites[k].update(label=r['addr'],osm=r['id'])
def find_label(t):return (t.get('addr:street','')+' '+t.get('addr:housenumber','')).strip() or t.get('name','')
used=set(str(s['osm']) for s in sites.values())
for s in sites.values():
 if s['osm']:continue
 q=center(s['p'])
 for key,(p,t) in bld.items():
  if math.dist(p[0],q)>110:continue
  if inside(q,p):
   s['osm']=key;used.add(key);s['label']=find_label(t);break
for key,(p,t) in bld.items():
 if key in used:continue
 q=center(p)
 if not keep(q) or any(math.dist(q,s['p'][0])<110 and inside(q,s['p']) and s['code']!='D647' for s in sites.values()):continue
 h=float(t.get('building:levels','3'))*3.35 if t.get('building:levels','3').isdigit() else 10
 if t['building'] in ('garage','garages','shed','roof','service'):h=3.1
 add('osm-'+key,p,0,h,find_label(t),'OSM',key)
duplicates=[]
for alias in ['213811658','213811835','213811953']:
 if alias not in bld:continue
 p,t=bld[alias]
 for k,s in sites.items():
  if inside(center(p),s['p']) and not k.startswith('osm-'):
   duplicates.append([alias,k,find_label(t),json.dumps(p),'RESEARCH','Centroid inside survey footprint. Confirm whether annex or separate property.'])
table('overlap_review.csv','osm_way gml address footprint status reason',duplicates)
def orientation(p):
 a,b=max(zip(p,p[1:]+p[:1]),key=lambda v:math.dist(*v))
 return round(math.degrees(math.atan2(b[1]-a[1],b[0]-a[0]))%180,1)
names={'D719':'Bazylika Katedralna','D7D1':'Ratusz','DE03':'Dom Handlowy Świt'}
scene=(run/'scene.tsv').read_text(encoding='utf8').splitlines()
rows=[];details=[];cameras=[]
for k,s in sites.items():
 p=s['p']; x,z=center(p)
 id=s['code'];osm=str(s['osm']);label=names.get(id,s['label']) or ''
 if id=='0755':label='Bernardyńska 13'
 if id=='D64B':label='Wałowa 24 / Brodzińskiego 1'
 t=ways.get(osm,([],{}))[1];level=t.get('building:levels','')
 ref='https://www.openstreetmap.org/way/'+osm if osm else ''
 src=s['src'];roof=t.get('roof:shape','') or ('inclined' if s['h']-s['eave']>.75 else 'unknown')
 node=next((l.split('\t')[0] for l in scene if (' '+id+'\tMeshInstance3D\ttrue') in l or (label.startswith('Rynek ') and label.split()[-1].isdigit() and l.startswith('Rynek/Rynek '+label.split()[-1].zfill(2)+'\t'))),'')
 status='IN PROGRESS' if node or src=='kr650' else 'RESEARCH'
 if 30<x<455 and -245<z<165 and (src in ('horizon','OSM') or (src=='rynek/district.json' and id not in ['D7C9','D7CA','D891','D773','E810'])) and not node and id not in ['DCF2','D945','D946','E08B']:
  details.append([id,p,s['base'],s['eave'],s['h'],int(level) if level.isdigit() else 0,src,label])
 if details and details[-1][0]==id:
  status='IN PROGRESS';node='OldTownEast/Lot_'+id
 if id=='D647':
  label='Zakątek Spycimira Leliwity - dawny obrys'
  node='City/Survey backdrop 2 2'
  status='RESEARCH'
  ref='https://tarnow.pl/Dla-mieszkancow/Aktualnosci/Miasto/Nowe-nazwy-na-mapie-Tarnowa'
 if id=='osm-913610792':
  label='Wałowa 25 - Multimedialne Centrum Artystyczne'
  status='IN PROGRESS'
  node='OldTownEast/Lot_osm-913610792'
 if id=='DE03':node='OldTownEast/DH_Swit_DE03'
 rows.append([k,label,x,z,json.dumps(p),orientation(p),level,s['h'] if src!='OSM' else '',roof,t.get('building:material',''),src,ref,node,status,'NOT VERIFIED','','','Requires individual reference and render review'])
table('building_inventory.csv','id address x_east z_south footprint_xz orientation_deg floors height_m roof facade source reference scene_node implementation validation architecture visual issues',rows)
table('street_inventory.csv','id street type surface path_xz reference validation walk car skate',[[k,n,t,s,json.dumps(p),'https://www.openstreetmap.org/way/'+k if k.isdigit() else 'https://tarnow.pl/content/download/211134/file/1_starowka_statut.pdf','NOT VERIFIED','','',''] for k,(n,t,p,s) in roads.items()])
foundations=[]
for row in rows:
 node=row[12]
 if not node.startswith('Rynek/'):continue
 line=next((l.split('\t') for l in scene if l.startswith(node+'\tMeshInstance3D')),None)
 if line and row[1].startswith('Rynek '):foundations.append([node,json.loads(row[4]),float(line[4])])
write('foundations.json',foundations)
write('parcels.json',[[sites[row[0]]['code'],json.loads(row[4]),row[12],row[7] or 0.] for row in rows])
import eaves660
write('blocks.json',eaves660.align(details))
write('ways.json',roads)
print(len(sites),len(roads),len(details),collections.Counter(r[6] for r in details))
print([(s['code'],s['label'],center(s['p'])) for s in sites.values() if s['code'] in names])
print(sorted(set(r[0] for r in roads.values())))
