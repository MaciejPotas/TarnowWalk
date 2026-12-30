"""Instrument a private copy of the game, load its normal Explore hub and inspect Rynek."""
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
from assess import assess


def sha(path):
    with path.open('rb') as fp:
        return hashlib.file_digest(fp, 'sha256').hexdigest()


def measure():
    out = project / 'qa' / 'frontage'
    bin_dir = out / 'bin'
    (bin_dir / 'music').mkdir(parents=True, exist_ok=True)
    pack = bin_dir / 'TarnowWalk.pck'
    attempt = out / str(time.time_ns())
    attempt.mkdir()
    with tempfile.TemporaryDirectory(dir=out) as folder:
        root = Path(folder)
        for sub in ('k63', 'citylife', 'v660'):
            shutil.copytree(game / sub, root / sub)
        shutil.copyfile(here / 'probe.gd', root / 'v660/probe.gd')
        shutil.copyfile(here / 'rynek.json', root / 'v660/rynek.json')
        manifest = {p.relative_to(root).as_posix(): sha(p) for p in sorted(root.rglob('*')) if p.is_file()}
        previous = build660.root
        try:
            build660.root = root
            pack.unlink(missing_ok=True)
            build660.build(project / 'base', bin_dir)
        finally:
            build660.root = previous
    exe = bin_dir / 'TarnowWalk.exe'
    log = attempt / 'engine.log'
    cmd = [str(exe), '--headless', '--fixed-fps', '60', '--log-file', str(log),
           '--', '--tw-probe', '--attempt=' + attempt.name]
    data = attempt / 'profile'
    data.mkdir()
    print(attempt, flush=True)
    with (attempt / 'console.log').open('wb') as console:
        result = engine660.run(cmd, cwd=bin_dir, timeout=160, stdout=console, stderr=subprocess.STDOUT,
                                env=dict(os.environ, APPDATA=str(data), LOCALAPPDATA=str(data)))
    manifest.update({p.name: sha(p) for p in [exe, pack, game / 'build660.py', Path(__file__), here / 'assess.py']})
    (attempt / 'manifest.json').write_text(json.dumps(manifest, indent=2), encoding='utf8')
    content = log.read_text(encoding='utf-8-sig')
    if result.returncode or 'ERROR:' in content or 'FRONTAGE_COMPLETE 23' not in content:
        raise RuntimeError(f'Failed, see {log}')
    assess(attempt)
    proof = {f.name: sha(f) for f in attempt.iterdir() if f.is_file()}
    (attempt / 'sha256.json').write_text(json.dumps(proof, indent=2), encoding='utf8')
    return attempt


if __name__ == '__main__':
    measure()
