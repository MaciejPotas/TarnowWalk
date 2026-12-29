"""Evaluate the recorded Oskar entrance measurements offline."""
import argparse
import hashlib
import json
import math
from pathlib import Path

LANES = (-.442, 0., .442)
CROSS = (-3.23, *LANES, 3.23)
BASE = -4.936
DOOR = 1.063
START = 7.44
PUSH = 300


def near(value, expected, tolerance=.002):
    return isinstance(value, (float, int)) and abs(value-expected) <= tolerance


def surface(row, axis, expected):
    return bool(row['mesh']) and near(row['mesh'][axis], expected)


def complete(rows, keys, targets):
    return sorted(tuple(item[k] for k in keys) for item in rows) == sorted(targets)


def stair_levels(data):
    rise = data['rise']
    result = []
    ids = []
    for k in range(9):
        front = 2.182+.337*k
        top = BASE-rise*k
        lines = [p for p in data['steps'] if p['level']==k]
        coverage = complete(lines, ['x'], [(x,) for x in CROSS])
        mesh = hit = visible = noses = 0
        bodies = set()
        gaps, rises = [], []
        for line in lines:
            samples = line['samples']
            coverage &= len(samples)==3 and all(near(p['z'],front+d) for p,d in
                                               zip(samples,(-.288,-.169,-.044)))
            for p in samples:
                layers = p['layers']
                mesh += surface(p, 1, top)
                # A buried step has its own collider even if the public ground wins.
                match = [h for h in layers if near(h['y'],top) and h['ny']>.995 and
                         h['body'].startswith('OldTownEast/') and '/Public_' not in h['body']]
                if len(match)==1:
                    bodies.add(match[0]['body'])
                    hit += 1
                    visible += layers[0]==match[0]
                public = [h['y'] for h in layers if '/Public_' in h['body']]
                if public:
                    gaps.append(top-max(public))
            nose = line['nose']
            h = nose['physics']
            if surface(nose, 2, front) and near(h.get('z'),front) and h['nz']>.995:
                bodies.add(h['body'])
                noses += 1
            if line['beyond']:
                rises.append(top-line['beyond']['y'])
        body = next(iter(bodies)) if len(bodies)==1 else None
        ids.append(body)
        built = coverage and bool(body) and mesh==hit==15 and noses==5
        exposed = (visible==15 and len(gaps)==15 and min(gaps)>0 and len(rises)==5
                   and all(near(h,rise) if k<8 else .002<h<.18 for h in rises))
        result.append(dict(level=k, expected_y=top, body=body, mesh=mesh, collision=hit,
                           exposed=visible, noses=noses, built=built, clear=exposed,
                           min_ground_gap_m=min(gaps,default=None), front_rises_m=rises))
    return ids, result


def doors(data):
    leaves = data['leaves']
    panels = len(leaves)==8 and all(
        sum(near(x,c) and near(y,BASE) and near(h,BASE+2.842) for x,y,h in leaves)==2
        for c in (-1.326,-.442,.442,1.326))
    rows = data['doors']
    ids = {row['physics'].get('body') for row in rows}
    body = next(iter(ids)) if len(ids)==1 else None
    coverage = complete(rows, ('x','y'), [(x,y) for x in LANES for y in (-3.75,-2.64)])
    # Centre ray hits the projecting mullion, other rays hit glazing.
    front = all(surface(row,2,1.0805 if row['x']==0 else 1.0125) and
                near(row['physics'].get('z'),DOOR) and row['physics']['nz']>.995 for row in rows)
    return body, dict(panels=panels, closure=bool(body) and coverage and front)


def skin(x):
    # Underside and top of the tilted plate, in vertical projection.
    left = -4.479+math.floor((x+4.479)/.498)*.498
    slope = -.046*(2*left+.498)
    centre = -1.118-.046*left**2+slope*(x-left)
    thick = .033*math.hypot(slope,1)
    return centre-thick, centre+thick


