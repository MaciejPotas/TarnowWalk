"""Production fleet overhead check. Replace only the isolated test camera script."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import engine660
import argparse, csv, ctypes, importlib.util, json, os, shutil, subprocess, tempfile, time
from pathlib import Path
from evidence import src,base,sha,write

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('campaign')
    parser.add_argument('--stall-preview',action='store_true',help='Stage the measured Targowa parking zone and updated fifth slot.')
    parser.add_argument('--slope',action='store_true',help='Record live parking brake and launch on the inclined surface.')
    parser.add_argument('--candidate5',nargs=4,type=float,metavar=('X','Y','Z','YAW'),help='Developer-only location preview, marked separately from campaign results.')
    parser.add_argument('--min-free-gb',type=float,default=7.6)
    parser.add_argument('--wait',type=int,default=0,help='Wait up to this many seconds for sufficient free RAM')
    args=parser.parse_args()
    if args.stall_preview:
        import parking_plan
        args.candidate5=parking_plan.SLOT[:4]
    if not args.campaign.isdecimal():raise ValueError('Numeric campaign ID expected')
    root=base/'campaigns'/args.campaign
    source=root/'src'
    manifest=json.loads((root/'freeze.json').read_bytes())
    preflight={f.relative_to(source).as_posix():sha(f) for f in source.rglob('*') if f.is_file()}
    if preflight!=manifest['files'] or preflight['build660.py']!=sha(src/'build660.py'):raise ValueError('Campaign changed')
    spec=importlib.util.spec_from_file_location('packer',src/'build660.py')
    packer=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(packer)
    out=base/'parking_views'/str(time.time_ns())
    out.mkdir(parents=True)
    view=Path(__file__).with_suffix('.gd')
    with tempfile.TemporaryDirectory(prefix='prepare-',dir=out) as stage:
        packer.root=Path(stage)
        for folder in ['citylife','v660','k63']:shutil.copytree(source/folder,packer.root/folder)
        shutil.copy2(view,packer.root/'v660'/'fleet_views.gd')
        if args.candidate5:
            import ast
            header=packer.root/'v660'/'start.gd'
            text=header.read_text(encoding='utf8')
            current=text.split('const PARK=')[1].split('\nvar ')[0].strip()
            fleet=ast.literal_eval(current)
            fleet[5]=[*args.candidate5,5]
            header.write_text(text.replace(current,json.dumps(fleet)),encoding='utf8')
            shutil.copy2(header,out/'candidate_start.gd')
        if args.stall_preview:
            write(out/'survey.json',parking_plan.survey(source))
            shader=packer.root/'v660'/'paving.gdshader'
            shader.write_text(parking_plan.paint(shader.read_text(encoding="utf-8")),encoding="utf-8")
            shutil.copy2(shader,out/'candidate_paving.gdshader')
            shutil.copy2(Path(parking_plan.__file__),out/'parking_plan.py')
        diff=[f.relative_to(packer.root).as_posix() for f in packer.root.rglob('*')
            if f.is_file() and sha(f)!=preflight[f.relative_to(packer.root).as_posix()]]
        permitted=['v660/fleet_views.gd']
        if args.candidate5:permitted.append('v660/start.gd')
        if args.stall_preview:permitted.append('v660/paving.gdshader')
        assert sorted(diff)==sorted(permitted)
        packer.build(src.parent/'base',out)
    shutil.copy2(view,out/view.name)
    shutil.copy2(Path(__file__),out/'parking_views.py')
    cmd=[str(out/'TarnowWalk.exe'),'--log-file',str(out/'engine.log'),'--quit-after','970','--','--qa660','--fleet-views']
    if args.slope:cmd.append('--parking-slope')
    status=dict(campaign=args.campaign,revision='PREVIEW' if args.candidate5 else manifest['revision'],
        original=manifest['revision'],preview=args.candidate5,camera=sha(view),pck=sha(out/'TarnowWalk.pck'),
        engine=sha(out/'TarnowWalk.exe'),command=cmd,overrides=diff)
    write(out/'launch.json',status)
    print(out,flush=True)
    deadline=time.monotonic()+args.wait
    if os.name=='nt':
        while True:
            ram=(ctypes.c_ulonglong*8)(64)
            ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(ram))
            if ram[2]>=args.min_free_gb*1e9:break
            if time.monotonic()>=deadline:raise RuntimeError('Insufficient memory budget')
            time.sleep(2)
    result=engine660.run(cmd,cwd=out,env=dict(os.environ,APPDATA=str(out/'preferences')),timeout=144)
    logs=(out/'engine.log').read_text(encoding="utf-8",errors="replace").splitlines()
    problems=[l for l in logs if l.startswith(('ERROR:', 'SCRIPT ERROR:')) or l.startswith("QA660 ") and l.endswith(' FAIL')]
    if result.returncode or problems or not 'PARKING END failures=0' in logs:raise RuntimeError((result.returncode,problems[:7]))
    images=out/'captures'
    records=list(map(json.loads,(images/'telemetry.jsonl').read_bytes().splitlines()))
    parked=list(map(json.loads,(images/'parked.jsonl').read_bytes().splitlines()))
    assert records and all(engine660.valid_display(r) and r['quality']==r['profile']==2 and r['renderer']=='forward_plus' for r in records)
    captures={}
    gaps=[]
    for r in parked:
        photo=images/(r['id']+'.jpg')
        assert photo.stat().st_size>10000 and r['id'] not in captures and len(r['wheels'])==4
        captures[r['id']]=sha(photo)
        gaps.extend(abs(w[-1]) for w in r['wheels'])
    assert len(captures)==36 and {r['slot'] for r in parked}==set(range(10))
    status.update(images=captures,telemetry=sha(images/'telemetry.jsonl'),parked=sha(images/'parked.jsonl'),
                  frames=len(records),max_wheel_gap=max(gaps))
    if args.slope:
        trace=list(map(json.loads,(images/'slope.jsonl').read_bytes().splitlines()))
        assert len(trace)>=351 and all(r['tick']==i and r['wheels']==4 and not r['collision'] and not r['recovered'] for i,r in enumerate(trace))
        status['slope']=dict(trace=sha(images/'slope.jsonl'),hood=sha(images/'hill_hood.jpg'),held=sha(images/'hill_held.jpg'),samples=len(trace))
    write(out/'evidence.json',status)
    print('Captured',len(captures),'frames, peak wheel gap',max(gaps),flush=True)

if __name__=='__main__':main()
