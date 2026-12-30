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
        for name in ('build660.py','DIAGNOSTYKA.txt','Diagnostyka.cmd','qa/diag_geometry.cjs','qa/diag_metrics.cjs'):
            shutil.copyfile(GAME/name,tmp/name)
        shutil.copyfile(GAME/'qa/spot660.gd',tmp/'v660/boot.gd')
        subprocess.run([sys.executable,'-B',str(tmp/'build660.py'),str(GAME.parent/'base'),str(dst)],check=True)

def verify(dst,area):
    """Report preview timings only. These images never qualify for historic_check."""
    from PIL import Image, ImageStat
    if __package__:
        from . import engine660
    else:
        import engine660
    if area not in ('walowa','square','corner','street'):
        raise ValueError('area')
    isolation=json.loads((dst/'isolation.json').read_bytes())
    if not isolation.get('preview') or not engine660.focus_test(isolation):
        raise ValueError('preview window')
    log=(dst/f'preview-{area}.log').read_text('utf-8-sig')
    if re.search(r'ERROR:|TW_BOOT|TW_START|TW660 sectors loaded',log):
        raise ValueError('engine error or full game launched')
    groups={key:json.loads(ids) for key,ids in re.findall(
        r'^ "([a-z]+)":(\[.*\])', (GAME/'qa/spot660.gd').read_text('utf8'),re.M)}
    groups['street']=groups['square']+groups['walowa']
    shots=re.findall(r'^TW_SPOT shot (\S+) (\d+)$',log,re.M)
    if [pair[0] for pair in shots]!=groups[area] or f'TW_SPOT preview only {len(shots)}' not in log:
        raise ValueError('incomplete local preview')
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
    p.add_argument('--verify',choices=('corner','walowa','square','street'))
    args=p.parse_args()
    if not re.fullmatch('[a-zA-Z0-9_-]+',args.name):
        p.error('invalid preview name')
    if args.verify:
        print(verify(WORK/args.name,args.verify))
    else:
        prepare(WORK/args.name)
