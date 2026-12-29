"""Production terrain and static pedestrian volume survey, separate from driving tests."""
import argparse, csv, hashlib, importlib.util, json, math, shutil, subprocess, sys, tempfile, time
from pathlib import Path
from evidence import src,base,sha,revision,write
parser=argparse.ArgumentParser()
parser.add_argument('--site',nargs=4,action='append',type=float,metavar=('X','Y','Z','RADIUS'))
parser.add_argument('--ids',nargs='+')
parser.add_argument('--all',action='store_true')
parser.add_argument('--actors',action='store_true')
parser.add_argument('--render-profiles',action='store_true',help='Use fullscreen Forward+ for genuine MultiMesh readback.')
parser.add_argument('--campus',action='store_true',help='Append three west streets, two school approaches and the step probe to the static network survey.')
parser.add_argument('--school-preview',action='store_true',help='Stage the proposed school access grade on a separate frozen copy.')
parser.add_argument('--join-preview', help='Stage the measured terrain update identified by a raw seams run.')
parser.add_argument('--seams',action='store_true',help='Measure all four boundaries of the imported city surface.')
parser.add_argument('--walls',action='store_true',help='Identify gaps below City meshes by sampling physical ground and walls.')
parser.add_argument('--rider',action='store_true',help='Measure board vs pedestrian separation under live controls.')
parser.add_argument('--drivers',action='store_true',help='Check the actor, steering and camera changes of each parked car.')
parser.add_argument('--entries',action='store_true',help='Hold and release the public-side entry of a live vehicle stream.')
parser.add_argument('--signs',action='store_true',help='Measure D-6 foundations, shape contact and overhead space in the live city.')
parser.add_argument('--rails',action='store_true')
parser.add_argument('--review',type=Path)
parser.add_argument('--frozen',help='Use production assets from a frozen street campaign')
parser.add_argument('--eave-preview',help='Stage an immutable eave proposal')
parser.add_argument('--museum-preview',action='store_true')
parser.add_argument('--joint-preview',action='store_true')
parser.add_argument('--probe-boxes',action='store_true',help='Measure visual backing from the transforms submitted to MultiMesh.')
parser.add_argument('--eave-ledger',action='store_true',help='Measure new eave heights and added backing mesh only.')
parser.add_argument('--eaves',action='store_true',help='Collect actual wall and roof triangles and facade reference elevations.')
opts=parser.parse_args()
work=base/'clearance'
def run():
    # The clearance executable and PCK are shared. Respect a reserved
    # rendering window, then hold an exclusive lease until Godot exits.
    work.mkdir(parents=True,exist_ok=True)
    windows=[base/'reserved_until.txt',base/'render_until.txt']
    with (work/'active.lck').open('a+b') as handle:
        if sys.platform=='win32':
            import msvcrt,ctypes
            handle.seek(0)
            while True:
                try:msvcrt.locking(handle.fileno(),msvcrt.LK_NBLCK,1)
                except OSError:
                    time.sleep(3)
                    continue
                break
        while True:
            if any(f.exists() and time.time()<float(f.read_text(encoding="ascii")) for f in windows):
                time.sleep(3)
                continue
            if sys.platform=='win32':
                state=(ctypes.c_ulonglong*8)(64)
                if ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(state)) and (state[2]<7_500_000_000 or state[4]<(11_500_000_000 if opts.render_profiles else 6_500_000_000)):
                    time.sleep(4)
                    continue
            break
        return launch()

def launch():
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
        if opts.school_preview:
            if not opts.frozen or opts.join_preview:raise ValueError('Specify a separate frozen package')
            from school_grade import proposal
            proposal(packer.root,work/'1798491982409310500')
        if opts.join_preview:
            from grade_join import join
            assert opts.join_preview.isdecimal() and opts.frozen and opts.seams
            update=join(packer.root,work/opts.join_preview)
        if opts.eave_preview:
            from eaves_overlay import stage as eaves_stage
            changed=eaves_stage(packer.root,opts.eave_preview)
        if opts.museum_preview:
            import apron
            apron.museum(packer.root)
        if opts.joint_preview:
            import apron
            apron.proposal(packer.root)
        if opts.probe_boxes:
            import box_support
            box_support.install(packer.root/'v660'/'district.gd')
        script=Path(__file__).with_suffix('.gd')
        shutil.copy2(script,packer.root/'v660'/'probe.gd')
        rev,files=revision(packer.root)
        ways=json.loads((packer.root/'v660'/'ways.json').read_bytes())
        if opts.campus:
            from campus import network,source as campus_source
            if not opts.all:raise SystemExit('Campus sweep uses --all')
            network(ways,(packer.root/'v660/motion_school.gd').exists())
        if not opts.all and (opts.probe_boxes or opts.eave_ledger or opts.eaves or opts.ids or opts.site or opts.signs or opts.entries or opts.drivers or opts.rider or opts.walls or opts.seams):ways={k:ways[k] for k in opts.ids or []}
        data={'sites':opts.site or [],'ways':ways,'rails':opts.rails,'actors':opts.actors,'signs':opts.signs,'entries':opts.entries,'drivers':opts.drivers,'rider':opts.rider,'walls':opts.walls,'seams':opts.seams}
        if opts.probe_boxes:data['boxes']=True
        if opts.eaves:data['eaves']=True
        if opts.eave_ledger:data['ledger']=True
        write(packer.root/'v660'/'pilot.json',data)
        packer.build(src.parent/'base',out)
        folder=work/str(time.time_ns())
        folder.mkdir()
        if opts.probe_boxes:shutil.copy2(packer.root/'v660'/'district.gd',folder/'instrumented-district.gd')
        if opts.eave_preview:
            for name in changed:
                dest=folder/'changes'/name
                dest.parent.mkdir(parents=True,exist_ok=True)
                shutil.copy2(packer.root/name,dest)
        write(folder/'manifest.json',dict(revision=rev,files=files,test=sha(script),pck=sha(out/'TarnowWalk.pck')))
        write(folder/'tasks.json',data)
        if opts.campus:write(folder/'west_sources.json',campus_source()[1])
        if opts.join_preview:write(folder/'grade.json',update)
    log=folder/'engine.log'
    cmd=[str(out/'TarnowWalk.exe'),'--headless','--fullscreen','--fixed-fps','60','--log-file',str(log),'--','--tw-probe','--expanded','--results=../'+folder.name]
    if opts.render_profiles:
        cmd.remove('--headless')
        cmd.extend(['--render-profiles'])
    write(folder/'launch.json',dict(command=cmd))
    print('PROFILE',folder,rev,len(ways),flush=True)
    import os
    environ=dict(os.environ,APPDATA=str(folder/'preferences')) if opts.render_profiles else None
    proc=subprocess.run(cmd,cwd=out,timeout=400,env=environ)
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
