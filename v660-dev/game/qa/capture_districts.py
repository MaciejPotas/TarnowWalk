"""Capture the building audit without copying the export for every district."""
from pathlib import Path
import argparse
import json
import os
import re
import shutil
import subprocess
from buildings import digest, game, qa, verify
from district import select

ROOT = game.parent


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


def capture(run, sha, label, flags):
    dest = qa/label
    probe = flags is None
    outputs = ['parcels.jsonl', 'utility.csv'] if probe else ['captures']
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
    whole = bool(flags and '--count=985 ' in flags)
    cmd = [str(run/'TarnowWalk.exe'),*args,'--log-file',str(log),'--quit-after',
           '380' if probe else ('49000' if whole else '3900'),'--',*opts]
    subprocess.run(cmd, cwd=run, env=dict(os.environ,APPDATA=str(profile)),timeout=3600 if whole else 480,check=True)
    verify(sha == digest(pack),'changed during run')
    messages = log.read_text('utf-8-sig').splitlines()
    problems = [s for s in messages if any(w in s for w in ('ERROR:', 'WARNING:', 'NO FLOOR',' FAIL'))]
    verify(not problems, problems[:5])
    if probe:
        data = (run/outputs[0]).read_bytes().splitlines()
        verify(len(data)==len({json.loads(s)['id'] for s in data})==985,'inventory')
        dest.mkdir()
        for leaf in outputs:
            if (run/leaf).exists():
                (run/leaf).rename(dest/leaf)
    else:
        folder = run/'captures'
        count = len(list(folder.rglob('*.jpg')))
        if '--count=' in flags:
            n=int(re.search(r'--count=(\d+)',flags)[1])
            verify(len(list((folder/'views').glob('*.jpg')))==5*n, 'missing views')
        verify(count>0, 'empty batch')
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


def series(run,tag,sha):
    # Gameplay has a separate launch path. All 17 photographic sectors
    # share one fullscreen session, including the 91 cross-checks.
    tagdir=qa/('series'+tag)
    plan=list(groups(tag))
    ids=[k for _,keys,_,_ in plan for k in keys]
    verify(len(ids)==len(set(ids))==985 and set(ids)==set(select('revisit',0,985)[0]),'survey IDs')
    if not tagdir.exists():
        verify(not any((qa/label).exists() for label,*_ in plan),'mixed capture modes')
    capture(run,sha,tagdir.name,'--views=0 --count=985 --revisit --crosscheck --only='+','.join(ids))
    partition(tagdir,sha,plan)
    capture(run,sha,'smoke'+tag,'--all-places')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('tag')
    parser.add_argument('--preview',action='store_true')
    parser.add_argument('--only')
    parser.add_argument('--probe',action='store_true')
    parser.add_argument('--per-sector',action='store_true',help='resume an older multi-launch run')
    args = parser.parse_args()
    verify(re.fullmatch('[A-Za-z0-9]+',args.tag),'batch name')
    run = qa/'previewAR' if args.preview else ROOT/'run'
    sha = digest(run/'TarnowWalk.pck')
    if args.probe:
        capture(run,sha,'probe'+args.tag,None)
    elif args.only:
        ids = args.only.split(',')
        verify(len(ids)==len(set(ids)) and set(ids)<=set(select('revisit',0,985)[0]),'invalid IDs')
        capture(run,sha,'yard'+args.tag,f'--views=0 --count={len(ids)} --revisit --only='+args.only)
    else:
        verify(not args.preview and (qa/('probe'+args.tag)/'pck.sha256').read_text().strip()==sha, 'probe first')
        if args.per_sector or (not (qa/('series'+args.tag)).exists()
                               and any((qa/label).exists() for label,*_ in groups(args.tag))):
            for label,flags in batches(args.tag):
                capture(run,sha,label,flags)
        else:
            series(run,args.tag,sha)
