import unittest
from survey_context import square, cross_section, recess


class ContextTests(unittest.TestCase):
    def test_denies_unverified_demolition(self):
        state=dict(state="DEMOLISHED",remaining_triangles=0,clear=176,samples=176,old_height=12.05)
        row=dict(extra_layers=[state],node="City/Survey backdrop 2 2",exists=True,issues=[])
        self.assertEqual(square(row),state)
        for field,value in [("clear",175),("samples",175),("remaining_triangles",3),("state","UNKNOWN")]:
            changed=dict(row,extra_layers=[dict(state,**{field:value})])
            self.assertRaises(ValueError,square,changed)

    def test_recess_is_relative_to_the_actual_front(self):
        ring=[None,[226.628,-123.288],[240.116,-127.518]]
        result=recess("D7CE",2,ring)
        self.assertGreater(result["min_difference_m"],4)
        ring[1]=[229.,-115.]
        self.assertRaises(ValueError,recess,"D7CE",2,ring)

    def test_nearby_section_is_not_an_interpolated_clearance(self):
        profile=[[-1,1,1.605,"/Approach walls"],[1.3,1,2.704,"/Approach walls"]]
        self.assertAlmostEqual(cross_section([151.625,7.66,-51.468],profile)
                               ["margin_at_narrower_section_m"],.0564,places=3)
        self.assertIsNone(cross_section([161.,7.66,-51.468],profile))
        self.assertIsNone(cross_section([151.,7.66,-51.468],profile[:1]))
