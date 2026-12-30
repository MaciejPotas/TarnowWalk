import json
import unittest
from pathlib import Path
import math

import gold_gate as g


class GoldTest(unittest.TestCase):
    def test_survey(self):
        assets = Path(__file__).resolve().parents[1] / 'v660'
        row, faces = next(pair for pair in json.loads((assets/'infill.json').read_bytes())
                          if pair[0][0] == 'DAC2')
        p, q = row[1][7:9]
        self.assertAlmostEqual(math.dist(p,q), g.GATE[0])
        self.assertEqual(len([s for kind,s in faces if kind == 'Wall' and
                              s[0][:2] == p and s[1][:2] == q]), 1)
        self.assertGreater((g.GATE[0]-g.GATE[1])/2, .65)
        self.assertGreater(g.GATE[4]-g.GATE[2], 1.22)
        self.assertLess(g.GATE[6], .16)

    def test_full_log(self):
        def door(x,z,nx,nz):
            row = ['DAC2',x,z,5.5,3,nx,nz,[[4.,'ground',0.,'door']]*3]
            return 'TW660 access path '+json.dumps(row,separators=(',',':'))+'\n'
        r = math.hypot(.51,3.8)
        m = math.hypot(13.06,2.38)
        base = 'TW660 survey tile replacement {"DAC2":3}\nTW_GOLD_GATE '+json.dumps(g.GATE)+'\n'
        front = door(299.44+.94*.51/r,-244.455-.94*3.8/r,-.51/r,3.8/r)
        side = door(292.6425,-257.2975,-13.06/m,-2.38/m)
        other = 'TW660 survey tile replacement {"D72A":13,"DDC1":8}\n'
        self.assertEqual(g.check(base+other+front+side,False), 2)
        with self.assertRaises(ValueError):
            g.check(base+base.splitlines()[0]+'\n'+front+side,False)
        for group in [front, side, front+side*2, front+side.replace('0.0,"door"', '0.41,"door"')]:
            with self.assertRaises(ValueError):
                g.check(base+group,False)

    def test_door_log(self):
        def log(seq):
            return ('TW660 survey tile replacement {"DAC2":3}\nTW_GATE_CLEARED 3\nTW_GOLD_GATE '+json.dumps(g.GATE)+'\nTW_GOLD_STEPS '+json.dumps(seq)
                    +'\nTW660 additional lots 1 surveyed shells 1\nTW_GOLDHAMMERA ["Goldhammera1_DAC2"]\n')
        rows = [[*step, 0.] for step in g.STEPS]
        self.assertEqual(g.check(log(rows)), 9)
        for bad in [log(rows[:-1]), log(rows).replace('1 surveyed shells', '2 surveyed shells'),
                    log(rows).replace('shells 1', 'shells 10'),
                    log(rows).replace('CLEARED 3','CLEARED 0'), log(rows).replace('"DAC2":3','"DAC2":0'),
                    log(rows).replace('0.146, 0.0', '0.0, 0.0'), log(rows)*2,
                    log(rows).replace('0.46, 0.0, 0.0','0.46, 0.0, 0.4')]:
            with self.assertRaises(ValueError):
                g.check(bad)
