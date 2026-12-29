"""Summarise measured layers and approaches. No building acceptance decisions."""
from pathlib import Path
import csv
import json
import sys


def delta(a,b):
    if a is None or b is None:
        return None
    return round(a-b,5)


def report(folder):
    doors = [json.loads(row) for row in (folder/'contacts.jsonl').read_bytes().splitlines()]
    if [d['id'] for d in doors]!=['D945_1','D945_2','D945_3','D892']:
        raise ValueError('Incomplete contact log')
    rows = []
    summary = {}
    for door in doors:
        if len(door['points'])!=50 or len(door['walks'])!=3:
            raise ValueError('Incomplete sampling grid for '+door['id'])
        candidates = door['leaf_y']
        leaf = min(candidates) if candidates and max(candidates)-min(candidates)<.002 else None
        overview = []
        for p in door['points']:
            peaks = p['mesh']
            terrain = max((v for k,v in peaks.items() if k.startswith('Public_')),default=None)
            flight = max((v for k,v in peaks.items() if k.startswith('flight:')),default=None)
            front = max((v for k,v in peaks.items() if not k.startswith(('Public_','flight:'))),default=None)
            top = max(peaks.values(),default=None)
            layers = p['collisions']
            y = layers[0][1] if layers else None
            support = layers[0][0] if layers else None
            below = max((h for name,h,ny in layers if ny>.7 and
                         ('GrandStair_' in name or '/Public_' in name or 'GrandLanding' in name)),default=None)
            row = dict(id=door['id'],x=p['x'],depth=p['depth'],X=p['world_xz'][0],Z=p['world_xz'][1],
                       door_y=leaf,W_foot=door['foot_W'],flight_mesh=flight,terrain_mesh=terrain,
                       other_mesh=front,highest_mesh=top,first_hit_y=y,first_body=support,
                       flight_or_terrain_hit=below,mesh_minus_door=delta(top,leaf),
                       hit_minus_door=delta(y,leaf),mesh_minus_hit=delta(top,y))
            rows.append(row)
            if abs(p['depth']-.60)<.0001:
                overview.append([p['x'],delta(top,leaf),delta(y,leaf)])
        attempts = []
        for walk in door['walks']:
            frames = walk['frames']
            if not frames:
                attempts.append(dict(lane=walk['lane'],problem='missing starting surface'))
                continue
            end = frames[-1]
            wall = walk['wall'].get('z')
            attempts.append(dict(lane=walk['lane'],start_y=frames[0]['y'],last_xyz=[end[k] for k in ('x','y','z')],
                                 last_support=end['under'].get('body'),last_y_minus_door=delta(end['y'],leaf),
                                 wall_z=wall,last_z_minus_wall=delta(end['z'],wall),
                                 final_grounded_samples=sum(r['floor'] for r in frames[-12:]),
                                 nearest_z=min(r['z'] for r in frames)))
        summary[door['id']] = dict(leaf_y=leaf,foot_W=door['foot_W'],
                                    at_060_x_meshMinusLeaf_hitMinusLeaf=overview,walks=attempts)
    with (folder/'levels.csv').open('w',newline='',encoding='utf8') as f:
        writer = csv.DictWriter(f, fieldnames=rows[0].keys())
        writer.writeheader()
        writer.writerows(rows)
    text = json.dumps(summary,indent=2)
    (folder/'summary.json').write_text(text,encoding='utf8')
    print(text)


if __name__=='__main__':
    report(Path(sys.argv[1]))
