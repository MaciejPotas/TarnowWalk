"""Lossless archive of old local probe packs, with a byte-verified restore.

python game/qa/pack_history.py restore structuresB
The original Windows export, screenshots, telemetry and any packs used in
independent decisions stay in place. No links or external storage required.
"""
import csv, hashlib, io, json, os, re, struct, sys, time, zlib
from pathlib import Path

root=Path(__file__).resolve().parents[2]
qa=root/'qa'
pool=qa/'history'/'blocks'

def sha(b):
    return hashlib.sha256(b).hexdigest()

def spans(file):
    header=file.read(112)
    if header[:4]!=b'GDPC':raise ValueError('Bad pack')
    start,index=struct.unpack_from('<QQ',header,24)
    file.seek(index)
    get=lambda:struct.unpack('<I',file.read(4))[0]
    regions=[]
    for i in range(get()):
        file.read(get())
        offset,length,md,flags=struct.unpack('<QQ16sI',file.read(36))
        if flags or start+offset+length>index:raise ValueError('Unsupported entry')
        regions.append((start+offset,length))
    cursor=0
    for offset,length in sorted(regions):
        if cursor>offset:raise ValueError('Overlapping resources')
        if offset>cursor:yield cursor,offset-cursor
        if length:yield offset,length
        cursor=offset+length
    yield cursor,file.seek(0,2)-cursor

def reconstruct(manifest,stream=None):
    h=hashlib.sha256()
    for key in manifest['parts']:
        if not re.fullmatch('[a-f0-9]{64}',key):raise ValueError('Bad block')
        data=zlib.decompress((pool/key).read_bytes())
        if sha(data)!=key:raise ValueError('Corrupt block')
        h.update(data)
        if stream is not None:stream.write(data)
    if h.hexdigest()!=manifest['sha256']:raise ValueError('Restore hash mismatch')

def archive(file,known):
    before=file.stat()
    manifest={'parts':[]}
    h=hashlib.sha256()
    with file.open('rb') as f:
        for offset,n in spans(f):
            f.seek(offset)
            data=f.read(n)
            h.update(data)
            key=sha(data)
            dest=pool/key
            if key not in known:
                if not dest.exists():
                    part=dest.with_suffix('.tmp')
                    with part.open('xb') as out:
                        out.write(zlib.compress(data,1))
                        out.flush()
                        os.fsync(out.fileno())
                    part.replace(dest)
                known.add(key)
            manifest['parts'].append(key)
    manifest['sha256']=h.hexdigest()
    index=file.with_suffix('.history.json')
    if index.exists():raise ValueError(index)
    with index.open('x') as out:
        json.dump(manifest,out)
        out.flush()
        os.fsync(out.fileno())
    # Read all compressed blocks back, including every shared resource.
    reconstruct(json.loads(index.read_bytes()))
    with file.open('rb') as f:
        if hashlib.file_digest(f,'sha256').hexdigest()!=h.hexdigest():raise ValueError(file)
    now=file.stat()
    if (now.st_ino,now.st_size,now.st_mtime_ns)!=(before.st_ino,before.st_size,before.st_mtime_ns):raise ValueError('changed')
    if now.st_nlink!=1 or file.resolve()!=file or file.is_symlink():raise ValueError(file)
    file.unlink()
    print(file.parent.name,h.hexdigest(),now.st_size,flush=True)

def target(name):
    if not re.fullmatch('(?:structures|check)[A-Za-z0-9_]*',name):raise ValueError(name)
    folder=qa/name
    if folder.resolve()!=folder or folder.is_symlink():raise ValueError(folder)
    return folder/'TarnowWalk.pck'

def main():
    if sys.argv[1]=='restore':
        path=target(sys.argv[2])
        temp=path.with_suffix('.restore')
        with temp.open('xb') as out:
            reconstruct(json.loads(path.with_suffix('.history.json').read_bytes()),out)
        if path.exists():raise ValueError('Already restored')
        temp.rename(path)
        return
    if sys.argv[1]!='archive':raise ValueError('archive or restore')
    used=set()
    for ledger in (root/'ref/audit').glob('*/decisions.csv'):
        with ledger.open(encoding='utf-8-sig') as source:
            for record in csv.DictReader(source):used.add(record.get('physics_stage'))
    pool.mkdir(exist_ok=True,parents=True)
    if pool.resolve()!=pool:raise ValueError(pool)
    known=set()
    count=0
    for folder in sorted(qa.iterdir()):
        if not re.fullmatch('(?:structures|check)[A-Za-z0-9_]*',folder.name) or folder.name in used:continue
        pack=target(folder.name)
        if not pack.is_file() or pack.resolve()!=pack or pack.is_symlink():continue
        if pack.with_suffix('.history.json').exists() or (folder/'captures').exists():continue
        if time.time()-max(pack.stat().st_mtime,folder.stat().st_mtime)<7200:continue
        if pack.stat().st_nlink!=1:continue
        archive(pack,known)
        count+=1
        if count>=int(sys.argv[2]):break

if __name__=='__main__':main()
