"""Audit DAC2, including both doors and the surveyed portal width."""
import json
import math
from pathlib import Path
import sys

if __package__:
    from .rybna29 import record
else:
    from rybna29 import record

GATE = [math.hypot(3.8, .51), 2.43, -.94, 4.125272, .321, .318, .146]
STEPS = [(True, k, h) for k,h in zip((.46, .85, 1.22, 1.42, 1.88, 2.13),
                                   (0., 0., 0., .146, .292, .292))]
STEPS.extend((False, k, 0.) for k in (.46, .85, 1.22))


def check(text, local=True):
    gate = record(text, 'TW_GOLD_GATE')
    if not math.dist(gate, GATE) < .001:
        raise ValueError('portal profile')
    # Other districts retire unrelated surfaces in their own passes.
    removals = [json.loads(s.split(' ', 4)[4]) for s in text.splitlines()
                if s.startswith('TW660 survey tile replacement ')]
    if [batch['DAC2'] for batch in removals if 'DAC2' in batch] != [3]:
        raise ValueError('legacy gate wall')
    if local:
        if [s for s in text.splitlines() if s.startswith('TW_GATE_CLEARED ')] != ['TW_GATE_CLEARED 3']:
            raise ValueError('door not cleared')
        samples = record(text, 'TW_GOLD_STEPS')
        if len(samples) != len(STEPS):
            raise ValueError('missing step')
        for sample, (front, stride, expected) in zip(samples, STEPS):
            if (len(sample) != 4 or sample[0] is not front or sample[1] != stride
                    or not abs(sample[2]-expected) < .07 or not 0 <= sample[3] < .002):
                raise ValueError('invalid DAC2 approach')
        shells = [s for s in text.splitlines() if s.startswith('TW660 additional lots ')]
        if (shells != ['TW660 additional lots 1 surveyed shells 1']
                or record(text, 'TW_GOLDHAMMERA') != ['Goldhammera1_DAC2']):
            raise ValueError('unexpected geometry')
        return len(samples)
    rows = [json.loads(line.split(' ', 3)[3]) for line in text.splitlines()
            if line.startswith('TW660 access path ["DAC2",')]
    for x, z, nx, nz, offset in [(299.44, -244.455, -.51, 3.8, -.94),
                                 (292.6425, -257.2975, -13.06, -2.38, 0.)]:
        length = math.hypot(nx,nz)
        normal = nx/length, nz/length
        p = x+offset*normal[0], z+offset*normal[1]
        hits = [r for r in rows if math.dist(p,r[1:3]) < .002 and math.dist(normal,r[5:7]) < .002]
        if len(hits) != 1:
            raise ValueError('missing or duplicate DAC2 door')
        door = hits[0]
        if len(door[-1]) != 3 or not all(g is not None and abs(g-door[3]+door[4]/2) < .07 and
                back is not None and 0 <= back < .002 for g,_,back,_ in door[-1]):
            raise ValueError('door collision')
    return 2


if __name__ == '__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig'), '--local' in sys.argv))
