import unittest
from edge_index import combine


class Coverage(unittest.TestCase):
    def test_require_exact_join(self):
        a=dict(id="A",edge=3,reason="gap")
        b=dict(id="B",edge=3,reason="shelter")
        raw=dict(total=2,edges=[a,b])
        groups=dict(inspect_wall=[a],inspect_posts_and_bays=[b])
        one=(("A",3),"hall")
        self.assertEqual([r["evidence"] for r in combine(raw,groups,[one])],["hall","context"])
        for entries in [[],[one,one],[one,(("B",3),"mapped")],[one,(("A",2),"mapped")]]:
            self.assertRaises(ValueError,combine,raw,groups,entries)
        for bad in [dict(inspect_wall=[a]),dict(inspect_wall=[a,b,b]),
                    dict(inspect_wall=[a,dict(b,reason="changed")])]:
            self.assertRaises(ValueError,combine,raw,bad,[one])
        self.assertRaises(ValueError,combine,dict(total=2,edges=[a,a]),groups,[one])
