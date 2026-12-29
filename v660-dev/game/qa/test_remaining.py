import unittest
from district import remaining, select


class SectorCoverage(unittest.TestCase):
    def test_partition(self):
        main = [(0, 90), (134, 23), (445, 20), (772, 47)]
        core = [k for start, n in main for k in select('revisit', start, n)[0]]
        core += select('facade_review', 0, 85)[0]
        for off in range(0, 720, 72):
            keys, origin = select('remaining', off, 72)
            self.assertEqual(origin, 0)
            core.extend(keys)
        self.assertEqual(len(core), 985)
        self.assertCountEqual(core, select('revisit', 0, 985)[0])

    def test_invalid_batches(self):
        self.assertRaises(ValueError, remaining, list(range(985)), list(range(85)))
        self.assertRaises(ValueError, remaining, list(range(985)), list(range(1000, 1085)))
        for start, count in [(-1, 1), (721, 1), (719, 2), (0, 0)]:
            self.assertRaises(ValueError, select, 'remaining', start, count)
