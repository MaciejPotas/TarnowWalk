import unittest

from shared_edges import validate


class SharedEdgeTests(unittest.TestCase):
    def setUp(self):
        self.rings={"A":[[0,0],[2,0],[0,2]],"B":[[2,0],[0,0],[2,-2]]}
        self.record=dict(owner="OldTownEast/Lot_B",edge=1,error=0,valid=True,
                         data=[[i,1,7.6,[[.0001,0.] for j in range(5)]] for i in range(1,20)])

    def test_exact_opposites(self):
        checked=validate("A",1,self.record,self.rings)
        self.assertEqual(checked["casts"],190)
        self.assertEqual(checked["length_m"],2.)

    def test_offset_or_missing_contact(self):
        for value in [-1.,.0091,float("nan")]:
            self.record["data"][9][3][4][1]=value
            with self.assertRaises(ValueError):
                validate("A",1,self.record,self.rings)

    def test_unrelated_or_incomplete(self):
        for k,v in [("owner","OldTownEast/Lot_A"),("edge",0),("valid",False),
                    ("data",self.record["data"][:-1])]:
            with self.assertRaises(ValueError):
                validate("A",1,{**self.record,k:v},self.rings)
        self.record["data"][3][1]=-1
        with self.assertRaises(ValueError):
            validate("A",1,self.record,self.rings)
