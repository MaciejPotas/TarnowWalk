"""Verify the live Windows package against the source, captures and instrumented probe."""
from pathlib import Path
import csv, hashlib, json, struct, sys
import building_policy as policy

game = Path(__file__).resolve().parents[1]
workspace = game.parent
qa = workspace / 'qa'

def digest(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()

def verify(condition, detail):
    if not condition:
        raise ValueError(detail)

def packaged(pck,source=None):
    source = game if source is None else source
    paths = {p.relative_to(source).as_posix():p for folder in ('v660','k63','citylife')
             for p in (source/folder).rglob('*') if p.is_file()}
    with pck.open('rb') as f:
        base, index = struct.unpack_from('<QQ', f.read(112), 24)
        f.seek(index)
        u32 = lambda: int.from_bytes(f.read(4), 'little')
        entries = {}
        for _ in range(u32()):
            key = f.read(u32()).rstrip(b'\0').decode()
            entries[key] = struct.unpack('<QQ16sI', f.read(36))
        for key,path in paths.items():
            pos, size, md, flags = entries[key]
            f.seek(base+pos)
            raw = f.read(size)
            verify(not flags and raw == path.read_bytes() and hashlib.md5(raw).digest() == md, key)
        verify({k for k in entries if k.startswith('v660/')} == {k for k in paths if k.startswith('v660/')},'stale v660 resources')
    return paths

def rows(path):
    return [json.loads(s) for s in path.read_text('utf-8-sig').splitlines() if s]

def unique(items):
    result = {x['id']:x for x in items}
    verify(len(result)==len(items),'duplicate IDs')
    return result

def review(path, field, ids):
    if not path.exists():
        return {}
    with path.open(encoding='utf-8-sig', newline='') as f:
        scores = unique(list(csv.DictReader(f)))
    verify(scores.keys() <= ids and all(0<=int(x[field])<=100 for x in scores.values()),field)
    if field=='architecture':
        for key,row in scores.items():
            policy.check_basis(key,row)
    return {i:int(x[field]) for i,x in scores.items()}

def main(tag, frontage, count, proofs, e191=None, decf=None, df82=None, stairs=None, grand=None, oskar=None, krasinskiego=None):
    pck = workspace/'run'/'TarnowWalk.pck'
    sha = digest(pck)
    paths = packaged(pck)
    batch = 'Rynek'+tag
    views, probe, smoke = [qa/(label+tag) for label in ('Rynek','probe','smoke')]
    for directory in (views, probe, smoke):
        verify((directory/'pck.sha256').read_text('utf-8-sig').strip().lower()==sha,directory)
        log, = directory.glob('*.log')
        msg = log.read_text('utf-8-sig')
        verify(not any(x in msg for x in ('ERROR:', 'WARNING:', 'NO FLOOR',' FAIL')),log)
    verify('QA660 END failures=0' in msg and msg.count(' PASS')==17,'smoke')
    samples = unique(rows(probe/'parcels.jsonl'))
    expected = {r[0] for r in json.loads((game/'v660/views.json').read_text())}
    verify(len(expected)==985 and samples.keys()==expected,'survey coverage')
    data = unique(rows(views/'view-0000.jsonl'))
    ids = set(json.loads((game/'v660/revisit.json').read_text())[:count])
    names = {f'views/{i}-{a}' for i in ids for a in ('front','left','right','detail','control')}
    verify(len(ids)==count and ids<=expected and {k for k in data if not k.startswith('proof-')}==names
           and len(data)==5*count+proofs, 'missing views')
    captures={}
    for key,frame in data.items():
        path = views/(key+'.jpg')
        verify(frame['renderer']=='forward_plus' and frame['fullscreen'] in (3,4)
               and frame['profile']==frame['quality']==2 and frame['size']==[1920,1080],key)
        captures[path.name]=digest(path)
        b = path.read_bytes()
        verify(len(b)>10000 and b.startswith(b'\xff\xd8') and b.endswith(b'\xff\xd9'),path)
    facing = qa/'frontage'/frontage
    manifest = json.loads((facing/'manifest.json').read_text())
    for k,path in paths.items():
        if k!='v660/probe.gd':
            verify(manifest[k]==digest(path),'instrumented run differs at '+k)
    result = json.loads((facing/'result.json').read_text())
    verify(not result['failures'] and result['fronts']>=23 and result['sweeps']>=3137 and result['routes']>=10,'frontage')
    from camera_clearance import audit
    stats = dict(pck=sha, overrides=len(paths), smoke=17, frontage=frontage, instrumented=result,
                 camera_clearance=audit(data),
                 parcels=len(samples), ground=sum(i['ground'] for i in samples.values()),
                 samples=sum(i['samples'] for i in samples.values()),
                 unnamed=sum(not i['exists'] for i in samples.values()),
                 extra_layers=sum(bool(i['extra_layers']) for i in samples.values()),
                 issues={k:v['issues'] for k,v in samples.items() if v['issues']},
                 captured=count, proofs=proofs, captures=captures)
    if 'v660/drive_checks.gd' in paths:
        from drive_audit import audit_drive
        combined=qa/('combined'+tag)
        images=combined/'drive' if combined.exists() else smoke/'drive'
        required='qa.shot("drive/' in paths['v660/drive_checks.gd'].read_text('utf8')
        canopy='func _clear_canopy(' in paths['v660/mobility.gd'].read_text('utf8')
        stats['driving']=audit_drive(smoke/'telemetry.jsonl',images if required else None,canopy)
        verify(not stats['driving']['failures'],stats['driving']['failures'])
    if 'v660/regrade_d760.gd' in paths:
        from test_west_survey import all_cameras,additional_cameras
        stats['camera_gaps']=all_cameras(qa,tag,sha,additional_cameras(paths))
        verify(not any(x['blocked'] for x in stats['camera_gaps'].values()),'blocked survey cameras')
    if 'v660/court_survey.gd' in paths:
        from test_courts import check_courts
        stats['courts']=check_courts((probe/'engine.log').read_text('utf-8-sig'),samples,game/'v660')
    if 'v660/planty_ticket.gd' in paths:
        from test_planty import check_planty
        stats['ticket']=check_planty((probe/'engine.log').read_text('utf-8-sig'),samples)
    if 'v660/planty_stop.gd' in paths:
        from test_planty import check_stop
        stats['stop']=check_stop((probe/'engine.log').read_text('utf-8-sig'))
    if 'v660/passage_survey.gd' in paths:
        from test_passage_survey import check_passage
        stats['passage']=check_passage((probe/'engine.log').read_text('utf-8-sig'))
    if 'v660/tertil.gd' in paths:
        from mesh_audit import audit as check_tertil
        stats['tertil']=check_tertil(probe,(probe/'engine.log').read_text('utf-8-sig'),samples,paths['v660/parcels.json'])
    if 'v660/e191.gd' in paths:
        verify(e191 and decf,'pass the E191 and DECF run IDs')
        east = qa/'e191'/e191
        west = qa/'decf'/decf
        block = json.loads((east/'result.json').read_bytes())
        annex = json.loads((west/'result.json').read_bytes())
        verify(block['pck']==sha and not block['errors'] and
               block['valid_solid_wall_rays']==block['wall_rays']==block['wall_first_contacts']==108 and
               block['valid_roof_rays']==block['roof_rays'] and block['roof_rays']>260,'E191')
        verify(samples['E191']['node']=='OldTownEast/E191_Envelope' and
               any(item[0]=='OldTownEast/E191_Envelope' and item[1]>.99 for item in samples['E191']['bbox_candidates']),
               'missing measured E191 geometry')
        manifest = json.loads((west/'manifest.json').read_bytes())
        for key,path in paths.items():
            if key!='v660/probe.gd':
                verify(manifest[key]==digest(path),'DECF instrumentation differs at '+key)
        verify(not annex['building_issues'] and annex['coverage']>.999 and
               abs(annex['measured_m']-annex['expected_m'])<.001 and annex['roof_and_wall_rays']==24,
               'DECF')
        for code,folder in [('E191',east),('DECF',west)]:
            source = folder/'result.json'
            stats[code]=dict(run=folder.name,sha256=digest(source))
            (game/'docs/v660'/(code+'-'+tag+'.json')).write_bytes(source.read_bytes())
    if 'v660/square.gd' in paths:
        verify(df82, "pass the DF82 run ID")
        church = qa/'df82'/df82
        source = church/'assessment.json'
        measured = json.loads(source.read_bytes())
        verify(json.loads((church/'manifest.json').read_bytes())['production_pck']==sha and
               measured['pass_df82'] and measured['vertices']==96 and
               measured['max_abs_error_m']<.001, 'DF82')
        stats['DF82']=dict(run=df82,sha256=digest(source))
        if 'v660/church_steps.gd' in paths:
            from test_passage import check_arcade, check_recess
            for key,number in [('12D7',2),('12D5',4)]:
                row=samples[key]
                stats[key]=check_recess(number,row['entry'])
                verify(not row['unverified_edges'] and row['verified_bodies'].get('K63/PassageWalls:recess')==1
                       and sum(row['verified_bodies'].values())==row['direct_contacts'],key)
            stats['1291']=check_arcade(samples['1291']['gate_8'])
            verify(not samples['1291']['unverified_edges'] and
                   samples['1291']['verified_bodies'].get('City/District walls:piers')==2,'1291')
            ramp=measured['ramp']
            verify(ramp['samples']==200 and ramp['max_center_error_m']<.002 and
                   ramp['max_increment_m']<.016 and len(measured['treads'])==4 and
                   all(v[k]['above_m2']<1e-8 for v in measured['treads'].values()
                       for k in ('terrain','sidewalk')), 'DF82 profile')
            stats['DF82']['ramp']=ramp
        (game/'docs/v660'/('DF82-'+tag+'.json')).write_bytes(source.read_bytes())
    if 'v660/kopernika.gd' in paths:
        verify(stairs,'pass the stairs22 run ID')
        folder=qa/'stairs22'/stairs
        source=folder/'assessment.json'
        measured=json.loads(source.read_bytes())
        manifest=json.loads((folder/'manifest.json').read_bytes())
        verify(manifest['production_pck']==sha==measured['production_pck'],'stairs22 production pack')
        verify(measured['pass_stairs22'] and all(measured['checks'].values()) and
               len(measured['levels'])==6 and measured['sweeps_ok']==12 and not measured['rail_issues'] and
               len(measured['attempts'])==3 and all(a['success'] for a in measured['attempts']) and
               len(measured['right']['attempts'])==3 and all(a['success'] for a in measured['right']['attempts']),'stairs22')
        stats['stairs22']=dict(run=stairs,sha256=digest(source))
        (game/'docs/v660'/('stairs22-'+tag+'.json')).write_bytes(source.read_bytes())
        stats['kopernika']={}
        log=(probe/'engine.log').read_text('utf-8-sig')
        for code,no in [('E166',4),('E165',6),('E161',8)]:
            s=samples[code]
            size,=[r[1:4] for r in s['model_sizes'] if r[0]=='OldTownEast/Lot_'+code+'/Envelope']
            errors=[abs(a-b) for a,b in zip(size,s['survey_size'],strict=True)]
            verify(max(errors)<.001 and s['samples']==s['ground']==s['direct_contacts'] and
                   not s['issues'] and not s['unverified_edges'] and not s['materials'],code)
            verify(log.count(f'TW660 Kopernika_{no:02d}_{code} datum=')==1,code)
            stats['kopernika'][code]=dict(address=no, size_m=size, deviation_m=errors,contacts=s['direct_contacts'])
    if 'v660/schody.gd' in paths:
        verify(log.count('TW660 PARTY check wall=90 base=18')==1 and
               log.count('TW660 E190 shared triangles=3 retained=34 foundation=3')==1, 'E190 junction')
        for key in ['E190','E191','D892','D945','E15E']:
            sample=samples[key]
            verify(sample['samples']==sample['direct_contacts']==sample['ground'] and
                   not sample['issues'] and not sample['unverified_edges'],key)
        stats['junction']=dict(shared_wall=90,footing=18,untouched_triangles=34,foundation_triangles=3)
    if 'v660/zydowska.gd' in paths:
        verify(grand,"pass the grand.v2 run ID")
        directory = qa/'grand'/grand
        source = directory/'assessment.json'
        measured = json.loads(source.read_bytes())
        verify(measured['production_pck']==sha and measured['recorded_checks_ok'] and
               measured['direct_contact_all_lanes'] and measured['frames_per_walk']==145 and
               measured['mesh_collision_mm_ok']==200 and measured['approaches_ok']==12 and
               measured['schema']=='grand.v2' and measured['capsule_source']=='measured' and
               measured['contacts_sha256']==digest(directory/'contacts.jsonl') and
               measured['probe_sha256']==digest(game/'qa/grand/probe.gd') and
               measured['assessor_sha256']==digest(game/'qa/grand/assess.py'),'Grand')
        stats['grand']=dict(run=grand,sha256=digest(source),points=200,approaches=12,
                            airborne_samples=measured['airborne_samples'])
        (game/'docs/v660'/('grand-'+tag+'.json')).write_bytes(source.read_bytes())
    if 'v660/oskar.gd' in paths:
        verify(oskar,"pass the oskar.v2 run ID")
        directory = qa/'oskar'/oskar
        source = directory/'assessment.json'
        measured = json.loads(source.read_bytes())
        manifest = json.loads((directory/'manifest.json').read_bytes())
        verify(manifest['production_pck']==sha==measured['production_pck'] and
               manifest['exe']==digest(pck.with_suffix('.exe')) and
               measured['data_sha256']==digest(directory/'scene.json') and
               manifest['rise']==measured['rise']==.088 and
               measured['criteria']=='oskar.v2' and measured['ok'] and
               all(measured['checks'].values()),'Oskar provenance')
        for key in ('v660/district.gd','v660/oskar.gd','v660/terrain.bin'):
            verify(manifest['files'][key]==digest(paths[key]),key)
        for key in ('probe.gd','run.py','assess.py','test_assess.py'):
            verify(manifest['test'][key]==digest(game/'qa/oskar'/key),key)
        from oskar.assess import assess
        repeat=assess(json.loads((directory/'scene.json').read_bytes()))
        verify(all(measured[k]==v for k,v in repeat.items()),'Oskar replay')
        canopy=measured['canopy']
        verify(canopy['roof_physics']==canopy['roof_mesh']==105 and canopy['roof_underside']==30
               and canopy['roof_bodies']==18 and len(measured['walks'])==3 and
               len(measured['levels'])==9 and all(level['exposed']==level['mesh']==level['collision']==15
               and level['noses']==5 for level in measured['levels']), 'Oskar coverage')
        stats['oskar']=dict(run=oskar,sha256=digest(source),points=135,approaches=3,
                           curved_roof_top=105,curved_roof_bottom=30)
        (game/'docs/v660'/('oskar-'+tag+'.json')).write_bytes(source.read_bytes())
    if 'v660/strusinska_grade.gd' in paths:
        import subprocess
        verify(krasinskiego,'pass the E193.v2 run ID')
        directory=qa/'krasinskiego'/krasinskiego
        source=directory/'assessment.json'
        measured=json.loads(source.read_bytes())
        manifest=json.loads((directory/'manifest.json').read_bytes())
        verify(manifest['production_pck']==sha==measured['production_pck'] and
               manifest['exe']==digest(pck.with_suffix('.exe')) and
               manifest['ref_sha256']==digest(workspace/'ref/kr650.json') and
               measured['data_sha256']==digest(directory/'scene.json') and
               measured['id']=='ID-1263-289CB8DD-E193-049C-E053-CC2BA8C00B14' , 'Krasinskiego provenance')
        for key in ('v660/district.gd','v660/krasinskiego.gd','v660/strusinska_grade.gd','v660/terrain.bin'):
            verify(manifest['files'][key]==digest(paths[key]),key)
        for key in ('probe.gd','run.py','assess.py','test_assess.py','survey.py'):
            verify(manifest['test'][key]==digest(game/'qa/krasinskiego'/key),key)
        if not measured['ok']:
            # Keep genuine render evidence for diagnosis. A failed package can
            # never be used for signoff, even after an unrelated code change.
            stats.update(release='REJECTED',failed_test='Krasinskiego',test_run=krasinskiego,
                         failure_sha256=digest(source))
            (game/'docs/v660'/('krasinskiego-'+tag+'.json')).write_bytes(source.read_bytes())
            (game/'docs/v660'/('evidence-'+batch+'.json')).write_text(json.dumps(stats,indent=2)+'\n')
            raise ValueError(('Krasinskiego geometry',krasinskiego))
        # Re-evaluation with --save refuses to overwrite a different historical result.
        subprocess.run([sys.executable,'-B',str(game/'qa/krasinskiego/assess.py'),
                        str(directory),sha,'--save'],stdout=subprocess.PIPE,check=True)
        sides=measured['faces']
        verify(sum(side['ground']['matched'] for side in sides.values())==531 and
               measured['northeast']['matched']==55 and sides['S']['ground']['original_pavement']
               and sum(sum(side['windows']['casements_by_floor']) for side in sides.values())==123,
               'Krasinskiego coverage')
        stats['krasinskiego']=dict(run=krasinskiego,sha256=digest(source),points=586,
                                  casements=123,portals=2,nominal_all=measured['nominal_all'])
        (game/'docs/v660'/('krasinskiego-'+tag+'.json')).write_bytes(source.read_bytes())
    if 'v660/facade_review.json' in paths:
        from test_grade import check_grade
        gameplay_log=(probe/'engine.log').read_text('utf-8-sig')
        stats['grade']=check_grade(gameplay_log, samples, game/'v660' if 'v660/konckich.gd' in paths else None)
        if 'v660/shared.gd' in paths:
            from test_shared import check_shared
            stats['shared']=check_shared(gameplay_log,samples)
        if 'v660/market_wings.gd' in paths:
            from test_market_wings import check_market
            stats['market']=check_market(gameplay_log,samples)
        if 'v660/regrade_d760.gd' in paths:
            from test_west_survey import west
            stats['west']=west(gameplay_log,samples)
        if 'v660/seminary.gd' in paths:
            from test_parish import check_parish
            stats['parish']=check_parish(gameplay_log,samples,game/'v660')
        if 'v660/walowa4.gd' in paths:
            from test_arcades import inspect as inspect_arcades
            stats['arcades']=inspect_arcades(gameplay_log,samples)
        if 'v660/kaczkowskiego.gd' in paths:
            from test_katedralna import inspect as inspect_katedralna
            stats['katedralna']=inspect_katedralna(gameplay_log,samples)
        if 'v660/moscickiego.gd' in paths:
            from test_passage import check_fronts
            stats['fronts']=check_fronts(gameplay_log)
        if 'v660/glowackiego.gd' in paths:
            marker='TW660 E810 DEM '
            line, = [s for s in gameplay_log.splitlines() if s.startswith(marker)]
            changed, excess = line[len(marker):].split()
            verify(int(changed)==71 and 0<=float(excess)<=.115 and not samples['E810']['issues'],
                   'E810 courtyard spikes')
            stats['E810']=dict(adjusted=int(changed),peak=float(excess))
        if 'v660/marzenie.gd' in paths:
            marker='TW660 DDF4 old triangles '
            line, = [s for s in gameplay_log.splitlines() if s.startswith(marker)]
            removed=json.loads(line[len(marker):])
            verify(removed=={"lime650_1691":282,"lime650_1791":1438,"metal650_1691":114,
                "metal650_1791":126,"oak650_1691":2820,"oak650_1791":14916,
                "render650_1691":5166,"render650_1791":22952,"rooms650_1691":92,
                "rooms650_1791":476},'DDF4 duplicate joinery')
            stats['DDF4']=dict(retired=removed,triangles=sum(removed.values()))
        if 'v660/switezianka.gd' in paths:
            from test_grade import check_school
            stats['school']=check_school(gameplay_log,samples)
            verify(gameplay_log.splitlines().count('TW660 Marzenie glass 497')==1,'cinema lettering')
        if 'v660/lwowska.gd' in paths:
            from test_lwowska import check_plan
            stats['lwowska']=check_plan(gameplay_log,samples)
        if 'v660/kazimierza.gd' in paths:
            from test_square import check_square
            stats['square']=check_square(gameplay_log,samples)
        if 'v660/kupiecka.gd' in paths:
            from test_east import check_east
            stats['east']=check_east(gameplay_log,samples)
        if 'v660/kreta.gd' in paths:
            from test_kreta import check_kreta, check_gate
            stats['kreta']=check_kreta(gameplay_log,samples)
            stats['DB16']=check_gate(samples['DB16']['gate_41'])
            for marker, expected in [('Walowa21',[14.499,4,11,21.531]),
                    ('measured dormer bays',[[2.68,7.29,11.72,16.23],[1.98,4.22,7.96,11.59,15.24,19.2,21.48]])]:
                prefix='TW660 '+marker+' '
                actual, = [json.loads(v[len(prefix):]) for v in gameplay_log.splitlines() if v.startswith(prefix)]
                verify(actual==expected,marker)
                stats[marker]=actual
    scores = {}
    for field in ('architecture','visual'):
        sheet = qa/(field+'-'+batch+'.csv')
        scores[field] = review(sheet,field,ids)
        points = scores[field]
        stats[field] = policy.summary(points)
        if sheet.exists():
            stats[field]['sha256'] = digest(sheet)
    stats['thresholds'] = {key:policy.limit(key) for key in sorted(ids)}
    stats['both_scores_met'] = policy.qualified(ids,scores)
    stats['release'] = 'NOT VERIFIED'
    out = game/'docs/v660'/('evidence-'+batch+'.json')
    out.write_text(json.dumps(stats,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print(out,{k:v for k,v in stats.items() if k!='captures'})

if __name__=='__main__':
    main(sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4]),*sys.argv[5:])
