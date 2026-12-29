"""Run an isolated E191 geometry survey. Requires exclusive access to qa/frontage/bin."""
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
    out = qa/'e191'/str(time.time_ns())
    out.mkdir(parents=True)
    print(out,flush=True)
    pck = qa/'frontage/bin/TarnowWalk.pck'
    exe = pck.with_suffix('.exe')
    (pck.parent/'music').mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory(dir=out) as stage:
        root=Path(stage)
        if '--H' in sys.argv:
            reference=json.loads((game/'docs/v660/evidence-RynekH.json').read_bytes())
            revision='389b5a005246e74d3ff937dd4db5e2ba58eb2b0d'
            # Match source bytes including Windows line endings to the H manifest.
            proof=json.loads((qa/'frontage'/reference['frontage']/'manifest.json').read_bytes())
            for key,expected in proof.items():
                if not key.startswith(('v660/','k63/','citylife/')) or key=='v660/rynek.json':
                    continue
                file = game/key
                dest = root/key
                dest.parent.mkdir(parents=True,exist_ok=True)
                if file.exists() and (key=='v660/probe.gd' or sha(file)==expected):
                    shutil.copyfile(file,dest)
                    continue
                raw=subprocess.check_output(['git','show',revision+':'+key],cwd=game)
                for data in (raw,raw.replace(b'\n',b'\r\n')):
                    if hashlib.sha256(data).hexdigest()==expected:
                        dest.write_bytes(data)
                        break
                else:
                    raise ValueError('H source mismatch '+key)
        else:
            for sub in ('k63','citylife','v660'):
                shutil.copytree(game/sub,root/sub)
        sources={p.relative_to(root).as_posix():sha(p) for p in root.rglob('*') if p.is_file()}
        build660.root=root
        pck.unlink(missing_ok=True)
        build660.build(project/'base',pck.parent)
    original=sha(pck)
    if '--H' in sys.argv and original!=reference['pck']:
        raise ValueError('H PCK mismatch '+original)
    instrument(pck)
    survey=project/'ref/kr650.json'
    lot,=(row for row in json.loads(survey.read_bytes()) if '-E191-' in row[0])
    points=[[lot[2][0],-lot[2][1]]] + [[x,-z] for x,z in lot[1]]
    rays=[]
    for typ,parts in lot[3]:
        if typ!='Wall':continue
        a,b,_,_=parts[0]
        u,v=b[0]-a[0],a[1]-b[1]
        scale=.48/(u*u+v*v)**.5
        for frac in (.15,.5,.85):
            for h in (.18,.5,.94):
                x,z=a[0]+u*frac,-a[1]+v*frac
                y=(1-h)*(a[2]*(1-frac)+b[2]*frac)+h*(parts[0][3][2]*(1-frac)+parts[0][2][2]*frac)-lot[2][2]-12.9
                rays.append([x+v*scale,y,z-u*scale,x-v*scale,y,z+u*scale])
    for z in range(97,154):
        for x in (-537,-535,-533,-531,-529):rays.append([x,12,z,x,-12,z])
    (out/'source.json').write_text(json.dumps(dict(lot=lot,points=points,rays=rays)),encoding='utf8')
    manifest=dict(production_pck=original,test_pck=sha(pck),exe=sha(exe),source=sha(survey),files=sources,
                  test={p.name:sha(p) for p in here.glob('*') if p.is_file()})
    (out/'manifest.json').write_text(json.dumps(manifest,indent=2),encoding='utf8')
    profile=out/'user'
    profile.mkdir()
    log=out/'engine.log'
    cmd=[str(exe),'--headless','--fixed-fps','60','--log-file',str(log),'--','--tw-probe']
    with (out/'console.log').open('wb') as stdout:
        run=subprocess.run(cmd,cwd=exe.parent,timeout=160,stdout=stdout,stderr=subprocess.STDOUT,
                           env=dict(os.environ,APPDATA=str(profile),LOCALAPPDATA=str(profile),E191_OUT=str(out)))
    text=log.read_text(encoding='utf-8-sig')
    if run.returncode or 'ERROR:' in text or 'WARNING:' in text or 'QA_E191_COMPLETE' not in text: raise RuntimeError(log)
    return out


if __name__=='__main__':
    folder=main()
    raise SystemExit(subprocess.call([sys.executable,str(here/'assess.py'),str(folder)]))
