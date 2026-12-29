"""Ramp the exposed Public terrain into the measured City collision edge.

Operates on a new staged terrain. Always read checks from an immutable,
unmodified HUD probe. City triangles and orthogonal directions here are
physical boundaries rather than the 112 mm visual paving overhang.
"""
import json,struct,math
from pathlib import Path
from hashlib import sha256
from array import array
EDGES={'W':(-145,-1,0),'E':(126,1,0),'N':(-126,0,-1),'S':(112,0,1)}
def join(folder,profile):
    baseline=folder/'v660'/'terrain.bin'
    original=baseline.read_bytes()
    source=json.loads((profile/'manifest.json').read_bytes())['files']
    assert sha256(original).hexdigest()==source['v660/terrain.bin']
    x0,z0,w,h=struct.unpack_from('<4i',original)
    grid=array('f',original[16:])
    assert len(grid)==w*h*3
    tri=list(map(json.loads,(profile/'margin.jsonl').read_bytes().splitlines()))
    tests={s:[] for s in EDGES};patch={}
    ledges={s:[] for s in EDGES}
    for s,j,x,z,points in map(json.loads,(profile/'seams.jsonl').read_bytes().splitlines()):
        front=points[1][4];back=points[2][4]
        if len(front)>=3 and len(back)>=3 and front[2]=='Walk surface' and back[2].startswith('Public_') and back[1]>.8 and front[1]>.8:
            axis_coord=z if s in 'WE' else x
            tests[s].append(axis_coord)
            # Walk surface can itself be the only knee-height obstruction
            # when approaching the tile from the lower side. Include it.
            if len(front)>=4 and len(back)>=4 and front[3] in ('','Walk surface') and back[3] in ('','Walk surface'):
                ledges[s].append(axis_coord)
    edits=[]
    for side,(edge,dx,dz) in EDGES.items():
        axis=0 if dx else 2
        n=2-axis
        ends=[]
        for face in tri:
            segment=[face[i:i+3] for i in [0,3,6] if abs(face[i+axis]-edge)<.0001]
            if len(segment)==2:ends.append(sorted(segment,key=lambda p:p[n]))
        for a,b in ends:
            for t in range(math.ceil(a[n]),math.floor(b[n])+1):
                if not any(abs(t-c)<.96 for c in tests[side]):continue
                x,z=(edge,t) if dx else (t,edge)
                i=3*((z-z0)*w+x-x0);step=3*(dz*w+dx)
                target=a[1]+(b[1]-a[1])*(t-a[n])/(b[n]-a[n])
                gap=target-grid[i]
                # Never extend a correction to hidden roofs, stair guards or
                # the top of a handrail at the boundary.
                notches=any(abs(t-c)<1.02 for c in ledges[side])
                if not .014<gap<(.34 if notches else .119):continue
                # Preserve a sub-centimetre break and avoid coplanar
                # material surfaces. Ease out along three exterior rows.
                lift=gap-.006
                span=8 if side=='S' and lift>.095 else 4
                for j in range(span):
                    u=j/span
                    weight=1.-u*u*(3.-2.*u) if span==8 else (1.,.79,.4,.12)[j]
                    k=i+j*step
                    patch[k]=max(patch.get(k,0.),lift*weight)
                edits.append([side,x,z,i,grid[i],target,lift])
    assert edits and len(edits)<1100
    for i,delta in patch.items():grid[i]+=delta
    changed=original[:16]+grid.tobytes()
    baseline.write_bytes(changed)
    print('GRADE_JOIN',len(edits),len(patch),min(patch.values()),max(patch.values()),sha256(changed).hexdigest(),flush=True)
    return dict(control=profile.name,source=source['v660/terrain.bin'],result=sha256(changed).hexdigest(),edges=edits)

def derive(source,profile,output):
    import tempfile,shutil
    with tempfile.TemporaryDirectory() as work:
        root=Path(work)
        (root/'v660').mkdir()
        old=source/'v660'/'terrain.bin'
        new=root/'v660'/'terrain.bin'
        shutil.copyfile(old,new)
        update=join(root,profile)
        original=old.read_bytes()
        x0,z0,w,h=struct.unpack_from('<4i',original)
        before=array('f',original[16:]);after=array('f',new.read_bytes()[16:])
        rows=[[x0+((i//3)%w),z0+(i//3)//w,before[i],after[i]] for i in range(0,len(before),3) if before[i]!=after[i]]
        assert len(rows)<=8*len(update['edges'])
        output.write_text(json.dumps(dict(source=update['source'],result=update['result'],profile=profile.name,points=rows),separators=(',',':')),encoding='ascii')
if __name__=='__main__':
    import argparse
    parser=argparse.ArgumentParser()
    parser.add_argument('profile',type=Path)
    parser.add_argument('output',type=Path)
    args=parser.parse_args()
    derive(Path(__file__).resolve().parents[2],args.profile,args.output)
