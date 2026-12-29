"""Production overlay and full measurements. Override the QA-only view ordering."""
import importlib.util,json,os,shutil,subprocess,time
from pathlib import Path
import argparse
parser=argparse.ArgumentParser()
parser.add_argument("--cuts",action="store_true")
parser.add_argument("--frozen",type=int)
parser.add_argument("--castle-preview",action="store_true")
parser.add_argument("--castle-cameras",action="store_true")
parser.add_argument("--dry",action="store_true")
parser.add_argument("--joint-cameras",action="store_true")
parser.add_argument('--joint-preview',action='store_true')
parser.add_argument('--cathedral',action='store_true')
parser.add_argument('--doors',action='store_true')
parser.add_argument('--shop',action='store_true')
parser.add_argument('--context',action='store_true')
parser.add_argument('--museum',action='store_true')
parser.add_argument('--museum-preview',action='store_true')
parser.add_argument('--mansions',action='store_true')
parser.add_argument('--curia',action='store_true')
parser.add_argument('--lyceum',action='store_true')
parser.add_argument('--stairs',action='store_true')
parser.add_argument('--eave-preview')
parser.add_argument('--eave-cameras',nargs='*')
args=parser.parse_args()
# Wait for enough commit space as well as available RAM. Materials compiled
# by Forward+ can otherwise force the page file to grow during capture.
if os.name=='nt':
    import ctypes
    memory=(ctypes.c_ulonglong*8)(64)
    deadline=time.monotonic()+600.
    while ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(memory)) and (memory[4]<11_500_000_000 or memory[2]<11_500_000_000 or shutil.disk_usage('.').free<900_000_000):
        if time.monotonic()>deadline: raise RuntimeError("Not enough physical or committed memory for a fullscreen capture")
        time.sleep(4)

if args.castle_preview or args.castle_cameras or args.joint_cameras:args.cuts=True
from evidence import src,base,sha,write,revision
keys="D949 DA14 DA16 DA17 DA71 DB89 DC42 DC43 DC44 DC45 DC4A DC4C DC4D DDC2 DDD5 E162 D6B0 12D5".split()
spec=importlib.util.spec_from_file_location('packer',src/'build660.py')
packer=importlib.util.module_from_spec(spec)
spec.loader.exec_module(packer)
out=base/'footings'/str(time.time_ns())
out.mkdir(parents=True)
packer.root=out/'source'
source=src
if args.frozen:
    source=base/'campaigns'/str(args.frozen)/'src'
    expected=json.loads((source.parent/'freeze.json').read_bytes())['files']
    actual={p.relative_to(source).as_posix():sha(p) for p in source.rglob('*') if p.is_file()}
    assert actual==expected and sha(src/'build660.py')==expected['build660.py']
