import json
import unittest
import shop47 as sw


class ShopTests(unittest.TestCase):
    def setUp(self):
        self.base='TW_47_SHOP '+json.dumps([sw.WIDTH,3.,5.098,6.,sw.OPENINGS])

    def test_treads(self):
        def log(seq):
            return [self.base,'TW_47_STEPS '+json.dumps(seq)]
        steps=[[n,j,.147*j,0.] for n in (3,1) for j in range(n+1)]
        sw.check(log(steps),True)
        for bad in [steps[:-1],steps[1:],steps[::-1]]:
            with self.assertRaises(ValueError):sw.check(log(bad),True)
        steps[2][2]=.147
        with self.assertRaises(ValueError):sw.check(log(steps),True)

    def test_real_door_planes_required(self):
        rows=[self.base]
        for j,(u,w,door) in enumerate(sw.OPENINGS):
            x=sw.A[0]+u*sw.DX-.373*sw.DZ
            z=sw.A[1]+u*sw.DZ+.373*sw.DX
            rows.append('TW660 bay '+json.dumps(['E093',0,0,j,door,x,z,4.,w,2.2],separators=(',',':')))
            if door:
                hits=[[3.-min(k,3 if j==1 else 1)*.147,'ground',0.,'door'] for k in (1,2,3)]
                rows.append('TW660 access path '+json.dumps(['E093',x,z,4.1,2.2,*sw.NORMAL,hits],separators=(',',':')))
        sw.check(rows,False)
        for bad in [rows[:-1],rows+rows[-1:],rows[:-1]+[rows[-1].replace('2.853','2.3')]]:
            with self.assertRaises(ValueError):sw.check(bad,False)
