"""Capture the building audit without copying the export for every district."""
from pathlib import Path
import argparse
import json
import os
import re
import shutil
import subprocess
import time
from buildings import digest, game, qa, verify
from district import select

ROOT = game.parent


def run_capture(cmd,run,profile,log,timeout):
    """Stop only this export if the engine cannot run its QA script."""
    deadline=time.monotonic()+timeout
    offset=0
    tail=b""
    with subprocess.Popen(cmd,cwd=run,env=dict(os.environ,APPDATA=str(profile))) as child:
        try:
            while True:
                try:
                    code=child.wait(timeout=min(1.,max(0.,deadline-time.monotonic())))
                except subprocess.TimeoutExpired:
                    if time.monotonic()>=deadline:
                        raise subprocess.TimeoutExpired(cmd,timeout)
                    try:
                        with log.open("rb") as stream:
                            stream.seek(offset)
                            block=tail+stream.read()
                            offset=stream.tell()
                    except (FileNotFoundError,PermissionError):
                        continue
                    if b"SCRIPT ERROR:" in block or b"ERROR: Failed to load script" in block:
                        raise RuntimeError(f"Godot script failure in {log}")
                    tail=block[-30:]
                    continue
                if code:
                    raise subprocess.CalledProcessError(code,cmd)
                return
        finally:
            if child.poll() is None:
                child.kill()
                child.wait()


def batches(tag):
    yield 'sectorBema'+tag, '--views=772 --count=47 --revisit'
    yield 'sectorFix'+tag, '--views=0 --count=54 --revisit --facades'
    yield 'smoke'+tag, '--all-places'
    yield 'Rynek'+tag, '--views=0 --count=56 --revisit --crosscheck'
    yield 'sectorCenter'+tag, '--views=56 --count=34 --revisit'
    yield 'sectorCathedral'+tag, '--views=134 --count=23 --revisit'
    yield 'sectorKrakowska'+tag, '--views=445 --count=20 --revisit'
    yield 'sectorAdditional'+tag, '--views=54 --count=31 --revisit --facades'
    for i in range(10):
        ids, _ = select('remaining', i*72, 72)
        yield f'sectorRest{i+1:02}{tag}', '--views=0 --count=72 --revisit --only='+','.join(ids)


def check_combined(folder, flags, messages, survey=None):
    verify('QA660 END failures=0' in messages and messages.count(' PASS')==17,'gameplay checks')
    expected={'menu','board10','board21','board36','ollie','board','car','interior'}
    expected.update('place%02d'%i for i in range(13))
    verify({p.stem for p in folder.glob('*.jpg')}==expected,'gameplay images')
    frames=[json.loads(line) for line in (folder/'telemetry.jsonl').read_bytes().splitlines()]
    verify(expected<={f['id'] for f in frames},'gameplay telemetry')
    ids=flags.split('--only=')[1].split()[0].split(',')
    expected={'views/'+k+'-'+angle for k in ids for angle in ('front','left','right','detail','control')}
    if survey is None:
        survey=folder/'survey'
    photos=[json.loads(line) for line in (survey/'view-0000.jsonl').read_bytes().splitlines()]
    keys=[f['id'] for f in photos]
    verify(len(keys)==len(set(keys)) and {k for k in keys if k.startswith('views/')}==expected,
           'duplicate, missing or unexpected views')
    verify(len(keys)==len(expected)+(91 if '--crosscheck' in flags else 0),'wrong photo count')
    verify({p.relative_to(survey).with_suffix('').as_posix() for p in survey.rglob('*.jpg')}==set(keys),
           'photographs do not match telemetry')
    for f in photos+frames:
        verify(f['renderer']=='forward_plus' and f['fullscreen'] in (3,4)
               and f['quality']==f['profile']==2 and f['size']==[1920,1080],f['id'])
    for image in [*folder.glob('*.jpg'),*survey.rglob('*.jpg')]:
        with image.open('rb') as stream:
            verify(image.stat().st_size>10000 and stream.read(2)==b'\xff\xd8',image)
            stream.seek(-2,2)
            verify(stream.read(2)==b'\xff\xd9',image)


PROBE_FILES=('parcels.jsonl','utility.csv','surfaces.bin','surfaces.json')
SHOP_VIEWS=('E424','E3B3','E2B5')


