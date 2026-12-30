"""Rebuild progress only from signed-off observations, route traces and engine logs."""
from pathlib import Path
import metrics660 as metrics
import json,csv,shutil,hashlib,html,collections,re,sys,datetime
from qa import building_policy
root=Path(__file__).resolve().parent
out=root/'docs/v660'
workspace=root.parent
audit=workspace/'ref/audit'
qa=workspace/'qa'
run=Path(sys.argv[1]) if len(sys.argv)>1 else workspace/'run'
logname=sys.argv[2] if len(sys.argv)>2 else 'fifth'
def read(p):return p.read_text(encoding="utf-8-sig",errors="replace") if p.is_file() else ''
def csvdata(p):return list(csv.DictReader(read(p).splitlines()))
def csvwrite(p,rows):
 if rows:
  with p.open('w',encoding='utf-8-sig',newline='') as f:
   w=csv.DictWriter(f,fieldnames=rows[0].keys());w.writeheader();w.writerows(rows)
def lines(p):return [json.loads(l) for l in read(p).splitlines() if l.endswith('}')]
def digest(p):return hashlib.file_digest(p.open('rb'),'sha256').hexdigest() if p.exists() else ''
def dump(p,v):p.write_text(json.dumps(v,indent=2,ensure_ascii=False),encoding='utf8')
def save(p,v):p.write_text(v,encoding='utf8')
def e(s):return html.escape(str(s))
build=digest(run/'TarnowWalk.pck')
baseline=read(run.parent/'snapshot/game/upstream.txt').strip() or '6f7d8274b2492acf7641353244f4e27df0a7a447'
survey=qa/'survey/captures/views'
# Never promote a score across binaries, even if the target object ID is unchanged.
import fleet_evidence660 as fleet_proof
certified={}
binaries={}
vehicle_reviews={}
release_records={}
release_images={}
for ledger in sorted(audit.glob('*/decisions.csv')):
 if ledger.parent.name.startswith('wallAudit'):continue  # Diagnostic views, no scores
 decisions=csvdata(ledger)
 kind=fleet_proof.classify(ledger,decisions)
 if kind=='empty':continue
 if kind=='fleet':
  for row in decisions:
   vehicle_reviews[ledger.parent.name,row['id']]=row
  continue
 tech=digest(ledger.with_name('measured.csv'))
 binaries={r[tag]:digest(qa/r[tag]/'TarnowWalk.pck') for r in decisions[:1] for tag in ('capture_stage','physics_stage')}
 for dec in decisions:
  if dec['pck_sha256']==build:release_records[dec['id']]=dec
  if dec['status']!='PASS':continue
  stage=dec['audit_stage']
  row=next((x for x in csvdata(audit/stage/'buildings.csv') if x['id']==dec['id']),{})
  shots=json.loads(dec['screenshots'])
  if (row.get('status')=='PASS' and dec['id'] in building_policy.rules()
      and min(int(row[x]) for x in ['architektura','wyglad'])>=building_policy.limit(dec['id'])
      and hashlib.sha256(json.dumps(row,sort_keys=True).encode()).hexdigest()==dec['review_sha256']
      and tech and tech==dec['technical_sha256'] and dec['pck_sha256']
      and all(binaries.get(dec[tag])==dec['pck_sha256'] for tag in ('capture_stage','physics_stage'))
      and len(shots)>=5 and all(h and digest(audit/path)==h for path,h in shots.items())):
   certified[stage,dec['id']]=dec
observations=csvdata(audit/'visual.csv')
observed={(r['etap'],r['id']) for r in observations}
for scores in sorted(audit.glob('fleet*/scores.csv')):
 for r in csvdata(scores):
  if r['etap']==scores.parent.name and (r['etap'],r['id']) not in observed:observations.append(r)
for path in sorted(audit.glob('city*/buildings.csv')):
 for row in csvdata(path):
  observations.append(dict(etap=path.parent.name,id=row['id'],architektura=row['architektura'],wyglad=row['wyglad'],status=row['status'],rendery=row['id']+'-*.jpg',odniesienie=row['odniesienie'],obserwacje=' / '.join(v for v in list(row.values())[6:] if v)))
# Preserve the evaluator's chronological log, including interleaved city/visual reviews.
def sequence(r):
 if re.fullmatch(r'fleet[0-9]+',r['etap']):return 400000+int(r['etap'][5:])
 m=re.fullmatch(r'(city|visual|axes|environment|sky|rider|fleet)([A-Z]+)(?:_(\d+|[A-Z]+)(\d+)?)?',r['etap'])
 if re.fullmatch(r'(museum|grove)\d+',r['etap']):return 1350+int(re.search(r'\d+',r['etap'])[0])
 if not m:raise ValueError(r['etap'])
 n=0
 for c in m[2]:n=n*26+ord(c)-64
 if m[1]=='fleet':return 300000+n
 if m[1] in ('sky','rider'):return 200000+n*2+int(m[1]=='rider')
 if m[1] in ('axes','environment'):return 100000+2*n
 sub=m[3] or '0'
 sub=int(sub) if sub.isdigit() else 9+sum((ord(c)-64)*26**i for i,c in enumerate(reversed(sub)))
 # Z1, Z2, ... follow Z but precede AA, including double-digit revisions.
 if m[4]:sub+=int(m[4])/(1+int(m[4]))
 return n*2+sub*.001 if m[1]=='city' else {1:-3,2:-2,3:-1,4:3,5:5,6:7,7:9,8:13,9:15}.get(n,n*2-3)
