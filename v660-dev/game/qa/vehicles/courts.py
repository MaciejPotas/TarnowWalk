"""Usage: python courts.py BASE NEW_REPORT_DIRECTORY [SOURCE_OVERLAY]
Captures only the courthouse, annex, arcade and Kapitulna details.
The sole instrumentation change is the camera driver in a temporary verify.gd.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import engine660
from pathlib import Path
import hashlib, json, os, re, shutil, subprocess, sys, tempfile

qa = Path(__file__).resolve().parent
game = qa.parents[1]
def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def stage(work, overlay):
    for sub in ('v660', 'k63', 'citylife'):
        shutil.copytree(game / sub, work / sub)
    shutil.copy2(game / 'build660.py', work)
    if overlay:
        for path in overlay.glob('*.gd'):
            shutil.copy2(path, work / 'v660')
    source = (game / 'v660/fleet_views.gd').read_text('utf-8')
    shots = [line.strip() for line in source.splitlines() if re.match(r'^\s*\["(?:Museum|Annex)_\d+"', line)]
    assert len(shots) == 20
    shots += [
        '["Kapitulna_01",247.243,10.793,-181.854,248.379,14.944,-173.049,79.],',
        '["Kapitulna_02",237.272,10.593,-176.785,247.445,14.836,-172.872,67.],',
        '["Kapitulna_03",256.887,10.817,-179.089,246.869,14.112,-172.664,69.],',
        '["Kapitulna_04",246.794,10.686,-176.991,247.516,10.626,-172.882,62.],',
        '["Kapitulna_05",249.342,12.784,-178.972,248.219,17.465,-172.991,68.],',
        '["Kapitulna_06",247.551,30.612,-183.364,246.571,19.332,-166.648,66.],',
        '["Kapitulna_07",252.737,37.687,-155.275,247.941,19.227,-165.338,70.],',
        '["Kapitulna_08",235.438,12.616,-181.758,243.314,15.779,-171.529,74.],',
        '["Kapitulna_09",250.237,10.747,-176.865,232.281,11.641,-170.915,62.],',
        '["Kapitulna_10",224.621,10.688,-156.029,232.192,10.596,-158.657,65.],',
        '["Kapitulna_11",228.668,10.798,-162.038,231.914,10.535,-167.464,67.],',
        '["Kapitulna_12",223.991,10.724,-173.988,224.214,10.371,-168.381,62.],',
        '["Arcade_01",150.636,7.925,-52.845,185.713,7.883,-60.091,66.],',
        '["Arcade_02",174.438,7.986,-57.684,150.636,7.842,-52.845,72.],',
        '["Arcade_03",185.713,7.734,-60.091,150.636,7.831,-52.845,68.],',
        '["Shade_01",60.0,5.62,-97.0,60.0,4.866,-90.0,68.],'
    ]
    verify = work / 'v660/verify.gd'
    text = verify.read_text('utf-8').split('func run(controller):')[0]
    text += (qa / 'museum_dynamic.gd').read_text('utf-8').split(' var seen=0')[0]
    text += ' DirAccess.make_dir_recursive_absolute(dir+"/context")\n var views=[\n  '
    text += '\n  '.join(row.split(']')[0]+'],' for row in shots)
    text += """
 ]
 for row in views:
  rig.global_position=Vector3(row[1],row[2],row[3])
  rig.look_at(Vector3(row[4],row[5],row[6]))
  rig.fov=row[7]
  rig.reset_physics_interpolation()
  await shot("context/"+row[0])
 log.close()
 t.quit(1 if bad else 0)
"""
    verify.write_text(text,'utf-8')
    return [row.split('"')[1] for row in shots]

def main():
    base, dest = [Path(p).resolve() for p in sys.argv[1:3]]
    dest.mkdir(parents=True, exist_ok=False)
    user = dest/'userdata'
    user.mkdir()
    with tempfile.TemporaryDirectory(dir=dest) as scratch:
        work = Path(scratch)
        ids = stage(work, Path(sys.argv[3]) if len(sys.argv)>3 else None)
        files = {f.name:sha(f) for f in (work/'v660').glob('*.gd')}
        (dest/'sources.json').write_text(json.dumps(files,indent=2))
        subprocess.run([sys.executable, work/'build660.py', base, dest], check=True)
    logfile = dest/'courts.log'
    exe = dest/'TarnowWalk.exe'
    engine660.run([exe,'--log-file',logfile,'--quit-after','600','--','--qa660'],
                   cwd=dest,env=dict(os.environ,APPDATA=str(user)),timeout=160,check=True)
    log = logfile.read_text('utf-8')
    assert 'ERROR:' not in log and ' FAIL' not in log
    assert 'TW_ANNEX_D7CC planes=2 walls=10' in log and 'TW_ANNEX_D7CD planes=6 walls=9' in log
    assert 'TW_K11 clay 36/36' in log
    shots = dest/'captures/context'
    frames = [json.loads(row) for row in (dest/'captures/telemetry.jsonl').read_text('utf-8').splitlines()]
    assert {row['id'][8:] for row in frames if row['id'].startswith('context/')}==set(ids)
    assert len(ids)==len(list(shots.glob('*.jpg')))
    assert all(engine660.valid_display(r) and r['quality']==r['profile']==2 for r in frames)
    hashes={k:sha(shots/(k+'.jpg')) for k in ids}
    assert len(set(hashes.values()))==len(ids)
    (dest/'views.json').write_text(json.dumps(hashes,indent=2))
    print(len(ids),'verified. Independent visual review needed.')

if __name__ == '__main__':
    main()
