import copy
import unittest

from edge_report import classify, verify_passage


class EdgeReportTests(unittest.TestCase):
    def test_passage(self):
        samples=[[[9.+i*.03,.99,3.2,[True,True]] for j in range(3)] for i in range(19)]
        for i in (0,1,17,18):
            for sample in samples[i]:
                sample[2]=None
        self.assertEqual(verify_passage(samples)["roof_samples"],45)
        for column,value in [(0,9.52),(1,.6),(2,None),(2,2.1),(3,[False,True]),(3,[True,False])]:
            with self.subTest(field=column,value=value),self.assertRaises(ValueError):
                changed=copy.deepcopy(samples)
                changed[6][0][column]=value
                verify_passage(changed)

    def test_wide_cast_is_not_a_decision(self):
        hit=[.42,1.,"Rynek/Market walls"]
        other=[0.,1.,"OldTownEast/Lot_DC6E"]
        for rays,kind in [([hit,hit],"surface outside tolerance"),
                          ([None,None],"no surface in search range"),
                          ([None,hit],"partial or multiple surfaces"),
                          ([other,other],"neighbouring body"),
                          ([other,hit],"partial or multiple surfaces")]:
            self.assertEqual(classify("D7CC",[rays]*3),kind)
        self.assertEqual(classify("osm-1032365459",[[None,None]]*3),"open shelter")
        for invalid in [[],[[None]]*3,[[None,[1.55,1.,"other"]]]*3]:
            with self.assertRaises(ValueError):
                classify("D7D1",invalid)
