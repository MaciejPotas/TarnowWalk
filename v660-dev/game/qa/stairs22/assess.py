"""Evaluate the exported Rynek 22 scene and both sets of uninterrupted walking attempts."""
from pathlib import Path
import json
import sys

LEVELS = [.849, .692, .535, .378, .221, .064]
LANES = (0., -.25, .25)
STAIR = 'OldTownEast/Rynek22Stair'


def near(value, expected, tolerance):
    return value is not None and abs(value-expected) <= tolerance


def on_landing(p):
    return (p['grounded'] and abs(p['x']) <= .47 and .38 <= p['z'] <= .82 and
            near(p['y'], LEVELS[0], .025) and p['under'].get('body') == STAIR+'0')


def walk(samples, lane, pavement):
    track = [s for s in samples if s['lane'] == lane]
    if [p['tick'] for p in track] != list(range(205)) or not pavement:
        return dict(lane=lane, success=False, problem='missing walk or pavement')
    start = track[0]
    valid_start = (near(start['z'], 3.55, .055) and near(start['x'], lane, .025)
                   and near(start['y'], pavement['y'], .035) and start['grounded']
                   and pavement['ny'] > .8 and not pavement['body'].startswith(STAIR))
    controls = all(not p['jump'] and p['forward'] == (1 <= p['tick'] <= 180) for p in track)
    straight = all(abs(p['x']-lane) < .16 and p['z'] >= .38 for p in track)
    stable = all(on_landing(p) for p in track[-12:])
    reached = next((p['tick'] for p in track if on_landing(p)), None)
    contacts = sorted(set(b for p in track[-48:] for b in p['contacts']))
    levels = sorted({p['under']['body'] for p in track if p['grounded']
                     and p['under'].get('body','').startswith(STAIR)})
    return dict(lane=lane, valid_start=valid_start, controls=controls, straight=straight,
                stable_landing=stable, arrival_tick=reached, last=track[-1],
                nearest_z=min(p['z'] for p in track), peak_y=max(p['y'] for p in track),
                first_rise_m=LEVELS[-1]-pavement['y'], last_contacts=contacts,
                sampled_support=levels, success=valid_start and controls and straight and stable
                and reached is not None and reached <= 180)


def assess(scene, samples):
    shapes = scene['shapes']
    body_ok = (len(shapes)==1 and abs(shapes[0]['foot'])<.002 and
               scene['mask']>0 and scene['hz']==60 and scene['mode']==0)
    radius = shapes[0]['radius'] if shapes else 0
    levels = []
    for k,y in enumerate(LEVELS):
        group = [s for s in scene['treads'] if s['level']==k]
        mesh = sum(near(s['surface'],y,.002) for s in group)
        hits = sum(s['physics'].get('body')==STAIR+str(k) and
                   near(s['physics'].get('y'),y,.002) and s['physics'].get('ny',0)>.995
                   for s in group)
        levels.append(dict(level=k, expected_y=y, tests=len(group), mesh_ok=mesh, collision_ok=hits))
    issues = []
    sweeps = 0
    coverage = {}
    for kind in ('posts','bars'):
        records = scene[kind]
        coverage[kind] = len({(s['level'],s['side']) for s in records})
        for s in records:
            side = s['side']
            surface = s['surface']
            phys = s['physics']
            expected_x = .783-(.026 if kind=='posts' else .042)
            if not near(surface,side*expected_x,.006):
                issues.append([kind,s['level'],side,'mesh',surface])
            if not near(phys.get('x'),side*.7435,.006) or phys.get('nx',0)*side>-.99:
                issues.append([kind,s['level'],side,'physics',phys])
            if kind=='posts':
                sweep = s.get('sweep',{})
                if (near(sweep.get('x'),side*(.7435-radius),.012)
                        and sweep.get('nx',0)*side<-.97
                        and sweep.get('body') and sweep['body']==phys.get('body')):
                    sweeps += 1
                else:
                    issues.append([kind,s['level'],side,'capsule',sweep])
    doors = scene['door']
    closed = len(doors)==3 and all(near(h.get('z'),.4,.01) and h.get('nz',0)>.99 for h in doors)
    pavement = {r['lane']:r['pavement'] for r in scene['approach']}
    attempts = [walk(samples,lane,pavement.get(lane)) for lane in LANES]
    checks = dict(body=body_ok,
                  levels=all(s['tests']==s['mesh_ok']==s['collision_ok']==9 for s in levels),
                  rails=not issues and coverage=={'posts':12,'bars':12} and sweeps==12,
                  closed_door=closed, walk=all(r['success'] for r in attempts))
    return dict(pass_stairs22=all(checks.values()),checks=checks,levels=levels,
                sweeps_ok=sweeps,rail_issues=issues,doors=doors,attempts=attempts)


