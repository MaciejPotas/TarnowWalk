"""Preserve the exact test overlay alongside its traces. Never archive a different build."""
from pathlib import Path
import argparse,hashlib,json,zipfile
from evidence import base,sha,write

def preserve(folder,source=None):
    folder=folder.resolve()
    if not folder.is_relative_to(base.resolve()):raise ValueError('outside QA')
    lane=folder.parent
    if source is None:source=lane.parent/'src'
    package=sha(lane/'TarnowWalk.pck')
    if package[:14]!=folder.name.split('-')[0]:raise ValueError('lane contains another PCK')
    manifest=json.loads((folder/'manifest.json').read_bytes())
    all_files={p.relative_to(source).as_posix():p for p in source.rglob('*') if p.is_file()}
    digest={name:sha(path) for name,path in sorted(all_files.items())}
    if any(digest.get(name)!=value for name,value in manifest['files'].items()):
        raise ValueError('overlay changed')
    if digest['v660/probe.gd']!=sha(folder/'pilot.gd') or digest['v660/pilot.json']!=sha(folder/'pilot.json'):
        raise ValueError('controller or tasks changed')
    archive=folder/'source.zip'
    if not archive.exists():
        with zipfile.ZipFile(archive,'x',compression=zipfile.ZIP_DEFLATED,compresslevel=2) as z:
            for name in digest:z.write(all_files[name],name)
    with zipfile.ZipFile(archive) as z:
        if set(z.namelist())!=set(digest):raise ValueError('manifest mismatch')
        if any(hashlib.sha256(z.read(name)).hexdigest()!=value for name,value in digest.items()):
            raise ValueError('archive mismatch')
    metadata=dict(revision=manifest['revision'],pck_sha256=package,executable_sha256=sha(lane/'TarnowWalk.exe'),
                  source_zip_sha256=sha(archive),overlay_sha256=digest)
    if (folder/'source.json').exists():
        if json.loads((folder/'source.json').read_bytes())!=metadata:raise ValueError('source record changed')
    else:write(folder/'source.json',metadata)

if __name__=='__main__':
    args=argparse.ArgumentParser()
    args.add_argument('runs',nargs='+')
    for run in args.parse_args().runs:
        preserve(base/run)
        print(run,'overlay verified')
