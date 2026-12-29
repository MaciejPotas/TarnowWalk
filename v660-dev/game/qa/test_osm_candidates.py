"""Address points supplement, but must never override, the surveyed inventory."""
import unittest
from osm_candidates import bbox, inside_unique, point_matches


class CandidateTest(unittest.TestCase):
    def setUp(self):
        self.ring=[(0,0),(8,0),(8,3),(4,3),(4,8),(0,8)]
        self.box=("one",self.ring,bbox(self.ring))

    def test_concavity_and_wall(self):
        self.assertTrue(inside_unique((2,6),self.ring))
        self.assertFalse(inside_unique((5,6),self.ring))
        self.assertFalse(inside_unique((.26,4),self.ring))
        self.assertFalse(inside_unique((5,3),self.ring))

    def test_multiple_candidates(self):
        points=[("1",(2,6),"A 5")]
        self.assertEqual(point_matches(points,[self.box]),{"one":("A 5","1")})
        self.assertFalse(point_matches(points, [self.box,("two",*self.box[1:])]))
        self.assertFalse(point_matches(points+[("2",(1,2),"B 7")],[self.box]))
        self.assertEqual(point_matches(points+[("2",(1,2),"A 5")],[self.box]),{"one":("A 5","1")})
