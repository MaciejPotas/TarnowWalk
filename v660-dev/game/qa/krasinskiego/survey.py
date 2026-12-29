"""Independent survey frames and fixed measurement locations for E193."""
from pathlib import Path
import math
import json
import hashlib

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[2]
ID = 'ID-1263-289CB8DD-E193-049C-E053-CC2BA8C00B14'
DATUM = 214.676
SIDES = {'E':1,'S':2,'W':3}
DEPTHS = (.396,.759,1.327)
BAYS = (2.984,5.668,8.885,11.971,15.11,18.212,20.981,24.384,27.715,30.591,33.304,35.915)


def plan():
    raw = (PROJECT/'ref/kr650.json').read_bytes()
    source, = [p for p in json.loads(raw) if p[0]==ID]
    if source[2][2]!=203.0:
        raise ValueError('Unexpected survey grade')
    faces = {}
    for key, idx in SIDES.items():
        kind, rings = source[3][idx]
        a,b,c,d = rings[0]
        if (kind!='Wall' or a[2]!=203.0 or b[2]!=203.0 or a[:2]!=d[:2] or b[:2]!=c[:2]
                or source[1][idx]!=b[:2] or source[1][idx+1]!=a[:2]):
            raise ValueError('Survey wall changed')
        length = math.dist(a[:2],b[:2])
        count = math.ceil(length/.5)
        stations = [(i+.5)*length/count for i in range(count)]
        openings = []
        for u in ([length*.5] if key=='S' else BAYS):
            for level in range(5):
                if key=='W' and level==0 and u in (11.971,27.715):
                    continue
                y = -8.591+level*2.813 if key=='S' else -8.766+level*2.821
                w,h = (.813,1.203) if key=='S' else ((1.526,1.449) if level<4 else (1.429,1.183))
                openings.append([u,y,w,h,level])
        faces[key] = dict(a=[a[0],-a[1]], b=[b[0],-b[1]], top=[d[2]-DATUM,c[2]-DATUM],
                          length=length, stations=stations, openings=openings,
                          doors=[length*t for t in (.315,.729)] if key=='W' else [])
    # Short NE continuation ends at the neighbouring D677 cadastral corner.
    a,b = source[3][0][1][0][:2]
    length = math.dist(a[:2],b[:2])
    extension = dict(a=[a[0],-a[1]], b=[b[0],-b[1]], length=length, doors=[],
                     stations=[(j+.5)*length/11 for j in range(11)],
                     depths=[*DEPTHS,2.1,3.257])
    return dict(id=ID, extension=extension, ref_sha256=hashlib.sha256(raw).hexdigest(), datum=DATUM,
                base=source[2][2]-DATUM, faces=faces, depths=list(DEPTHS))
