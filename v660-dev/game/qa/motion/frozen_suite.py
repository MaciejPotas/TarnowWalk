"""One immutable production revision, with dedicated logs for every test."""
from pathlib import Path
import argparse,subprocess,sys,time,json
src=Path(__file__).resolve().parents[2]
arg=argparse.ArgumentParser()
arg.add_argument('campaign')
arg.add_argument('--min-free-gb',type=float,default=7.8)
args=arg.parse_args()
if not args.campaign.isdecimal():raise SystemExit('Expected numeric campaign ID')
folder=src.parent/'qa'/'motion'/'frozen'/args.campaign
if any(folder.glob('**/attempts/*/results.jsonl')):raise SystemExit('Already issued results for that campaign.')
cmd=[sys.executable,'-B',str(Path(__file__).with_name('run.py')),'--frozen',args.campaign,'--min-free-gb',str(args.min_free_gb)]
checks=[['--models','0','1','7','--meeting'],['--models','0','7','--crowd'],['--models','0','--bench'],['--fps','60','30','120'],['--routes'],['--contacts']]
results=[]
audit=[sys.executable,'-B',str(Path(__file__).with_name('regression.py')),args.campaign,'--meeting']
folder.mkdir(parents=True,exist_ok=True)
for selection in checks:
    window=src.parent/'qa'/'streets'/'render_until.txt'
    while window.is_file() and time.time()<float(window.read_text(encoding="ascii")):time.sleep(4)
    proc=subprocess.run(cmd+selection)
    with (folder/'batches.jsonl').open('a',encoding='utf8') as f:
        f.write(json.dumps({'selection':selection,'exit':proc.returncode,'time':time.time_ns()})+'\n')
    results.append(proc.returncode)
    if proc.returncode==2:break
    subprocess.run(audit)
print('FROZEN MOTION RESULTS',results,flush=True)
raise SystemExit(int(any(results) or subprocess.run(audit).returncode))