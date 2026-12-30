"""Cross-check the arch at Krakowska 8 and the central flight of the church."""
import unittest
from df82.assess import check_profile


def check_arcade(record):
    lanes = (-.84,-.42,0.,.42,.84)
    required = {
        'masonry': {(n,x,y) for n in (0,1) for x in (-1.52,0.,1.52) for y in (-2.4,-1.34,.66)},
        'floor': {(j,x) for j in range(17) for x in lanes},
        'through': {(x,y) for x in lanes for y in (-2.5,-1.68,-.58)},
        'sides': {(j,x) for j in range(1,16) for x in (-1,1)}
    }
    for kind, coords in required.items():
        rows=record[kind]
        arity = 3 if kind=='masonry' else 2
        if len(rows)!=len(coords) or {tuple(row[:arity]) for row in rows}!=coords:
            raise ValueError('incomplete profile '+kind)
    for _,x,y,name,ok in record['masonry']:
        if not ok or name!=('District walls' if x or y>0 else ''):
            raise ValueError('unexpected jamb or lintel')
    if any(name for _,_,name in record['through']):
        raise ValueError('blocked passage')
    if any(name!='PassageWalls' or not 1.155<d<1.165 for _,_,d,name in record['sides']):
        raise ValueError('changed corridor width')
    floors = {}
    for j,x,y,normal in record['floor']:
        if not (-3.<y< -2.65 and .95<normal<=1.0001):
            raise ValueError('uneven floor')
        floors[j,x]=y
    rise=max(abs(floors[j,x]-floors[j-1,x]) for j in range(1,17) for x in lanes)
    if rise>.08:
        raise ValueError('sudden elevation change')
    return {k:len(v) for k,v in required.items()}


class TestPassage(unittest.TestCase):
    def setUp(self):
        lanes = (-.84,-.42,0.,.42,.84)
        self.r = dict(
            masonry=[[n,x,y,'District walls' if x or y>0 else '',True]
                     for n in (0,1) for x in (-1.52,0.,1.52) for y in (-2.4,-1.34,.66)],
            through=[[x,y,''] for x in lanes for y in (-2.5,-1.68,-.58)],
            floor=[[j,x,-2.91+j*.01,1.] for j in range(17) for x in lanes],
            sides=[[j,x,1.16,'PassageWalls'] for j in range(1,16) for x in (-1,1)])

    def test_complete(self):
        self.assertEqual(sum(check_arcade(self.r).values()),148)

    def test_fake_wall(self):
        self.r['masonry'][3][3]='District walls'
        with self.assertRaises(ValueError):check_arcade(self.r)

    def test_obstruction(self):
        self.r['through'][10][2]='Gate'
        with self.assertRaises(ValueError):check_arcade(self.r)

    def test_wrong_ownership(self):
        self.r['sides'][10][3]='Neighbor'
        with self.assertRaises(ValueError):check_arcade(self.r)

    def test_missing_station(self):
        self.r['floor'][6]=self.r['floor'][7]
        with self.assertRaises(ValueError):check_arcade(self.r)

    def test_drop(self):
        self.r['floor'][40][2]=-2.985
        with self.assertRaises(ValueError):check_arcade(self.r)

    def test_collision_at_all_four_treads(self):
        levels=(-12.421,-12.324,-12.226,-12.129)
        rows=[[x,j,-12.4213+j*.0121875,.97,'Krakowska/Ramp'] for x in (-2.61,-1.,0.,1.,2.61) for j in range(-10,30)]
        self.assertEqual(check_profile(rows,levels)['samples'],200)
        for i in range(4):
            with self.subTest(i=i), self.assertRaises(ValueError):
                check_profile(rows,[y-(.02 if j==i else 0) for j,y in enumerate(levels)])
        with self.assertRaises(ValueError):check_profile(rows[1:],levels)


def check_recess(num, record):
    depth, half, floor, lintel = {2:(3.29,1.04,-.69,1.54),4:(4.08,.957,-1.6,1.73)}[num]
    sections = {
        "masonry": {(x,round(y,3)) for x in (-1.23,0,1.23) for y in (floor+.42,floor+1.6,lintel+.48)},
        "back": {(x,round(floor+h,3)) for x in (-.67,0,.67) for h in (.38,1.34,1.92)},
        "sides": {(j,d) for j in range(1,10) for d in (-1,1)},
        "grade": {(j,) for j in range(1,10)}
    }
    for kind,coords in sections.items():
        rows=record[kind]
        arity=1 if kind=="grade" else 2
        if len(rows)!=len(coords) or {tuple(row[:arity]) for row in rows}!=coords:
            raise ValueError('incomplete recess '+kind)
    for x,y,name in record['masonry']:
        if name!=('District walls' if x or y>lintel else ''):
            raise ValueError('unexpected door jamb or lintel')
    for section,expected in [('back',depth),('sides',half)]:
        for _,_,name,d in record[section]:
            if name!='PassageWalls' or not abs(d-expected)<.005:
                raise ValueError('wrong closing wall '+section)
    for j,name,y,up in record['grade']:
        if name!='Walk surface' or not abs(y-floor)<.06 or not .95<up<=1.0001:
            raise ValueError('invalid entry surface')
    return dict(samples=sum(map(len,sections.values())),width_m=2*half,depth_m=depth)