for folder in ['citylife','v660','k63']:shutil.copytree(source/folder,packer.root/folder)
rev,files=revision(packer.root)
overrides=['v660/revisit.json','v660/view_offsets.json']
if args.cuts:
    import footing_angles
    if args.eave_preview:
        import eaves_overlay
        overrides+=eaves_overlay.stage(packer.root,args.eave_preview)
    if args.castle_preview or args.castle_cameras:
        import castle_views
        points=castle_views.stage(packer.root,args.dry,args.castle_preview)
        if args.castle_preview:
            overrides+=['v660/motion_join.json','v660/motion_bond.gdshader','v660/motion_school.gd','v660/motion_clean.gdshader','v660/motion_castle.gd','v660/motion_foundations.gd']
    elif args.joint_cameras:
        if args.joint_preview:
            import apron
            overrides+=apron.proposal(packer.root)
        if args.museum_preview:
            import apron
            overrides+=apron.museum(packer.root)
        def edge_cameras(root):
            import math
            # Reuse measured position, pitch, yaw and FOV of
            # qa/axesA/captures/axes.jsonl, id axes/998245177-f0.
            def slope(shift=0.,tilt=0.,distance=0.,rise=0.,fov=67.):
                x,y,z=-170.279022216797,-3.170161485672,-136.082214355469
                pitch,yaw=.170333385467529,-2.85983180999756
                x-=distance*math.sin(yaw)
                z-=distance*math.cos(yaw)
                y+=rise
                return [x,y,z,x-math.sin(yaw+shift)*7.,y+math.tan(pitch+tilt)*7.,z-math.cos(yaw+shift)*7.,fov]
            cams={
                "DC4C":[[118.711,8.195,-143.215,123.82,8.789,-141.278,65],
                       [121.29,8.578,-147.013,123.246,7.86,-142.625,68],
                       [121.04,8.475,-137.476,123.411,7.91,-142.738,70],
                       [118.83,8.252,-141.125,123.996,9.44,-141.26,76],
                       [121.915,8.603,-143.672,123.804,9.03,-141.541,71]] if args.doors else [[123.36,6.8,-123.27,139.516,7.948,-153.728,66],[123.36,9.5,-123.27,139.516,7.948,-153.728,66],
                        [124.65,7.0,-133.11,131.499,7.758,-147.475,56],[135.127,8.47,-123.73,137.552,7.723,-131.517,64],
                        [118.284,7.234,-143.168,136.2,7.86,-148.537,58]] if args.cathedral else [slope(),slope(.43),slope(-.48),slope(.29,-.15,3.8,.21,61.),slope(-.34,-.07,5.,.53,64.)],
                "DC4D":[[122.71,5.75,-80.27,126.24,4.78,-80.48,71],
                        [125.24,5.46,-81.566,126.35,4.677,-80.413,67],
                        [125.12,5.776,-83.12,126.218,4.77,-80.24,65],
                        [126.24,8.615,-80.73,126.249,5.15,-80.83,75],
                        [128.62,6.664,-82.63,126.18,5.26,-80.34,67]],
                "E162":[[123.36,6.8,-123.27,126.25,5.702,-123.26,72],
                        [124.053,6.634,-123.889,126.29,5.66,-123.105,71],
                        [127.722,8.678,-125.842,126.476,6.14,-123.12,68],
                        [126.25,8.331,-123.18,126.285,5.448,-123.214,76],
                        [122.359,8.128,-124.243,126.23,6.063,-123.32,68]]
            }
            if args.doors:
                cams["E162"]=[[144.04,8.95,-119.55,144.07,8.451,-126.163,66],
                    [150.16,9.232,-123.455,144.447,7.739,-125.706,72],
                    [137.642,8.734,-122.056,144.35,8.041,-125.567,72],
                    [146.982,9.303,-123.654,145.387,7.771,-126.148,64],
                    [142.983,9.184,-121.167,143.283,10.44,-125.6,72]]
            if args.shop:
                cams["DC4D"]=[[155.24,9.12,-111.771,143.356,12.41,-111.813,67],
                    [154.74,9.483,-122.1,139.428,11.816,-115.315,67],
                    [135.37,8.517,-124.09,141.65,8.647,-119.636,76],
                    [127.143,7.77,-125.59,127.304,7.285,-121.727,70],
                    [149.916,9.213,-110.555,143.319,9.442,-114.317,65]]
            if args.context:
                cams["DC4D"]=[[118.928,9.721,-134.853,128.132,11.216,-121.944,91],
                    [149.74,16.483,-128.1,136.428,11.816,-115.315,67],
                    [137.37,9.817,-124.09,130.65,8.647,-121.636,76],
                    [155.143,23.77,-128.59,141.304,14.285,-113.727,70],
                    [119.64,6.74,-127.745,113.109,7.878,-124.64,77]]
            if args.museum:
                cams["DC4C"]=[[117.51,6.818,-129.553,110.712,8.791,-127.917,75],
                    [115.214,6.973,-129.716,111.174,7.179,-128.678,72],
                    [114.223,21.931,-125.798,106.992,17.143,-128.403,79],
                    [114.89,8.071,-130.201,115.638,10.391,-123.413,83],
                    [95.883,14.185,-132.723,101.773,13.277,-130.463,68]]
                cams["DC4D"]=[[122.15,7.311,-132.792,114.233,9.017,-138.67,69],
                    [120.587,8.007,-141.911,117.589,8.592,-145.626,69],
                    [121.334,8.54,-146.827,117.848,8.96,-145.371,66],
                    [98.245,17.536,-148.784,108.36,13.115,-144.664,69],
                    [122.253,17.063,-140.182,114.742,11.749,-140.831,80]]
                cams["E162"]=[[125.135,8.85,-153.517,121.647,10.467,-156.16,77],
                    [123.781,9.179,-157.923,121.989,8.996,-156.835,73],
                    [129.837,10.245,-163.109,122.46,10.811,-156.563,73],
                    [110.461,8.235,-163.517,115.217,10.031,-160.518,76],
                    [122.217,8.327,-149.63,121.177,9.327,-155.23,74]]
            if args.curia:
                cams["DC4C"]=[[163.31,9.036,-102.326,144.669,11.947,-99.751,46],
                    [149.791,9.186,-91.212,144.556,10.869,-99.237,80],
                    [151.683,11.419,-110.269,144.199,10.636,-100.117,73],
                    [147.887,8.518,-98.081,144.616,8.382,-98.294,66],
                    [158.043,26.497,-96.427,138.9,14.638,-99.588,79]]
                cams["DC4D"]=[[139.069,8.464,-81.156,134.255,10.55,-88.083,89],
                    [124.481,7.157,-76.751,133.453,9.277,-87.366,81],
                    [146.878,9.877,-88.127,134.097,9.779,-88.278,83],
                    [135.601,6.764,-85.531,133.981,6.474,-87.764,67],
                    [137.821,33.977,-78.081,132.239,12.919,-98.549,72]]
                cams["E162"]=[[163.141,10.592,-106.553,143.679,11.916,-106.224,64],
                    [157.553,10.238,-92.672,143.327,11.56,-110.616,76],
                    [151.728,8.939,-124.517,143.168,10.502,-111.763,70],
                    [149.141,8.836,-112.516,143.5,9.363,-112.526,62],
                    [136.919,24.103,-126.327,134.598,16.363,-120.372,69]]
            if args.curia and args.dry:
                cams["DC4C"][0]=[163.31,9.026,-101.124,144.669,11.947,-99.751,48]
                cams["DC4C"][4]=[130.391,12.722,-100.851,128.427,9.488,-96.955,87]
                cams["DC4D"][4]=[129.877,23.577,-99.781,130.239,8.919,-100.549,87]
            if args.mansions:
                cams["DC4C"]=[[130.212,10.763,-160.418,131.274,12.142,-165.155,84],
                    [127.334,9.372,-159.211,131.879,9.988,-165.763,63],
                    [133.168,13.416,-159.513,129.716,12.713,-164.378,78],
                    [138.829,10.431,-163.477,131.863,10.862,-165.571,78],
                    [128.016,24.626,-156.921,131.376,15.863,-168.633,73]]
                cams["DC4D"]=[[144.716,10.782,-161.767,145.207,13.831,-169.881,79],
                    [140.38,9.827,-163.821,141.364,10.448,-168.381,66],
                    [150.441,12.978,-164.989,144.069,13.342,-169.853,70],
                    [141.775,21.658,-160.624,144.982,17.42,-170.211,71],
                    [149.741,27.133,-179.336,139.76,13.77,-175.827,78]]
                cams["E162"]=[[122.685,10.145,-149.73,125.034,12.392,-159.416,79],
                    [125.99,10.461,-155.093,129.298,11.418,-164.15,78],
                    [115.681,8.937,-167.627,122.218,11.732,-170.651,80],
                    [119.094,12.19,-176.091,125.93,11.745,-172.727,73],
                    [116.343,26.087,-179.856,131.959,14.151,-167.826,77]]
            if args.stairs:
                cams["DC4C"]=[[226.81,-2.962,47.644,223.57,-1.842,30.265,68],
                    [223.51,-2.448,42.173,223.257,-2.313,30.032,81],
                    [224.619,-.581,28.204,223.28,-1.285,30.476,78],
                    [223.88,-.738,32.327,223.29,-.928,30.665,53],
                    [221.789,-.596,23.315,226.736,-3.289,46.085,72]]
                cams["DC4D"]=[[197.046,7.223,-34.456,206.545,7.656,-36.784,76],
                    [221.726,-.796,28.676,227.874,.953,32.952,94],
                    [226.8,-1.475,38.075,221.053,1.238,34.614,84],
                    [211.052,7.211,-38.622,206.545,7.233,-36.784,84],
                    [209.663,5.885,-19.656,212.851,6.391,-25.598,78]]
                cams["E162"]=[[212.555,5.056,-16.974,209.433,5.732,-28.942,69],
                    [210.381,5.39,-20.202,209.553,5.716,-28.438,74],
                    [211.241,6.748,-24.317,206.73,6.103,-19.948,70],
                    [209.144,6.927,-32.857,206.687,10.753,-38.93,86],
                    [208.088,7.403,-32.066,211.856,4.407,-18.48,82]]
            if args.lyceum:
                cams={
                 'DC4C':[[64.6,-1.49,-230.73,37.93,5.1,-230.23,64],
                   [57.101,-1.48,-201.118,37.55,5.63,-228.76,62],
                   [52.875,-1.75,-250.82,37.65,5.02,-231.5,72],
                   [43.1,-1.563,-230.1,38.17,-1.35,-230.24,61],
                   [55.84,16.321,-216.555,38.18,4.21,-224.33,69]],
                 'E162':[[21.,3.55,-185.7,16.9,4.35,-209.5,66],
                   [6.27,3.985,-195.41,16.3,4.4,-209.123,63],
                   [44.8,-1.452,-193.91,22.,4.91,-208.99,60],
                   [33.35,-1.731,-199.821,33.78,1.936,-208.704,67],
                   [40.61,21.08,-185.291,19.5,4.83,-214.8,58]],
                 'DC4D':[[58.525,6.,-230.689,37.865,10.602,-230.,42],
                   [47.52,-1.38,-216.676,43.92,-1.411,-217.708,54],
                   [47.676,-2.085,-242.448,44.644,-2.11,-240.995,59],
                   [39.78,-2.16,-230.68,38.211,-2.886,-230.227,70],
                   [55.475,.925,-197.813,51.25,-1.427,-205.082,64]]
                }
            if args.eave_cameras is not None:
                import eave_views
                return eave_views.cameras(root,source,args.eave_cameras)
            return cams,{}
        footing_angles.cameras=edge_cameras
        points=footing_angles.stage(packer.root)
        script=packer.root/'v660/views.gd'
        text=script.read_text(encoding="utf-8").replace('var key="views/"+r[0]+"-"','var key="views/"+("JointNorth" if r[0]=="E162" else ("Batorego" if r[0]=="DC4C" else "JointCentre"))+"-"')
        if args.eave_cameras is not None:text=script.read_text(encoding="utf-8")
        if args.dry:
            marker=' c.make_current()'
            assert marker in text
            text=text.replace(marker,marker+"""
 var a660=qa.hub.a
 var weather=a660.city.settings.values
 weather.time=1
 weather.season=0
 weather.weather=0
 a660.quick_dusk=false
 a660.seasonal(weather)
 a660.update_light(.1,weather,c,true)
 await qa.tick(9)""")
        if args.lyceum:text=text.replace("Batorego","LyceumEast").replace("JointNorth","LyceumSouth").replace("JointCentre","LyceumHall")
        if args.stairs:text=text.replace("Batorego","GrandSouth").replace("JointNorth","GrandNorth").replace("JointCentre","GrandWay")
        if args.curia:text=text.replace("Batorego","ParishEast").replace("JointNorth","BookRidge").replace("JointCentre","ParishSouth")
        if args.mansions:text=text.replace("Batorego","KanoniaI").replace("JointNorth","Link").replace("JointCentre","KanoniaII")
        if args.museum:text=text.replace("Batorego","Scholasteria").replace("JointNorth","Mikolajowski").replace("JointCentre","Akademiola")
        if args.context:text=text.replace("JointCentre","BookshopWide")
        if args.shop:text=text.replace("JointCentre","Bookshop")
        if args.doors:text=text.replace("Batorego","TowerWest").replace("JointNorth","SouthEntrance")
        if args.cathedral:text=text.replace("Batorego","CathedralEdge")
        script.write_text(text,encoding="utf-8")
    else:points=footing_angles.stage(packer.root)
    keys=list(points)
    write(out/'cuts.json',points)
    overrides.append('v660/views.gd')
