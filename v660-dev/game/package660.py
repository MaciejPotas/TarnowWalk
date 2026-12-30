"""Reproducible candidate packaging. Verifies a fresh extraction in the target renderer."""
import argparse, csv, hashlib, json, os, shutil, subprocess, sys, time, zipfile
from pathlib import Path
import build660
from qa import retention660

game=Path(__file__).resolve().parent
workspace=game.parent
parser=argparse.ArgumentParser()
parser.add_argument('revision',type=str)
parser.add_argument('--stage',choices=['prepare','play','rescore','cadence','sources','snapshot','all'],default='all')
parser.add_argument('--campaign',help='Use the exact source snapshot of a driving campaign')
parser.add_argument('--candidate',help='Prepare from an isolated qa/<candidate>/game while a street campaign runs.')
args=parser.parse_args()
if args.candidate and (not args.candidate.isalnum() or args.campaign or args.stage not in ('prepare','snapshot')):
 raise SystemExit('Use --candidate only for prepare or snapshot.')
if args.campaign and not args.campaign.isdecimal():raise SystemExit('Expected campaign number')
if not args.revision.isalnum():raise SystemExit('Use an alphanumeric revision name')
revision=args.revision
target=workspace/'qa'/revision
stage=target/'stage'
root=target/'unpacked'
zipname='TarnowWalk-6.6.0-dev-Windows-x64.zip'
manifest=target/'manifest.json'
def sha(p):
 with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def isolated_game():
 staged=(workspace/'qa'/args.candidate/'game').resolve()
 if not staged.is_relative_to((workspace/'qa').resolve()) or sha(staged/'build660.py')!=sha(game/'build660.py'):
  raise ValueError('Different staging root or builder')
 return staged
def archive(file,paths,parent):
 with zipfile.ZipFile(file,'x',zipfile.ZIP_DEFLATED,compresslevel=2) as z:
  for path in sorted(set(paths)):
   if path.is_dir() and path.name=='music':
    z.mkdir(path.relative_to(parent).as_posix()+'/')
    continue
   if not path.is_file():continue
   z.write(path,path.relative_to(target/"snapshot") if (target/"snapshot") in path.parents else path.relative_to(parent),zipfile.ZIP_STORED if path.suffix in ['.jpg','.png','.gz'] else zipfile.ZIP_DEFLATED)
 with zipfile.ZipFile(file) as z:
  error=z.testzip()
  if error:raise ValueError(error)
 print(file,sha(file),flush=True)
def prepare():
 from qa.check_scopes import check
 check(isolated_game() if args.candidate else game)
 target.mkdir(parents=True,exist_ok=False)
 guard.touch(exist_ok=False)
 snap=target/'snapshot/game'
 shutil.copytree(game,snap,ignore=shutil.ignore_patterns('.git','__pycache__','*.tmp','terrain.next'))
 if args.candidate:
  staged=isolated_game()
  for sub in ('k63','citylife','v660'):
   def inputs(folder):
    return {f.relative_to(folder):sha(f) for f in folder.rglob('*') if f.is_file() and '__pycache__' not in f.parts}
   expected=inputs(staged/sub)
   if not expected or inputs(snap/sub).keys()-expected.keys():
    raise ValueError('Incomplete candidate '+sub)
   shutil.copytree(staged/sub,snap/sub,dirs_exist_ok=True,ignore=shutil.ignore_patterns('__pycache__'))
   if inputs(snap/sub)!=expected or inputs(staged/sub)!=expected:raise ValueError('Unstable candidate '+sub)
 if args.campaign:
  frozen=workspace/'qa/streets/campaigns'/args.campaign/'src'
  if not (frozen.parent/'freeze.json').exists():raise FileNotFoundError(frozen.parent/'freeze.json')
  spec=json.loads((frozen.parent/'freeze.json').read_bytes())
  if any(sha(frozen/p)!=h for p,h in spec['files'].items()):raise ValueError('Frozen files changed before export')
  for sub in ('k63','citylife','v660','qa/streets'):
   def inventory(path):return {p.relative_to(path):sha(p) for p in path.rglob('*') if p.is_file() and '__pycache__' not in p.parts}
   source=inventory(frozen/sub)
   if not source:raise ValueError('No frozen data '+sub)
   if sub!='qa/streets' and inventory(snap/sub).keys()-source.keys():raise ValueError('Additional files after freeze '+sub)
   shutil.copytree(frozen/sub,snap/sub,dirs_exist_ok=True,ignore=shutil.ignore_patterns('__pycache__'))
   if any(sha(snap/sub/k)!=v for k,v in source.items()):raise ValueError(sub)
  shutil.copyfile(frozen/'build660.py',snap/'build660.py')
  if sha(snap/'build660.py')!=sha(game/'build660.py'):raise ValueError('Builder changed')
  shutil.copyfile(frozen.parent/'freeze.json',snap/'docs/v660/freeze.json')
 build660.root=snap
 build660.build(workspace/'base',stage)
 (stage/'CREDITS.txt').write_bytes((workspace/'base/CREDITS.txt').read_bytes()+b'\r\nTarnow Walk 3D 6.6 development: additional survey geometry, controls and models. OpenStreetMap contributors (ODbL), https://www.openstreetmap.org/copyright and GUGiK LoD2, CC BY 4.0.\r\n')
 archive(target/zipname,stage.rglob('*'),stage)
 with zipfile.ZipFile(target/zipname) as z:z.extractall(root)
 files={p.relative_to(stage).as_posix():sha(p) for p in stage.rglob('*') if p.is_file()}
 if not all(sha(root/p)==h for p,h in files.items()):raise ValueError("Unpacked payload differs")
 data=dict(revision=revision,campaign=args.campaign,files=files,archive=sha(target/zipname),source={p.relative_to(snap).as_posix():sha(p) for sub in ('k63','citylife','v660') for p in (snap/sub).rglob('*') if p.is_file()})
 manifest.write_text(json.dumps(data,indent=2))
 retention660.remember(target, target/"snapshot")