def verify_inventory(run, messages, *, bundled=False):
    prefix='TW660 geometry cache '
    receipts=[json.loads(line[len(prefix):]) for line in messages if line.startswith(prefix)]
    if bundled:
        verify(all((run/p).is_file() for p in PROBE_FILES),'missing probe output')
        verify(messages.count('TW660 measured 985 parcels')==1 and
               sum(line.startswith('TW660 hotel traversal ') for line in messages)==1,'incomplete inspection')
        counts=[sum(line.startswith('TW660 '+field+' ') for line in messages)
                for field in ('cell','bay','access path')]
        totals=[json.loads(line.removeprefix('TW660 access totals ')) for line in messages
                if line.startswith('TW660 access totals ')]
        verify(all(counts) and totals==[counts] and
               sum(line.startswith('TW660 hall carvings ') for line in messages)==1,'incomplete facade measurements')
    if bundled or receipts or any((run/p).exists() for p in PROBE_FILES[2:]):
        verify(receipts==[[len(json.loads((run/'surfaces.json').read_bytes())),
                           digest(run/'surfaces.bin'),digest(run/'surfaces.json')]],'surface snapshot')
    data=(run/'parcels.jsonl').read_bytes().splitlines()
    verify(len(data)==len({json.loads(s)['id'] for s in data})==985,'inventory')
    failures={r["id"]:r["issues"] for r in map(json.loads,data) if r.get("issues")}
    verify(not failures,failures)


def capture(run, sha, label, flags):
    dest = qa/label
    probe = flags is None
    bundled=bool(flags and '--inspect-city' in flags.split())
    outputs = PROBE_FILES if probe else (('captures',*PROBE_FILES) if bundled else ('captures',))
    if bundled:
        verify(label.startswith('combined') and '--after-smoke' in flags,'combined inspection only')
        probe_dir=qa/('probe'+label.removeprefix('combined'))
        verify(not probe_dir.exists(),'existing inspection')
    pack = run/'TarnowWalk.pck'
    verify(sha == digest(pack), 'export changed')
    if dest.exists():
        verify((dest/'pck.sha256').read_text().strip()==sha, 'mismatched or interrupted capture')
        print('already recorded', label, flush=True)
        return
    verify(shutil.disk_usage(run).free>1_000_000_000, 'low disk space')
    for leaf in outputs:
        verify(not (run/leaf).exists(), 'unfinished capture '+leaf)
    log = run/(label+'.log')
    verify(not log.exists(), log)
    profile = qa/('userdata' if not probe else 'probe-profile')
    args = ['--headless','--fixed-fps','60'] if probe else ['--fullscreen']
    opts = ['--tw-probe','--expanded','--inspect'] if probe else ['--qa660',*flags.split()]
    mixed = bool(flags and '--after-smoke' in flags)
    whole = bool(flags and '--count=985 ' in flags)
    cmd = [str(run/'TarnowWalk.exe'),*args,'--log-file',str(log),'--quit-after',
           '380' if probe else ('49000' if whole or mixed else '3900'),'--',*opts]
    run_capture(cmd,run,profile,log,3600 if whole else 480)
    verify(sha == digest(pack),'changed during run')
    messages = log.read_text('utf-8-sig').splitlines()
    problems = [s for s in messages if any(w in s for w in ('ERROR:', 'WARNING:', 'NO FLOOR',' FAIL'))]
    verify(not problems, problems[:5])
    if probe or bundled:
        verify_inventory(run,messages,bundled=bundled)
    if probe:
        dest.mkdir()
        for leaf in outputs:
            if (run/leaf).exists():
                (run/leaf).rename(dest/leaf)
    else:
        folder = run/'captures'
        count = len(list(folder.rglob('*.jpg')))
        if mixed:
            check_combined(folder,flags,'\n'.join(messages))
        elif '--count=' in flags:
            n=int(re.search(r'--count=(\d+)',flags)[1])
            verify(len(list((folder/'views').glob('*.jpg')))==5*n, 'missing views')
        verify(count>0, 'empty batch')
        if bundled:
            probe_dir.mkdir()
            for name in PROBE_FILES:
                (run/name).rename(probe_dir/name)
            shutil.copyfile(log,probe_dir/'engine.log')
            (probe_dir/'pck.sha256').write_text(sha)
        folder.rename(dest)
    log.rename(dest/'engine.log')
    (dest/'pck.sha256').write_text(sha)
    print(label, '985 records' if probe else str(count)+' frames', sha, flush=True)