def canopy(data):
    rows = data['roof']
    roof = complete(rows, ('i','z'), [(i,z) for i in range(1,36) for z in (1.263,3.019,5.121)])
    matches = 0
    covered = []
    errors = []
    pillar_ids = {row['physics'].get('body') for row in data['posts']}
    for row in rows:
        i = row['i']
        x = -4.479+i*.249
        matches += surface(row,1,skin(x)[1])
        hit = row['physics']
        # A nearby beam, end of a support or horizontal bounding box is
        # insufficient. Require the top face of the actual sloping skin.
        ok = (hit.get('body') and hit['body'] not in pillar_ids
              and near(hit['x'],x) and near(hit['z'],row['z']) and hit['ny']>.90
              and near(hit['y'],skin(x)[1]) and surface(row,1,hit['y']))
        if ok:
            covered.append(hit['body'])
        else:
            errors.append(dict(i=i,z=row['z'],expected_y=skin(x)[1],hit=hit))
    posts = data['posts']
    columns = complete(posts, ('side','z'), [(s,z) for s in (-1,1) for z in (1.209,3.996)])
    ends = []
    bodies = set()
    for row in posts:
        s = row['side']
        h = row['physics']
        bodies.add(h.get('body'))
        caps = [p['y'] for p in row['shape'] if p['body']==h.get('body')]
        # A horizontal cap must enter the skin over its full width and
        # stay below its surface, including both collider edges.
        low = max(skin(s*x)[0] for x in (3.76,3.918))
        high = min(skin(s*x)[1] for x in (3.76,3.918))
        cap = caps[0] if len(caps)==1 else None
        fitted = (cap is not None and low<=cap<=high and len(row['cap'])==2
                  and all(near(v,cap) and low<=v<=high for v in row['cap']))
        ends.append(dict(side=s,z=row['z'],top=cap,interval=[low,high],fitted=fitted))
        columns &= (surface(row,0,s*3.7675) and near(h.get('x'),s*3.76)
                    and h['nx']*s<-.995 and bool(row['ground']) and fitted)
    clearance = data['clearance']
    depths = [1.482]+[1.676+.337*k for k in range(1,9)]+[5.092]
    grid = sorted((x,round(z,4)) for x in LANES for z in depths)
    coverage = sorted((p['x'],round(p['z'],4)) for p in clearance)==grid
    room = [p['mesh'][1]-p['ground']['y'] for p in clearance if p['ground'] and p['mesh']]
    free = all(not p['physics'] or p['physics']['y']-p['ground']['y']>1.79
               for p in clearance if p['ground'])
    # The visual trusses are below the skin. Compare upward rays with
    # the design underside, separately from visual clearance under trusses.
    undersides = sum(1 for p in clearance if p['physics'].get('body') in covered
                     and p['physics']['ny']<-.90 and near(p['physics']['y'],skin(p['x'])[0]))
    checks = dict(roof=roof and matches==105, roof_collision=roof and len(covered)==105,
                  roof_underside=coverage and undersides==30, posts=columns and len(bodies)==4,
                  headroom=coverage and len(room)==30 and min(room)>1.79 and free)
    return checks, dict(post_caps=ends,roof_mesh=matches, roof_physics=len(covered),
                        roof_hits=sum(bool(p['physics']) for p in rows),
                        roof_underside=undersides,roof_bodies=len(set(covered)),
                        roof_failures=errors,
                        min_clearance_m=min(room,default=None))


def capsule(snapshot):
    shapes = snapshot['shapes']
    if snapshot['hz']!=60 or snapshot['mask']!=7 or len(shapes)!=1:
        return False
    s = shapes[0]
    return (s['type']=='CapsuleShape3D' and near(s['height'],1.79) and near(s['radius'],.31)
            and near(s['foot'],0) and near(s['upright'],1) and all(near(v,1) for v in s['scale'])
            and all(near(v,w) for v,w in zip(s['offset'],[0,.895,0])))


def first(rows, predicate):
    return next((p['tick'] for p in rows if predicate(p)),None)


def ordered(ticks):
    return None not in ticks and all(a<b for a,b in zip(ticks,ticks[1:]))


