"""Run from any directory using python run.py BASE NEW_REPORT_DIRECTORY [street|models|swit|north|east|west|south|trees|museum|groves].
BASE is the original folder accepted by build660.py. Defaults to all ten visual tests.
Tests launch in an isolated window and maximum quality. Caches are report-local.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import engine660
from pathlib import Path
import json
import os
import shutil
import subprocess
import sys
import tempfile

qa = Path(__file__).resolve().parent
game = qa.parents[1]


def stage(folder, mode):
    for sub in ('v660', 'k63', 'citylife'):
        shutil.copytree(game / sub, folder / sub)
    shutil.copy2(game / 'build660.py', folder)
    if mode in ('models', 'swit'):
        filename = 'swit_probe.gd' if mode == 'swit' else 'vehicles_probe.gd'
        shutil.copy2(qa / filename, folder / 'v660/probe.gd')
        return
    test = folder / 'v660/verify.gd'
    src = test.read_text(encoding='utf-8')
    header = src[:src.index('func run(controller)')]
    if mode in ('north', 'east', 'west', 'south', 'trees', 'museum', 'groves'):
        # The export reports the original parser line through dynamic loading.
        district = folder / 'v660/district.gd'
        doc = district.read_text(encoding='utf-8-sig')
        doc = doc.replace('preload("res://v660/north.gd")', 'load("res://v660/north.gd")')
        district.write_text(doc, encoding='utf-8')
        test.write_text(header + (qa / (mode + '_dynamic.gd')).read_text(encoding='utf-8-sig'), encoding='utf-8')
        return
    token = ' var c=get_viewport()' 
    assert header.count(token) == 1
    header = header.replace(token, ''' if ride.mode!=0:
  var model=ride.body.get_child(0)
  r["wheel_basis"]=str(model.get_node("Axle0").basis)
  if ride.mode==1:r["gauge"]=model.get_node("shell/speed").rotation.z
 var c=get_viewport()''')
    test.write_text(header + (qa / 'run_dynamic.gd').read_text(encoding='utf-8-sig'), encoding='utf-8')


def run(base, dest, mode, env):
    assert mode in ('street', 'models', 'swit', 'north', 'east', 'west', 'south', 'trees', 'museum', 'groves')
    with tempfile.TemporaryDirectory(dir=dest) as scratch:
        overlay = Path(scratch)
        stage(overlay, mode)
        out = dest / mode
        subprocess.run([sys.executable, overlay / 'build660.py', base, out], check=True)
    dynamic = mode in ('street', 'north', 'east', 'west', 'south', 'trees', 'museum', 'groves')
    logfile = out / (mode + '.log')
    launch = [out / 'TarnowWalk.exe', '--log-file', logfile,
              '--quit-after', '1800' if mode == 'street' else ('1350' if mode in ('south', 'trees', 'museum', 'groves') else '240'), '--', '--qa660' if dynamic else '--tw-probe']
    engine660.run(launch, cwd=out, env=env, check=True, timeout=300)
    log = logfile.read_text(encoding='utf-8')
    if 'ERROR:' in log or ' FAIL' in log:
        raise RuntimeError(logfile)
    if mode in ('north', 'east', 'west', 'south', 'trees', 'museum', 'groves'):
        frames = [json.loads(row) for row in (out / 'captures/telemetry.jsonl').read_text(encoding='utf-8').splitlines()]
        ok = (log.count('NORTH_REPLACED') == 4 and frames and
              all(engine660.valid_display(r) and r['quality']==r['profile']==2 for r in frames) and
              len(list((out / 'captures').glob('*.jpg'))) == {'north':30,'east':36,'west':49,'south':67,'trees':36,'groves':311,'museum':30+log.count('AI_VERIFY ')}[mode] and
              (mode != 'east' or log.count('EAST_REPLACED') == 5) and
              (mode != 'museum' or (sum(line.startswith('COURT ') for line in log.splitlines())==7 and 'TW_ANNEX_D7CD planes=6 walls=9' in log and log.count('AI_VERIFY ')>0 and log.count('COURT_ATTIC ')==1 and log.count('AI_VERIFY ')==log.count('AI_ROTATION '))) and
              (mode != 'groves' or ('TW_NORTH_LINE ' in log and 'WING_DDC1 PASS' in log and 'WING_D72A PASS' in log and 'TW_TRUNK_SHEATH 152' in log and 'TW_SZAFABUTOW_PIT ' in log and 'TW_K20_SEATED 2' in log and log.count('FOUNTAIN_SEASON_')==3 and 'LAMP_DAY PASS' in log and 'LAMP_DUSK PASS' in log and 'TW_ALIGN_LAMP completed' in log and 'TW_HIP_SCHOOL 11' in log and 'TW_SCHOOL ' in log and log.count('QA660 SEASON_')==3 and 'ROOTS_ON_GROUND PASS' in log and 'UTILITY_5_FACES PASS' in log and log.count('WILLOW_')==3 and log.count('AVENUE_SEEN ')==3 and 'TW_CROWNS_PROOF 17024/17024 crowns=1064/1064' in log and 'TW_W12_RETIRED ' in log and 'TW_GOLDHAMMERA' in log and 'Surveyed fixtures and monuments 560' in log and log.count('APRON_SEASON_')==3 and 'APRON_WET PASS' in log and 'APRON_DRIED PASS' in log and log.count('PARKED_POWDER_')==3 and 'AVENUE_0 PASS' in log and 'AVENUE_1 PASS' in log and 'AVENUE_2 PASS' in log and 'TW_GROVES stems=277 crowns=277' in log)) and
              (mode != 'trees' or ('TREE_FIR_FILTER 3650 ' in log and 'WINTER_TREES street=105 avenue=152' in log and
                                    log.count('TREE_FIR ') == 3 and
                                    log.count('SOUTH_REPLACED') == 8)) and
              (mode != 'south' or log.count('SOUTH_REPLACED') == 8) and
              (mode != 'west' or log.count('WEST_REPLACED') == 4))
    elif dynamic:
        frames = [json.loads(row) for row in (out / 'captures/telemetry.jsonl').read_text(encoding='utf-8').splitlines()]
        ok = ('QA_DYNAMICS 0' in log and log.count(' PASS') == 47 and frames and
              all(engine660.valid_display(r) and r['quality']==r['profile']==2 for r in frames) and
              len(list((out / 'captures').glob('*.jpg'))) == 99)
    else:
        n = 27 if mode == 'models' else 10
        ok = ('"quality": 2 } 3 ' in log and log.count('SAVED ') == n and len(list(out.glob('*.jpg'))) == n)
    if not ok:
        raise RuntimeError('Review required: ' + str(logfile))
    print(mode, 'capture integrity confirmed. Independent visual review required.')


if __name__ == '__main__':
    if any(arg in ('-h', '--help') for arg in sys.argv[1:]):
        print(__doc__)
        sys.exit(0)
    if len(sys.argv)<3:
        sys.exit(__doc__)
    base, dest = [Path(p).resolve() for p in sys.argv[1:3]]
    dest.mkdir(parents=True, exist_ok=False)
    user = dest / 'userdata'
    user.mkdir()
    env = dict(os.environ, APPDATA=str(user))
    for mode in sys.argv[3:] or ['models', 'swit', 'street', 'north', 'east', 'west', 'south', 'trees', 'museum', 'groves']:
        run(base, dest, mode, env)