# T has two distinct, unnamed StaticBody3D nodes. Recover their identities
# from the vertical and horizontal rays before judging the Walker contacts.
def assess_right(scene, samples, radius):
    heights = (.184,.055)
    floor_ids = []
    levels = []
    for k,y in enumerate(heights):
        group = [s for s in scene['treads'] if s['level']==k]
        faces = [s for s in scene['risers'] if s['level']==k]
        bodies = {s['physics'].get('body') for s in group+faces}
        body = next(iter(bodies)) if len(bodies)==1 else None
        floor_ids.append(body)
        # The limestone cap is 7 mm above the structural collision surface.
        mesh = sum(near(s['surface'],y+.007,.002) for s in group)
        hits = sum(near(s['physics'].get('y'),y,.002) and
                   s['physics'].get('ny',0)>.995 for s in group)
        risers = sum(near(s['physics'].get('z'),(.7905,1.1045)[k],.002) and
                     s['physics'].get('nz',0)>.995 for s in faces)
        complete = (all(sum(r['lane']==lane for r in group)==3 for lane in LANES)
                    and {r['lane'] for r in faces}==set(LANES))
        levels.append(dict(level=k, expected_y=y, body=body, mesh_ok=mesh,
                           collision_ok=hits, riser_ok=risers,
                           success=complete and bool(body) and len(group)==mesh==hits==9
                           and len(faces)==risers==3))
    valid_levels = all(r['success'] for r in levels) and floor_ids[0]!=floor_ids[1]
    wall = 'OldTownEast/MarketContact_22'
    doors = scene['door']
    closed = (len(doors)==3 and all(h.get('body')==wall and near(h.get('z'),.4,.01)
                                  and h.get('nz',0)>.99 for h in doors))
    pavement = {r['lane']:r['pavement'] for r in scene['approach']}
    attempts = []
    for lane in LANES:
        track = [s for s in samples if s['lane']==lane]
        grade = pavement.get(lane)
        if [p['tick'] for p in track]!=list(range(205)) or not grade:
            attempts.append(dict(lane=lane, success=False, problem='missing walk or pavement'))
            continue
        start = track[0]
        valid_start = (near(start['z'],3.55,.055) and near(start['x'],lane,.025)
                       and near(start['y'],grade['y'],.035) and start['grounded']
                       and grade['ny']>.8 and grade['body'] not in floor_ids)
        controls = all(not p['jump'] and p['forward']==(1<=p['tick']<=180) for p in track)
        straight = all(abs(p['x']-lane)<.16 and p['z']>=.38 for p in track)
        # The stopped capsule must rest on the upper block and be touching
        # the closed door, not merely stop against the first riser.
        def arrived(p):
            return (p['grounded'] and near(p['z'],.4+radius,.025)
                    and near(p['y'],heights[0],.025) and near(p['x'],lane,.04)
                    and floor_ids[0] and p['under'].get('body')==floor_ids[0]
                    and near(p['under'].get('y'),heights[0],.002))
        reached = next((p['tick'] for p in track if arrived(p)),None)
        stable = all(arrived(p) for p in track[-12:])
        touched = any(wall in p['contacts'] and arrived(p) for p in track[1:181])
        contact_ticks = [next((p['tick'] for p in track[1:181] if body in p['contacts']),None)
                         for body in floor_ids]
        ordered = (None not in contact_ticks and contact_ticks[1]<contact_ticks[0])
        attempts.append(dict(lane=lane,valid_start=valid_start,controls=controls,
                             straight=straight,stable_landing=stable,arrival_tick=reached,
                             door_contact=touched,contact_ticks_top_bottom=contact_ticks,
                             nearest_z=min(p['z'] for p in track),last=track[-1],
                             last_contacts=sorted({b for p in track[-48:] for b in p['contacts']}),
                             success=valid_start and controls and straight and stable and
                             ordered and touched and reached is not None and reached<=180))
    checks = dict(right_levels=valid_levels,right_closed_door=closed,
                  right_walk=all(a['success'] for a in attempts))
    return dict(checks=checks,levels=levels,doors=doors,attempts=attempts)


def main(folder):
    scene = json.loads((folder/'scene.json').read_bytes())
    samples = list(map(json.loads,(folder/'walk.jsonl').read_bytes().splitlines()))
    report = assess(scene,samples)
    right_scene = json.loads((folder/'right_scene.json').read_bytes())
    right_samples = list(map(json.loads,(folder/'right_walk.jsonl').read_bytes().splitlines()))
    radius = scene['shapes'][0]['radius'] if scene['shapes'] else 0
    report['right'] = assess_right(right_scene,right_samples,radius)
    report['checks'].update(report['right']['checks'])
    report['pass_stairs22'] = report['pass_stairs22'] and all(report['right']['checks'].values())
    report['production_pck'] = json.loads((folder/'manifest.json').read_bytes())['production_pck']
    text = json.dumps(report,indent=2)
    (folder/'assessment.json').write_text(text,encoding='utf8')
    print(text)
    return 0 if report['pass_stairs22'] else 1


if __name__ == '__main__':
    raise SystemExit(main(Path(sys.argv[1])))
