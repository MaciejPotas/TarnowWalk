import json
import math
from pathlib import Path
import re
import unittest

import rybna29 as r


class CornerTest(unittest.TestCase):
    def test_offsets_follow_both_neighbours(self):
        assets = Path(__file__).resolve().parents[1] / 'v660'
        block = next(b for b in json.loads((assets/'blocks.json').read_bytes()) if b[0] == 'DBAB')
        gd = (assets/'walowa_27.gd').read_text('utf8').split('func corner(')[1]
        vectors = re.findall(r'var [nm]=Vector3\(([.0-9-]+),0\.,([.0-9-]+)\).normalized', gd)
        self.assertEqual(len(vectors), 2)
        for vector, side in zip(vectors, (7, 1)):
            a, b = block[1][side-1:side+1]
            self.assertLess(math.dist(list(map(float, vector)), [a[1]-b[1], b[0]-a[0]]), .00001)
        self.assertAlmostEqual(block[8][1]-block[8][7], .05)

    def test_reject_missing_duplicate_or_obstructed_approach(self):
        rows = [list(p)+[.11, 0.] for p in r.PROBES]
        def log(seq):
            return 'TW_29_BAY '+json.dumps(r.BAY)+'\nTW_29_APPROACH '+json.dumps(seq)+'\n'
        self.assertEqual(r.check(log(rows)), .11)
        for bad in [rows[:-1], rows[1:]+[rows[-1]], [rows[0][:3]+[.18, 0.]]+rows[1:],
                    [rows[0][:3]+[.1, .003]]+rows[1:], [rows[0][:3]+[float('nan'), 0.]]+rows[1:]]:
            with self.assertRaises(ValueError):
                r.check(log(bad))
        for bad in [log(rows)*2, log(rows).replace('1.22, 4,', '1.22, 2,')]:
            with self.assertRaises(ValueError):
                r.check(bad)
