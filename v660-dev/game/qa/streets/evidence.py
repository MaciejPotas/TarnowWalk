"""Revision-aware regression log for isolated street simulation runs."""
import csv,hashlib,json,os,time
from pathlib import Path
src=Path(__file__).resolve().parents[2]
if src.name=='src' and src.parent.parent.name=='campaigns' and (src.parent/'freeze.json').is_file():
    # A frozen utility still writes issued evidence alongside the original
    # QA records. Production files are selected by run.py --frozen.
    src=src.parents[4]/'game'
base=src.parent/'qa'/'streets'
def sha(path):
    with path.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def revision(root):
    # Include runtime scripts and world geometry. Developer-only scripts
    # (including the probe used for the simulation) are hashed separately.
    files={}
    for folder in ('v660','k63','citylife'):
        for file in sorted((root/folder).rglob('*')):
            if not file.is_file() or file.suffix not in {'.gd','.json','.bin','.gdshader'}:continue
            if file.name in ('probe.gd','pilot.json','verify.gd','views.gd','views.json','view_offsets.json'):continue
            files[file.relative_to(root).as_posix()]=sha(file)
    digest=hashlib.sha256(json.dumps(files,sort_keys=True).encode()).hexdigest()[:16]
    return digest,files
def write(path,data):
    temp=path.with_suffix('.tmp.'+str(os.getpid()))
    temp.write_text(json.dumps(data,ensure_ascii=False,indent=1),encoding='utf-8')
    for attempt in range(10):
        try:
            temp.replace(path)
            break
        except PermissionError:
            if attempt==9:raise
            time.sleep(.025)
def manifest(folder,root,kind,direction):
    rev,files=revision(root)
    script=root/'v660'/'probe.gd'
    tasks=json.loads((root/'v660'/'pilot.json').read_text(encoding='utf-8'))
    manifest=dict(kind=kind,direction=direction,revision=rev,files=files,test_revision=sha(script)[:16],
                  run=folder.relative_to(base).as_posix(),started_ns=(root/'v660'/'pilot.json').stat().st_mtime_ns,
                  expected=len(tasks),cases=[[t[0],t[2]] for t in tasks])
    write(folder/'manifest.json',manifest)
    (folder/'pilot.json').write_bytes((root/'v660'/'pilot.json').read_bytes())
    (folder/'pilot.gd').write_bytes(script.read_bytes())
def rows(path):
    if not path.is_file():return []
    return [json.loads(line) for line in path.read_text(encoding='utf-8').splitlines(keepends=True) if line.endswith('\n')]