observations.sort(key=sequence)
csvwrite(out/'visual_scores.csv',observations)
# Bind the 26 environment decisions to the reviewed executable, exact frames
# and all three supported viewpoints. Keep partial and failed scores visible.
graphics={}
proof_digests={}
for file in sorted(audit.glob('graphic*.csv')):
 suffix=file.stem[7:]
 for item in csvdata(file):
  if not build or item['pck_sha256']!=build:continue
  name=item['id']
  v=next((x for x in observations if x['etap']=='sky'+suffix and x['id']==name),{})
  raw=json.loads(item['proofs'])
  for path in raw:
   if path not in proof_digests:proof_digests[path]=digest(audit/path)
  modes=set(json.loads(item['modes']))
  ok=bool(raw) and all(sha and proof_digests[k]==sha for k,sha in raw.items())
  ok=ok and v.get('status')==item['status'] and hashlib.sha256(json.dumps(v,sort_keys=True).encode()).hexdigest()==item['sha256']
  for stage in {'sky'+suffix,'rider'+suffix}:
   if stage not in binaries:binaries[stage]=digest(qa/stage/'TarnowWalk.pck')
   ok=ok and binaries[stage]==build
  status=item['status']
  if not ok or (status=='PASS' and (int(v['wyglad'])<80 or modes!={0,1,2})):status='NOT VERIFIED'
  graphics[name]=dict(id=name,score=v.get('wyglad',''),status=status,views=sorted(modes),evidence=len(raw),stage=file.stem,notes=v.get('obserwacje',''))
graphics_pass=sum(v['status']=='PASS' for v in graphics.values())
last={}
for r in observations:
 if r['etap'].startswith('fleet'):
  rec=vehicle_reviews.get((r['etap'],r['id']),{})
  if not fleet_proof.verified_vehicle(r,rec,build,audit,digest):continue
 old=last.get(r['id'],{})
 last[r['id']]=dict(r,architektura=r['architektura'] or old.get('architektura',''),wyglad=r['wyglad'] or old.get('wyglad',''))
review=[]
for key,r in last.items():
 if r['status']!='PASS' or int(r['wyglad'] or -1)<building_policy.rules().get(key,80):
  review.append({'id':key,'status':r['status'],'reason':r['obserwacje'],'from':r['etap'],'action':'revise and recapture' if r['status']=='REJECTED' else 'verify'})
buildings=csvdata(out/'building_inventory.csv')
streets=csvdata(out/'street_inventory.csv')
test_rows={}
trace_rows=[]
for f in sorted((qa/'streets').glob('**/routes.jsonl'),key=lambda f:(f.parent.stat().st_ctime, f.stat().st_mtime)):
 if f.parent.parent.name!='bin':continue
 for row in lines(f):
  row['path']=str(f.parent.name)
  trace_rows.append(row)
  if row['id']=='PARK' or row['id'].startswith('MENU'):continue
  test_rows[(row['id'],row['mode'])]=row
manifest=json.loads(read(run.parent/'manifest.json') or '{}')
campaign=manifest.get('campaign')
evidence_path=qa/'streets/latest.json'
if campaign:
 folder=qa/'streets/campaigns'/campaign
 frozen=folder/'freeze.json'
 freeze=json.loads(frozen.read_bytes())
 if manifest['files']['TarnowWalk.pck']!=build:raise ValueError('Different binary')
 for name,h in freeze['files'].items():
  if name.startswith(('v660/','k63/','citylife/')) and manifest['source'].get(name)!=h:raise ValueError('Source mismatch '+name)
 evidence_path=folder/'evidence.json'
 if not evidence_path.exists():
  evidence_path=audit/('independent-'+campaign)/'evidence.json'
evidence=json.loads(evidence_path.read_bytes()) if evidence_path.exists() else {}
if campaign:
 if evidence and (evidence.get('freeze_sha256')!=digest(frozen) or evidence.get('revision')!=freeze['revision']):raise ValueError('Incompatible route evidence')
 test_rows={}
if evidence:
 test_rows={(r['id'],r['mode'],r['direction']):r for r in evidence['routes']}
