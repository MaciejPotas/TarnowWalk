"""Regression checks for surveyed fronts lost after lowering the street."""
import json
import unittest
from pathlib import Path
import re


def konckich_faces(assets, samples):
    # The five manual E190 planes have reversed endpoints to face the street.
    table = json.loads((assets/'elevations.json').read_bytes())
    expected = {tuple(row[1:5]):i for i,row in enumerate(table)
                if row[0]=='E190' and (row[5]>.9 or row[6]>.9)}
    gd = (assets/'konckich.gd').read_text('utf-8')
    dispatcher = (assets/'courtyards.gd').read_text('utf-8')
    if ('preload("res://v660/konckich.gd").new().streets(d)' not in dispatcher or
            'if r[0]=="E190" and (r[5]>.9 or r[6]>.9):continue' not in dispatcher or
            set(expected.values())!={156,157,158,159,160}):
        raise ValueError('E190 replacement mapping')
    pattern = r'^ plane\W+Vector2\(([^)]+)\),Vector2\(([^)]+)\)\)\n (gallery|two_levels)\('
    found = []
    for end,start,method in re.findall(pattern,gd,re.M):
        key = tuple(map(float,(start+','+end).split(',')))
        index = expected[key]
        if (index==158)!=(method=='gallery'):
            raise ValueError('wrong E190 balcony')
        found.append(index)
    point = samples['E190']
    if (len(found)!=5 or set(found)!=set(expected.values()) or point['issues'] or
            not (point['ground']==point['direct_contacts']==point['samples']==12)):
        raise ValueError('E190 contact or frontage')
    return sorted(found)


FACES = """f219:DB2A f224:E0D9 f225:E0D9 e45:E197 e46:E197 e47:E197
e48:E197 e49:E197 e50:E197 e52:E199 e53:E199 e54:E199 e55:E199 e163:E193
e167:E193 e168:E193 e180:E0D8 e181:E0D9 e182:E0D9 e195:DA60 e196:DA60 e197:DA60""".split()
LOTS = {key.split(':')[1] for key in FACES}


def check_grade(log, samples, assets=None):
    def read(key):
        prefix = 'TW660 '+key+' '
        item, = (s[len(prefix):] for s in log.splitlines() if s.startswith(prefix))
        return json.loads(item)
    restored = read('grade restored')
    adjusted = read('grade adjusted')
    openings = read('grade openings')
    for records in (restored,adjusted):
        if len(set(records)) != len(records) or not set(FACES) <= set(records):
            raise ValueError(('incomplete fronts',set(FACES)-set(records)))
    if set(openings)!=set(restored) or any(type(n)!=int or n<=0 for n in openings.values()):
        raise ValueError('missing facade opening')
    custom = konckich_faces(assets,samples) if assets is not None else []
    count = read('exposed elevations')
    if 'TW660 threshold too low' in log or count + len(custom) < (858 if custom else 855):
        raise ValueError('height regression')
    for key in LOTS:
        s = samples[key]
        if s['issues'] or not (s['samples']==s['ground']==s['direct_contacts']>0):
            raise ValueError(key)
    return dict(generated=count,custom_e190=custom,fronts=len(restored),openings=sum(openings.values()),adjusted=len(adjusted),counts=openings)


def check_school(log, samples):
    prefix='TW660 Kosciuszki correction '
    row, = [line[len(prefix):] for line in log.splitlines() if line.startswith(prefix)]
    vertices, drop = row.split()
    if int(vertices)!=3969 or abs(float(drop)-4.23976)>.001:
        raise ValueError('unexpected height change near DA65')
    contacts = {'DA65':17,'DD40':9,'D721':15,'D722':13,'12DA':8,'0F77':16}
    for key, n in contacts.items():
        s=samples[key]
        if s['issues'] or s['unverified_edges'] or not (s['ground']==s['direct_contacts']==s['samples']==n):
            raise ValueError(('incomplete wall or ground',key))
    envelope, = [r for r in samples['DD40']['model_sizes'] if r[0].endswith('Lot_DD40/Envelope')]
    if abs(envelope[-1]+12.901)>.01:
        raise ValueError('DD40 foundation did not follow the DEM')
    return dict(changed=int(vertices),largest_drop=float(drop),foundation=envelope[-1],contacts=contacts)


class TestSchool(unittest.TestCase):
    def setUp(self):
        self.log='TW660 Kosciuszki correction 3969 4.23975658'
        self.data={k:dict(samples=n,ground=n,direct_contacts=n,issues=[],unverified_edges=[])
                   for k,n in [('DA65',17),('DD40',9),('D721',15),('D722',13),('12DA',8),('0F77',16)]}
        self.data['DD40']['model_sizes']=[['OldTownEast/Lot_DD40/Envelope',20.,10.,11.,-12.901]]

    def test_complete(self):
        self.assertEqual(check_school(self.log,self.data)['contacts']['DA65'],17)

    def test_annex_buried(self):
        self.data['DA65']['direct_contacts']=15
        with self.assertRaises(ValueError):check_school(self.log,self.data)

    def test_missing_foundation(self):
        self.data['DD40']['model_sizes'][0][-1]=-12.294
        with self.assertRaises(ValueError):check_school(self.log,self.data)

    def test_missing_correction(self):
        with self.assertRaises(ValueError):check_school('',self.data)


class TestGrade(unittest.TestCase):
    def setUp(self):
        self.log = '\n'.join('TW660 '+label+' '+json.dumps(data) for label,data in (
            ('grade adjusted',FACES),('grade restored',FACES),
            ('grade openings',dict.fromkeys(FACES,1)),('exposed elevations',855)))
        self.samples = {k:dict(samples=3,ground=3,direct_contacts=3,issues=[]) for k in LOTS}

    def test_valid(self):
        check_grade(self.log,self.samples)

    def test_broken(self):
        for log in (self.log.replace(FACES[0],FACES[1]),self.log.replace(FACES[0],'other'),
                    self.log+'\nTW660 threshold too low E193',self.log.replace(': 1',': 0'),
                    self.log.replace('855','854')):
            with self.subTest(log=log), self.assertRaises(ValueError):
                check_grade(log,self.samples)

    def test_e190_substitution(self):
        assets = Path(__file__).resolve().parents[1]/'v660'
        p = self.samples['E190'] = dict(samples=12,ground=12,direct_contacts=12,issues=[])
        log = self.log.replace('855','853')
        self.assertEqual(check_grade(log,self.samples,assets)['custom_e190'],list(range(156,161)))
        with self.assertRaises(ValueError):
            check_grade(log.replace('853','852'),self.samples,assets)
        p['direct_contacts'] = 11
        with self.assertRaises(ValueError):
            check_grade(log,self.samples,assets)

    def test_lost_contact(self):
        self.samples['DB2A']['direct_contacts']=2
        with self.assertRaises(ValueError):
            check_grade(self.log,self.samples)


if __name__ == '__main__':
    unittest.main()
