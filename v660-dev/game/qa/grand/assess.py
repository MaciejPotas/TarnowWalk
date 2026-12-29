"""Offline checks for four Wielkie Schody bays. No engine, no building verdict.

python -B game/qa/grand/assess.py qa/grand/<attempt> [--save] [--sha256 EXPECTED]
Exit 0 = recorded technical checks met, 1 = discrepancy, 2 = invalid input.
--save writes assessment.json beside the raw log. The measurements are never
rewritten. The same geometry targets apply to every input, including controls.
"""
from pathlib import Path
import argparse
import hashlib
import json
import math
import sys

# Centre X,Z, panel foot Y, closure depth, body. D945_2 is a shop window.
TARGET = {
    'D945_1': (208.31,-19.578,4.119,.293,'GrandBay_0'),
    'D945_2': (207.92,-21.158,4.478,.474,'GrandBay_1'),
    'D945_3': (207.53,-22.738,4.719,.293,'GrandBay_2'),
    'D892': (206.182993,-27.175397,5.679,.5495,'ChapelDoor'),
}
PART = 'OldTownEast/'
LANES = (0.,-.16,.16)
V1_PROBES = {
    '77a9113dcdc30dd115f90832dd2d2423ad345a08c39bb7373c25fabc8674d4db',
    'd0e6c3a69fdb4a7cb37fa203ff1aafcb4cf14808e068c1467158ba6fcb1cf087',
}
LEGACY_TICKS = list(range(0,132,8))+list(range(132,145))
FULL_TICKS = list(range(145))
RADIUS = .31  # qa/stairs22/1798534747033194300/scene.json
MM = .001


def close(v,expected,tol=MM):
    return isinstance(v,(float,int)) and abs(v-expected)<=tol


