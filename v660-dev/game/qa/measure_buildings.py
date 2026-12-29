"""Run eight engine checks in sequence, sharing only the disposable QA export."""
import argparse
import json
from pathlib import Path
import re
import subprocess
import sys

from buildings import digest, game, qa, verify


def measure(tag):
    verify(re.fullmatch('[A-Za-z0-9]+',tag), 'batch name')
    probe=qa/('probe'+tag)
    pack=game.parent/'run/TarnowWalk.pck'
    sha=(probe/'pck.sha256').read_text('utf-8-sig').strip()
    checks=probe/"checks"
    checks.mkdir(exist_ok=True)
    progress=probe/'measurements.json'
    ids=json.loads(progress.read_bytes()) if progress.exists() else {}
    tasks={
        'krasinskiego':[sha], 'oskar':[sha,'--rise','.088'],
        'grand':[sha], 'stairs22':[sha], 'frontage':[], 'e191':[],
        'decf':[str(game.parent/'ref/kr650.json')], 'df82':[]
    }
    for key,args in tasks.items():
        verify(digest(pack)==sha,'export changed during measurements')
        root=qa/key
        if key in ids:
            verify(str(ids[key]).isdigit() and (root/ids[key]/'manifest.json').exists(),key)
            continue
        def attempts():
            return {p.name for p in root.glob('*') if p.is_dir() and p.name.isdigit()}
        prior=attempts()
        print('Checking',key,flush=True)
        cmd=[sys.executable,'-B',str(game/'qa'/key/'run.py'),*args]
        with (checks/(key+'-check.log')).open('wb') as log:
            subprocess.run(cmd,cwd=game.parent,stdout=log,stderr=subprocess.STDOUT,check=True)
        run,=attempts()-prior
        verify((root/run/'manifest.json').exists(),key)
        ids[key]=run
        tmp=progress.with_suffix('.tmp')
        tmp.write_text(json.dumps(ids,indent=2)+'\n',encoding='utf-8')
        tmp.replace(progress)
        print(key,run,flush=True)
    grand=qa/'grand'/ids['grand']
    with (checks/'grand-assess.log').open('wb') as log:
        subprocess.run([sys.executable,'-B',str(game/'qa/grand/assess.py'),str(grand),
                        '--sha256',sha,'--save'],cwd=game.parent,stdout=log,
                       stderr=subprocess.STDOUT,check=True)
    verify(set(ids)==set(tasks) and digest(pack)==sha,'measurement set')
    return ids


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('tag')
    measure(parser.parse_args().tag)
