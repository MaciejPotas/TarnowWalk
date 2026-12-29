"""Compare the run to original GUGiK data independently of the correction code."""
import hashlib
import json
from pathlib import Path
import math
import sys
from collections import Counter


def check(ok, message):
    if not ok:
        raise ValueError(message)


def records(path):
    return {row['id']:row for row in map(json.loads, path.read_bytes().splitlines())}


def verify(folder, survey):
    source = json.loads(survey.read_bytes())
    lot, = (r for r in source if '-DECF-' in r[0])
    ring = [(x,-z) for x,z in lot[1]]
    roof, = (parts[0] for kind,parts in lot[3] if kind=='Roof')
    levels = {(x,-z):y-lot[2][2] for x,z,y in roof}
    check(len(ring)==4 and set(ring)==set(levels), 'survey mismatch')
    probe = json.loads((folder/'geometry.json').read_bytes())
    grade = probe['ground']
    moved = Counter()
    unchanged = 0
    wall_edges = Counter()
    corners = set()
    for key,batch in probe['batches'].items():
        is_body = key.startswith('Krakowska/')
        kind = 'collider' if is_body else 'roof' if key.startswith('roof') else 'wall'
        if not is_body:
            unchanged += batch['vertices']//3 - len(batch['changed'])
        for tri in batch['changed']:
            moved[kind] += 1
            vertices = set()
            for old,new in tri:
                x,y,z = new
                xy = (round(x,2),round(z,2))
                check(xy in levels and [old[0],old[2]]==[x,z], 'neighbor or footprint moved')
                vertices.add(xy)
                if old==new:
                    check(kind!='roof' and y<grade, 'unexpected unchanged eave')
                else:
                    check(abs(y-grade-levels[xy])<.001, 'incorrect surveyed corner height')
                    if kind=='roof':
                        corners.add(xy)
            if kind=='wall':
                wall_edges[frozenset(vertices)] += 1
    expected_edges = Counter({frozenset((pt,ring[i-1])):2 for i,pt in enumerate(ring)})
    check(wall_edges==expected_edges and corners==set(ring), 'incomplete shell')
    check(moved=={'wall':8,'roof':2,'collider':8}, 'unexpected changed triangle count')
    hits = Counter()
    for hit in probe['hits']:
        i = hit['edge']
        kind = hit['surface']
        hits[kind,i] += 1
        check('point' in hit, 'missing collision')
        x,y,z = hit['point']
        if kind=='wall':
            a,b = ring[i],ring[(i+1)%4]
            target = [a[j]+hit['u']*(b[j]-a[j]) for j in (0,1)]
            check('wall650_' in hit['body'] and math.dist((x,z),target)<.001, 'incorrect wall position')
        else:
            check(hit['body'].endswith('/DECF_Roof') and min(levels.values())<=y-grade<=max(levels.values()), 'incorrect roof')
    check(hits=={(k,i):3 for i in range(4) for k in ('roof','wall')}, 'incomplete ray set')
    baseline = folder.parents[1]/'probeE'/'parcels.jsonl'
    before = records(baseline)
    after = records(folder/'parcels.jsonl')
    check(len(after)==985 and before.keys()==after.keys(), 'survey coverage changed')
    for key in ('DECE','DDF4'):
        # Probe E predates the DB16 archway field. Both neighbors must
        # still have no archway measurements and all old fields must match.
        expected = before[key].copy()
        if 'gate_41' in after[key]:
            expected.setdefault('gate_41', {})
        check(expected==after[key], 'neighbor changed '+key)
    decf = after['DECF']
    reading = decf['roof_measurement']
    check(not decf['issues'] and decf['contacts']==decf['ground']==decf['samples']==4, 'failed original probe')
    check(reading['coverage']>.999 and abs(reading['height']-max(levels.values()))<.001,'survey height mismatch')
    report = dict(gugik_id=lot[0],survey_sha256=hashlib.sha256(survey.read_bytes()).hexdigest(),
                  baseline_sha256=hashlib.sha256(baseline.read_bytes()).hexdigest(),
                  previous_m=before['DECF']['roof_measurement']['height'], measured_m=reading['height'],
                  expected_m=max(levels.values()), coverage=reading['coverage'],
                  changed_triangles=moved, unchanged_shared_mesh_triangles=unchanged,
                  roof_and_wall_rays=sum(hits.values()), verified_neighbors=['DECE','DDF4'],
                  building_issues=decf['issues'], other_issues={k:v['issues'] for k,v in after.items() if v['issues']})
    (folder/'result.json').write_text(json.dumps(report,indent=2),encoding='utf8')
    print(report)


if __name__ == '__main__':
    verify(Path(sys.argv[1]),Path(sys.argv[2]))
