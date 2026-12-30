"""Prepare a private local-scene test package. Never used by the game release."""
import argparse
import json
import re
import hashlib
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

GAME=Path(__file__).resolve().parents[1]
WORK=GAME.parent/'qa'/'spot'

def prepare(dst):
    dst=Path(dst).resolve()
    if dst.parent!=WORK.resolve() or dst.name.startswith('W660C'):
        raise ValueError('Expected a new local preview folder')
    dst.mkdir(parents=True,exist_ok=False)
    # Use the normal builder, with a different bootstrap in a disposable source tree.
    # No settings, logs, or changes to the playable game are carried into this copy.
    with tempfile.TemporaryDirectory(prefix='spot660-') as tmp:
        tmp=Path(tmp)
        for sub in ('k63','citylife','v660'):
            shutil.copytree(GAME/sub,tmp/sub)
        (tmp/'qa').mkdir()
        for name in ('build660.py','DIAGNOSTYKA.txt','Diagnostyka.cmd','qa/diag_geometry.cjs','qa/engine660.py','qa/render_queue660.py','qa/preview660.py','qa/diag_metrics.cjs'):
            shutil.copyfile(GAME/name,tmp/name)
        shutil.copyfile(GAME/'qa/spot660.gd',tmp/'v660/boot.gd')
        subprocess.run([sys.executable,'-B',str(tmp/'build660.py'),str(GAME.parent/'base'),str(dst)],check=True)

        source=fingerprint(tmp)
        if source!=fingerprint(GAME):
            raise ValueError('source changed while preparing')
        (dst/'spot.json').write_text(json.dumps(identity(dst,source)),'utf8')

def scopes():
    gd=(GAME/'qa/spot660.gd').read_text('utf8')
    data=json.loads(gd.split('const SCOPES=',1)[1].split('\nvar scene',1)[0])
    for key,(lots,_,views) in data.items():
        if not lots or not views or len(set(lots))!=len(lots) or len(set(views))!=len(views):
            raise ValueError('invalid scope '+key)
    return data

def check_log(log,area,preview):
    lots,_,ids=scopes()[area]
    if re.search(r'ERROR:|TW_BOOT|TW_START|TW660 sectors loaded|QA FAIL',log):
        raise ValueError('engine error or full game launched')
    if area in ('lwfront','lwshop'):
        if __package__:
            from . import lw_front
        else:
            import lw_front
        lw_front.check(log)
    if area.startswith('dac2'):
        if __package__:
            from . import gold_gate
        else:
            import gold_gate
        gold_gate.check(log)
    if area in ('dbab','dbabsign'):
        if __package__:
            from . import rybna29
        else:
            import rybna29
        rybna29.check(log)
    if area.startswith('waska'):
        if __package__:
            from . import waska
        else:
            import waska
        waska.check(log,lots)
    if 'E7C8' in lots:
        if __package__:
            from . import bima_court
        else:
            import bima_court
        bima_court.check(log)
    if {'DC35','DC36'}.intersection(lots):
        if __package__:
            from . import entry_checks
        else:
            import entry_checks
        entry_checks.check(log,lots)
    if 'DC35' in lots:
        if __package__:
            from . import wekslarska17
        else:
            import wekslarska17
        wekslarska17.check(log,lots)
    if 'DC36' in lots:
        if __package__:
            from . import wekslarska19
        else:
            import wekslarska19
        wekslarska19.check(log)
    if area in ('weks4','weks46'):
        if __package__:
            from . import wekslarska4
        else:
            import wekslarska4
        wekslarska4.check(log,area=='weks4')
    if area in ('weks6','weks46'):
        if __package__:
            from . import wekslarska6
        else:
            import wekslarska6
        wekslarska6.check(log,area=='weks6')
        if area=='weks46':wekslarska6.joint(log,True)
    if area=='tickets':
        if __package__:
            from . import pilznenska3
        else:
            import pilznenska3
        pilznenska3.check(log,True)
    if area=='bp5':
        if __package__:
            from . import pilznenska5
        else:
            import pilznenska5
        pilznenska5.check(log,True)
    if area=='hotel':
        if __package__:
            from . import zakatna19
        else:
            import zakatna19
        zakatna19.check(log,True)
    if area=='gate17':
        if __package__:
            from . import zydowska17
        else:
            import zydowska17
        zydowska17.check(log,True)
    if area=='heritage':
        if __package__:
            from . import zydowska8
        else:
            import zydowska8
        zydowska8.check(log,True)
    if area in ('gable12','lanepair'):
        if __package__:
            from . import zydowska12
        else:
            import zydowska12
        zydowska12.check(log,True)
    if area in ('inn','innroof','lanepair'):
        if __package__:
            from . import zydowska16
        else:
            import zydowska16
        zydowska16.check(log,True)
        if __package__:
            from . import skwer
        else:
            import skwer
        skwer.check(log)
    if 'DD16' in lots:
        if __package__:
            from . import florence
        else:
            import florence
        florence.check(log,area)
    if 'DCF6' in lots:
        if __package__:
            from . import zydowska19
        else:
            import zydowska19
        zydowska19.check(log)
    if 'DCF3' in lots:
        if __package__:
            from . import kreta10
        else:
            import kreta10
        kreta10.check(log)
    if area in ('z22','garden','bp4join'):
        if __package__:
            from . import ogrod22
        else:
            import ogrod22
        ogrod22.check(log,local=True)
    if area in ('bp4','bp4join','bp4west','garden'):
        if __package__:
            from . import pilznenska4
        else:
            import pilznenska4
        pilznenska4.check(log)
    if area in ('shop47','roof47'):
        if __package__:
            from . import shop47
        else:
            import shop47
        shop47.check(log.splitlines(),True)
        if area=='roof47':
            shop47.check_roof(log.splitlines(),True)
    lines=[line for line in log.splitlines() if line.startswith('TW_SPOT ')]
    if len(lines)!=(3+len(ids) if preview else 3):
        raise ValueError('incomplete or repeated run')
    if not re.fullmatch('TW_SPOT begin '+re.escape(area)+r' \d+',lines[0]):
        raise ValueError('wrong area')
    built=re.fullmatch(r'TW_SPOT built (\[.*\]) \d+',lines[1])
    if not built or sorted(json.loads(built[1]))!=sorted(lots):
        raise ValueError('unexpected geometry')
    mode='preview' if preview else 'geometry'
    if lines[-1]!=f'TW_SPOT {mode} only {len(ids)}':
        raise ValueError('wrong end marker')
    shots=re.findall(r'^TW_SPOT shot (\S+) (\d+)$',log,re.M)
    if preview and [pair[0] for pair in shots]!=ids:
        raise ValueError('incomplete local preview')
    times=[int(t) for _,t in shots]
    if times!=sorted(times):
        raise ValueError('unordered shots')
    return shots

