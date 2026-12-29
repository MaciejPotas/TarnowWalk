"""Cross-check street fronts against the plan, roof, wall rays and signage."""
import json
import math
import unittest
from pathlib import Path

ASSETS=Path(__file__).resolve().parents[1]/'v660'
# edge, above-ground storeys and retained wall probes
STREET={'twL01':(1,3,5),'twL02':(6,2,7),'twL03':(1,3,4),'twL04':(3,3,8),
        'twL05':(1,3,6),'twL06':(3,2,4),'twL08':(3,2,4),'twL10':(4,3,5),
        'twL12':(3,3,4),'twL14':(3,4,8)}
REMOVED={"oak650_498":48,"oak650_499":24,"render650_498":1622,"render650_499":552,"render650_599":340}


def check_plan(log,samples):
    def marker(prefix):
        line, = [s for s in log.splitlines() if s.startswith(prefix)]
        return json.loads(line[len(prefix):])
    fronts=marker('TW660 Lwowska ')
    removed=marker('TW660 sign panels ')
    if set(fronts)!=set(STREET) or removed!=REMOVED:
        raise ValueError('incomplete Lwowska fronts or wrong legacy sign panels')
    def data(name):
        return {r[0]:r for r in json.loads((ASSETS/(name+'.json')).read_bytes())}
    rows,parcels,views=map(data,('eastern','parcels','views'))
    if rows['twL12'][1][1:3]!=rows['twL14'][1][3:5][::-1]:
        raise ValueError('shared wall between Lwowska 12 and 14')
    for key,(edge,count,hits) in STREET.items():
        r=rows[key]
        a,b=r[1][edge-1:edge+1]
        s=samples[key]
        if not (s['ground']==s['samples']==s['direct_contacts']==hits) or s['issues'] or s['unverified_edges']:
            raise ValueError(('incomplete contact',key))
        if not (r[5]==count==fronts[key][0] and abs(fronts[key][1]-math.dist(a,b))<.002
                and r[1]==parcels[key][1] and parcels[key][3]==views[key][6]==round(r[4],2)
                and r[4]>r[3]>0):
            raise ValueError(('inconsistent plan',key))
    return dict(fronts=fronts,removed=removed,contacts=sum(s[2] for s in STREET.values()))


class TestStreet(unittest.TestCase):
    def setUp(self):
        plan={r[0]:r for r in json.loads((ASSETS/'eastern.json').read_bytes())}
        self.fronts={i:[n,math.dist(*plan[i][1][e-1:e+1])] for i,(e,n,h) in STREET.items()}
        self.samples={i:dict(samples=h,ground=h,direct_contacts=h,issues=[],unverified_edges=[]) for i,(_,_,h) in STREET.items()}

    def log(self):
        return 'TW660 Lwowska '+json.dumps(self.fronts)+'\nTW660 sign panels '+json.dumps(REMOVED)

    def test_complete(self):
        self.assertEqual(check_plan(self.log(),self.samples)['contacts'],55)

    def test_short_rear_edge(self):
        self.samples['twL14'].update(samples=7,ground=7,direct_contacts=7)
        with self.assertRaises(ValueError):check_plan(self.log(),self.samples)

    def test_extra_storey(self):
        self.fronts['twL08'][0]=3
        with self.assertRaises(ValueError):check_plan(self.log(),self.samples)

    def test_unexpected_sign_triangles(self):
        with self.assertRaises(ValueError):check_plan(self.log().replace('1622','1621'),self.samples)