# A changed street can keep the same ID while its alignment and length change.
# Its old traces remain in the campaign summary but must not colour the new map.
frozen_roads=json.loads((folder/'src/v660/ways.json').read_bytes()) if campaign else {}
changed_sections=set()
for r in streets:
 if campaign and (r['id'] not in frozen_roads or json.loads(r['path_xz'])!=frozen_roads[r['id']][2]):
  changed_sections.add(r['id'])
  review.append(dict(id=r['id'],status='NOT VERIFIED',action='repeat all visits on the changed alignment'))
 for mode in ('walk','board','car'):
  name='skate' if mode=='board' else mode
  for direction in ['forward','reverse']:
   row={} if r['id'] in changed_sections else test_rows.get((r['id'],mode,direction),{})
   suffix='' if direction=='forward' else '_reverse'
   r[name+suffix]=row.get('status','NOT VERIFIED')
   r[name+suffix+'_revision']=row.get('revision','')
   r[name+suffix+'_current']=row.get('current',False)
axis_frames=metrics.streets_data(streets,audit,qa)
for r in streets:
 if r['id'] in changed_sections:
  r.update(validation='NOT VERIFIED',score='',problems='Zmieniono przebieg odcinka po eksporcie. Wymagane ponowne próby i ocena widoków.')
csvwrite(out/'street_inventory.csv',streets)
car_names=['Miejski','Hatchback','Sedan','Kombi','Klasyczny','SUV','Fastback','Dostawczy']
fleet=[]
for i,name in enumerate(car_names+['Deskorolka']):
 key='car'+str(i) if i<8 else 'board';r=last.get(key,{})
 rec=vehicle_reviews.get((r.get('etap'),key),{})
 verified=fleet_proof.verified_vehicle(r,rec,build,audit,digest)
 fleet.append(dict(id=key,model=name,source='v660/models.gd',status=r['status'] if verified else 'NOT VERIFIED',visual=r['wyglad'] if verified else '',evidence=r['etap'] if verified else '',notes=r['obserwacje'] if verified else ''))
csvwrite(out/'vehicle_inventory.csv',fleet)
photos={}
for where in [survey]+sorted(qa.glob('city*/captures/views'),key=lambda p:p.stat().st_ctime):
 if 'ERROR:' in read(where.parent.parent/'survey.log'):continue
 for photo in where.glob('*.jpg'):
  if photo.stat().st_size>10000:photos[photo.name]=photo
views=collections.Counter(name.rsplit('-',1)[0] for name in photos)
aliases=json.loads((root/'v660/aliases.json').read_bytes())
measurements={}
probe_sha=''
for file in sorted(qa.glob('structures*/parcels.jsonl'),key=lambda p:p.stat().st_mtime,reverse=True):
 if build and digest(file.parent/'TarnowWalk.pck')!=build:continue
 rows=lines(file)
 if any(s in read(file.parent/'probe.log') for s in ('ERROR:', 'WARNING:')):continue
 if len(rows)!=len(buildings) or 'TW660 measured '+str(len(buildings)) not in read(file.parent/'probe.log'):continue
 measurements={r['id']:r for r in rows}
 probe_sha=digest(file.parent/'TarnowWalk.pck')
 break
