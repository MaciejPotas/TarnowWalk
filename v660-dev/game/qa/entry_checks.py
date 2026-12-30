"""Validate the full entry registry and the same queries in selected local scenes."""
import json
from math import isfinite

# Measured centres, not the foot of the door. Indexed by lot and bay.
WEKS = {('DC35',1):(384.287,-98.250,4.959), ('DC35',3):(385.296,-93.835,4.962),
        ('DC36',3):(383.173,-103.189,5.051)}

def check(log, lots=None):
    rows = log.splitlines()
    def data(prefix):
        return [json.loads(row[len(prefix):]) for row in rows if row.startswith(prefix)]
    paths = data('TW660 access path ')
    totals, = data('TW660 access totals ')
    if not paths or totals[2]!=len(paths):
        raise ValueError('incomplete entry log')
    targets = {k:v for k,v in WEKS.items() if lots is None or k[0] in lots}
    seen,landings = set(),set()
    for key,x,z,y,h,nx,nz,scans in paths:
        if len(scans)!=3 or not any(s[0] is not None and isfinite(s[0]) and s[1] for s in scans):
            raise ValueError(f'no ground at {key} {x} {z}')
        if key not in ('DC35','DC36'):
            continue
        match, = [k for k,(a,b,c) in targets.items()
                  if k[0]==key and abs(x-a)<.005 and abs(z-b)<.005 and abs(y-c)<.005]
        if match in seen or not all(ground is not None and abs(ground-(y-h*.5))<.1 and support
                                    and miss is not None and 0<=miss<.002 and wall.endswith('/Lot_'+key)
                                    for ground,support,miss,wall in scans):
            raise ValueError('wrong street, ground or wall at '+key)
        seen.add(match)
    for key,face,i,supports,hits in data('TW660 door paving '):
        if key not in ('DC35','DC36'):
            continue
        if face!=3 or (key,i) in landings or len(hits)!=5 or not all(
                v and abs(v[0])<.04 and v[1]>.99 and 0<=v[2]<len(supports) and
                supports[v[2]] and v[3]==[] for v in hits):
            raise ValueError('threshold obstruction or drop at '+key)
        landings.add((key,i))
    if seen!=set(targets) or seen!=landings:
        raise ValueError('missing or extra Wekslarska entry')
    return dict(entries=len(paths),street_samples=3*len(seen),threshold_samples=5*len(landings))
