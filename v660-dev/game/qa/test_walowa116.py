"""Verify the original DB74 side entrance and both square passage probes."""
import json
import math
import sys
import unittest
from pathlib import Path

ASSETS = Path(__file__).resolve().parents[1] / 'v660'
RING = next(r[1] for r in json.loads((ASSETS / 'blocks.json').read_bytes()) if r[0] == 'DB74')
A, B = RING[-1], RING[0]
NORMAL = [(A[1]-B[1])/math.dist(A, B), (B[0]-A[0])/math.dist(A, B)]
STATION = [a + .625*(b-a) for a, b in zip(A, B)]


def audit(lines, *, headless=False):
    lines = list(lines)
    ends = [line for line in lines if line.startswith('TW_HISTORIC_PHYSICS_END')]
    if (headless or ends) and ends != ['TW_HISTORIC_PHYSICS_END 0']:
        raise ValueError('incomplete or failed physics run')
    solids = [json.loads(line.split(' ', 1)[1]) for line in lines if line.startswith('TW_SQUARE_SOLIDS ')]
    expected = ['back']*2 + ['bed'] + ['seat']*2 + ['wall']*4
    if solids != [expected]:
        raise ValueError(('missing solid', solids))
    gates, side = [], []
    for line in lines:
        if line.startswith('TW_SQUARE_PASSAGES '):
            gates.append(json.loads(line.split(' ', 1)[1]))
        if not line.startswith('TW660 access path '):
            continue
        key, x, z, y, h, nx, nz, hits = json.loads(line.split(' ', 3)[3])
        if key != 'DB74' or math.dist((nx, nz), NORMAL) > .01:
            continue
        if math.dist((x, z), STATION) > .02 or h < 2:
            raise ValueError('wrong side entrance')
        if not any(g is not None and abs(g-y+h/2) < .20 and
                   back is not None and back < .10 for g, _, back, _ in hits):
            raise ValueError('blocked side entrance')
        side.append([round(x, 3), round(z, 3)])
    if gates != [[2*3*9, []]]:
        raise ValueError(('passages', gates))
    if len(side) != 1:
        raise ValueError(('side entrance count', side))
    return dict(solids=solids[0], passage_samples=gates[0][0], defects=gates[0][1], side_door=side[0])


class SquareTests(unittest.TestCase):
    solids = 'TW_SQUARE_SOLIDS ' + json.dumps(['back']*2 + ['bed'] + ['seat']*2 + ['wall']*4)
    gates = 'TW_SQUARE_PASSAGES [54,[]]'

    def door(self, back=.01, position=STATION, normal=NORMAL):
        return 'TW660 access path ' + json.dumps(
            ['DB74', *position, 3.64, 2.52, *normal, [[2.42, '', back, '']]])

    def test_headless_receipt(self):
        log = [self.solids, self.gates, self.door()]
        for suffix in ([], ['TW_HISTORIC_PHYSICS_END 1'], ['TW_HISTORIC_PHYSICS_END 0']*2):
            with self.assertRaisesRegex(ValueError, 'physics'):
                audit(log + suffix, headless=True)
        with self.assertRaisesRegex(ValueError, 'solid'):
            audit(log[1:])
        audit(log + ['TW_HISTORIC_PHYSICS_END 0'], headless=True)

    def test_station(self):
        self.assertLess(math.dist(STATION, (367.61, -195.089)), .002)
        self.assertEqual(audit([self.solids, self.gates, self.door()])['passage_samples'], 54)

    def test_incomplete_or_blocked_passages(self):
        for line in ['', 'TW_SQUARE_PASSAGES [53,[]]', 'TW_SQUARE_PASSAGES [54,[[1,0,2,"floor"]]]']:
            with self.assertRaisesRegex(ValueError, 'passages'):
                audit([self.solids, line, self.door()])

    def test_missing_duplicate_displaced_or_blocked_door(self):
        for doors in ([], [self.door(), self.door()], [self.door(.3)],
                      [self.door(position=A)], [self.door(normal=[0, 1])]):
            with self.assertRaisesRegex(ValueError, 'side entrance'):
                audit([self.solids, self.gates, *doors])


if __name__ == '__main__':
    if len(sys.argv) in (2, 3) and not sys.argv[1].startswith('-'):
        with Path(sys.argv[1]).open(encoding='utf-8-sig') as log:
            print(audit(log.read().splitlines(), headless='--headless' in sys.argv))
    else:
        unittest.main()
