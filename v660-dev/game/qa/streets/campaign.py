"""Run both route directions, launch choices and parking probes on one frozen overlay."""
import argparse,ast,concurrent.futures,collections,json,math,shutil,subprocess,sys,time
from pathlib import Path
from evidence import src,base,sha,snapshot,write,revision,rows
arg=argparse.ArgumentParser()
arg.add_argument('--base',type=Path,default=src.parent/'base')
arg.add_argument('--ids',nargs='+',help='Use a smaller development sample, still checking all starts and parking.')
arg.add_argument('--jobs',type=int,choices=range(1,7),default=2)
arg.add_argument('--stagger',type=int,default=0,help='Wait seconds between starting workers to limit peak memory use.')
arg.add_argument('--lane',type=int,default=20,help='First free build lane. Reserve one lane per worker.')
arg.add_argument('--only-missing-worker',type=int,help='Resume one worker that never started. Requires --resume on a stalled coordinator.')
arg.add_argument('--queue',action='store_true',help='Freeze now, assign this snapshot to the next full campaign in the selected lane.')
arg.add_argument('--resume',help='Complete batches that could not start because of resource pressure. Never replays an issued test.')
opts=arg.parse_args()
here=Path(__file__).parent.resolve()
ready=base/'campaigns'/f'next-{opts.lane}.json'
reserved=base/'reserved_until.txt'
if not opts.resume and not opts.queue:
    while reserved.is_file() and time.time()<float(reserved.read_text(encoding='ascii')):
        time.sleep(3)
queued=None
if opts.queue and (opts.ids or opts.resume or ready.exists()):raise SystemExit('A single full campaign can be queued per lane')
if not opts.queue and not opts.ids and not opts.resume and ready.exists():
    queued=json.loads(ready.read_bytes())
    opts.resume=queued['campaign']
key=opts.resume or str(time.time_ns())
if not key.isdecimal():raise SystemExit('Expected numeric campaign ID')
folder=base/'campaigns'/key
frozen=folder/'src'
if opts.resume:
    if (folder/'results.json').exists():raise SystemExit('Campaign already finalized.')
    previous=json.loads((folder/'freeze.json').read_bytes())
    original=json.loads((folder/'commands.json').read_bytes())
    digest,files=revision(frozen)
    freeze={p.relative_to(frozen).as_posix():sha(p) for p in frozen.rglob('*') if p.is_file()}
    if previous['revision']!=digest or previous['files']!=freeze:raise SystemExit('Frozen archive changed')
    opts.jobs=original['jobs']
    opts.lane=original['lane']
    write(folder/('resume-'+str(time.time_ns())+'.json'),dict(stagger=opts.stagger,coordinator=sha(Path(__file__))))
else:
    frozen.mkdir(parents=True)
    digest,files=revision(src)
    for sub in ['k63','citylife','v660']:shutil.copytree(src/sub,frozen/sub)
    (frozen/'qa'/'streets').mkdir(parents=True)
    (frozen/'qa'/'motion').mkdir(parents=True)
    for support in (src/'qa'/'motion').iterdir():
        if support.is_file() and support.suffix in ('.py','.gd'):
            shutil.copy2(support,frozen/'qa'/'motion'/support.name)
    shutil.copy2(src/'build660.py',frozen/'build660.py')
    for utility in here.iterdir():
        if utility.is_file() and (utility.suffix in ('.py','.gd') or utility.name=='school_node.osm'):
            shutil.copy2(utility,frozen/'qa'/'streets'/utility.name)
    if revision(frozen)!=(digest,files) or revision(src)!=(digest,files):raise SystemExit('Runtime changed during capture. Retry on a stable revision.')
    freeze={p.relative_to(frozen).as_posix():sha(p) for p in frozen.rglob('*') if p.is_file()}
    write(folder/'freeze.json',dict(revision=digest,files=freeze))
print('Campaign',key,digest,folder,flush=True)
script=(frozen/'v660'/'start.gd').read_text(encoding='utf-8')
fleet=ast.literal_eval(script.split('const PARK=')[1].split('\nvar ')[0].strip())
places=ast.literal_eval(script.split('const PLACES=')[1].split('const PARK=')[0].strip())
ways=json.loads((frozen/'v660'/'ways.json').read_bytes())
if opts.ids:
    ways={i:ways[i] for i in opts.ids}