yard_file=run.parent/'snapshot/game/v660/west_fill.json'
yards={lot[0]:lot for lot,faces in json.loads(yard_file.read_bytes())} if yard_file.is_file() else {}
for r in buildings:
 k=r['id'].split('-')[3] if r['id'].startswith('ID-') else r['id']
 record=last.get(k,{})
 verdict=release_records.get(k,{})
 current_review=next((x for x in observations if x['etap']==verdict.get('audit_stage') and x['id']==k),{})
 if current_review:record=current_review
 if not record:record=last.get(r['address'],{}) if r['address'] in ['Ratusz','Bazylika Katedralna','Dom Handlowy Świt'] else {}
 if k in ["osm-1009182516","osm-1009182539","osm-1009182514","osm-1009182532","osm-1009182533"]:
  r.update(floors="1",height_m="3.138" if k in ["osm-1009182516","osm-1009182539"] else "3.405",roof="flat",facade="Parterowy pawilon. Wysokość modelu szacunkowa")
 if k=="osm-1032365459":r.update(floors="1",height_m="3.15",roof="canopy",reference="https://www.openstreetmap.org/way/1032365459",facade="Wiata samochodowa. Podpory i materiały oszacowane")
 if k=="osm-1032365483":r.update(floors="1",height_m="4.34",roof="pitched",scene_node="K63/Kiosk_1",reference="https://www.openstreetmap.org/way/1032365483",facade="Kiosk przy muzeum")
 if k=="osm-1225949162":r.update(floors="1",height_m="3.1",roof="canopy",facade="Wiata parkingowa przy tylnej ścianie domu Wałowa 3",reference="https://www.openstreetmap.org/way/1225949162")
 if k=="0F7E":r.update(address="Generała Józefa Bema 9/11",reference="https://zseg.tarnow.pl/wp-content/uploads/2024/05/szk01.jpg",facade="ZSEG, skrzydło wschodnie i wejście",floors="4")
 if k=="0F78":r.update(reference="https://zseg.tarnow.pl/wp-content/uploads/2024/05/szk01.jpg",facade="Skrzydło zachodnie, 7 osi łukowych od Bema")
 if k in ["DB75","DB76","E14A","E148","E149"]:r.update(reference="https://neodom.pl/storage/media/images/full/20240507093948_1.jpg",facade="Pierzeja Szerokiej od Bernardyńskiej")
 if k=="E0B4":r.update(address="Kapitulna 8",reference="https://www.openstreetmap.org/way/913956783",facade="Przejście na Basztową")
 if k=="E92C":r.update(address="Urszulańska 3",reference="https://www.openstreetmap.org/way/221183009")
 if k=="CD2E":r.update(address="Karola Kaczkowskiego 7",reference="https://www.openstreetmap.org/way/221182514")
 if k=="0755":r.update(address="Bernardyńska 13",reference="https://visitmalopolska.pl/obiekt/-/poi/klasztor-bernardynow-tarnow")
 if k=="D706":r.update(address="Wałowa 18",reference="https://www.openstreetmap.org/way/213811614",facade="Środkowy ryzalit")
 if k=="D709":r.update(address="Wałowa 16",reference="https://stap.org.pl/",facade="Galeria ARTEKA")
 if k=="D651":r.update(address="Wałowa 20",reference="https://obk.pik.org.pl/print/102",facade="Księgarnia Współczesna")
 if k=="D64B":r.update(address="Wałowa 24 / Brodzińskiego 1",reference="https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Walowa_24.jpg")
 if k=="D650":r.update(address="Wałowa 22",reference="https://mpl3.pl/o-nas",facade="Miejska Przychodnia Lekarska nr III")
 if k in ['osm-213811542','osm-213811823','osm-999704095','osm-999704096']:
  part=next(x for x in json.loads((root/'v660/annexes.json').read_bytes()) if x[0]==k)
  r.update(height_m=part[4],floors=part[5],roof='estimated',facade='Dokładny obrys OSM. Dach, kolor i kondygnacje szacunkowe.')
 if k=="D647":
  r.update(address="Zakątek Spycimira Leliwity - dawny obrys",scene_node="City/Survey backdrop 2 2",implementation="RESEARCH",reference="https://tarnow.pl/Dla-mieszkancow/Aktualnosci/Miasto/Nowe-nazwy-na-mapie-Tarnowa",issues="Rozbiórka. Zweryfikować granicę placu i porównać z półbasztą.")
 r['physical_id']=aliases.get(k,k)
 probe=measurements.get(k,{})
 if k in yards:
  lot=yards[k]
  if lot[6]=='OSM':
   use='Garaże' if k in ('osm-1036392811','osm-1034298929') else 'Oficyna mieszkalna' if k=='osm-221183016' else 'Zabudowa podwórza'
   r.update(floors=str(lot[5]),height_m=str(lot[4]),roof='flat (estimated)',reference='https://www.openstreetmap.org/way/'+k[4:],facade=use+'. Obrys OSM. Wysokość, liczba kondygnacji i wykończenie szacunkowe.')
  else:
   r.update(floors=str(lot[5]),height_m=str(lot[4]),roof='GML LoD2',facade='Bryła i dach wg GUGiK. Podziały i kolorystyka do porównania z fotografią.')
 if probe.get('node','').startswith('OldTownEast/Lot_'):
  r.update(scene_node=probe['node'],implementation='IN PROGRESS')
 for field in ('samples','ground','contacts'):
  r['probe_'+field]=probe.get(field,'')
 r['probe_run']=file.parent.name if probe else ''
 r['probe_flags']=' '.join(probe.get('issues',[]))
 if r['probe_flags']:review.append(dict(id=k,status='NOT VERIFIED',reason=r['probe_flags'],action='verify geometry and provenance'))
 r['captures']=str(views[k])
 r['visual']=record.get('wyglad','');r['architecture']=record.get('architektura','')
 r['validation']='REJECTED' if record.get('status')=='REJECTED' else 'NOT VERIFIED'
 seal=certified.get((record.get('etap'),record.get('id')),{})
 r['accepted_pck']=seal.get('pck_sha256','')
 r['accepted_stage']=seal.get('audit_stage','')
 r['release_match']=bool(seal and build==r['accepted_pck'])
 if seal and r['release_match'] and probe and probe_sha==build and not r['probe_flags']:
  r['validation']='PASS'
 elif record.get('status')=='PASS':
  review.append(dict(id=k,status='NOT VERIFIED',action='repeat independent decision on release binary',previous_pck=r['accepted_pck']))
 if record:r['issues']=record['obserwacje']
 if r['validation']!='PASS' and not record:review.append({'id':k,'action':'verify' if views[k]>=4 else 'capture missing views','status':r['validation']})
csvwrite(out/'building_inventory.csv',buildings)
for r in test_rows.values():
 if r['status']!='PASS':review.insert(0,dict(id=r['id'],mode=r['mode'],reason=r['issue'],status=r['status'],action='repair route and rerun'))
