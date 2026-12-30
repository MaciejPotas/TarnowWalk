import json
from pathlib import Path
import unittest
import cathedral_survey as survey

class Passage(unittest.TestCase):
    def setUp(self):
        data=json.loads((Path(__file__).resolve().parents[1]/"docs/v660/cathedral111.json").read_bytes())
        self.rows=data["samples"]
        self.baseline=data["metrics"]

    def test_replay(self):
        self.assertEqual(survey.metrics(self.rows),self.baseline)
        self.assertEqual(self.baseline["lower_rays"],144)
        self.assertEqual(self.baseline["upper_misses"],69)

    def test_duplicate(self):
        self.rows[-1]=self.rows[0]
        self.assertRaises(ValueError,survey.metrics,self.rows)

    def test_displaced_eye(self):
        self.rows[23][2][0]+=.15
        self.assertRaises(ValueError,survey.metrics,self.rows)

    def test_stair(self):
        self.rows[44][2][1]+=.22
        self.assertRaises(ValueError,survey.metrics,self.rows)

    def test_displaced_wall(self):
        self.rows[11][4][1]=1.
        self.assertRaises(ValueError,survey.metrics,self.rows)

    def test_obstruction(self):
        self.rows[39][3]='Column'
        self.assertRaises(ValueError,survey.metrics,self.rows)

    def test_upper_shadow(self):
        self.rows[42][6]=['Tree',2.4]
        self.assertRaises(ValueError,survey.metrics,self.rows)


    def test_treads_measured_separately_from_slope(self):
        for row in self.rows:
            if row[0]<=2.5:
                row[2][1]={1.:9.73,1.5:9.73,2.:9.58,2.5:9.43}[row[0]]
        survey.metrics(self.rows,stairs=True)
        self.assertRaises(ValueError,survey.metrics,self.rows)
        self.rows[2][2][1]+=.05
        with self.assertRaisesRegex(ValueError,"stair height"):
            survey.metrics(self.rows,stairs=True)