def approach(row, ids, door, rise):
    lane = row['lane']
    frames = row['frames']
    if [p['tick'] for p in frames]!=list(range(PUSH+25)):
        return dict(ok=False,lane=lane,error='missing or unordered frames')
    clock = [p['physics_tick'] for p in frames]
    start, end = frames[0], frames[-1]
    wall = row['wall']
    park = row['pavement']
    drive = frames[1:PUSH+1]
    contacts = [first(drive,lambda f: ids[k] in f['contacts']) for k in reversed(range(9))]
    supports = [first(drive,lambda f: f['floor'] and ids[k] and f['under'].get('body')==ids[k]
                      and near(f['under'].get('y'),BASE-rise*k)) for k in reversed(range(9))]
    door_tick = first(drive,lambda p: door in p['contacts'])
    def seated(p):
        return (p['floor'] and p['under'].get('body')==ids[0] and near(p['y'],BASE,.005)
                and near(p['under'].get('y'),BASE) and near(p['z'],DOOR+.31,.005))
    checks = dict(
        capsule=capsule(row['capsule_start']) and capsule(row['capsule_end']),
        clock=clock==list(range(clock[0],clock[0]+PUSH+25)),
        start=(start['floor'] and near(start['x'],lane,.05) and near(start['z'],START,.03)
               and park.get('ny',0)>.8 and near(start['y'],park['y'],.03)
               and '/Public_' in park['body'] and start['under'].get('body')==park['body']),
        input=all(p['forward']==(0<p['tick']<=PUSH) and p['jump'] is False for p in frames),
        corridor=all(abs(p['x']-lane)<.16 and p['z']>=DOOR+.31-.005 for p in frames),
        grounded=all(p['floor'] for p in frames),
        wall=wall.get('body')==door and near(wall.get('z'),DOOR) and wall['nz']>.995,
        ascending=ordered(contacts) and ordered(supports),
        contact=door_tick is not None and supports[-1] is not None and door_tick>supports[-1],
        arrival=any(seated(p) for p in drive),
        stable=all(seated(p) and ids[0] in p['contacts'] for p in frames[-12:]))
    return dict(ok=all(checks.values()),lane=lane,checks=checks,contact_ticks=contacts,
                support_ticks=supports,door_tick=door_tick,last_xyz=[end[k] for k in 'xyz'],
                unsupported=[p['tick'] for p in frames if not p['floor']])


def assess(data):
    ids, levels = stair_levels(data)
    door, checks = doors(data)
    cover, details = canopy(data)
    attempts = [approach(row,ids,door,data['rise']) for row in data['walks']]
    checks.update(cover)
    checks.update(geometry=len(data['steps'])==45 and len(set(ids))==9 and door not in ids
                  and all(s['built'] for s in levels), exposed=all(s['clear'] for s in levels),
                  walks=data['mode']==0 and complete(attempts,['lane'],[(x,) for x in LANES])
                  and all(a['ok'] for a in attempts))
    return dict(criteria='oskar.v2',ok=all(checks.values()),checks=checks,levels=levels,door=door,canopy=details,walks=attempts)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('folder',type=Path)
    parser.add_argument('sha256')
    parser.add_argument('--save',action='store_true')
    args = parser.parse_args()
    folder = args.folder
    m = json.loads((folder/'manifest.json').read_bytes())
    log = (folder/'engine.log').read_text(encoding='utf-8-sig')
    if m['production_pck']!=args.sha256.lower() or m['production_pck']==m['test_pck']:
        raise ValueError('PCK mismatch')
    if 'QA_OSKAR_COMPLETE 45 3' not in log or 'ERROR:' in log or 'WARNING:' in log:
        raise ValueError('Incomplete run or engine error')
    raw = (folder/'scene.json').read_bytes()
    data = json.loads(raw)
    if data['schema']!='oskar.v1' or not near(data['rise'],m['rise'],.00001):
        raise ValueError('Mismatched geometry target')
    result = assess(data)
    result.update(production_pck=m['production_pck'],rise=m['rise'],
                  data_sha256=hashlib.sha256(raw).hexdigest())
    print(json.dumps(result,indent=2))
    if args.save:
        path = folder/'assessment.json'
        encoded = json.dumps(result,indent=2)
        if path.exists() and path.read_text(encoding='utf8') != encoded:
            raise ValueError('Historical assessment preserved. Re-evaluate without --save.')
        if not path.exists():
            path.write_text(encoded,encoding='utf8')
    return 0 if result['ok'] else 1


if __name__=='__main__':
    raise SystemExit(main())
