"""Production scene route exerciser. No in-route teleportation, screenshots or visual scores."""
import argparse, tempfile, time, hashlib, importlib.util, json, shutil, subprocess
from pathlib import Path
from evidence import manifest,snapshot,base,sha
from archive import preserve
from passages import linked
from dropoff import stop_for
from evidence import src
work = src.parent/'qa'/'streets'
parser = argparse.ArgumentParser()
parser.add_argument('--base', type=Path, default=src.parent/'base')
parser.add_argument('--frozen',help='Use a previously frozen campaign source bundle within the QA root.')
parser.add_argument('--campus-roads',action='store_true',help='Supplementary OSM centre lines inside the west edge of City.')
parser.add_argument('--school-preview',action='store_true',help='Build a candidate SP3 and raw terrain package for supplemental physics tests only.')
parser.add_argument('--school',action='store_true',help='Measure the western SP3 path omitted by the original clipping rectangle.')
parser.add_argument('--test-pilot',action='store_true',help='Use the current driver in a supplementary frozen run.')
parser.add_argument('--museum-preview',action='store_true')
parser.add_argument('--joint-preview',action='store_true')
parser.add_argument('--join-preview',help='Test a candidate City seam correction. Supplementary runs only.')
parser.add_argument('--supplementary',action='store_true',help='Use a frozen source package for separate probes without entering the full regression totals.')
parser.add_argument('--sync-preview',action='store_true')
parser.add_argument('--prior-motion',type=int,help='Control only: previous frozen movement on the current street test')
parser.add_argument('--trace-crossers',action='store_true')
parser.add_argument('--prefix-run',help='Reproduce a frozen route order through the named ID using the corrected driver. Requires --supplementary and --through.')
parser.add_argument('--candidate-pilot',type=Path,help='Use a staged pilot.gd for a separate archived prefix replay.')
parser.add_argument('--through',help='Last way to exercise when replaying an exact initial sequence.')
parser.add_argument('--ids', nargs='+')
parser.add_argument('--streets', nargs='+', default=['Żydowska','Bernardyńska','Targowa'])
parser.add_argument('--modes',nargs='+',choices=['walk','board','car'],default=['walk','board'])
parser.add_argument('--reverse',action='store_true')
parser.add_argument('--paired',action='store_true',help='Development run on both directions of selected ways in one scene.')
parser.add_argument('--detail',action='store_true')
parser.add_argument('--encounters',type=int,default=0,help='Repeat four traffic approaches, outside the route acceptance totals.')
parser.add_argument('--entry-lanes',action='store_true',help='Exercise local vehicle merge points in both directions within --encounters.')
parser.add_argument('--menu',action='store_true',help='Exercise all start places in all three modes via the menu')
parser.add_argument('--all',action='store_true')
parser.add_argument('--passages',action='store_true',help='Test mapped passages across connected ways in one traversal')
parser.add_argument('--lane',type=int,default=0,help='Independent build directory for concurrent regression sets')
parser.add_argument('--parking',action='store_true',help='Test production parking clearances instead of following ways')
opts=parser.parse_args()
if opts.entry_lanes and not opts.encounters:raise SystemExit('Specify --encounters for the merge suite')
# A visible validation pass shares the machine with the physics queue.
# Honour a bounded reservation before packaging more concurrent scenes.
hold=base/'reserved_until.txt'
while hold.is_file() and time.time()<float(hold.read_text(encoding='ascii')):
    time.sleep(3)
if opts.candidate_pilot:
    if not (opts.prefix_run and opts.supplementary and opts.frozen and opts.candidate_pilot.name=='pilot.gd' and opts.candidate_pilot.is_file()):
        raise SystemExit('A staged pilot requires a supplementary prefix replay and an existing pilot.gd')
    work=work/'prefix'/str(opts.lane)
elif opts.paired:
    if opts.encounters or opts.menu or opts.parking or opts.passages or opts.frozen or opts.reverse or opts.all or not opts.ids or opts.school or opts.campus_roads:
        raise SystemExit('Use --paired with an explicit local --ids selection only.')
    work=work/'paired'/str(opts.lane)
