"""Developer physics regression, separate from independent acceptance."""
import argparse, importlib.util, shutil, subprocess, sys, tempfile, time, hashlib, json
from pathlib import Path
src = Path(__file__).resolve().parents[2]
work = src.parent/'qa'/'motion'
spec = importlib.util.spec_from_file_location('packer',src/'build660.py')
packer = importlib.util.module_from_spec(spec)
spec.loader.exec_module(packer)
parser=argparse.ArgumentParser()
parser.add_argument('--base',type=Path,default=src.parent/'base')
parser.add_argument('--frozen',help='Use assets from an immutable street campaign')
parser.add_argument('--min-free-gb',type=float,default=0.,help='Defer additional instances on a busy test machine')
parser.add_argument('--models',type=int,nargs='+',default=list(range(8)))
parser.add_argument('--fps',type=int,nargs='+',default=[60])
parser.add_argument('--asphalt',action='store_true')
parser.add_argument('--routes',action='store_true')
parser.add_argument('--contacts',action='store_true')
parser.add_argument('--bench',action='store_true')
parser.add_argument('--crowd',action='store_true')
parser.add_argument('--meeting',action='store_true')
opts=parser.parse_args()
production=src
frozen=None
if opts.frozen:
    root=src.parent/'qa'/'streets'/'campaigns'
    frozen=(root/opts.frozen).resolve()
    if frozen.parent!=root.resolve():raise ValueError('invalid campaign name')
    def digest(p):
        with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
    production=frozen/'src'
    expected=json.loads((frozen/'freeze.json').read_bytes())
    actual={p.relative_to(production).as_posix():digest(p) for p in production.rglob('*') if p.is_file()}
    if expected['files']!=actual:raise ValueError('frozen gameplay source changed')
    for test_file in ('checks.gd','run.py'):
        signature=actual.get('qa/motion/'+test_file)
        if signature and digest(Path(__file__).with_name(test_file))!=signature:
            raise ValueError('controller differs from the frozen motion suite')
    if digest(src/'build660.py')!=actual['build660.py']:raise ValueError('build script changed')
    work=work/'frozen'/opts.frozen
if opts.bench:work=work/'bench'
if opts.crowd:work=work/'crowd'
if opts.meeting:work=work/'meeting'
work.mkdir(parents=True,exist_ok=True)
stage=tempfile.TemporaryDirectory(prefix='prepare-',dir=work)
packer.root=Path(stage.name)
for folder in ('k63','citylife','v660'):
    shutil.copytree(production/folder, packer.root/folder, dirs_exist_ok=True)
shutil.copy2(Path(__file__).with_name('checks.gd'), packer.root/'v660'/'probe.gd')
# All frozen controls use one ordered PCK with identical production files
# and a single immutable checks.gd. Each case still gets its own manifest.
out = (src.parent/'qa'/'motion'/'frozen'/opts.frozen/'bin') if frozen else work/'bin'
packer.build(opts.base.resolve(), out)
attempt=work/'attempts'/str(time.time_ns())
attempt.mkdir(parents=True)
files={}
if frozen:
    (attempt/'freeze.json').write_text(json.dumps({'revision':expected['revision'],'campaign':opts.frozen,
        'hash':digest(frozen/'freeze.json'),'test':digest(Path(__file__).with_name('checks.gd'))},indent=2),encoding='utf8')
    shutil.copy2(Path(__file__).with_name('checks.gd'),attempt/'checks.gd')
    shutil.copy2(Path(__file__),attempt/'run.py')
print(attempt,flush=True)
for path in sorted(packer.root.rglob('*')):
    if path.is_file():
        with path.open('rb') as stream:files[path.relative_to(packer.root).as_posix()]=hashlib.file_digest(stream,'sha256').hexdigest()
with (out/'TarnowWalk.pck').open('rb') as stream:
    files['TarnowWalk.pck']=hashlib.file_digest(stream,'sha256').hexdigest()
(attempt/'manifest.json').write_text(json.dumps(files,indent=2),encoding='utf-8')
stage.cleanup()
fail = False
for fps in opts.fps:
    for car in opts.models:
        run_id = f'motion-{car}-{fps}' + ('-meeting' if opts.meeting else '-crowd' if opts.crowd else '-bench' if opts.bench else '-contacts' if opts.contacts else '-routes' if opts.routes else ('-asphalt' if opts.asphalt else '-setts'))
        log = out/f'{run_id}.log'
        cmd = [str(out/'TarnowWalk.exe'), '--headless', '--fullscreen', '--fixed-fps', str(fps), '--log-file', str(log),
               '--', '--tw-probe', '--model='+str(car), '--motion-id='+run_id]
        if opts.crowd:
            cmd.append('--crowd')
        if opts.meeting:
            cmd.append('--meeting')
        if opts.bench:
            cmd.append('--bench')
        if opts.contacts:
            cmd.append('--contacts')
        if opts.routes:
            cmd.append('--routes')
        if opts.asphalt:
            cmd.append('--asphalt')
        if opts.min_free_gb>0 and sys.platform=='win32':
            import ctypes
            mem=(ctypes.c_ulonglong*8)(64)
            deadline=time.monotonic()+2700
            while ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(mem)) and mem[2]<opts.min_free_gb*1e9:
                if time.monotonic()>=deadline:raise RuntimeError('Insufficient memory budget')
                time.sleep(8)
        reservation=src.parent/'qa'/'streets'/'reserved_until.txt'
        while reservation.is_file() and time.time()<float(reservation.read_text(encoding='ascii')):
            time.sleep(3)
        started=time.time_ns()
        try:
            code=subprocess.run(cmd,cwd=out,timeout=150).returncode
        except subprocess.TimeoutExpired:
            code=-1
        for path in [log,log.with_suffix('.jsonl')]:
            if path.exists() and path.stat().st_mtime_ns>=started-10**8:
                shutil.copy2(path,attempt/path.name)
        archived=attempt/log.name
        lines=archived.read_text(encoding='utf-8',errors='replace').splitlines() if archived.exists() else []
        status = [ln for ln in lines if ln.startswith(('ERROR:', 'SCRIPT ERROR:', 'FAIL ', 'CHECKS '))]
        ok=not code and len(status)==1 and status[0].startswith('CHECKS PASS') and archived.with_suffix('.jsonl').is_file()
        result=dict(id=run_id,code=code,checks=status,passed=ok,command=cmd[1:])
        with (attempt/'results.jsonl').open('a',encoding='utf-8') as stream:stream.write(json.dumps(result)+'\n')
        print(run_id,code, *status[:10],sep='\n',flush=True)
        if not ok:
            fail=True
            if any('Parse Error' in ln for ln in lines):
                sys.exit(2)
sys.exit(int(fail))