log=read(run/(logname+'.log'))
checks=re.findall(r'^QA660 (\w+) (PASS|FAIL)',log,re.M)
issues=[l for l in log.splitlines() if l.startswith(('ERROR','SCRIPT ERROR','WARNING','SHADER ERROR'))]
smoke_ok=len(checks)==17 and all(q=='PASS' for k,q in checks) and not issues and 'QA660 END failures=0' in log
if not smoke_ok:review.insert(0,dict(id='launch',status='FAIL',action='rebuild and rerun',reason=issues))
def parse_logs(where,glob,pat):
 results=[]
 for path in sorted(where.glob(glob)):
  text=read(path)
  v=re.findall(pat,text)
  if v:results.append(dict(log=path.name,passed=int(v[-1][0]),failed=int(v[-1][1]),sha256=digest(path)))
 return results
independent=parse_logs(audit/'rerun/bin','*.log',r'RESULT (\d+) FAILED (\d+)')
dev=parse_logs(qa/'motion/bin','motion-*-*-*.log',r'CHECKS \w+ passed=(\d+) failed=(\d+)')
control={}
if campaign:
 bundle=qa/'motion/frozen'/campaign/'regression.json'
 if bundle.exists():
  control=json.loads(bundle.read_bytes())
  if control['revision']!=freeze['revision'] or control['campaign']!=campaign:raise ValueError('Different controller revision')
  cases=control['cases']
  if control['status']=='PASS':
   if (len(cases)!=46 or len({r['case'] for r in cases})!=46 or sum(r['frames'] for r in cases)!=control['frames']
       or sum(r['passed'] for r in cases)!=control['passed'] or control['passed']!=control['expected']
       or any(r['problems'] for r in cases) or control.get('missing') or control.get('issues')):
    raise ValueError('Invalid controller evidence')
  control['ledger_sha256']=digest(bundle)
control_line=(f"Sterowanie w tej samej wersji źródeł. {control['status']}, {control['passed']}/{control['expected']} asercji w {len(control['cases'])} scenariuszach i {control['frames']} krokach." if control else "Brak raportu sterowania dla tej wersji źródeł.")
telemetry=lines(run/'captures/telemetry.jsonl')
rec=telemetry[-1] if telemetry else {}
results={'release':'6.6.0-dev','status':'OPEN','build_sha256':build,'source':'MaciejPotas/TarnowWalk '+baseline+' + local overlay','log':logname,'adapter':rec.get('adapter'),'renderer':rec.get('renderer'),'size':rec.get('size'),'display_mode':rec.get('fullscreen'),'quality':rec.get('quality'),'smoke':dict(checks),'smoke_complete':smoke_ok,'engine_issues':issues,'developer_harness':dev,'independent_harness':independent,'route_results':list(test_rows.values()),'history':trace_rows,'captures':{k:str(v.relative_to(workspace)) for k,v in photos.items()},'capture_counts':dict(views),'scope_confirmed':False,'independent_final_review':'NOT VERIFIED','mandatory_suite':'NOT VERIFIED','release_allowed':False}
results['spatial_aliases']=aliases
results['frozen_controller']=control
results['alignments_changed_after_export']=sorted(changed_sections)
results['geometry_probe']=measurements
results['geometry_pck']=probe_sha
results['graphic_decisions']=list(graphics.values())
results['verified_decisions']=list(certified.values())
results['candidate_reviews']=release_records
results['input_verification']=evidence
manifest=json.loads(read(run.parent/'manifest.json') or '{}')
results['expanded_test_run']=manifest
results['axis_frames']=axis_frames
links=evidence.get('passages',[]) if campaign else evidence.get('passages',[]) or json.loads(read(qa/'streets/links/latest.json') or '{}').get('passages',[])
results['passages']=links
# The active source inventory may have grown since the selected archive.
total_expected=sum(1 for r in streets for _ in metrics.fields(r))
results['working_segment_trials']=total_expected
if campaign:
 total_expected=sum(1 for road in frozen_roads.values() for _ in metrics.fields({'type':road[1]}))