elif opts.encounters:work=work/'encounters'/str(opts.lane)
elif opts.passages:work=work/'links'/str(opts.lane)
elif opts.lane:work=work/str(opts.lane)
build_script=src/'build660.py'
frozen=None
if opts.frozen:
    frozen=(base/'campaigns'/opts.frozen).resolve()
    if frozen.parent!=(base/'campaigns').resolve():raise ValueError('invalid campaign name')
    src=frozen/'src'
    expected=json.loads((frozen/'freeze.json').read_bytes())['files']
    actual={p.relative_to(src).as_posix():sha(p) for p in src.rglob('*') if p.is_file()}
    if expected!=actual:raise ValueError('frozen files changed')
if frozen and sha(build_script)!=expected['build660.py']:raise ValueError('build script changed')
spec=importlib.util.spec_from_file_location('packer',build_script)
packer=importlib.util.module_from_spec(spec)
spec.loader.exec_module(packer)
work.mkdir(parents=True,exist_ok=True)
stage=tempfile.TemporaryDirectory(prefix='prepare-',dir=work)
packer.root=Path(stage.name)
for folder in ('k63','citylife','v660'):
    shutil.copytree(src/folder,packer.root/folder,dirs_exist_ok=True)
if opts.museum_preview:
    import apron
    apron.museum(packer.root)
if opts.joint_preview:
    if not opts.frozen or not opts.supplementary:raise SystemExit('Separate preview requires --frozen --supplementary')
    import apron
    apron.proposal(packer.root)
if opts.sync_preview:
    if not opts.frozen or not opts.supplementary:raise SystemExit('Separate preview requires --frozen --supplementary')
    current=Path(__file__).resolve().parents[2]/'v660'/'mobility.gd'
    shutil.copy2(current,packer.root/'v660'/'mobility.gd')
if opts.prior_motion:
    if not opts.frozen or not opts.supplementary or opts.sync_preview:raise SystemExit('Separate before/after study only')
    prev=base/'campaigns'/str(opts.prior_motion)
    candidate=prev/'src'/'v660'/'mobility.gd'
    if sha(candidate)!=json.loads((prev/'freeze.json').read_bytes())['files']['v660/mobility.gd']:raise SystemExit('Incorrect control hash')
    shutil.copy2(candidate,packer.root/'v660'/'mobility.gd')
if opts.school_preview:
    if not opts.frozen or not opts.supplementary or opts.join_preview:raise SystemExit('Separate preview requires --frozen --supplementary')
    from school_grade import proposal
    proposal(packer.root,base/'clearance'/'1798491982409310500')
if opts.join_preview:
    from grade_join import join
    assert opts.supplementary and opts.frozen and opts.join_preview.isdecimal()
    update=join(packer.root,base/'clearance'/opts.join_preview)
shutil.copy2(src/'qa'/'streets'/'pilot.gd',packer.root/'v660'/'probe.gd')
if opts.test_pilot:
    if not opts.frozen or not opts.supplementary:raise SystemExit('Use --test-pilot only with --supplementary --frozen')
    shutil.copy2(Path(__file__).with_name('pilot.gd'),packer.root/'v660'/'probe.gd')
ways=json.loads((packer.root/'v660'/'ways.json').read_text(encoding='utf-8'))
if opts.campus_roads:
    if not opts.frozen or not opts.supplementary:raise SystemExit('Use --supplementary --frozen')
    roads={
        '1524548541':['Stanisława Staszica','residential',[[-114.162,-42.635],[-114.608,-48.371],[-120.868,-71.516]],''],
        '190237326':['','residential',[[-114.608,-48.371],[-111.567,-54.988],[-109.594,-56.797],[-107.386,-57.811],[-101.96,-57.711]],''],
        '1443037299':['Stefana Batorego','residential',[[-120.868,-71.516],[-123.847,-76.606],[-149.918,-101.181],[-174.45,-126.609]],'']
    }
    ways.update(roads)
    opts.ids=list(roads)