class TestRecess(unittest.TestCase):
    def setUp(self):
        self.r = dict(
            masonry=[[x,y,'District walls' if x or y>1.54 else '']
                     for x in (-1.23,0.,1.23) for y in (-.27,.91,2.02)],
            back=[[x,y,'PassageWalls',3.29] for x in (-.67,0.,.67) for y in (-.31,.65,1.23)],
            sides=[[j,d,'PassageWalls',1.04] for j in range(1,10) for d in (-1,1)],
            grade=[[j,'Walk surface',-.69,1.] for j in range(1,10)])

    def test_partial_door(self):
        self.assertEqual(check_recess(2,self.r)['samples'],45)
        self.r['masonry'][3][2]='District walls'
        with self.assertRaises(ValueError):check_recess(2,self.r)

    def test_missing_back(self):
        self.r['back'][0][2]=''
        with self.assertRaises(ValueError):check_recess(2,self.r)

    def test_wrong_depth(self):
        self.r['back'][8][3]=4.08
        with self.assertRaises(ValueError):check_recess(2,self.r)

    def test_wrong_landing(self):
        self.r['grade'][6][2]=-.2
        with self.assertRaises(ValueError):check_recess(2,self.r)

    def test_nearby_wall(self):
        self.r['sides'][3][2]='District walls'
        with self.assertRaises(ValueError):check_recess(2,self.r)


def check_fronts(log):
    import json
    from math import isclose
    targets={
        "Bernardynska":([7,63,2292,9,9],0.),
        "Hotel D72B":([11.7855,14.265,14.265],.001),
        "portal DF7D":([-401.986,65.596,3.323,1.742,-11.626],.002),
        # No. 18 is reached under the western arch, not below the balcony.
        # See docs/v660/moscickiego/references/dom18.md (203.262 m sill).
        "portal DF7E":([-389.081,60.590,3.122,1.332,-11.584],.002),
        "portal DD66":([-513.229,126.251,2.52,1.51,-13.005],.002),
        "DF7E footing":([24,-11.404,-11.163],.002)
    }
    out={}
    for key,(expected,tolerance) in targets.items():
        prefix='TW660 '+key+' '
        observed,=[json.loads(line[len(prefix):]) for line in log.splitlines() if line.startswith(prefix+'[')]
        if len(observed)!=len(expected) or not all(type(a) in (float,int) and isclose(a,b,abs_tol=tolerance,rel_tol=0.)
                                                     for a,b in zip(observed,expected)):
            raise ValueError('changed facade geometry '+key)
        out[key]=observed
    return out


class TestStreetFronts(unittest.TestCase):
    LOG="""TW660 Bernardynska [7,63,2292,9,9]
TW660 Hotel D72B [11.785,14.265,14.265]
TW660 portal DF7D [-401.986,65.596,3.323,1.742,-11.626]
TW660 portal DF7E [-389.081,60.590,3.122,1.332,-11.584]
TW660 portal DD66 [-513.229,126.251,2.52,1.51,-13.005]
TW660 DF7E footing [24,-11.404,-11.163]
"""

    def test_numbered_facade_does_not_replace_street(self):
        extra='TW660 Bernardynska 4 [5,-4.037,-1.886,-0.246]\n'
        self.assertEqual(check_fronts(extra+self.LOG),check_fronts(self.LOG))
        with self.assertRaises(ValueError):
            check_fronts(extra+self.LOG.split('\n',1)[1])
        with self.assertRaises(ValueError):
            check_fronts(self.LOG+self.LOG.splitlines()[0])

    def test_fronts(self):
        self.assertEqual(len(check_fronts(self.LOG)),6)

    def test_incomplete(self):
        for old,new in [('2292','202'),('9,9','8,9'),('11.785','4.981'),
                        ('-11.626','-12.936'),('-401.986','-403.369'),('-389.081','-382.49'),('-11.584','-12.936'),
                        ('-11.404','-10.659'),('[24,','[23,'),('DF7E footing','other'),
                        ('-513.229','NaN'),('1.51','true')]:
            with self.subTest(field=old),self.assertRaises(ValueError):
                check_fronts(self.LOG.replace(old,new))

    def test_duplicate(self):
        with self.assertRaises(ValueError):check_fronts(self.LOG+self.LOG)
