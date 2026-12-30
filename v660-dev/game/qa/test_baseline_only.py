import unittest
from historic_check import new_baselines, VIEWS


class ExtraBaselines(unittest.TestCase):
    def test_junction_migration_must_be_explicit_and_complete(self):
        from historic_check import OLD_JUNCTION,NEW_JUNCTION
        keep={'historic-BP4-corner','historic-BP4-front','historic-BP4-plan'}
        old=keep|{OLD_JUNCTION}
        extra={'views/BP4-'+v for v in VIEWS|{'control'}}|{NEW_JUNCTION}
        frames=keep|extra
        self.assertEqual(new_baselines(old,frames,['E093'],['BP4'],relocate=True),sorted(extra))
        extra_e092={'views/E092-'+v for v in VIEWS|{'control'}}
        self.assertEqual(new_baselines(old,frames|extra_e092,['E093'],['BP4','E092'],relocate=True),sorted(extra|extra_e092))
        with self.assertRaises(ValueError):new_baselines(old,frames|extra_e092,['E093'],['BP4'],relocate=True)
        for bad in [frames|old,frames-keep,frames-{NEW_JUNCTION},frames-{'views/BP4-left'}]:
            with self.assertRaises(ValueError):
                new_baselines(old,bad,['E093'],['BP4'],relocate=True)
        with self.assertRaises(ValueError):new_baselines(old,frames,['E093'],['BP4'])
        with self.assertRaises(ValueError):new_baselines(old,frames,['BP4'],['BP4'],relocate=True)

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