results['expected_segment_trials']=total_expected
dump(out/'validation_results.json',results)
dump(out/'queue.json',review)
n=len(buildings)
snapshot=run.parent/'snapshot/game/v660/parcels.json'
package_n=len(json.loads(snapshot.read_bytes())) if snapshot.is_file() else n
with_views=sum(int(r['captures'])>=4 for r in buildings)
accepted=sum(r['validation']=='PASS' for r in buildings)
tested=sum(r['status']=='PASS' for r in test_rows.values())
current=sum(r['status']=='PASS' and r.get('current',False) and r.get('engine')=='complete' for r in test_rows.values())
menu=evidence.get('menu',[])
parking=evidence.get('parking',[])
menu_ok=sum(r['status']=='PASS' for r in menu)
parking_ok=sum(r['status']=='PASS' for r in parking)
fail=len(test_rows)-tested
def sumup(rows):return sum(r['passed'] for r in rows),sum(r['failed'] for r in rows)
source_note='na źródłach pakietu '+str(campaign)+' ('+evidence.get('status','oczekiwanie')+')' if campaign else 'z różnych rewizji'
route_note='Przebieg zmieniony po eksporcie ('+', '.join(sorted(changed_sections))+'). Poprzednie wyniki nie potwierdzają nowej trasy.' if changed_sections else 'Geometria badanych odcinków odpowiada trasom w rejestrze.' if campaign else 'Zbiór obejmuje różne wersje tras.'
status=f"""# Tarnów Walk 3D 6.6.0-dev

Cel aktywny. Brak akceptacji wydania.

- Rejestr roboczy obejmuje {n} obrysów ({len(aliases)} par pokrywa się w obu źródłach) i {len(streets)} odcinków. W osobnym pliku pozostają obrysy OSM możliwe do połączenia z budynkami GUGiK.
- Budynki z czterema lub większą liczbą zapisanych kadrów w kampanii {with_views}/{n}. To liczba plików, bez oceny ich zawartości.
- W badanym eksporcie jest {package_n} obrysów. Niezależny PASS powiązany z tym eksportem ma {accepted}/{package_n}. We wszystkich sprawdzonych wersjach potwierdzono {len(set(k for stage,k in certified))} różnych obiektów.
- Test uruchomienia i wyboru lokalizacji w profilu wysokim {'PASS' if smoke_ok else 'FAIL'}, {sum(v=='PASS' for k,v in checks)}/17. {rec.get('adapter','')} {rec.get('renderer','')}.
- Grafika w badanym eksporcie. Zaliczone kategorie {graphics_pass}/26. Zarejestrowano {len(graphics)} ocen z tego pakietu.
- {control_line}
- Testy kontrolera na osobnych kompilacjach. Niezależne asercje zaliczone {sumup(independent)[0]}, błędne {sumup(independent)[1]}. Deweloperskie zaliczone {sumup(dev)[0]}, błędne {sumup(dev)[1]}.
- Macierz punktów wejścia i trybów {menu_ok}/39. Kontrole miejsc postojowych {parking_ok}/10. Ostatnie wyniki zarejestrowano oddzielnie dla każdej próby.
- Próby tras z ruchem gracza {source_note}. Zaliczone {tested}/{total_expected}, błędne {fail}, bez wyniku {total_expected-tested-fail}. Zaliczone w zakończonych przebiegach dla wybranej rewizji {current}. Wartości historyczne nie stanowią odbioru bieżącego eksportu.
- Przejścia bez ponownego ustawienia postaci {sum(r['status']=='PASS' for r in links)}/18. Niezależnie ocenionych odcinków {sum(bool(r['score']) for r in streets)}/{len(streets)}. Zapisano {len(axis_frames)} ujęć wzdłuż ulic.
- {route_note}
- Weryfikacja granic kadru, pełny zakres testów i niezależny odbiór końcowy są otwarte.
"""
save(out/'STATUS.md',status)
save(out/'OPEN_ISSUES.md','# Otwarte problemy\n\n'+ '\n'.join('- '+str(q['id'])+' - '+str(q.get('reason') or q['action']) for q in review if q['status'] in ['FAIL','REJECTED'])+'\n\nPozostałe niezweryfikowane obiekty i trasy są w queue.json oraz rejestrach CSV.\n')
save(out/'NEXT_ACTION.md','# Kontynuacja\n\n'+status+'\nPierwsze pozycje do obsługi\n\n'+'\n'.join('- '+q['id']+' - '+q['action']+' - '+str(q.get('reason','')) for q in review[:8]))

def table_html(head,rows):
 return '<div class="scroll"><table><thead><tr>'+''.join('<th>'+e(a)+'</th>' for a in head)+'</tr></thead><tbody>'+''.join('<tr>'+''.join('<td>'+e(c)+'</td>' for c in r)+'</tr>' for r in rows)+'</tbody></table></div>'
def shape(p):return ' '.join(str(round(x,2))+','+str(round(z,2)) for x,z in json.loads(p))
map_svg='<svg viewBox="-880 -450 1584 1140" xmlns="http://www.w3.org/2000/svg"><rect x="-880" y="-450" width="1584" height="1140" fill="#192e36"/>'
for r in buildings:
 fill='#65ce94' if r['validation']=='PASS' else '#ce7866' if r['validation']=='REJECTED' else ('#87b1bc' if int(r['captures'])>=4 else '#526b75')
 map_svg+='<polygon points="'+shape(r['footprint_xz'])+'" fill="'+fill+'" stroke="#192e36" stroke-width=".6"><title>'+e((r['address'] or r['id'])+' / '+r['validation'])+'</title></polygon>'
