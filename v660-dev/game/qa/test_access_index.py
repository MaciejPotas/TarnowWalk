import unittest
from grid_doors import CollisionTests
from access_index import alignment,comparison,coverage,door_key


class CoverageTests(unittest.TestCase):
    def test_select_lines_without_matching_prefix_in_payload(self):
        from test_west_survey import read
        log='TW660 foo 1\r\nTW660 foo+ 9\nTW660 text "TW660 foo 5"\rTW660 foo 2\nTW660 foo 3'
        self.assertEqual(read(log,"foo"),[1,2,3])

    def setUp(self):
        self.bays=[["A",1,0,0,True,3,0,1.3,1.4,2.4],["A",1,1,0,False,3,0,4.5,1.4,1.8]]
        self.cells=[["A",1,0,0,9,0,-.4,7,0,1,"Survey"],
                    ["B",1,9,0,0,0,-.55,3,0,-1,"Survey"]]
        self.rings={"A":[(0,0),(9,0)],"B":[(9,0),(0,0)]}

    def test_exact_and_reversed_only_below_other_eave(self):
        expected,partial,count=coverage(self.rings,self.cells,self.bays)
        self.assertEqual(expected,{("A",1,0,0):("B",1)})
        self.assertEqual((count,partial),(1,{}))
        self.assertEqual(alignment(self.cells,self.bays),expected)
        self.cells[1][7]=2.15
        self.assertEqual(coverage(self.rings,self.cells,self.bays)[1],{"door":1})
        self.assertFalse(alignment(self.cells,self.bays))

    def test_nearby_only_if_both_jambs_fit(self):
        b=self.cells[1]
        b[2:6]=[4,.02,1,.02]
        self.assertEqual(len(alignment(self.cells,self.bays)),1)
        b[2]=3.8
        self.assertFalse(alignment(self.cells,self.bays))
        b[2:6]=[4,.03,1,.03]
        self.assertFalse(alignment(self.cells,self.bays))
        b[2:6]=[4,0,1,0]
        self.assertFalse(alignment(self.cells+[["C",*b[1:]]],self.bays))
        b[9]=1
        self.assertFalse(alignment(self.cells,self.bays))

    def test_door_registry_difference(self):
        a=door_key("A",3,0,1.3,2.4)
        b=door_key("B",6,2,1.3,2.4)
        removed=alignment(self.cells,self.bays)
        self.assertEqual(comparison(self.bays,[a,b],[b],removed),[a])
        for wrong in [[],[a,b]]:
            with self.assertRaises(ValueError):comparison(self.bays,[a,b],wrong,removed)
