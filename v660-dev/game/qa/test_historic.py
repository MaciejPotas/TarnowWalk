import json
import tempfile
import unittest
from pathlib import Path
import historic as h
import historic_report as html

class Atlas(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = h.snapshot(h.read(h.STATE))
        cls.sites = cls.data['registry']

    def test_inventory(self):
        sites = self.sites
        self.assertEqual(len([s for s in sites.values() if s['kind']=='model']),308)
        self.assertEqual(self.sites['BP4']['node'],'OldTownEast/Lot_BP4')
        self.assertFalse(h.inside([391.42,-139.11],sites['BP4']['poly']))
        self.assertEqual(len([s for s in sites.values() if s['kind']=='candidate']),2)
        self.assertEqual(sites['DCF3']['address'],'Kręta 10')
        self.assertIn('Wekslarska 10',sites['DCF3']['addresses'])
        for key,n in [('DCF2',1),('DCF1',3),('DCF0',5),('DCEF',7),('D9A4',9),('DC39',11),('DC38',13),('DC37',15)]:
            self.assertEqual(sites[key]['address'],f'Wekslarska {n} / Zakątna {n+1}')
        self.assertEqual(sites['DC94']['address'],'Brama Pilzneńska 3')
        self.assertEqual(sites['E094']['address'],'Brama Pilzneńska 5')
        self.assertEqual(sites['E6DF']['address'],'Zakątna 19')
        self.assertEqual(sites['E6DF']['addresses'],['Zakątna 19'])
        self.assertEqual(sites['E08D']['address'],'Plac Rybny 5 / Żydowska 8')
        self.assertEqual(sites['E08D']['addresses'],['Plac Rybny 5','Żydowska 8'])
        self.assertEqual(sites['D647']['status'],'ARCHIVE')
        self.assertNotIn('D647',self.data['queue'])
        self.assertNotIn('osm-213811614',sites)
        self.assertIn('osm-213811614',sites['D706']['ids'])
        self.assertEqual(len([x for x in sites.values() if x['address'].startswith('Rynek ')]),22)
        self.assertEqual({x['area'] for x in sites.values()},set('ABCDEFG'))
        self.assertTrue(h.inside([329.605,-176.398],sites['E7C8']['poly']))
        self.assertEqual({sites[k]['tier'] for k in ('D719','D7D1','E7C8')},{'A+'})
        self.assertEqual(sites['D648']['address'],'Wałowa 27 / Basztowa 5')
        self.assertEqual(sites['DBAB']['address'],'Wałowa 29 / Rybna 4')

    def test_route(self):
        geo = h.geometry()
        self.assertLess(geo['bounds']['rms_m'],4)
        self.assertIn([245.441,-244.108],geo['walk'])
        self.assertIn([311.859,-233.888],geo['walk'])
        self.assertTrue(all(b[0]>a[0] for a,b in zip(geo['walk'],geo['walk'][1:])))
        self.assertTrue(h.inside([182.39,116.1],geo['osm']['market']))
        self.assertEqual(self.sites['DABB']['route'][1],'L')
        self.assertEqual(self.sites['DBAB']['route'][1],'P')
        self.assertEqual(geo['osm']['total'],geo['osm']['matched']+len(geo['osm']['multiple'])+len(geo['osm']['unmatched'])+1)

    def test_validation(self):
        base = dict(note='test',revision='a',evidence='photos')
        event = lambda action,**d:dict(base,action=action,**d)
        trail = [event('research',refs=['https://example.org/ref']),event('baseline'),
                 event('change',author='A'),event('test',ok=True),
                 event('render',matched=True,views=list(h.VIEWS))]
        def evaluate(*events):
            return h.next_step(self.sites['D7D1'],trail+list(events))
        self.assertEqual(evaluate()['status'],'PENDING_REVIEW')
        review = event('review',reviewer='B',scores=h.CRITERIA,blockers=[],decision='PASS')
        self.assertEqual(evaluate(review)['status'],'PASS')
        for change in (dict(reviewer='A'),dict(scores={}),dict(revision='stale')):
            with self.assertRaises(ValueError): evaluate(dict(review,**change))
        for change in (dict(blockers=['collision']),dict(scores=dict(h.CRITERIA,shape=9))):
            self.assertEqual(evaluate(dict(review,**change))['status'],'FAIL')
        self.assertEqual(evaluate(review,event('invalidate'))['best']['score'],100)
        self.assertNotEqual(evaluate(review,event('invalidate'))['status'],'PASS')

    def test_strategy(self):
        trail = [dict(action='baseline',note='camera',evidence='frames'),
                 dict(action='research',note='reference',refs=['https://example.org/ref'])]
        for revision in range(4):
            d = dict(note='test',revision=str(revision),evidence='photos')
            trail.extend([dict(d,action='change',author='A'),dict(d,action='test',ok=True),
                          dict(d,action='render',matched=True,views=list(h.VIEWS)),
                          dict(d,action='review',decision='FAIL',blockers=['door'],reviewer='B',scores=h.CRITERIA)])
        self.assertTrue(h.next_step(self.sites['D7D1'],trail)['strategy'])
        with self.assertRaises(ValueError):
            h.next_step(self.sites['D7D1'],trail+[dict(action='change',author='A',revision='5',note='fix')])

    def test_walowa_camera_owners(self):
        for suffix in ('DB74-west-lower','DB74-west-upper','walowa-turn','walowa-exit'):
            keys=html.EXTRA['historic-'+suffix]
            self.assertTrue(keys and all(k in self.sites for k in keys))
            if suffix.startswith('DB74'):self.assertEqual(keys,['DB74'])

    def test_media(self):
        with tempfile.TemporaryDirectory() as temp:
            path=Path(temp)
            (path/'views').mkdir()
            row = dict.fromkeys(html.CAMERA_FIELDS,1)
            row['id']='views/E7C8-front'
            (path/'view-0000.jsonl').write_text(json.dumps(row),encoding='utf-8')
            (path/'views/E7C8-front.jpg').write_bytes(b'\xff\xd8'+b'Z'*10200+b'\xff\xd9')
            pair = html.media(path,path,self.sites)
            self.assertEqual(pair['checks'][row['id']],['identical file'])
            (path/'views/E7C8-front.jpg').write_bytes(b'')
            with self.assertRaises(ValueError): html.media(path,None,self.sites)