if opts.school:
    if not opts.frozen or not opts.supplementary:raise SystemExit('Use a supplementary frozen run')
    key='999267226'
    # district.osm projected by survey660.proj. The two connector
    # nodes must coincide with the other two ways in the active release.
    path=[[-107.737,-66.706],[-107.397,-67.949],[-100.223,-101.833],[-99.249,-106.428],[-95.907,-122.224],[-101.418,-127.681],[-104.059,-136.771]]
    assert path[3]==ways['999267228'][2][0] and path[4]==ways['999267227'][2][0]
    ways[key]=['','footway',path,'']
    ways['999267235']=['','footway',[path[2],[-125.193,-117.856],[-124.795,-141.723]],'']
    opts.ids=[key,'999267227','999267228','999267235']
    if (packer.root/'v660'/'motion_school.gd').exists():
        # Separate straight approach over the measured run of six steps.
        # This is a geometric test, not an OSM road.
        ways['SchoolSteps']=['SP 3','steps',[[-124.806,-139.759],[-118.472,-139.611]],'paving_stones']
        opts.ids.append('SchoolSteps')
if opts.passages:
    ways=linked(ways)
    opts.all=not bool(opts.ids)
tasks=[]
def priority(item):
    key,(name,kind,line,surface)=item
    return (0 if name in opts.streets else 1 if name else 2, 0 if all(p[0]>-70 for p in line) else 1, name,key)
for key,(name,kind,line,surface) in sorted(ways.items(),key=priority):
    if not opts.all and not (key in opts.ids if opts.ids else name in opts.streets):
        continue
    for mode in opts.modes:
        if mode=='car' and kind not in ['residential','service','tertiary','living_street','unclassified']:
            continue
        tasks.append([key,name,mode,line[::-1] if opts.reverse else line,kind,stop_for(key,line,mode,opts.reverse)])
if opts.parking:tasks=[['PARK','Fleet','car',[]]]
if opts.menu:
    start=(src/'v660'/'start.gd').read_text(encoding='utf-8')
    import ast
    places=ast.literal_eval(start.split('const PLACES=')[1].split('const PARK=')[0].strip())
    tasks=[['MENU',place[0],mode,i] for i,place in enumerate(places) for mode in ('walk','board','car')]
if opts.prefix_run:
    if not opts.frozen or not opts.supplementary or not opts.through or opts.encounters or opts.menu or opts.parking or opts.passages:
        raise SystemExit('Exact prefix checks require a supplementary frozen street run and final way.')
    source_run=(base/opts.prefix_run).resolve()
    if not source_run.is_relative_to(base.resolve()) or (source_run/'campaign.txt').read_text(encoding='utf8')!=opts.frozen:
        raise SystemExit('Mismatched original campaign')
    original=json.loads((source_run/'pilot.json').read_bytes())
    original_info=json.loads((source_run/'manifest.json').read_bytes())
    opts.reverse=original_info['direction']=='reverse'
    tasks=original[:max(i+1 for i,t in enumerate(original) if t[0]==opts.through)]
    # Only the test driver changes. Keep the case order and production
    # scripts, traffic and terrain from the original archive intact.
    shutil.copy2(opts.candidate_pilot or Path(__file__).with_name('pilot.gd'),packer.root/'v660'/'probe.gd')
if opts.encounters:
    if opts.encounters<1 or opts.menu or opts.parking or opts.passages or opts.frozen:
        raise SystemExit('Separate development encounter suite only.')
    # Preserve the mapped road geometry. Alternate the order so that no two
    # iterations have the same absolute phase of the live vehicle convoys.
    tasks=[]
    for lap in range(opts.encounters):
        approaches=[('210018535',True,'car'),('949151751',True,'car'),('173066051',False,'car'),('210018537',True,'walk')]
        if opts.entry_lanes:
            approaches=[('210018537',True,'car'),('949151750',True,'walk'),('949151750',True,'board'),
                        ('949151750',True,'car'),('949151750',False,'car'),('210018534',True,'car')]
        if lap%2:approaches.reverse()
        for key,rev,mode in approaches:
            if opts.ids and key not in opts.ids:continue
            name,kind,line,surface=ways[key]
            tag=f"entry{lap:03d}_{'rev' if rev else 'fwd'}_{key}" if opts.entry_lanes else f"phase{lap:03d}_{key}"
            tasks.append([tag,name,mode,line[::-1] if rev else line,kind,{}])
