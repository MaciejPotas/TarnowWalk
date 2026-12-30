"""Capture a headless snapshot of the STAIRS22 entrance in an isolated PCK."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import engine660
from pathlib import Path
import hashlib, json, os, shutil, struct, subprocess, sys, tempfile, time
here = Path(__file__).resolve().parent
game = here.parents[1]
project = game.parent
qa = project/'qa'
sys.path.insert(0,str(game))
import build660


def sha(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()


def instrument(pck):
    # Repoint only the QA entry to the appended script. All production
    # bytes and the original index stay in the same private working PCK.
    script = (here/'probe.gd').read_bytes()
    with pck.open('r+b') as f:
        start, index = struct.unpack_from('<QQ',f.read(112),24)
        f.seek(index)
        count = int.from_bytes(f.read(4),'little')
        for _ in range(count):
            key = build660.read(f).rstrip(b'\x00')
            if key == b'v660/probe.gd':
                target = f.tell()
                break
            f.seek(36,1)
        else:
            raise ValueError('Missing probe')
        f.seek(0,2)
        f.write(b'\x00'*(-f.tell()%16))
        offset = f.tell()-start
        f.write(script)
        f.seek(target)
        f.write(struct.pack('<QQ16sI',offset,len(script),hashlib.md5(script).digest(),0))


def main():
    out = qa/'stairs22'/str(time.time_ns())
    out.mkdir(parents=True)
    print(out,flush=True)
    # Sequential headless tests reuse a disposable export, never the playable build.
    pck = qa/'frontage/bin/TarnowWalk.pck'
    exe = pck.with_suffix('.exe')
    (pck.parent/'music').mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory(dir=out) as stage:
        root=Path(stage)
        for sub in ('k63','citylife','v660'):
            shutil.copytree(game/sub,root/sub)
        sources={p.relative_to(root).as_posix():sha(p) for p in root.rglob('*') if p.is_file()}
        build660.root=root
        pck.unlink(missing_ok=True)
        build660.build(project/'base',pck.parent)
    original=sha(pck)
    if len(sys.argv)>1 and sys.argv[1].lower()!=original:
        raise ValueError('PCK mismatch: '+original)
    instrument(pck)
    manifest=dict(production_pck=original,test_pck=sha(pck),exe=sha(exe),files=sources,
                  test={p.name:sha(p) for p in here.glob('*') if p.is_file()})
    (out/'manifest.json').write_text(json.dumps(manifest,indent=2),encoding='utf8')
    profile=out/'user'
    profile.mkdir()
    log=out/'engine.log'
    cmd=[str(exe),'--headless','--fixed-fps','60','--log-file',str(log),'--','--tw-probe']
    with (out/'console.log').open('wb') as stdout:
        run=engine660.run(cmd,cwd=exe.parent,timeout=280,stdout=stdout,stderr=subprocess.STDOUT,
                           env=dict(os.environ,APPDATA=str(profile),LOCALAPPDATA=str(profile),STAIRS22_OUT=str(out)))
    text=log.read_text(encoding='utf-8-sig')
    if run.returncode or 'ERROR:' in text or 'WARNING:' in text or 'QA_STAIRS22_COMPLETE' not in text: raise RuntimeError(log)
    return out


if __name__=='__main__':
    folder=main()
    raise SystemExit(subprocess.call([sys.executable,'-B',str(here/'assess.py'),str(folder)]))
