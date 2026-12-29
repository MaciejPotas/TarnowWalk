"""Calibrate the SP3 courtyard and front steps to the adjoining City paving.

The raw DTM includes a constant 23.5% descent starting exactly at
z=-126. Lift the lawn, entrance and court towards the prior foundation
datum. Keep the low service court at the separate north entrance.
"""
import json, struct, hashlib, math
from array import array
def taper(x):
    x=min(1.,max(0.,x))
    return x*x*(3-2*x)
def stage(v660):
    path=v660/'motion_join.json'
    delta=json.loads(path.read_bytes())
    original=(v660/'terrain.bin').read_bytes()
    assert hashlib.sha256(original).hexdigest()==delta['source']
    x0,z0,w,h=struct.unpack_from('<4i',original)
    grid=array('f',original[16:])
    def index(x,z):return 3*(x-x0+w*(z-z0))
    edits={(r[0],r[1]):r for r in delta['points']}
    for x,z,before,after in edits.values():grid[index(x,z)]=after
    count=0
    for z in range(-173,-126):
        for x in range(-144,-71):
            i=index(x,z)
            raw=grid[i]
            south=taper((-z-126)/4.)
            # South side of WS22 is the main access court. The north side
            # connects a lower service path, with the transition inside the shell.
            east=taper((x+115.)/9.)
            reach=taper((z+173.)/26.)*(1.-east)+taper((z+145.)/7.)*east
            weight=south*reach*taper((x+145.)/19.)*taper((-x-71.)/14.)
            grade=.01459639309*x-.0264967553*z-.061
            # The full width of the six steps lands on one level tread.
            level=taper((x+126)/3.)*taper((-x-116)/2.)*taper((z+145)/3.)*taper((-z-134)/3.)
            grade+=(1.857-grade)*level
            if weight<=0 or raw>=grade:continue
            grid[i]=raw+(grade-raw)*weight
            before=edits.get((x,z),(0,0,raw))[2]
            edits[x,z]=[x,z,before,grid[i]]
            count+=1
    # The GML roof of the WC/service projection over the back path
    # is at 3.9 m. Keep at least 3m clear to the eaves and let the
    # approach fall away gradually before the next OSM lots.
    for z in range(-182,-139):
        for x in range(-121,-71):
            i=index(x,z)
            raw=grid[i]
            w1=taper((z+182.)/26.)*taper((-z-139.)/7.)
            w2=taper((x+122.)/13.)*taper((-x-72.)/20.)
            grade=.781+max(-.41,min(.12,.029*(x+104.)+.033*(z+152.)))
            if raw>=grade or w1*w2<=0:continue
            grid[i]=raw+w1*w2*(grade-raw)
            before=edits.get((x,z),(0,0,raw))[2]
            edits[x,z]=[x,z,before,grid[i]]
            count+=1
    delta['points']=list(edits.values())
    delta['result']=hashlib.sha256(original[:16]+grid.tobytes()).hexdigest()
    delta['school_samples']=count
    path.write_text(json.dumps(delta,separators=(',',':')),encoding='ascii')
    print('SP3 grade',count,'total',len(edits),delta['result'],flush=True)
def proposal(root,control):
    import grade_join,shutil
    from pathlib import Path
    v=root/'v660'
    if not (v/'motion_school.gd').exists():raise SystemExit('Select a baseline with school geometry.')
    shutil.copyfile(Path(__file__).with_name('motion_school.gd'),v/'motion_school.gd')
    grade_join.derive(root,control,v/'motion_join.json')
    stage(v)
    foundation=v/'motion_foundations.gd'
    foundation.write_text(foundation.read_text(encoding="utf-8").replace('i in [6,22]:return','i in [6,7,8,9,10,11,22]:return'),encoding="utf-8")