def digest(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def grid(bay):
    chapel = bay['id']=='D892'
    X,Z,base,_,_ = TARGET[bay['id']]
    ax,az = (-3.07,-9.72) if chapel else (-1.17,-4.74)
    length = math.hypot(ax,az)
    edge = .518 if chapel else .58
    depths = ((.583,.60,.675,.75,.835,.94,1.04,1.15,1.25,1.44) if chapel else
              (.39,.48,.56,.60,.69,.75,.845,.92,1.07,1.25))
    points = bay['points']
    plan = {(x,d) for x in (-edge,-.5,0.,.5,edge) for d in depths}
    if len(points)!=50 or {(p['x'],p['depth']) for p in points}!=plan:
        raise ValueError('Missing or duplicated samples for '+bay['id'])
    issues = []
    matches = 0
    peak = 0.
    for p in points:
        u,d = p['x'],p['depth']
        px,pz = p['world_xz']
        if not (close(px,X+(ax*u-az*d)/length) and close(pz,Z+(az*u+ax*d)/length)):
            raise ValueError('Survey frame mismatch for '+bay['id'])
        layers = p['collisions']
        if not layers or not p['mesh']:
            issues.append([u,d,'no mesh or collision'])
            continue
        name,y,ny = layers[0]
        top = max(p['mesh'].values())
        peak = max(peak,abs(top-y))
        if close(top,y) and ny>=.99:
            matches += 1
        else:
            issues.append([u,d,'mesh vs first contact',round(top-y,6),ny])
        if chapel:
            # Treads 367 mm deep, centred at 1.462, 1.095 and .728 m.
            step = 0 if d>1.2785 else 1 if d>.9115 else 2
            target = base+.067*(1+step)
            if (name!=PART+'ChapelStep_'+str(step) or not close(y,target)
                    or not close(top,target) or not close(p['mesh'].get('WielkieSchody_1_D892'),target)):
                issues.append([u,d,'tread',step,round(y,5)])
            if not any(close(h,base) and normal>.99 for _,h,normal in layers[1:]):
                issues.append([u,d,'no underlying base at 5.679'])
        elif d<=.8885:
            if not (name.startswith(PART+'GrandSill_') and close(top,base) and close(y,base)
                    and any(k.startswith('box:') and close(h,base) for k,h in p['mesh'].items())):
                issues.append([u,d,'flat sill',round(y,5)])
        elif d<=1.20:
            # The public flight can cover part of the intermediate apron.
            if not any(b.startswith(PART+'GrandApron_') and close(h,base-.143)
                       and n>.99 for b,h,n in layers):
                issues.append([u,d,'apron'])
            if not base-.143-MM<=y<=base+MM:
                issues.append([u,d,'outside approach gradient'])
    panel = len(bay['leaf_y'])>=2 and all(close(y,base) for y in bay['leaf_y'])
    return dict(panel_ok=panel,mesh_collision_mm_ok=matches,max_delta_m=round(peak,6),
                problems=issues,ok=panel and matches==50 and not issues)


def first_tick(track, condition):
    return next((p['tick'] for p in track if condition(p)),None)


def ascent(track,base):
    # A capsule can touch the next edge before the vertical ray crosses it.
    # Require both sequences, not simultaneous contact and vertical support.
    touching,under = [],[]
    for i in range(3):
        name = PART+'ChapelStep_'+str(i)
        touching.append(first_tick(track,lambda f: name in f['contacts']))
        under.append(first_tick(track,lambda f: f['floor'] and f['under'].get('body')==name
                                and close(f['under'].get('y'),base+.067*(i+1))))
    def ordered(seq):
        return None not in seq and seq[0]<seq[1]<seq[2]
    base_seen = first_tick(track,lambda f: 1.6455<f['z']<1.971
                           and close(f['under'].get('y'),base))
    ok = (ordered(touching) and ordered(under) and base_seen is not None
          and base_seen<under[0] and all(f['floor'] for f in track))
    return dict(ok=ok,step_contact_ticks=touching,under_axis_ticks=under,
                approach_base_tick=base_seen)


def sampling(probe_hash,bays):
    # Never infer the cadence from which frames happen to survive.
    if probe_hash.lower() in V1_PROBES:
        if any('schema' in b or 'stride' in b for b in bays):
            raise ValueError('Legacy probe has incompatible metadata')
        return 'grand.v1'
    if all(b.get('schema')=='grand.v2' and b.get('stride')==1 for b in bays):
        return 'grand.v2'
    raise ValueError('Unknown probe, missing version or conflicting cadence')


def capsule(snapshot):
    shapes = snapshot['shapes']
    if (snapshot['hz']!=60 or snapshot['mask']<=0 or len(shapes)!=1
            or shapes[0]['type']!='CapsuleShape3D'):
        raise ValueError('Expected one active Walker capsule at 60 Hz')
    c = shapes[0]
    sx,sy,sz = c['scale']
    dx,dy,dz = c['offset']
    radius = c['radius']*sx
    height = c['height']*sy
    if not (close(sx,1.) and close(sy,1.) and close(sz,1.)
            and close(c['upright'],1.) and close(dx,0.) and close(dz,0.)
            and close(c['foot'],0.) and close(dy,height*.5)
            and close(radius,RADIUS) and close(height,1.79)):
        raise ValueError('Walker capsule scale, dimensions or origin changed')
    return radius,height


def walk(key,a,schema):
    _,_,base,face,stop = TARGET[key]
    chapel = key=='D892'
    lane = a['lane']
    frames = a['frames']
    full = schema=='grand.v2'
    if [p['tick'] for p in frames]!=(FULL_TICKS if full else LEGACY_TICKS):
        return dict(lane=lane,ok=False,problem='missing or unordered frames')
    if full:
        physics = [p['physics_tick'] for p in frames]
        if not all(type(t) is int for t in physics) or physics!=list(range(physics[0],physics[0]+145)):
            return dict(lane=lane,ok=False,problem='discontinuous physics clock')
        radius,height = capsule(a['capsule_start'])
        r_end,h_end = capsule(a['capsule_end'])
        if not (close(radius,r_end,.00001) and close(height,h_end,.00001)):
            return dict(lane=lane,ok=False,problem='capsule changed during walk')
    else:
        radius,height = RADIUS,None
    wall = a['wall']
    start,end = frames[0],frames[-1]
    drive = [f for f in frames if 0<f['tick']<=120]
    surface = PART+('ChapelStep_2' if chapel else 'GrandSill_')
    expected_y = base+(.201 if chapel else 0.)
    def settled(f):
        ground = f['under']
        return (f['floor'] and ground.get('body','').startswith(surface)
                and close(ground.get('y'),expected_y) and ground.get('ny',0)>.99
                and close(f['y'],expected_y,.005) and close(f['z'],face+radius,.005))
    # A sloping approach may support the capsule on a neighbouring tread.
    # Validate its plan position, input and actual settled support separately.
    checks = {
        'start': (start['floor'] and close(start['z'],2.62,.015)
                  and close(start['x'],lane,.05) and a['pavement'].get('ny',0)>.7),
        'controls': all(f['forward']==(0<f['tick']<=120) for f in frames),
        'corridor': all(abs(f['x']-lane)<.16 and f['z']>=face+radius-.005 for f in frames),
        'closure_ray': (wall.get('body')==PART+stop and close(wall.get('z'),face)
                        and close(wall.get('x'),lane) and close(wall.get('ny'),0.)),
        'arrival': any(settled(f) for f in drive),
        'final_support': all(settled(f) and f['under']['body'] in f['contacts']
                             for f in frames[-12:]),
    }
    if full:
        checks['no_jump'] = all(f['jump'] is False for f in frames)
    touched = first_tick(drive,lambda f: PART+stop in f['contacts'])
    stairs = ascent(drive,base) if chapel else None
    # The acceptance target for a walk is a stable position at the closure.
    # A sampled slide contact is stronger evidence and is reported separately.
    if chapel:
        checks['ascent'] = stairs['ok']
    else:
        checks['front_contact'] = touched is not None
    return dict(lane=lane,ok=all(checks.values()),checks=checks,stairs=stairs,
                radius_m=radius,height_m=height,frames=len(frames),
                closure_contact_count=sum(PART+stop in f['contacts'] for f in drive),
                last_xyz=[round(end[c],6) for c in ('x','y','z')],
                closure_contact_tick=touched,closure_ray_m=wall.get('z'),
                clearance_m=round(end['z']-face-radius,6),
                unsupported_ticks=[f['tick'] for f in frames if not f['floor']])


def assess(folder,expected=None):
    raw = folder/'contacts.jsonl'
    manifest = json.loads((folder/'manifest.json').read_bytes())
    production = manifest['production_pck']
    if expected and production!=expected.lower():
        raise ValueError('Unexpected PCK '+production)
    engine = (folder/'engine.log').read_text(encoding='utf-8-sig')
    if 'QA_GRAND_COMPLETE 4 ' not in engine or 'ERROR:' in engine or 'WARNING:' in engine:
        raise ValueError('Incomplete run or engine error')
    bays = [json.loads(row) for row in raw.read_bytes().splitlines()]
    if len(bays)!=4 or {b['id'] for b in bays}!=set(TARGET):
        raise ValueError('Missing or duplicate bay')
    schema = sampling(manifest['test']['probe.gd'],bays)
    result = {}
    for bay in bays:
        key = bay['id']
        lanes = bay['walks']
        if sorted(t['lane'] for t in lanes)!=sorted(LANES):
            raise ValueError('Missing or duplicated approach for '+key)
        surface = grid(bay)
        attempts = [walk(key,a,schema) for a in lanes]
        # At least one real contact must establish the closure at every bay.
        contacts = sum(t.get('closure_contact_tick') is not None for t in attempts)
        result[key] = dict(grid=surface,walks=attempts,direct_contact_lanes=contacts,
                           ok=surface['ok'] and contacts>0 and all(t['ok'] for t in attempts))
    trials = [t for b in result.values() for t in b['walks']]
    missing = [[n,t['lane']] for n,b in result.items() for t in b['walks']
               if t.get('closure_contact_tick') is None]
    air = [[n,t['lane'],t['unsupported_ticks']] for n,b in result.items() for t in b['walks']
           if t.get('unsupported_ticks')]
    limitations = ['Descent and diagonal access',
                   'Full width of the chapel base in front of the bottom step',
                   'Appearance, interiors and whole-building acceptance']
    if schema=='grand.v1':
        limitations.extend(['Continuous support between sampled ticks',
                            'Capsule dimensions in this run, assumed radius 0.310 m from stairs22'])
    if missing:
        limitations.append('Direct player contact with the closure when no slide contact was recorded')
    return dict(recorded_checks_ok=all(b['ok'] for b in result.values()),
                schema=schema,frames_per_walk=145 if schema=='grand.v2' else len(LEGACY_TICKS),
                capsule_source='measured' if schema=='grand.v2' else 'historical assumption',
                production_pck=production,probe_sha256=manifest['test']['probe.gd'],
                contacts_sha256=digest(raw),assessor_sha256=digest(Path(__file__)),
                mesh_collision_mm_ok=sum(b['grid']['mesh_collision_mm_ok'] for b in result.values()),
                approaches_ok=sum(t['ok'] for t in trials),direct_contact_all_lanes=not missing,
                closure_contacts_not_logged=missing,
                airborne_samples=air,scope='Recorded ground, collision planes and frontal approaches only',
                unconfirmed=limitations,bays=result)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('folder',type=Path)
    parser.add_argument('--save',action='store_true')
    parser.add_argument('--sha256')
    args = parser.parse_args()
    try:
        result = assess(args.folder,args.sha256)
        data = json.dumps(result,indent=2,allow_nan=False)
        if args.save:
            (args.folder/'assessment.json').write_text(data+'\n',encoding='utf8')
    except (OSError,ValueError,TypeError,KeyError,IndexError) as error:
        print('Invalid record:',error,file=sys.stderr)
        return 2
    print(data)
    return 0 if result['recorded_checks_ok'] else 1


if __name__=='__main__':
    raise SystemExit(main())
