import unittest
from historic_check import new_baselines, VIEWS


class ExtraBaselines(unittest.TestCase):
    def test_details_are_extra_only_once(self):
        from historic_check import C121_DETAILS
        old={'views/DAC2-'+v for v in VIEWS|{'control'}}
        images=old|C121_DETAILS
        self.assertEqual(new_baselines(old,images,['DAC2'],[],True),sorted(C121_DETAILS))
        for key in images:
            with self.assertRaises(ValueError):
                new_baselines(old,images-{key},['DAC2'],[],True)
        with self.assertRaises(ValueError):
            new_baselines(images,images,['DAC2'],[],True)

    def test_require_complete_additions_and_all_pairs(self):
        old={'views/E093-'+v for v in VIEWS|{'control'}}
        extra={'views/DBAB-'+v for v in VIEWS|{'control'}}
        ids=['E093']
        self.assertEqual(new_baselines(old,old,ids,[]),[])
        self.assertEqual(new_baselines(old,old|extra,ids,['DBAB']),sorted(extra))
        for frames,declared in [
                (old|extra,[]), (old|extra,['DBAB','DBAB']), (old,['E093']),
                (old|extra|{'unused'},['DBAB']), (old,['DBAB']),
                ((old|extra)-{'views/DBAB-left'},['DBAB']),
                ((old|extra)-{'views/E093-front'},['DBAB'])]:
            with self.assertRaises(ValueError):
                new_baselines(old,frames,ids,declared)
        with self.assertRaises(ValueError):
            new_baselines(old|extra,old|extra,ids,['DBAB'])
