"""Run one probe against an explicitly selected production export, never game/ sources."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import engine660
from pathlib import Path
import argparse
import hashlib
import json
import os
import shutil
import struct
import subprocess
import sys
import time
from survey import plan

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[2]
QA = PROJECT / 'qa'
BIN = QA / 'frontage' / 'bin'


def sha(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()


def instrument(pck):
    # Same index redirection as frontage. Read identities from the actual pack.
    script = (HERE / 'probe.gd').read_bytes()
    with pck.open('r+b') as f:
        start, index = struct.unpack_from('<QQ', f.read(112), 24)
        f.seek(index)
        files = {}
        for _ in range(int.from_bytes(f.read(4), 'little')):
            name = f.read(int.from_bytes(f.read(4), 'little')).rstrip(b'\0').decode()
            entry = f.tell()
            offset, length, _, flags = struct.unpack('<QQ16sI', f.read(36))
            if name in ('v660/probe.gd', 'v660/krasinskiego.gd', 'v660/district.gd', 'v660/terrain.bin',
                        'v660/strusinska_grade.gd'):
                if flags or name in files:
                    raise ValueError('Ambiguous entry '+name)
                files[name] = (entry, start+offset, length)
        if not {'v660/probe.gd','v660/krasinskiego.gd','v660/terrain.bin','v660/district.gd'} <= files.keys():
            raise ValueError('Missing E193 resources')
        hashes = {}
        for name, (_, pos, length) in files.items():
            f.seek(pos)
            hashes[name] = hashlib.sha256(f.read(length)).hexdigest()
        f.seek(0, 2)
        f.write(b'\0'*(-f.tell() % 16))
        offset = f.tell()-start
        f.write(script)
        f.seek(files['v660/probe.gd'][0])
        f.write(struct.pack('<QQ16sI', offset, len(script), hashlib.md5(script).digest(), 0))
    return hashes


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('sha256', help='required production PCK SHA-256')
    args = parser.parse_args()
    expected = args.sha256.lower()
    source = PROJECT / 'run' / 'TarnowWalk.pck'
    if sha(source) != expected:
        raise ValueError('Wrong run/TarnowWalk.pck SHA-256')
    pck = BIN / source.name
    exe = pck.with_suffix('.exe')
    if BIN.resolve() != BIN or pck.is_symlink() or exe.is_symlink():
        raise ValueError('Expected a local disposable bin')
    (BIN / 'music').mkdir(parents=True, exist_ok=True)
    if not exe.exists():
        shutil.copyfile(source.with_suffix('.exe'), exe)
    exe_hash = sha(exe)
    if exe_hash != sha(source.with_suffix('.exe')):
        raise ValueError('Unexpected QA executable')
    out = QA / 'krasinskiego' / str(time.time_ns())
    out.mkdir(parents=True)
    print(out, flush=True)
    reference = plan()
    (out/'source.json').write_text(json.dumps(reference),encoding='utf8')
    profile = out / 'user'
    profile.mkdir()
    log = out / 'engine.log'
    # Exclusive use of the same disposable slot as frontage and grand.
    pck.unlink(missing_ok=True)
    try:
        shutil.copyfile(source, pck)
        if sha(pck) != expected:
            raise ValueError('PCK changed during copy')
        hashes = instrument(pck)
        manifest = dict(production_pck=expected, test_pck=sha(pck), files=hashes, exe=exe_hash,
                        ref_sha256=reference['ref_sha256'], test={p.name:sha(p) for p in HERE.iterdir() if p.is_file()})
        (out/'manifest.json').write_text(json.dumps(manifest, indent=2), encoding='utf8')
        env = dict(os.environ, APPDATA=str(profile), LOCALAPPDATA=str(profile),
                   E193_OUT=str(out))
        cmd = [str(exe), '--headless', '--fixed-fps', '60', '--log-file', str(log), '--', '--tw-probe']
        with (out/'console.log').open('wb') as stdout:
            engine660.run(cmd, cwd=BIN, timeout=300, env=env, stdout=stdout,
                           stderr=subprocess.STDOUT, check=True)
        if sha(pck) != manifest['test_pck']:
            raise ValueError('QA PCK changed during run')
    finally:
        pck.unlink(missing_ok=True)
    return subprocess.call([sys.executable, '-B', str(HERE/'assess.py'), str(out), expected, '--save'])


if __name__ == '__main__':
    raise SystemExit(main())