def play():
 data=json.loads(manifest.read_bytes())
 if (root/(revision+'.log')).exists():raise FileExistsError('Keep previous evidence')
 if any(sha(root/p)!=h for p,h in data['files'].items()):raise ValueError('Unpacked files changed')
 user=workspace/'qa/userdata'
 env=dict(os.environ,APPDATA=str(user))
 start=time.perf_counter()
 proc=subprocess.run([str(root/'TarnowWalk.exe'),'--fullscreen','--log-file',str(root/(revision+'.log')),'--quit-after','2400','--','--qa660','--all-places'],cwd=root,env=env,timeout=300)
 duration=time.perf_counter()-start
 (target/'launch.json').write_text(json.dumps({'seconds':duration,'exit':proc.returncode}))
 rescore()
def rescore():
 data=json.loads(manifest.read_bytes())
 if any(sha(root/p)!=h for p,h in data['files'].items()):raise ValueError('Unpacked files changed')
 log=root/(revision+'.log')
 history=log.read_text(encoding="utf-8")
 if 'QA660 END failures=0' not in history or 'ERROR:' in history:raise ValueError('Launch was not successful')
 launch=target/'launch.json'
 # Older uninstrumented launches only have engine telemetry and file timestamps.
 measured=json.loads(launch.read_bytes()) if launch.exists() else {}
 duration=measured.get('seconds')
 subprocess.run([sys.executable,'-X','utf8',str(game/'report660.py'),str(root),revision],check=True)
 result=json.loads((game/'docs/v660/validation_results.json').read_bytes())
 rows=[json.loads(line) for line in (root/'captures/telemetry.jsonl').read_text(encoding='utf8').splitlines()]
 images=[p.name for p in (root/'captures').glob('*.jpg') if p.stat().st_size>10000]
 checks={'exit':measured.get('exit')==0,'startup':result['smoke_complete'],'telemetry':bool(rows),
 'fullscreen':all(r['fullscreen']==3 and r['quality']==r['profile']==2 for r in rows),
 'renderer':all(r['renderer']=='forward_plus' for r in rows),
 'all_starts':all('place%02d.jpg'%i in images for i in range(13)),
 'controls':all(f+'.jpg' in images for f in ('menu','board','ollie','car','interior'))}
 data.update(checks=checks,seconds=duration,adapter=rows[0]['adapter'],video_bytes=max(r['video_bytes'] for r in rows),images=images,first_capture_ms=rows[0]['time_us']/1000)
 manifest.write_text(json.dumps(data,indent=2))
 print(checks,flush=True)
 if not all(checks.values()):raise SystemExit(1)
