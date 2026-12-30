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
    def test_cameras_clear_even_unloaded_neighbours(self):
        lots={r[0]:r[1] for r in json.loads((ROOT/'parcels.json').read_bytes())}
        from historic import BP4_OUTLINE
        lots['BP4']=BP4_OUTLINE
        self.assertFalse(clear(402.56,-127.745,BP4_OUTLINE))
        self.assertFalse(clear(374.259,-140.301,lots['E092']))
        self.assertFalse(clear(373.962,-139.497,lots['E092']))
        lines=(ROOT/'views.gd').read_text('utf8').splitlines()
        views=[json.loads(s.strip().rstrip(',')) for s in lines if s.strip().startswith(('["DCF6-','["E091-','["DD16-','["E090-','["E08F-','["E08D-','["DCF7-','["E6DF-','["E094-','["DC94-','["DCF4-','["DCF5-'))]
        self.assertEqual(len(views),156)
        for key,x,y,z,*_ in views:
            for lot,poly in lots.items():
                self.assertTrue(clear(x,z,poly),key+' too close to '+lot)
