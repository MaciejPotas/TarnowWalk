import json
import unittest
import lw_front as lw


class FrontTests(unittest.TestCase):
    def setUp(self):
        w=lw.WIDTH
        self.front='TW_LWOWSKA_FRONT '+json.dumps([w,[.148,.381,.597,.767,.895],
                    .383*w,.084*w,-1.263,[.62*w,.317*w,.4145]])+'\n'
        self.rows=[[x,z,stride,.065,0.] for x,z in lw.DOORS for stride in (.46,.85,1.22)]

    def test_local(self):
        def log(rows):
            return self.front+'TW_LW_APPROACH '+json.dumps(rows)
        self.assertEqual(lw.check(log(self.rows))['samples'],9)
        for bad in [self.rows[:-1],self.rows*2,self.rows[1:]+[self.rows[1]]]:
            with self.assertRaises(ValueError):lw.check(log(bad))
        for idx,value in enumerate([8.,.3,.44,.21,.03]):
            bad=[row[:] for row in self.rows]
            bad[0][idx]=value
            with self.assertRaises(ValueError):lw.check(log(bad))
        with self.assertRaises(ValueError):lw.check(log(self.rows).replace('-1.263','0'))

    def test_full(self):
        rows=[]
        for x,z in lw.DOORS:
            p=lw.A[0]+lw.DX*x-lw.DZ*z
            q=lw.A[1]+lw.DZ*x+lw.DX*z
            rows.append('TW660 access path '+json.dumps(['twL02',p,q,4.,3.,-lw.DZ,lw.DX,[[2.44,'floor',0.,'door']]*3]))
        log=self.front+'\n'.join(rows)
        self.assertEqual(lw.check(log,False)['samples'],9)
        with self.assertRaises(ValueError):lw.check(log.replace('2.44','null'),False)
        with self.assertRaises(ValueError):lw.check(self.front+rows[1],False)