assert set(keys)<={r[0] for r in json.loads((packer.root/'v660'/'views.json').read_bytes())}
write(packer.root/'v660'/'revisit.json',keys)
offsets=packer.root/'v660'/'view_offsets.json'
points=json.loads(offsets.read_bytes())
points['DC4D'][1]=[-111.217,67.194]
write(offsets,points)
# Reusable developer launcher for successive small sets. Each immutable
# overlay, camera script, PCK digest, log and image remains in its own ID.
runner=(base/'footings'/'bin') if args.cuts else out
if runner!=out and (runner/'captures').exists():raise RuntimeError('Unarchived captures in reusable runner')
packer.build(src.parent/'base',runner)
write(out/'source.json',dict(revision=rev,files=files,cameras=keys,override=overrides,campaign=args.frozen,preview=args.castle_preview,dry=args.dry,overrides_sha={f:sha(packer.root/f) for f in overrides},pck=sha(runner/'TarnowWalk.pck'),shared_runner=(runner!=out)))
print(out,rev,flush=True)
for test in ['views'] if args.cuts else ['views','probe']:
    log=out/(test+'.log')
    cmd=[str(runner/'TarnowWalk.exe'),'--fullscreen','--log-file',str(log),'--quit-after','1800']
    if test=='views':cmd+=['--','--qa660','--views=0','--count='+str(len(keys)),'--revisit']
    else:cmd+=['--headless','--fixed-fps','60','--','--tw-probe','--expanded','--inspect']
    try:
        result=subprocess.run(cmd,cwd=runner,env=dict(os.environ,APPDATA=str(out/'preferences')),timeout=210)
    finally:
        if runner!=out and (runner/'captures').is_dir():
            capture=(runner/'captures').resolve(strict=True)
            target=(out/'captures').resolve()
            assert capture.parent==(base/'footings'/'bin').resolve() and capture.name=='captures'
            assert target.parent.parent==(base/'footings').resolve() and not target.exists()
            capture.rename(target)
    problems=[l for l in log.read_text(encoding="utf-8",errors="replace").splitlines() if l.startswith(('ERROR:', 'SCRIPT ERROR:'))]
    print(test,result.returncode,problems[:7],flush=True)
    if result.returncode or problems:raise RuntimeError('Engine error')
images=out/'captures'
records=list(map(json.loads,(images/'view-0000.jsonl').read_bytes().splitlines()))
assert records and all(r['fullscreen']==3 and r['quality']==r['profile']==2 and r['renderer']=='forward_plus' for r in records)
captures={p.name:sha(p) for p in (images/'views').glob('*.jpg')}
assert len(captures)==5*len(keys)
if args.cuts:
    write(out/'evidence.json',dict(revision=rev,images=captures,telemetry=sha(images/'view-0000.jsonl'),cameras=sha(out/'cuts.json')))
    print(len(captures),'photos,',len(records),'samples')
    raise SystemExit(0)
review=out/'parcels.jsonl'
write(out/'evidence.json',dict(revision=rev,images=captures,telemetry=sha(images/'view-0000.jsonl'),parcels=sha(review),count=len(review.read_bytes().splitlines())))
print(len(captures),'photos,',len(records),'samples,',len(review.read_bytes().splitlines()),'parcels')
