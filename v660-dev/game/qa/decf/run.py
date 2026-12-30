"""Run privately in the idle frontage QA bin. Uses only one test PCK."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import engine660
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time

here = Path(__file__).resolve().parent
game = here.parents[1]
project = game.parent
sys.path.insert(0, str(game))
import build660


def sha(path):
    with path.open('rb') as fp:
        return hashlib.file_digest(fp, 'sha256').hexdigest()


def measure():
    out = project / 'qa' / 'decf' / str(time.time_ns())
    out.mkdir(parents=True)
    print(out, flush=True)
    target = project / 'qa' / 'frontage' / 'bin'
    (target / 'music').mkdir(parents=True, exist_ok=True)
    pck = target / 'TarnowWalk.pck'
    exe = target / 'TarnowWalk.exe'
    with tempfile.TemporaryDirectory(dir=out) as folder:
        src = Path(folder)
        for sub in ('k63', 'citylife', 'v660'):
            shutil.copytree(game / sub, src / sub)
        shutil.copyfile(here / 'probe.gd', src / 'v660/probe.gd')
        if 'res://v660/decf.gd' not in (src / 'v660/district.gd').read_text(encoding='utf8'):
            raise RuntimeError('DECF not wired in district.gd')
        hashes = {p.relative_to(src).as_posix():sha(p) for p in src.rglob('*') if p.is_file()}
        build660.root = src
        pck.unlink(missing_ok=True)
        build660.build(project / 'base', target)
    hashes.update({p.name:sha(p) for p in [exe,pck,Path(__file__),here/"assess.py"]})
    (out / 'manifest.json').write_text(json.dumps(hashes,indent=2),encoding='utf8')
    profile = out/'profile'
    profile.mkdir()
    log = out / 'engine.log'
    cmd = [str(exe), '--headless', '--fixed-fps', '60', '--log-file', str(log), '--', '--tw-probe']
    with (out / 'console.log').open('wb') as stdout:
        run = engine660.run(cmd, cwd=target, timeout=165, stdout=stdout, stderr=subprocess.STDOUT,
                             env=dict(os.environ, APPDATA=str(profile), LOCALAPPDATA=str(profile), DECF_TEST_OUT=str(out)))
    content = log.read_text(encoding='utf-8-sig')
    if run.returncode or 'ERROR:' in content or 'WARNING:' in content or 'DECF_TEST_COMPLETE' not in content:
        raise RuntimeError(log)
    return out


if __name__ == '__main__':
    if len(sys.argv) != 2 or not Path(sys.argv[1]).is_file():
        raise SystemExit('Usage: python game/qa/decf/run.py PATH_TO_KR650_JSON')
    folder = measure()
    subprocess.run([sys.executable, str(here/'assess.py'), str(folder), *sys.argv[1:]], check=True)
