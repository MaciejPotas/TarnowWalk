from collections import Counter
import csv
import json
from pathlib import Path
import sys


def read_rows(path):
    return [json.loads(line) for line in path.read_bytes().splitlines()]


def assess(folder):
    log = (folder / "engine.log").read_text(encoding="utf-8-sig")
    if 'ERROR:' in log or 'FRONTAGE_COMPLETE 23' not in log:
        raise ValueError(f'Engine errors or incomplete run in {folder}')
    data = read_rows(folder / 'scan.jsonl')
    routes = read_rows(folder / 'routes.jsonl')
    controls = read_rows(folder / "control.jsonl")
    summary = []
    failures = []
    if sorted(r['number'] for r in controls) != [3, 13, 14, 19, 20, 21, 23]:
        raise ValueError('Missing controls')
    for test in controls:
        if (test['enabled']['status'] != 'blocked' or test['disabled']['status'] != 'blocked'
                or test['enabled']['stop'] < test['disabled']['stop'] + .25):
            failures.append(['no measured effect of restoring colliders', test])
    arcades = {13, 14, 19, 20, 21}
    expected = {*range(2, 25), *range(181, 186), 1841}
    if {r['number'] for r in data} != expected:
        raise ValueError('Incomplete Rynek scan')
    if Counter((r['number'], r['direction']) for r in routes) != Counter(
            (n, d) for n in arcades for d in (-1, 1)):
        raise ValueError('Incomplete arcade sweeps')
    for route in routes:
        if route['blocked']:
            failures.append(['blocked arcade', route])
    for n in sorted(expected):
        layers = [[r for r in data if r['number'] == n and r['y'] == y] for y in (1.25, 1.65, 5.85)]
        count = len(layers[0])
        if count == 0 or count * .1 < layers[0][0]['width'] - .001:
            raise ValueError('Insufficient samples at ' + str(n))
        opened = 0
        widest = consecutive = 0
        bay_hits = [0, 0]
        bay_run = [0, 0]
        contacts = 0
        max_rear_error = 0
        closest = 99
        for i, (low, eye, high) in enumerate(zip(*layers, strict=True)):
            x = low['x']
            u = x / low['width']
            if any(abs(rec['x'] - (i+.5)*rec['width']/count) > .001 for rec in (low, eye, high)):
                raise ValueError('Invalid sample spacing')
            passage = n == 4 and 7.08 < x < 9.79
            if high['mesh'] is None:
                failures.append(['upper facade missing', high])
            for rec in (low, eye):
                if not passage and (rec['mesh'] is None or rec['wall'] is None):
                    failures.append(['missing wall or mesh', rec])
                if n in arcades:
                    # Check the wall behind the arcade separately, even behind a pier.
                    if rec.get('mesh_rear') is None or rec['rear'] is None:
                        failures.append(['missing arcade rear wall', rec])
                    else:
                        error = abs(rec['mesh_rear'] - rec['rear'])
                        max_rear_error = max(max_rear_error, error)
                        if error > .30:
                            failures.append(['rear wall offset exceeds capsule radius margin', rec])
                    if rec['mesh'] is not None and rec['mesh'] > -.5 and rec['wall'] is not None and rec['wall'] < -1.5:
                        failures.append(['missing arcade pier', rec])
            move = low['move']
            if 'first_contact' in low:
                original = low['first_contact']
                # Independent horizontal section of the right jamb. A narrow
                # ray beyond its edge sees the plaster at .138. The circular
                # footprint of the player can still touch its .400 corner.
                if n != 22 or not 10.95 < x < 13.15:
                    failures.append(['unexpected floor contact', low])
                    continue
                lateral = max(11.32-x, x-12.76, 0.)
                front = .400 if lateral==0 else .138
                radius = .310
                reach = max(0.,radius**2-lateral**2)**.5
                stop = max(.138+radius,.400+reach)
                normal = reach/radius if stop>.138+radius else 1.
                if (original['status'] != 'ground' or move['status'] != 'blocked' or
                        move['body'] == original['body'] or abs(move['normal']-normal) > .025 or
                        move['stop'] > original['stop'] or low['wall'] is None or
                        move['body'] != 'OldTownEast/MarketContact_22' or
                        move['body'] != low['wall_node'] or abs(move['stop']-stop) > .006 or
                        abs(low['wall']-front) > .002):
                    failures.append(['unproven wall behind low step', low])
            if move['status'] == 'open':
                opened += 1
                consecutive += 1
                widest = max(widest, consecutive)
                if not passage:
                    failures.append(['unintended opening', low])
            elif move['status'] != 'blocked':
                failures.append(['no valid contact', low])
            else:
                consecutive = 0
                contacts += 1
                if n in arcades:
                    side = int(u >= .5)
                    bay_run[side] = bay_run[side] + 1 if move['stop'] < -1.25 else 0
                    bay_hits[side] = max(bay_hits[side], bay_run[side])
                if not passage and low['mesh'] is not None and eye['mesh'] is not None:
                    clearance = move['stop'] - max(low['mesh'], eye['mesh'])
                    closest = min(clearance, closest)
                    if clearance < -.001:
                        failures.append(['capsule axis behind facade', low, eye])
            if n == 3 and (.16 < u < .34 or .63 < u < .81):
                if low['wall'] is None or abs(low['wall'] + .745) > .12:
                    failures.append(['missing gate', low])
        if n == 4 and widest * low['width']/count < 1.9:
            failures.append(['Tertila clear width below 1.9 m', opened])
        if n in arcades and min(bay_hits) * low['width']/count < 1.2:
            failures.append(['arcade bay too narrow', n, bay_hits])
        summary.append(dict(section=n, width_m=round(low['width'], 3), stations=count,
                            open_to_6m=opened, contact_count=contacts,
                            min_axis_clearance_m=round(closest, 4),
                            max_arcade_rear_delta_m=round(max_rear_error, 4) if n in arcades else ''))
    with (folder / 'frontage.csv').open('w', encoding='utf8', newline='') as fp:
        writer = csv.DictWriter(fp, fieldnames=summary[0].keys())
        writer.writeheader()
        writer.writerows(summary)
    report = dict(fronts=23, returns=6, sections=len(summary), mesh_samples=len(data),
                  sweeps=sum(r['stations'] for r in summary),
                  step_retests=sum('first_contact' in r for r in data), routes=len(routes), controls=len(controls), failures=failures)
    (folder / 'result.json').write_text(json.dumps(report, indent=2), encoding='utf8')
    print(folder, 'sweeps', report['sweeps'], 'failures', len(failures))
    if failures:
        raise SystemExit(1)


if __name__ == '__main__':
    assess(Path(sys.argv[1]))
