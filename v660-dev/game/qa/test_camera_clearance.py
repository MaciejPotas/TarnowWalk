import unittest

from camera_clearance import audit


class CameraChecks(unittest.TestCase):
    parcels=[['AB-10',[[1,1],[1,1],[1,6],[4,6],[4,1]]]]

    def check(self,**cameras):
        return audit({'views/AB-10-'+k:dict(camera=v) for k,v in cameras.items()},self.parcels)

    def test_obstruction_and_control(self):
        result=self.check(front=(2,0,3),left=(.9,1,2),right=(.9,1,2),control=(-3,1,3))
        self.assertEqual(result['repeated_stations'],{'AB-10':[['left','right']]})
        self.assertEqual(result['near'],{'views/AB-10-front':{'AB-10':0.},
            'views/AB-10-left':{'AB-10':.1},'views/AB-10-right':{'AB-10':.1}})

    def test_diagonal_distance(self):
        self.assertEqual(self.check(left=(0,0,0))['near'],{})
        self.assertEqual(self.check(left=(.4,0,.2))['near']['views/AB-10-left']['AB-10'],1.)

    def test_missing_position(self):
        with self.assertRaises(ValueError):
            self.check(front=(0,float('nan'),0))

