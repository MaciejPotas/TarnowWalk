"""Confirm all six fronts on both sides of Zydowska 11, 13 and 15."""
import json
from pathlib import Path
import math
import unittest

ASSETS = Path(__file__).resolve().parents[1] / 'v660'
EXPECTED = {'DCFA': [(2,3),(0,3)], 'DCF9': [(2,3),(4,2)], 'DCF8': [(2,2),(0,2)]}


def dimensions():
    rows = {r[0]:r for r in json.loads((ASSETS/'blocks.json').read_bytes())}
    return {k:[[i,math.dist(rows[k][1][i-1], rows[k][1][i]),
                rows[k][2]+rows[k][8][i], n] for i,n in sides] for k,sides in EXPECTED.items()}


def check_kreta(log, samples):
    prefix = 'TW660 Kreta '
    line, = [s for s in log.splitlines() if s.startswith(prefix)]
    actual = json.loads(line[len(prefix):])
    if set(actual)!=set(EXPECTED):
        raise ValueError('missing parcel')
    for key, sides in dimensions().items():
        sample = samples[key]
        if sample['issues'] or not (sample['ground']==sample['samples']>0):
            raise ValueError(('terrain',key))
        for a,b in zip(actual[key],sides,strict=True):
            if len(a)!=4 or not all(abs(x-y)<.001 for x,y in zip(a,b)):
                raise ValueError(('changed edge, length, eave or floors',key,a,b))
    return actual


class TestKreta(unittest.TestCase):
    def setUp(self):
        self.data = dimensions()
        self.samples = {k:dict(issues=[],ground=5,samples=5) for k in EXPECTED}

    def run_check(self):
        return check_kreta('TW660 Kreta '+json.dumps(self.data),self.samples)

    def test_six_sides(self):
        self.assertEqual(sum(map(len,self.run_check().values())),6)

    def test_missing_rear(self):
        self.data['DCF8'].pop()
        with self.assertRaises(ValueError):
            self.run_check()

    def test_preserve_both_floor_counts(self):
        self.data['DCF9'][1][3]=3
        with self.assertRaises(ValueError):
            self.run_check()

    def test_length_or_height(self):
        for i in [1,2]:
            self.data=dimensions()
            self.data['DCFA'][0][i]+=.127
            with self.assertRaises(ValueError):
                self.run_check()


def check_gate(record):
    if (len(record['masonry'])!=18 or len(record['through'])!=15 or len(record['floor'])!=85):
        raise ValueError('incomplete portal measurement')
    lanes = {-1.52, -.934, 0., .934, 1.52}
    ends = {(i,x,y) for i in [0,1] for x in [-2.204,0.,2.204] for y in [-11.2,-9.6,-5.7]}
    through = {(x,y) for x in lanes for y in [-12.32,-11.2,-10.07]}
    ground = {(j,x) for j in range(17) for x in lanes}
    for i,x,y,node,ok in record['masonry']:
        if not ok or node!=('brick650_1493_col' if x!=0 or y>-6. else ''):
            raise ValueError('unexpected jamb or lintel')
        ends.remove((i,x,y))
    for x,y,hit in record['through']:
        if hit:
            raise ValueError('blocked passage')
        through.remove((x,y))
    for j,x,level,normal in record['floor']:
        if not (-12.8<level< -12.4 and .95<normal<=1.0001):
            raise ValueError('uneven floor')
        ground.remove((j,x))
    return dict(piers_and_voids=18,rays=15,ground=85)


class TestGate(unittest.TestCase):
    def setUp(self):
        lanes = [-1.52,-.934,0.,.934,1.52]
        self.data = dict(
            masonry=[[i,x,y,'brick650_1493_col' if x or y> -6. else '',True]
                     for i in [0,1] for x in [-2.204,0.,2.204] for y in [-11.2,-9.6,-5.7]],
            through=[[x,y,''] for x in lanes for y in [-12.32,-11.2,-10.07]],
            floor=[[j,x,-12.58,1.] for x in lanes for j in range(17)])

    def test_open(self):
        self.assertEqual(check_gate(self.data)['ground'],85)

    def test_wall_in_passage(self):
        self.data['through'][7][2]='brick650_1493_col'
        with self.assertRaises(ValueError):
            check_gate(self.data)

    def test_missing_lintel(self):
        self.data['masonry'][5][3]=''
        with self.assertRaises(ValueError):
            check_gate(self.data)

    def test_missing_ground(self):
        self.data['floor'][56][2]=-100
        with self.assertRaises(ValueError):
            check_gate(self.data)