motor={'residential','service','tertiary','living_street','unclassified'}
units=[]
target=set()
for k,(name,kind,line,surface) in ways.items():
    modes=['walk','board']+(['car'] if kind in motor else [])
    for rev in ('forward','reverse'):
        target.update((rev,k,m) for m in modes)
    length=sum(math.dist(a,b) for a,b in zip(line,line[1:]))
    units.append(((length+15.)*len(modes),k))
groups=[[] for i in range(min(len(units),max(1,(opts.jobs+1)//2)))]
loads=[0.]*len(groups)
for cost,k in sorted(units,reverse=True):
    dest=loads.index(min(loads))
    groups[dest].append(k)
    loads[dest]+=cost
commands=[]
for group in groups:
    for rev in [False,True]:
        commands.append(['--ids',*group,'--modes','walk','board','car']+(['--reverse'] if rev else []))
if not opts.ids:
    commands+=[['--passages','--modes','walk','board','car'],['--passages','--modes','walk','board','car','--reverse']]
commands+=[['--menu'],['--parking']]
# Execute the QA scripts from the same immutable directory as the
# production assets. -B avoids writing cache files into this evidence.
tools=frozen/'qa'/'streets'
if opts.resume:
    if original['commands']!=commands:raise SystemExit('Requested cases do not match frozen campaign.')
else:write(folder/'commands.json',dict(jobs=opts.jobs,stagger=opts.stagger,lane=opts.lane,commands=commands))
if opts.queue:
    write(ready,dict(campaign=key,revision=digest,manifest=sha(folder/'freeze.json'),commands=sha(folder/'commands.json')))
    print('Queued',ready,flush=True)
    raise SystemExit(0)
if queued:
    if queued['manifest']!=sha(folder/'freeze.json') or queued['commands']!=sha(folder/'commands.json') or queued['revision']!=digest:
        raise SystemExit('Invalid queued package.')
    ready.rename(folder/'started.json')
def rendering():
    schedule=base/'render_until.txt'
    return schedule.is_file() and time.time()<float(schedule.read_text(encoding='ascii'))

def room_for_campaign():
    # Older coordinators may be completing a previous revision at the
    # same time. Observe real active trials across releases, not just
    # outstanding Python futures of the current campaign.
    active=0
    for group in ('*/bin/*/campaign.txt','links/*/bin/*/campaign.txt'):
        for marker in base.glob(group):
            if time.time()-marker.stat().st_mtime>7200:continue
            if (marker.parent/'issues.json').is_file():continue
            active+=1
    return active<(2 if rendering() else 4)

def claim_launch():
    # Serialize the short gap between a successful memory check and
    # run.py creating campaign.txt, including adjacent releases.
    import msvcrt
    with (base/'campaign_launch.bin').open('a+b') as state:
        state.seek(0)
        try:msvcrt.locking(state.fileno(),msvcrt.LK_NBLCK,1)
        except OSError:return False
        try:
            state.seek(0)
            last=float(state.read() or b'0')
            if time.time()-last<24 or not room_for_campaign():return False
            state.seek(0)
            state.truncate(0)
            state.write(str(time.time()).encode('ascii'))
            state.flush()
            return True
        finally:
            state.seek(0)
            msvcrt.locking(state.fileno(),msvcrt.LK_UNLCK,1)

def wait_for_ram():
    reservation=base/'reserved_until.txt'
    while reservation.is_file() and time.time()<float(reservation.read_text(encoding='ascii')):
        time.sleep(3)
    if sys.platform!='win32':return
    import ctypes
    state=(ctypes.c_ulonglong*8)(64)
    deadline=time.monotonic()+2700
    while time.monotonic()<deadline:
        if reservation.is_file() and time.time()<float(reservation.read_text(encoding='ascii')):
            time.sleep(3)
            continue
        if (not ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(state)) or (state[2]>=7_000_000_000 and state[4]>=6_500_000_000)) and claim_launch():return
        time.sleep(8)
    raise RuntimeError('Insufficient memory budget for another full city instance')
def worker(worker_id):
    lane=str(opts.lane+worker_id)
    if opts.stagger>0:time.sleep(opts.stagger*worker_id)
    results=[]
    for i in range(worker_id,len(commands),opts.jobs):
        issued=folder/f'worker-{i}.log'
        if issued.exists():
            if not opts.resume:raise RuntimeError('Unexpected prior campaign output')
            lines=issued.read_text(encoding='utf8',errors='replace').splitlines()
            roots=[Path(line.rsplit(' cases ',1)[0]) for line in lines if ' cases ' in line]
            if len(roots)!=1 or not roots[0].resolve().is_relative_to(base.resolve()):
                raise RuntimeError(f'Cannot verify existing batch {i}. Preserve all prior evidence.')
            path=roots[0]
            if (path/'campaign.txt').read_text(encoding='utf8')!=key or not (path/'issues.json').is_file():
                raise RuntimeError(f'Batch {i} is not complete for this campaign.')
            reported=json.loads((path/'issues.json').read_bytes())
            code=int(bool(reported['issues'] or reported['errors'] or reported['engine_exit'] or reported['completed']!=reported['expected']))
            results.append(code)
            print('Retained batch',i,'lane',lane,'exit',code,flush=True)
            continue
        wait_for_ram()
        command=[sys.executable,'-B',str(tools/'run.py'),'--base',str(opts.base),'--lane',lane,'--frozen',key,*commands[i]]
        with (folder/f'worker-{i}.log').open('xb') as log:
            code=subprocess.run(command,stdout=log,stderr=subprocess.STDOUT).returncode
        print('Batch',i,'lane',lane,'exit',code,flush=True)
        results.append(code)
    return results
if opts.only_missing_worker is not None:
    chosen=opts.only_missing_worker
    if not opts.resume or chosen not in range(opts.jobs):raise SystemExit('Specify an existing campaign and worker')
    if any((folder/f'worker-{i}.log').exists() for i in range(chosen,len(commands),opts.jobs)):
        raise SystemExit('Worker already issued, preserving original evidence')
    raise SystemExit(int(any(worker(chosen))))
with concurrent.futures.ThreadPoolExecutor(max_workers=opts.jobs) as pool:
    exits=sum(pool.map(worker,range(opts.jobs)),[])
state=snapshot()
issues=[]
if {p.relative_to(frozen).as_posix():sha(p) for p in frozen.rglob('*') if p.is_file()}!=freeze:
    issues.append(['frozen source changed'])
runs=[]
seen=set()
continuity=set()
kinds=collections.Counter()
for run in state['runs']:
    path=base/run['run']
    marker=path/'campaign.txt'
    if not marker.exists() or marker.read_text(encoding='utf-8')!=key:continue
    runs.append(run)
    kinds[run['kind']]+=1
    if run['revision']!=digest or run['engine']!='complete' or run['failed']:
        issues.append([run['run'],'engine, cases or revision'])
    source=json.loads((path/'source.json').read_bytes())
    if source['source_zip_sha256']!=sha(path/'source.zip'):
        issues.append([run['run'],'archive'])
    if run['kind'] in ('routes','passages'):
        for row in rows(path/'routes.jsonl'):
            trial=run['direction'],row['id'],row['mode']
            records=seen if run['kind']=='routes' else continuity
            if trial in records:issues.append([run['run'],'duplicate',trial])
            records.add(trial)
        code=subprocess.run([sys.executable,'-B',str(tools/'review.py'),'--run',run['run']]).returncode
        if code:issues.append([run['run'],'trace review'])
    if run['kind']=='menu':
        choices={(row['id'],row['mode']) for row in rows(path/'routes.jsonl')}
        if choices!={(f'MENU{i:02d}',m) for i in range(len(places)) for m in ['walk','board','car']}:
            issues.append([run['run'],'menu'])
    if run['kind']=='parking':
        log=rows(path/'parking.jsonl')
        if {row['index'] for row in log}!=set(range(len(fleet))) or any(row['issue'] or row['wheels']!=4 or row['doors']<1 or row['clearance']<3. for row in log):
            issues.append([run['run'],'parking'])
if not opts.ids:
    from passages import linked
    expected_links={(d,k,m) for k,(name,kind,line,surface) in linked(ways).items() for m in ['walk','board','car'] if m!='car' or kind in motor for d in ['forward','reverse']}
    if continuity!=expected_links:issues.append(['missing connections',sorted(expected_links-continuity)])
if seen!=target:issues.append(['route coverage',sorted(target-seen),sorted(seen-target)])
if len(runs)!=len(commands) or kinds['menu']!=1 or kinds['parking']!=1 or any(exits):
    issues.append(['batch coverage',dict(kinds),exits])
report=dict(revision=digest,current=state['revision']==digest and state['test_revision']==freeze['qa/streets/pilot.gd'][:16],
            full=not bool(opts.ids),linked_checks=len(continuity),checks=len(seen),expected=len(target),runs=runs,issues=issues,
            status='FAIL' if issues else 'PASS')
write(folder/'results.json',report)
print('Frozen',digest,report['status'],'current',report['current'],'full',report['full'],'issues',len(issues))
raise SystemExit(int(bool(issues)))