def cadence():
 data=json.loads(manifest.read_bytes())
 if not all(data.get('checks',{}).values()) or not data.get('checks'):raise ValueError("Check launch first")
 if any(sha(root/p)!=h for p,h in data['files'].items()):raise ValueError('Unpacked files changed')
 log=root/'cadence.log'
 if log.exists():raise FileExistsError(log)
 telemetry=root/'captures/telemetry.jsonl'
 telemetry.rename(root/'captures/startup.jsonl')
 try:
  subprocess.run([str(root/'TarnowWalk.exe'),'--fullscreen','--log-file',str(log),'--quit-after','3000','--','--qa660','--cadence'],cwd=root,env=dict(os.environ,APPDATA=str(workspace/'qa/userdata')),timeout=300,check=True)
 finally:
  if telemetry.exists():telemetry.rename(root/'captures/rate_trace.jsonl')
  (root/'captures/startup.jsonl').rename(telemetry)
 logs=log.read_text(encoding="utf-8")
 if 'TW660 CADENCE failures=0' not in logs or any(q in logs for q in ['ERROR:','WARNING:']):raise ValueError('Review cadence log')
 trace=[json.loads(line) for line in (root/'captures/rate_trace.jsonl').read_text(encoding="utf8").splitlines()]
 if not trace or any(r['fullscreen']!=3 or r['quality']!=2 or r['profile']!=2 for r in trace):raise ValueError('Profile changed')
 entries=[json.loads(line) for line in (root/'captures/cadence.jsonl').read_text(encoding="utf8").splitlines()]
 if len(entries)!=6:raise ValueError('Incomplete rate test')
 for mode in ('car','board'):
  runs=[r for r in entries if r['id'].startswith(mode)]
  rates=[r['measured_fps'] for r in runs]
  distances=[r['distance'] for r in runs]
  print(mode,rates,distances,flush=True)
  if {r['limit'] for r in runs}!={30,60,120} or max(rates)-min(rates)<5 or min(distances)<=.5 or max(distances)/min(distances)>1.05:raise ValueError('Inconsistent motion, inspect the traces')
 data['cadence']=entries
 manifest.write_text(json.dumps(data,indent=2))
 subprocess.run([sys.executable,'-X','utf8',str(game/'report660.py'),str(root),revision],check=True)
def snapshot():
 # Standalone rebuild kit for a targeted development export. The full
 # geographic archive and release review remain separate.
 data=json.loads(manifest.read_bytes())
 snap=target/'snapshot/game'
 production=('k63','citylife','v660')
 for folder in (isolated_game() if args.candidate else game,snap):
  current={p.relative_to(folder).as_posix():sha(p) for sub in ('k63','citylife','v660')
           for p in (folder/sub).rglob('*') if p.is_file()}
  if data['source']!=current:raise ValueError('Different production source '+str(folder))
 if sha(game/'build660.py')!=sha(snap/'build660.py'):raise ValueError('Different builder')
 # Runtime files always come from the verified export snapshot. Include current
 # tooling and QA receipts without mixing runtime revisions in the rebuild kit.
 paths=[p for p in game.rglob('*') if p.is_file() and p.relative_to(game).parts[0] not in production
        and not {'.git','__pycache__','.venv'}.intersection(p.parts)
        and p.suffix.lower() not in ('.tmp','.pyc','.next')]
 paths.extend(snap/p for p in data['source'])
 base=workspace/'base'
 paths.extend(base/name for name in ('TarnowWalk.exe','TarnowWalk.pck','CREDITS.txt'))
 paths.extend((base/'licenses').rglob('*'))
 paths.extend([base/'music',manifest])
 file=target/f'TarnowWalk-6.6.0-dev-{revision}-Sources.zip'
 archive(file,paths,workspace)
 rebuild=target/'rebuild-kit'
 rebuild.mkdir()
 with zipfile.ZipFile(file) as z:z.extractall(rebuild)
 subprocess.run([sys.executable,'-B','game/build660.py','base','run'],cwd=rebuild,check=True)
 for name in ('TarnowWalk.exe','TarnowWalk.pck'):
  if sha(rebuild/'run'/name)!=data['files'][name]:raise ValueError('Rebuild mismatch '+name)
 retention660.remember(target, file, rebuild)
 print('Source kit verified',flush=True)