if opts.paired:
    if set(opts.ids)!={t[0] for t in tasks} or len(set(opts.modes))!=len(opts.modes):
        raise SystemExit('Check missing ways, unsupported modes or duplicate modes.')
    tasks=[[direction+'_'+key,name,mode,line[::-1] if direction=='rev' else line,kind,
            stop_for(key,line,mode,direction=='rev')]
           for key,name,mode,line,kind,_ in tasks for direction in ('fwd','rev')]
if not tasks:
    raise SystemExit('No matching routes')
(packer.root/'v660'/'pilot.json').write_text(json.dumps(tasks),encoding='utf-8')
out=work/'bin'
packer.build(opts.base.resolve(),out)
route_id=hashlib.file_digest((out/'TarnowWalk.pck').open('rb'),'sha256').hexdigest()[:14]
if (out/route_id).exists():route_id+='-'+str(time.time_ns())
folder=out/route_id
folder.mkdir()
manifest(folder,packer.root,'paired' if opts.paired else 'encounters' if opts.encounters else 'menu' if opts.menu else 'parking' if opts.parking else 'passages' if opts.passages else 'routes',
         'both' if opts.paired else 'none' if opts.menu or opts.parking else 'reverse' if opts.reverse else 'forward')
if opts.join_preview:(folder/'grade.json').write_text(json.dumps(update,indent=2),encoding='utf8')
preserve(folder,packer.root)
stage.cleanup()
if frozen:
    (folder/('source_campaign.txt' if opts.supplementary else 'campaign.txt')).write_text(opts.frozen,encoding='utf-8')
if opts.prefix_run:
    (folder/'prefix_source.json').write_text(json.dumps({'run':opts.prefix_run,'original_pilot':original_info['test_revision'],
        'driver':sha(folder/'pilot.gd'),'through':opts.through,'cases':len(tasks)},indent=2),encoding='utf8')
log=folder/'engine.log'
cmd=[str(out/'TarnowWalk.exe'),'--headless','--fullscreen','--fixed-fps','60','--log-file',str(log),'--','--tw-probe','--expanded','--results='+route_id]
if opts.trace_crossers:cmd.append('--trace-crossers')
if opts.detail:cmd.append('--motion-detail')
print(folder,'cases',len(tasks),flush=True)
# Fail closed on a dependency error even when some gameplay remains usable.
with subprocess.Popen(cmd,cwd=out) as proc:
    deadline=time.monotonic()+140+90*len(tasks)
    cursor=0
    while proc.poll() is None:
        time.sleep(1.)
        if log.exists():
            with log.open('rb') as stream:
                stream.seek(cursor)
                added=stream.read()
                cursor=stream.tell()
            if b'SCRIPT ERROR:' in added or b'ERROR:' in added:
                proc.terminate()
                break
        if time.monotonic()>deadline:
            proc.terminate()
            break
    code=proc.wait()
print("Engine exit",code,flush=True)
lines=log.read_text(encoding='utf-8',errors='replace').splitlines()
errors=[ln for ln in lines if ln.startswith(('ERROR:', 'SCRIPT ERROR:'))]
report=folder/'routes.jsonl'
rows=[json.loads(line) for line in report.read_text(encoding='utf-8').splitlines()] if report.exists() else []
for row in rows:
    print(row['id'],row['mode'],row['status'],row['issue'],round(row['furthest_m'],1),'/',round(row['length_m'],1))
issues=[r for r in rows if r['status']!='PASS']
(folder/'issues.json').write_text(json.dumps(dict(expected=len(tasks),completed=len(rows),engine_exit=code,errors=errors,issues=issues),indent=2,ensure_ascii=False),encoding='utf-8')
if opts.encounters:
    with (folder/'encounters.json').open('w',encoding='utf8') as report:
        json.dump({'rounds':opts.encounters,'records':len(rows),'expected':len(tasks),
                   'gap_waits':sum(r.get('gap_wait_ticks',0)>0 for r in rows),
                   'entry_test':opts.entry_lanes,'entry_deferrals':sum(r.get('deferred_entries',0) for r in rows),
                   'contacts':sum(r.get('contacts',0) for r in rows),'failed':issues,'errors':errors},report,indent=2)
elif not opts.paired and not opts.candidate_pilot:snapshot()
if errors:print(*errors[:10],sep='\n')
raise SystemExit(int(code!=0 or len(rows)!=len(tasks) or bool(issues) or bool(errors)))