def groups(tag):
    """Match the legacy per-sector layout and telemetry offsets."""
    for label,flags in batches(tag):
        if '--all-places' in flags:
            continue
        count=int(re.search(r'--count=(\d+)',flags)[1])
        start=int(re.search(r'--views=(\d+)',flags)[1])
        if '--only=' in flags:
            ids=flags.split('--only=')[1].split(',')
        else:
            ids,start=select('facade_review' if '--facades' in flags else 'revisit',start,count)
        verify(len(ids)==count,label)
        yield label,ids,start,'--crosscheck' in flags


def partition(folder,sha,plan):
    """Route unmodified telemetry lines and frames to the existing validators."""
    verify((folder/'pck.sha256').read_text().strip()==sha,'different capture package')
    log=folder/'engine.log'
    telemetry={}
    for line in (folder/'view-0000.jsonl').read_bytes().splitlines(keepends=True):
        row=json.loads(line)
        key=row['id']
        verify(key not in telemetry,'duplicate frame '+key)
        verify(row['renderer']=='forward_plus' and row['fullscreen'] in (3,4)
               and row['profile']==row['quality']==2 and row['size']==[1920,1080],key)
        telemetry[key]=line
    proofs=[key for key in telemetry if re.fullmatch(r'proof-[\w-]+',key)]
    verify(len(proofs)==91*sum(proof for _,_,_,proof in plan),'proof frames')
    assigned=set()
    jobs=[]
    for label,ids,offset,proof in plan:
        names=['views/'+key+'-'+side for key in ids for side in ('front','left','right','detail','control')]
        if proof:
            names.extend(proofs)
        verify(not assigned.intersection(names) and len(set(names))==len(names),label)
        assigned.update(names)
        jobs.append((label,names,offset))
    verify(assigned==telemetry.keys(),'unexpected or missing telemetry')
    for label,names,offset in jobs:
        dest=folder.parent/label
        index=dest/f'view-{offset:04}.jsonl'
        stream=b''.join(telemetry[key] for key in names)
        stamp=dest/'pck.sha256'
        if stamp.exists():
            verify(stamp.read_text().strip()==sha and index.read_bytes()==stream,label)
        (dest/'views').mkdir(parents=True,exist_ok=True)
        for key in names:
            image=Path(key+'.jpg')
            source,target=folder/image,dest/image
            # A resumed partition can find a frame in either location, never both.
            verify(source.is_file()!=target.is_file(),key)
            if source.is_file():
                source.rename(target)
            verify(target.stat().st_size>0,key)
        if not stamp.exists():
            index.write_bytes(stream)
            shutil.copyfile(log,dest/'engine.log')
            stamp.write_text(sha)
        print(label,len(names),'frames',sha,flush=True)


def targeted_ids(ids,probe,sha):
    """Include required projection checks for this exact survey before rendering."""
    stamp=probe/'pck.sha256'
    if not stamp.exists():
        return ids
    verify(stamp.read_text().strip()==sha,'survey belongs to another PCK')
    with (probe/'engine.log').open(encoding='utf-8-sig') as log:
        if any(line.startswith('TW660 Burek shops ') for line in log):
            return ids+[k for k in SHOP_VIEWS if k not in ids]
    return ids


def combined(run,tag,sha,ids,full=False,*,daylight=False,inspect_city=False):
    verify(ids and len(ids)==len(set(ids)) and set(ids)<=set(select('revisit',0,985)[0]),'invalid IDs')
    folder=qa/('combined'+tag)
    if inspect_city:
        # The probe report is not yet available when the camera plan is
        # created. Include all mandatory storefront shots from the outset.
        ids=ids+[k for k in SHOP_VIEWS if k not in ids]
    if not full and not folder.exists():
        planned=targeted_ids(ids,qa/('probe'+tag),sha)
        if planned!=ids:
            print('Including mandatory shop views:',','.join(planned[len(ids):]),flush=True)
            ids=planned
    elif not full and (folder/'plan.txt').exists():
        # A retry may supply the original short list. Only extend it
        # when this reproduces the saved plan exactly.
        original=(folder/'plan.txt').read_text().split('--only=')[-1].split(',')
        if original!=ids:
            verify(targeted_ids(ids,qa/('probe'+tag),sha)==original,'different targets')
            ids=original
    smoke=qa/('smoke'+tag)
    survey=qa/(('series' if full else 'yard')+tag)
    flags='--all-places --after-smoke --views=0 --revisit --count='+str(len(ids))
    if daylight:flags+=' --survey-daylight'
    if inspect_city:flags+=' --inspect-city --inspect'
    if full:
        flags+=' --crosscheck'
    flags+=' --only='+','.join(ids)
    if not folder.exists():
        verify(not smoke.exists() and not survey.exists(),'existing session')
        capture(run,sha,folder.name,flags)
        (folder/'plan.txt').write_text(flags)
    verify((folder/'plan.txt').read_text()==flags and (folder/'pck.sha256').read_text()==sha,
           'different combined session')
    if inspect_city:
        probe=qa/('probe'+tag)
        verify((probe/'pck.sha256').read_text()==sha and
               digest(probe/'engine.log')==digest(folder/'engine.log'),'different inspection')
    if not survey.exists():
        (folder/'survey').rename(survey)
    smoke.mkdir(exist_ok=True)
    for path in [*folder.glob('*.jpg'),folder/'telemetry.jsonl']:
        if path.exists():
            verify(not (smoke/path.name).exists(),path)
            path.rename(smoke/path.name)
    for target in [smoke,survey]:
        for name in ['engine.log','pck.sha256']:
            path=target/name
            if not path.exists():
                shutil.copyfile(folder/name,path)
            verify(digest(path)==digest(folder/name),path)
    verify(len(list(smoke.glob('*.jpg')))==21 and (smoke/'telemetry.jsonl').is_file(),'incomplete smoke')
    verify((survey/'view-0000.jsonl').is_file(),'missing survey')