for r in streets:
 c=metrics.street_style(r)
 map_svg+='<polyline points="'+shape(r['path_xz'])+'" fill="none" stroke="'+c+'" stroke-width="1.45"><title>'+e(r['street']+' '+r['id']+' / '+r['walk']+' / '+r['skate'])+'</title></polyline>'
for label,x,y in [('Świt',-562,179),('Krakowska',-333,135),('Rynek',199,-104),('Burek',185,159),('Katedra',104,-164),('K. Misjonarzy',-675,359),('Wałowa',20,-200),('Żydowska',291,-151),('Bernardyńska',281,48)]:
 map_svg+=f'<text x="{x}" y="{y}" style="font: bold 15px Arial;fill:white;stroke:#182f39;stroke-width:3px;paint-order:stroke">{label}</text>'
map_svg+='</svg>'
save(out/'coverage.svg',map_svg)
import base64
def image(path,title):
 if not path.exists():return ''
 return '<figure><img loading="lazy" src="data:image/jpeg;base64,'+base64.b64encode(path.read_bytes()).decode()+'"><figcaption>'+e(title)+'</figcaption></figure>'
pics=''
for key,name,old in [('place07','Świt','before-clip'),('place08','Burek','third'),('place11','Żydowska','third'),('car','Prowadzenie','before-clip'),('board','Deskorolka','before-clip')]:
 pics+='<h3>'+name+'</h3><div class="pair">'+image(qa/old/'captures'/(key+'.jpg') if (qa/old/'captures').is_dir() else qa/old/(key+'.jpg'),'Wcześniejsza próba')+image(run/'captures'/(key+'.jpg'),'Test '+logname)+'</div>'
for key,name in [('D719','Bazylika'),('D7D1','Ratusz'),('DC31','Zakątna'),('DB78','Bernardyńska')]:
 file=key+'-front.jpg'
 pics+='<h3>'+name+'</h3><div class="pair">'+image(survey/file,'Pierwsza kampania')+image(photos.get(file,survey/file),'Powtórne ujęcie')+'</div>'
for label,key,previous,new in [
 ('Śnieg w pasażu','proof-D889-passage','cityZQ','cityZR'),
 ('Podstawa półbaszty','proof-Bastion-detail','cityZQ','cityZR'),
 ('Bema 9/11, starsze skrzydło','views/0F78-front','cityZR','cityZX'),
 ('Witryny przy Szerokiej','views/E149-front','cityZR','cityZX'),
 ('Przychodnia przy Wałowej 22','views/D650-front','cityZT','cityZX'),
 ('Księgarnia przy Wałowej 20','views/D651-front','cityZT','cityZX'),
 ('Widok z Lwowskiej w stronę wschodniej zabudowy','views/twLE05-front','cityZS','cityZT')]:
 files=[qa/stage/'captures'/(key+'.jpg') for stage in (previous,new)]
 if all(path.is_file() for path in files):
  pics+='<h3>'+label+'</h3><div class="pair">'+image(files[0],previous+' / wcześniejsza próba')+image(files[1],new+' / po zmianach')+'</div>'