def digest(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f,'sha256').hexdigest()

def fingerprint(root):
    h=hashlib.sha256()
    paths=[root/'build660.py']+[p for sub in ('k63','citylife','v660')
           for p in (root/sub).rglob('*') if p.is_file()]
    for p in sorted(paths):
        source=GAME/'qa/spot660.gd' if root==GAME and p==GAME/'v660/boot.gd' else p
        h.update(p.relative_to(root).as_posix().encode()+b'\0'+digest(source).encode())
    return h.hexdigest()

def identity(dst,source=None):
    return {'source':source or fingerprint(GAME),'pck':digest(dst/'TarnowWalk.pck'),'exe':digest(dst/'TarnowWalk.exe')}

def check_package(dst):
    if identity(dst)!=json.loads((dst/'spot.json').read_bytes()):
        raise ValueError('different local package or sources')

def probe(dst,area):
    prepare(dst)
    check_package(dst)
    name=f'headless-{area}.log'
    subprocess.run([sys.executable,'-B',str(GAME/'qa/engine660.py'),'--mode','headless',
                    '--timeout','65',str(dst),'--log-file',name,'--quit-after','600',
                    '--','--spot660','--area='+area],check=True)
    check_log((dst/name).read_text('utf-8-sig'),area,False)
    (dst/'probe.json').write_text(json.dumps({'area':area,'log':digest(dst/name)}),'utf8')
    print('Local geometry verified',area)

def verify(dst,area):
    """Report preview timings only. These images never qualify for historic_check."""
    from PIL import Image, ImageStat
    if __package__:
        from . import engine660
    else:
        import engine660
    if area not in scopes():
        raise ValueError('area')
    isolation=json.loads((dst/'isolation.json').read_bytes())
    if not isolation.get('preview') or not engine660.focus_test(isolation):
        raise ValueError('preview window')
    check_package(dst)
    head=dst/f'headless-{area}.log'
    if json.loads((dst/'probe.json').read_bytes())!={'area':area,'log':digest(head)}:
        raise ValueError('missing headless receipt')
    check_log(head.read_text('utf-8-sig'),area,False)
    log=(dst/f'preview-{area}.log').read_text('utf-8-sig')
    shots=check_log(log,area,True)
    hashes=set()
    for name,_ in shots:
        p=dst/('spot-'+area)/(name+'.jpg')
        with Image.open(p) as im:
            if im.size!=(1280,720) or ImageStat.Stat(im.convert('L')).stddev[0]<=3:
                raise ValueError('invalid image '+name)
        hashes.add(hashlib.sha256(p.read_bytes()).digest())
    if len(hashes)!=len(shots):
        raise ValueError('duplicate local shots')
    return dict(local_only=True,area=area,frames=len(shots),first_ms=int(shots[0][1]),
                last_ms=int(shots[-1][1]),seconds=round(isolation['seconds'],3))

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('name')
    mode=p.add_mutually_exclusive_group(required=True)
    mode.add_argument('--verify',choices=scopes())
    mode.add_argument('--probe',choices=scopes())
    args=p.parse_args()
    if not re.fullmatch('[a-zA-Z0-9_-]+',args.name):
        p.error('invalid preview name')
    if args.verify:
        print(verify(WORK/args.name,args.verify))
    else:
        probe(WORK/args.name,args.probe)