def series(run,tag,sha,merge=False):
    # Gameplay has a separate launch path. All 17 photographic sectors
    # share one fullscreen session, including the 91 cross-checks.
    tagdir=qa/('series'+tag)
    plan=list(groups(tag))
    ids=[k for _,keys,_,_ in plan for k in keys]
    verify(len(ids)==len(set(ids))==985 and set(ids)==set(select('revisit',0,985)[0]),'survey IDs')
    if not tagdir.exists():
        verify(not any((qa/label).exists() for label,*_ in plan),'mixed capture modes')
    if merge:
        combined(run,tag,sha,ids,True)
    else:
        capture(run,sha,tagdir.name,'--views=0 --count=985 --revisit --crosscheck --only='+','.join(ids))
    partition(tagdir,sha,plan)
    if not merge:
        capture(run,sha,'smoke'+tag,'--all-places')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('tag')
    parser.add_argument('--preview',action='store_true')
    parser.add_argument('--only')
    parser.add_argument('--probe',action='store_true')
    parser.add_argument('--inspect-city',action='store_true',help='Include geometry and hotel traversal in a targeted gameplay and photo run.')
    parser.add_argument('--daylight',action='store_true',help='Use summer daylight during the targeted survey only.')
    parser.add_argument('--combined',action=argparse.BooleanOptionalAction,default=None,
                        help='share gameplay and photography (default for fresh full audits)')
    parser.add_argument('--unpacked',action='store_true',help='use qa/<tag>/unpacked from package660')
    parser.add_argument('--per-sector',action='store_true',help='resume an older multi-launch run')
    args = parser.parse_args()
    verify(re.fullmatch('[A-Za-z0-9]+',args.tag),'batch name')
    run = qa/'previewAR' if args.preview else ROOT/'run'
    if args.unpacked:
        verify(not args.preview,'choose one package')
        run=qa/args.tag/'unpacked'
    verify(not args.combined or not (args.probe or args.per_sector),'incompatible options')
    verify(not args.daylight or (args.combined and args.only),'daylight requires --combined --only')
    verify(not args.inspect_city or (args.combined and args.only and args.unpacked),'inspection requires --unpacked --combined --only')
    sha = digest(run/'TarnowWalk.pck')
    if args.probe:
        capture(run,sha,'probe'+args.tag,None)
    elif args.only:
        ids = args.only.split(',')
        verify(len(ids)==len(set(ids)) and set(ids)<=set(select('revisit',0,985)[0]),'invalid IDs')
        if args.combined:
            combined(run,args.tag,sha,ids,daylight=args.daylight,inspect_city=args.inspect_city)
        else:
            capture(run,sha,'yard'+args.tag,f'--views=0 --count={len(ids)} --revisit --only='+args.only)
    else:
        verify(not args.preview and (qa/('probe'+args.tag)/'pck.sha256').read_text().strip()==sha, 'probe first')
        if args.per_sector or (not (qa/('series'+args.tag)).exists()
                               and any((qa/label).exists() for label,*_ in groups(args.tag))):
            for label,flags in batches(args.tag):
                capture(run,sha,label,flags)
        else:
            merge=args.combined
            if merge is None:
                merge=(qa/('combined'+args.tag)).exists() or not (qa/('series'+args.tag)).exists()
            series(run,args.tag,sha,merge)
