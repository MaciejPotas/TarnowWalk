import unittest
from frame_audit import audit,metrics


class FrameTests(unittest.TestCase):
    def test_featureless_camera(self):
        blank=[0]*256
        blank[110]=160
        blank[111]=30
        blank[112]=10
        blank[150]=40
        self.assertTrue(metrics(blank*3)["review"])
        self.assertFalse(metrics([1]*768)["review"])

    def test_low_contrast(self):
        self.assertTrue(metrics(([1]*10+[0]*246)*3)["review"])

    def test_bad_evidence(self):
        for hist in ([0]*768,[1]*767,[1]*767+[0]):
            with self.assertRaises(ValueError):
                metrics(hist)
        with self.assertRaises(ValueError):
            audit({"../bad.jpg":""},None)