def snapshot(selected=None):
    rev,files=revision(src)
    test=sha(Path(__file__).with_name('pilot.gd'))[:16]
    latest={k:{} for k in ('menu','parking','routes','passages')}
    trials={}
    incomplete=[]
    frontage=[]
    audit=src.parent/'ref'/'audit'/'frontage'/'review.csv'
    review={}
    audit_routes=audit.with_name('routes.jsonl')
    reviewed_rows=rows(audit_routes)
    if audit.is_file():
        with audit.open(encoding='utf-8-sig',newline='') as stream:
            for obs in csv.DictReader(stream):
                review[(obs['id'],obs['mode'],obs['trace_sha256'])]=obs
    if selected:
        manifest=(base/selected/'manifest.json').resolve()
        if not manifest.is_relative_to(base.resolve()):raise ValueError('Run must be inside streets QA output')
        runs=[json.loads(manifest.read_text(encoding='utf8'))]
        if runs[0]['run']!=selected:raise ValueError('Mismatched run ID')
    else:
        runs=[json.loads(path.read_text(encoding='utf-8')) for path in base.glob('*/bin/*/manifest.json')]
        runs.extend(json.loads(path.read_text(encoding='utf-8')) for path in base.glob('bin/*/manifest.json'))
        runs.extend(json.loads(path.read_text(encoding='utf-8')) for path in base.glob('links/*/bin/*/manifest.json'))
    runs.sort(key=lambda r:r['started_ns'])
    for run in runs:
        folder=base/run['run']
        report=folder/'issues.json'
        log=folder/'engine.log'
        kind=run['kind']
        cases=rows(folder/'routes.jsonl')
        run['engine']='running'
        run['completed']=len(cases)
        run['failed']=sum(x['status']!='PASS' for x in cases)
        # Keep the original run ID and file hashes intact when comparing
        # evidence from before developer-only camera overrides were excluded.
        run['files'].pop('v660/view_offsets.json',None)
        run['current']=run['files']==files
        run['current_test']=run['test_revision']==test
        run['changed']=sorted(f for f in set(files)|set(run['files']) if files.get(f)!=run['files'].get(f))
        if report.is_file() and report.stat().st_size:
            try:result=json.loads(report.read_text(encoding='utf-8'))
            except json.JSONDecodeError:continue
            run['engine']='complete' if (not result['errors'] and result['engine_exit']==int(bool(run['failed']))
                and len(cases)==run['expected']) else 'error'
        if log.is_file() and 'ERROR:' in log.read_text(encoding='utf-8',errors='replace'):
            run['engine']='error'
        if kind=='parking':
            cases=[dict(row,id='PARK%02d'%row['index'],mode='car',status='FAIL' if row['issue'] else 'PASS',trace='parking.jsonl') for row in rows(folder/'parking.jsonl')]
        if run['engine']=='error':
            incomplete.append({key:run[key] for key in ('run','kind','revision','test_revision','direction','completed','expected','current','current_test')})
        for row in cases:
            if run['engine']=='error':
                row.update(status='FAIL',issue='ENGINE_ERROR')
            if kind in ('routes','passages') and row['status']=='PASS':
                f=folder/row['trace']
                if not f.exists() or not f.stat().st_size:row.update(status='FAIL',issue='NO_TRACE')
                elif min(row['furthest_m'],row['distance_m'])<row['length_m']*.90:row.update(status='FAIL',issue='SHORT_TRAVERSAL')
            for key in ('direction','revision','test_revision','run','engine','current','current_test'):
                row[key]=run[key]
            if kind=='routes' and row.get('frontage',{}).get('candidate') and run['engine']=='complete':
                trace=folder/row['trace']
                digest=sha(trace) if trace.is_file() else ''
                # Audit extracts can contain only the reviewed subset.
                # Match both the observed record and its trace, then attach
                # that external opinion only to the original matching trial.
                original=rows(folder/'routes.jsonl')
                reviewed=bool(reviewed_rows) and all(item in original for item in reviewed_rows)
                signed=review.pop((row['id'],row['mode'],digest),None) if reviewed else None
                frontage.append(dict(id=row['id'],mode=row['mode'],direction=run['direction'],
                    name=row['street'],run=run['run'],revision=run['revision'],test_revision=run['test_revision'],
                    strict_status=row['status'],strict_issue=row['issue'],observation=row['frontage'],
                    trace_sha256=digest,external_assessment=signed,
                    access_status='BLOCKED_PASSAGE' if row['id']=='913956784' else 'UNREVIEWED',
                    connected_tunnel='913956783' if row['id']=='913956784' else None))
            latest.setdefault(kind,{})[(row['id'],row['mode'],run['direction'])]=row
            key=(kind,row['id'],row['mode'],run['direction'],run['revision'],run['test_revision'])
            trials.setdefault(key,[]).append({k:row[k] for k in ('run','status','issue','engine')})
        del run['cases'],run['files']
    mixed=[]
    for (kind,k,mode,direction,ver,pilot),attempts in trials.items():
        if len({r['status'] for r in attempts})>1:
            mixed.append(dict(kind=kind,id=k,mode=mode,direction=direction,revision=ver,test_revision=pilot,
                              current=ver==rev and test==pilot,attempts=attempts))
    data={'revision':rev,'test_revision':test,'runs':runs,'incomplete_runs':incomplete,'mixed_outcomes':mixed,'frontage_reviews':frontage,**{k:list(v.values()) for k,v in latest.items()}}
    if selected:return data
    base.mkdir(parents=True,exist_ok=True)
    write(base/'latest.json',data)
    write(base/'frontage.json',frontage)
    if (base/'links').is_dir():
        write(base/'links'/'latest.json',{'revision':rev,'test_revision':test,'passages':data['passages']})
    return data
if __name__=='__main__':
    data=snapshot()
    print(data['revision'],len(data['runs']),'runs',len(data['routes']),'routes',len(data['menu']),'menu',len(data['parking']),'parking')