def sources():
 data=json.loads(manifest.read_bytes())
 snap=target/'snapshot/game'
 current={p.relative_to(snap).as_posix():sha(p) for sub in ('k63','citylife','v660') for p in (snap/sub).rglob('*') if p.is_file()}
 if data['source']!=current:raise ValueError('Different source revision. Prepare a new candidate.')
 shutil.copytree(game/'docs',snap/'docs',dirs_exist_ok=True)
 paths=list(snap.rglob('*'))
 paths.extend((workspace/'ref/TarnowWalk/geodata').rglob('*'))
 paths.extend((workspace/'ref/audit').glob('*.csv'))
 paths.extend(p for p in (workspace/'base').rglob('*') if p.suffix.lower() not in ['.bat','.cmd','.lnk'])
 paths.extend([manifest,workspace/'qa/wideGround/terrain.bin',workspace/'qa/wideGround/scene.tsv',workspace/'qa/structuresBase/parcels.jsonl',workspace/'qa/structuresBase/probe.log',workspace/'qa/structuresM/silhouettes.jsonl',workspace/'qa/structuresP/facets.jsonl',workspace/'qa/structuresX/facets.jsonl'])
 archive(target/'TarnowWalk-6.6.0-dev-Sources.zip',paths,workspace)
 rebuild=target/'rebuild'
 if rebuild.exists():raise FileExistsError(rebuild)
 with zipfile.ZipFile(target/'TarnowWalk-6.6.0-dev-Sources.zip') as archive_zip:
  archive_zip.extractall(rebuild)
 subprocess.run([sys.executable,'-X','utf8','game/build660.py','base','run'],cwd=rebuild,check=True)
 for name in ['TarnowWalk.exe','TarnowWalk.pck']:
  if sha(rebuild/'run'/name)!=sha(root/name):raise ValueError('Rebuild mismatch '+name)
 print('Rebuild from source archive verified',flush=True)
 evidence=[manifest,root/(revision+'.log'),*(root/'captures').rglob('*')]
 evidence.extend(p for p in (workspace/'ref/audit').rglob('*') if p.suffix in ['.py','.gd','.log','.csv','.jsonl','.jpg','.md','.sha256'] and not {'src','userdata'}.intersection(p.parts) and not (p.parent==workspace/'ref/audit' and p.suffix.lower() in ['.jpg','.png','.webp'] and p.stem.startswith('F') and p.stem[1:].isdigit()))
 evidence.extend((game/'docs/v660').rglob('*'))
 if (root/'cadence.log').exists():evidence.append(root/'cadence.log')
 evidence.extend(workspace.glob('qa/structures*/parcels.jsonl'))
 evidence.extend(workspace.glob('qa/structures*/probe.log'))
 evidence.extend(workspace.glob('qa/streets/latest.json'))
 evidence.extend(workspace.glob('qa/streets/links/latest.json'))
 evidence.extend(workspace.glob('qa/axes*/survey.log'))
 evidence.extend(workspace.glob('qa/axes*/captures/*.jsonl'))
 evidence.extend(workspace.glob('qa/axes*/captures/axes/*.jpg'))
 evidence.extend(workspace.glob('qa/city*/captures/*.jsonl'))
 evidence.extend(workspace.glob('qa/vehicles/*/*/captures/*.jpg'))
 for name in ['routes.jsonl','manifest.json','engine.log','issues.json','pilot.gd','pilot.json']:
  evidence.extend(workspace.glob('qa/streets/**/bin/*/'+name))
 evidence.extend(workspace.glob('qa/motion/bin/*.log'))
 evidence.extend(workspace.glob('qa/city*/survey.log'))
 report=json.loads((game/'docs/v660/validation_results.json').read_bytes())
 if report['build_sha256']!=sha(root/'TarnowWalk.pck'):raise ValueError("Mismatched report")
 evidence.extend(workspace/p for p in report['captures'].values())
 archive(target/'TarnowWalk-6.6.0-dev-Review.zip',evidence,workspace)
 retention660.remember(target, rebuild, target/'TarnowWalk-6.6.0-dev-Sources.zip', target/'TarnowWalk-6.6.0-dev-Review.zip')
# Mark later phases (play, snapshot, etc.) while they use an existing build.
# prepare/all create the target themselves. The manifest appears after verification.
guard=target/'.building'
existing=args.stage not in ('prepare','all')
if existing:
 guard.touch(exist_ok=False)
try:
 if args.stage=='snapshot':snapshot()
 if args.stage=='rescore':rescore()
 if args.stage in ('prepare','all'):prepare()
 if args.stage in ('play','all'):play()
 if args.stage in ('cadence','all'):cadence()
 if args.stage in ('sources','all'):sources()
finally:
 if existing or sys.exc_info()[0] is None:guard.unlink()
if args.stage in ('prepare','all','snapshot','sources'):
 retention660.after_build(workspace,revision)