pics+='<h3>Przejście przez Kapitulną 8</h3><div class="pair">'+image(qa/'axesA/captures/axes/913956784-r0.jpg','Przed zmianą')+image(qa/'axesD/captures/axes/913956784-r0.jpg','Po otwarciu przejścia')+'</div>'
refs=''.join('<li><a href="'+e(r['odniesienie'])+'">'+e(r['id']+' '+r['obiekt'])+'</a></li>' for r in csvdata(audit/'sources.csv') if r['odniesienie'].startswith('https://'))
doc="""<!doctype html><html lang="pl"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Tarnów Walk / 6.6.0-dev</title>
<style>body{background:#f3f1ec;color:#162f39;font:16px/1.5 system-ui;margin:auto;max-width:1180px;padding:3vw}h1{font:normal clamp(40px,6vw,80px) Georgia;margin:20px 0}h2{font:normal 32px Georgia;border-top:1px solid #bec9c4;padding-top:24px;margin-top:44px}.eyebrow{letter-spacing:.15em;font-weight:650;font-size:13px;color:#a34128}.pair,.metrics{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(345px,100%),1fr));gap:15px}article{background:#173740;color:#efebdf;padding:24px;border-radius:8px}article b{display:block;color:#f5d399;font-size:34px}.scroll{overflow:auto;max-height:52vh}table{border-collapse:collapse;font-size:14px;width:100%}td,th{padding:9px;text-align:left;border-bottom:1px solid #d5d9d4;vertical-align:top}th{position:sticky;top:0;background:#dce4e1}figure{margin:0}img,svg{display:block;width:100%;border-radius:8px}figcaption{padding:8px 0;color:#52686a}a{color:#216868}code{overflow-wrap:anywhere}input{padding:10px;width:90%;margin-bottom:12px}</style>
<div class="eyebrow">RAPORT TECHNICZNY / CEL AKTYWNY</div><h1>Tarnów Walk 3D</h1>
<p>6.6.0-dev / Windows x64. Wydanie niezatwierdzone. Profil wysoki, pełny ekran. Wyniki dotyczą konkretnych prób, nie są końcową oceną gry.</p>"""
doc+=f'<div class="metrics"><article><b>{accepted} / {package_n}</b>PASS w badanym eksporcie</article><article><b>{with_views*100/n:.1f}%</b>Co najmniej 4 pliki ujęć na obiekt</article><article><b>{tested} / {total_expected}</b>Udane przejścia i przejazdy w wykonanych próbach</article></div>'
doc+='<h2>Obszar i stan kontroli</h2>'+map_svg+'<p>Zielone obrysy oznaczają niezależny PASS na sprawdzanym pakiecie. Jasny błękit oznacza zebrane kadry, szary brak pełnego zestawu, czerwony odrzucenie. Zielone linie oznaczają komplet prób wymaganych trybów w obu kierunkach na rewizji z ostatniego skanu. Niebieskie łączą wyniki różnych rewizji, pomarańczowe wskazują błędną próbę, żółte brakujące wyniki. Kursorem można wskazać budynek lub trasę.</p><p>Źródła geometrii obejmują GUGiK LoD2 CC BY 4.0 i © OpenStreetMap contributors ODbL 1.0. Zasięg przyjęty z danych projektu i planu Starówki. P1-P10 to szkice z planu. Dokładne krawędzie obrazu i ciągłość zabudowy wymagają osobnego sprawdzenia.</p>'
doc+='<h2>Testy funkcjonalne</h2><p>'+e(rec.get('adapter',''))+' / '+e(rec.get('renderer',''))+' / '+e(rec.get('size',''))+'</p>'+table_html(['Próba w eksporcie','Wynik'],checks)
doc+='<p>Kontrole pomocnicze uruchomiono na osobnych pakietach testowych. Wyniki niezależnych testów i zespołu implementacji są oddzielne. Bez testu całej trasy jej wynik pozostaje nieznany.</p>'+table_html(['Rodzaj','Plik','Zaliczone','Błędne'],[[label,r['log'],r['passed'],r['failed']] for label,group in [('Niezależne',independent),('Deweloperskie',dev)] for r in group])
doc+='<p>'+e(control_line)+'</p>'
doc+=metrics.details(table_html,manifest,telemetry,links,streets,buildings)
doc+='<h2>Weryfikacja miejsc startu</h2>'+table_html(['Miejsce','Tryb','Wynik','Rewizja'],[[r['street'],r['mode'],r['status'],r['revision']] for r in menu])
doc+='<h2>Postój</h2>'+table_html(['ID','Kontakt kół','Wolne drzwi','Wynik','Rewizja'],[[r['id'],r['wheels'],r['doors'],r['status'],r['revision']] for r in parking])
doc+=f'<h2>Grafika badanego pakietu ({graphics_pass}/26)</h2>'+table_html(['Kategoria','Ocena','Decyzja','Liczba dowodów','Obserwacje'],[[r[k] for k in ('id','score','status','evidence','notes')] for r in graphics.values()])
doc+='<h2>Pojazdy</h2>'+table_html(['Model','Ocena','Decyzja','Obserwacje'],[[r[k] for k in ('model','visual','status','notes')] for r in fleet])
doc+='<h2>Porównanie kolejnych wersji</h2>'+pics+'<h3>Fotografie referencyjne</h3><ul>'+refs+'</ul>'
doc+='<h2>Uzasadnienia niezależnych ocen</h2>'+table_html(list(observations[0].keys()),[r.values() for r in reversed(observations)]) if observations else ''
doc+='<h2>Budynki i otwarte problemy</h2><input placeholder="Szukaj adresu, ID lub statusu" oninput="for(let r of this.nextElementSibling.querySelectorAll(\'tbody tr\'))r.hidden=!r.innerText.toLowerCase().includes(this.value.toLowerCase())">'+table_html(['ID','Adres','Kadry','Arch.','Wygląd','Stan','Etap odbioru','Problem'],[[r[k] for k in ('id','address','captures','architecture','visual','validation','accepted_stage','issues')] for r in buildings])
doc+='<h2>Odcinki i przejścia</h2>'+table_html(['ID','Nazwa','Typ','Pieszo','Deska','Auto','Powrót pieszo','Powrót deska','Powrót auto','Ocena'],[[r[k] for k in ('id','street','type','walk','skate','car','walk_reverse','skate_reverse','car_reverse','validation')] for r in streets])
doc+='<h2>Nieudane próby tras</h2>'+table_html(['Odcinek','Tryb','Kierunek','Problem','Postęp w m','Cel w m'],[[r['id'],r['mode'],r.get('direction',''),r['issue'],round(r['furthest_m'],1),round(r['length_m'],1)] for r in test_rows.values() if r['status']!='PASS'])
doc+='<p>SHA-256 badanego PCK <code>'+build+'</code></p></html>'
save(out/'report.html',doc)
print(status)
