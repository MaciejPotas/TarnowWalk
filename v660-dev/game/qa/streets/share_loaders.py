"""Remove only byte-identical copies of the game loader in completed developer QA directories."""
import argparse,hashlib,time,json,os
from pathlib import Path
src=Path(__file__).resolve().parents[2]
qa=(src.parent/'qa').resolve()
original=(src.parent/'base'/'TarnowWalk.exe').resolve(strict=True)
assert original.name.lower()=='tarnowwalk.exe' and not original.is_relative_to(qa)
def digest(file):
    with file.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
original_hash=digest(original)
size=original.stat().st_size
def candidates():
    for suite in ('streets','motion'):
        root=qa/suite
        if suite=='streets':
            for harness in ('parking_views','footings'):
                for file in (root/harness).glob('*/TarnowWalk.exe'):
                    if file.resolve()!=file or file.is_symlink() or file.stat().st_size!=size:continue
                    if not file.parent.name.isdecimal():continue
                    complete=file.parent/'evidence.json'
                    data=file.parent/'TarnowWalk.pck'
                    if not complete.is_file() or not data.is_file():continue
                    if max(complete.stat().st_mtime,data.stat().st_mtime)>time.time()-240:continue
                    if not json.loads(complete.read_bytes()).get('images'):continue
                    yield file,complete
        for file in sorted(root.glob('**/bin/TarnowWalk.exe')):
            assert file.parent.name=='bin' and file.name=='TarnowWalk.exe'
            if file.resolve()!=file or file.is_symlink() or file.stat().st_size!=size:continue
            if (file.parent/'TarnowWalk.pck').is_file()==False:continue
            parts=file.relative_to(root).parts
            if suite=='streets':
                if parts[0] in ('clearance','12','59','60','61','62'):continue
                if parts[0] not in ('links','encounters') and not parts[0].isdecimal():continue
                if parts[0] in ('links','encounters') and parts[1] in ('12','59','60','61','62'):continue
                attempts=sorted(file.parent.glob('*/manifest.json'),key=lambda f:f.stat().st_mtime)
                if not attempts or not (attempts[-1].parent/'issues.json').is_file():continue
                complete=attempts[-1].parent/'issues.json'
                if json.loads(complete.read_bytes()).get('engine_exit') not in (0,1):continue
            else:
                if parts[0]!='frozen' or not parts[1].isdecimal() or parts[1]=='1798484701687618300':continue
                complete=root/'frozen'/parts[1]/'regression.json'
                if not complete.is_file() or json.loads(complete.read_bytes()).get('status')!='PASS':continue
            if max(complete.stat().st_mtime,(file.parent/'TarnowWalk.pck').stat().st_mtime)>time.time()-240:continue
            yield file,complete
args=argparse.ArgumentParser()
args.add_argument('--apply',action='store_true')
options=args.parse_args()
checks=list(candidates())
print('Eligible',len(checks),sum(f.stat().st_size for f,_ in checks),flush=True)
if not options.apply:raise SystemExit(0)
out=qa/'streets'/('loader_archive_'+str(time.time_ns())+'.jsonl')
with out.open('x',encoding='utf8') as log:
    log.write(json.dumps(dict(original=str(original),sha256=original_hash,size=size))+'\n')
    count=0
    for f,marker in checks:
        if f.resolve()!=f or not f.is_relative_to(qa/'streets') and not f.is_relative_to(qa/'motion'):continue
        if original.samefile(f):continue
        if f.stat().st_nlink!=1:continue
        stamp=f.stat().st_mtime_ns
        if digest(f)!=original_hash or f.stat().st_mtime_ns!=stamp:continue
        if not original.exists() or original.stat().st_size!=size:raise SystemExit('Original changed')
        log.write(json.dumps(dict(duplicate=str(f.relative_to(qa)),sha256=original_hash,completion=str(marker.relative_to(qa))))+'\n')
        log.flush()
        ref=f.parent/'engine.sha256'
        note=original_hash+'  '+Path(os.path.relpath(original,f.parent)).as_posix()+'\n'
        if ref.exists():
            if ref.is_symlink() or ref.read_text(encoding='ascii')!=note:continue
        else:ref.write_text(note,encoding='ascii')
        try:f.unlink()
        except OSError as e:
            log.write(json.dumps(dict(error=str(e),kept=str(f)))+'\n')
            continue
        count+=1
        if count%10==0:print('Reclaimed',count,size*count,flush=True)
    assert digest(original)==original_hash
    log.write(json.dumps(dict(source_verified=True,reclaimed=count*size,copies=count))+'\n')
    print('Original verified',count,size*count,out,flush=True)
