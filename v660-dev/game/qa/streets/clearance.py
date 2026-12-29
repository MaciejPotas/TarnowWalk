"""Production terrain and static pedestrian volume survey, separate from driving tests."""
import argparse, csv, hashlib, importlib.util, json, math, shutil, subprocess, tempfile, time
from pathlib import Path
from evidence import src,base,sha,revision,write
parser=argparse.ArgumentParser()
parser.add_argument('--site',nargs=4,action='append',type=float,metavar=('X','Y','Z','RADIUS'))
parser.add_argument('--ids',nargs='+')
parser.add_argument('--all',action='store_true')
parser.add_argument('--actors',action='store_true')
parser.add_argument('--drivers',action='store_true',help='Check the actor, steering and camera changes of each parked car.')
parser.add_argument('--entries',action='store_true',help='Hold and release the public-side entry of a live vehicle stream.')
parser.add_argument('--signs',action='store_true',help='Measure D-6 foundations, shape contact and overhead space in the live city.')
parser.add_argument('--rails',action='store_true')
parser.add_argument('--review',type=Path)
parser.add_argument('--frozen',help='Use production assets from a frozen street campaign')
opts=parser.parse_args()
work=base/'clearance'
def run():
    source=src
    if opts.frozen:
        frozen=(base/'campaigns'/opts.frozen).resolve()
        if frozen.parent!=(base/'campaigns').resolve():raise ValueError('invalid campaign name')
        source=frozen/'src'
        expected=json.loads((frozen/'freeze.json').read_bytes())['files']
        actual={p.relative_to(source).as_posix():sha(p) for p in source.rglob('*') if p.is_file()}
        if expected!=actual:raise ValueError('frozen files changed')
        if sha(src/'build660.py')!=expected['build660.py']:raise ValueError('build script changed')
    spec=importlib.util.spec_from_file_location('packer',src/'build660.py')
    packer=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(packer)
    out=work/'bin'
    out.mkdir(exist_ok=True,parents=True)
    with tempfile.TemporaryDirectory(prefix='prepare-',dir=work) as stage:
        packer.root=Path(stage)
        for folder in ('k63','citylife','v660'):shutil.copytree(source/folder,packer.root/folder)
        script=Path(__file__).with_suffix('.gd')
        shutil.copy2(script,packer.root/'v660'/'probe.gd')
        rev,files=revision(packer.root)
        ways=json.loads((packer.root/'v660'/'ways.json').read_bytes())
        if not opts.all and (opts.ids or opts.site or opts.signs or opts.entries or opts.drivers):ways={k:ways[k] for k in opts.ids or []}
        data={'sites':opts.site or [],'ways':ways,'rails':opts.rails,'actors':opts.actors,'signs':opts.signs,'entries':opts.entries,'drivers':opts.drivers}
        write(packer.root/'v660'/'pilot.json',data)
        packer.build(src.parent/'base',out)
        folder=work/str(time.time_ns())
        folder.mkdir()
        write(folder/'manifest.json',dict(revision=rev,files=files,test=sha(script),pck=sha(out/'TarnowWalk.pck')))
        write(folder/'tasks.json',data)
    log=folder/'engine.log'
    cmd=[str(out/'TarnowWalk.exe'),'--headless','--fullscreen','--fixed-fps','60','--log-file',str(log),'--','--tw-probe','--expanded','--results=../'+folder.name]
    print('PROFILE',folder,rev,len(ways),flush=True)
    proc=subprocess.run(cmd,cwd=out,timeout=400)
    errors=[line for line in log.read_text(encoding='utf8',errors='replace').splitlines() if line.startswith(('ERROR:', 'SCRIPT ERROR:'))]
    if proc.returncode or errors:raise SystemExit(f'engine {proc.returncode} {errors[:5]}')
    if opts.signs:
        records=list(map(json.loads,(folder/'signs.jsonl').read_bytes().splitlines()))
        expected=json.loads((source/'v660'/'signs.json').read_bytes())
        assert len(records)==len(expected) and records and all(r['pass'] for r in records)
        print('D6 live',len(records),'minimum clear',min(r['minimum_m'] for r in records),'m')
    return folder
if __name__=='__main__':
    folder=opts.review or run()
    from profile_review import review
    review(folder)
