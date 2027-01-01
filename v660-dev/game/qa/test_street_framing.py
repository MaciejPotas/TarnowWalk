import json
from pathlib import Path
import unittest

ROOT=Path(__file__).resolve().parents[1]/'v660'

def clear(x,z,poly,radius=.35):
    inside=False
    for (a,b),(c,d) in zip(poly,poly[1:]+poly[:1]):
        if (b>z)!=(d>z) and x<a+(c-a)*(z-b)/(d-b):
            inside=not inside
        dx,dz=c-a,d-b
        t=max(0,min(1,((x-a)*dx+(z-b)*dz)/max(dx*dx+dz*dz,1e-12)))
        if (x-a-t*dx)**2+(z-b-t*dz)**2<radius**2:
            return False
    return not inside

class FramingTest(unittest.TestCase):
    def test_pilznenska_and_wekslarska_pavements(self):
        from math import hypot
        from historic import BP4_OUTLINE
        lots={r[0]:r[1] for r in json.loads((ROOT/'parcels.json').read_bytes())}
        lots['BP4']=BP4_OUTLINE
        cameras=json.loads((ROOT/'street_cameras.json').read_bytes())
        for lot in ['DC94','DCF4','DCF5','DC37','DC38','DC39','D9A4']:
            self.assertEqual(set(cameras[lot]),set('01234'))
            for k,(x,z,a,b) in cameras[lot].items():
                length=hypot(a-x,b-z)
                self.assertGreater(length,2.)
                points=[(x,z)]
                if k=='4':points.append((x+(b-z)*1.15/length,z-(a-x)*1.15/length))
                for u,v in points:
                    for key,poly in lots.items():
                        self.assertTrue(clear(u,v,poly,.88),f'{lot}/{k} {u},{v} too close to {key}')

    def test_sightline_migration_keeps_originals(self):
        from historic_check import new_baselines,C157_DETAILS,C158_DETAILS
        ids=['DC37','DC38','DCF6']
        original=C157_DETAILS|{'views/DCF6-pedestrian'}
        updated=original|C158_DETAILS
        self.assertEqual(new_baselines(original,updated,ids,[],sightlines=True),sorted(C158_DETAILS))
        for bad in [updated-{'views/DCF6-pedestrian'},updated-{'historic-DC38-clear14'},updated|{'extra'}]:
            with self.assertRaises(ValueError):
                new_baselines(original,bad,ids,[],sightlines=True)

    def test_supplemental_courtyard_sightlines(self):
        from math import hypot
        lines=(ROOT/'views.gd').read_text('utf8').splitlines()
        views=[json.loads(line.strip().rstrip(',')) for line in lines
               if line.strip().startswith(('["DC38-inside14"', '["DC38-clear14"'))]
        self.assertEqual(len(views),2)
        # Both endpoints on the facade side of the entire hedge strip.
        # The signed normal distance varies linearly over each sightline.
        for key,x,y,z,a,b,c,fov in views:
            for u,v in [(x,z),(a,c)]:
                depth=((u-369.17)*2.8+(v+71.56)*9.14)/hypot(2.8,9.14)
                self.assertLessEqual(depth,2.948-.55-.35,key)

    def test_cameras_clear_even_unloaded_neighbours(self):
        lots={r[0]:r[1] for r in json.loads((ROOT/'parcels.json').read_bytes())}
        from historic import BP4_OUTLINE
        lots['BP4']=BP4_OUTLINE
        self.assertFalse(clear(402.56,-127.745,BP4_OUTLINE))
        self.assertFalse(clear(374.259,-140.301,lots['E092']))
        self.assertFalse(clear(373.962,-139.497,lots['E092']))
        lines=(ROOT/'views.gd').read_text('utf8').splitlines()
        views=[json.loads(s.strip().rstrip(',')) for s in lines if 'D7CD-emblem' not in s and s.strip().startswith(('["DCF6-','["E091-','["DD16-','["E090-','["E08F-','["E08D-','["DCF8-','["DCF9-','["DCFA-','["DDB2-','["DDE6-','["E0B2-','["E0B3-','["DC66-','["E0B4-','["D7CD-','["D72C-','["D7CC-','["DDB4-','["E08E-','["E08B-','["D76E-','["E08C-','["DD17-','["D828-','["DCF7-','["E6DF-','["E094-','["DC94-','["DCF4-','["DCF5-','["DC37-','["DC38-','["DCEF-','["DCF0-','["DCF1-','["DCF2-','["DC39-','["D9A4-'))]
        west={'DCF3-west','DCF3-elbow','DCF3-lantern','DCF3-shallow','DCF3-attic','DCF3-oblique','DCF3-seam','DCF3-courtwest','DCF3-bibi'}
        views.extend(view for line in lines if line.strip().startswith('["DCF3-')
                     for view in [json.loads(line.strip().rstrip(','))] if view[0] in west)
        self.assertEqual(len(views),842)
        # Allow for the blind bay beyond the cadastral D8DC wall.
        north,=[r for r in views if r[0]=='E08B-north3']
        self.assertTrue(clear(north[1],north[3],lots['D8DC'],1.55))
        self.assertFalse(clear(265.381,-156.158,lots['D8DC'],1.55))
        for key,x,y,z,*_ in views:
            for lot,poly in lots.items():
                if lot=='E0B4' and key.startswith('E0B4-') and not clear(x,z,poly):
                    along=(z+194.018)*.996078+(x-220.313)*.088474
                    lateral=(x-220.313)*.996078-(z+194.018)*.088474
                    self.assertTrue(.35<along<16.05 and abs(lateral)<.56 and 10.<y<11.6,key)
                    continue
                self.assertTrue(clear(x,z,poly),key+' too close to '+lot)
