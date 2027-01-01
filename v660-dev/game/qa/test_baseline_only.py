import unittest
from historic_check import new_baselines, VIEWS


class ExtraBaselines(unittest.TestCase):
    def test_both_market_wings(self):
        from historic_check import WING15_DETAILS,KAP13_DETAILS,SQUARE15_DETAILS,SQUARE19_DETAILS
        ids=['DDB4','D7CC']
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}|WING15_DETAILS|KAP13_DETAILS
        extra=SQUARE15_DETAILS|SQUARE19_DETAILS
        self.assertEqual(len(extra),33)
        self.assertEqual(new_baselines(old,old|extra,ids,[],fronts=True),sorted(extra))
        for key in extra:
            with self.assertRaises(ValueError):new_baselines(old,(old|extra)-{key},ids,[],fronts=True)
        with self.assertRaises(ValueError):new_baselines(old-KAP13_DETAILS,old|extra,ids,[],fronts=True)

    def test_kapitulna14(self):
        from historic_check import KAP14_DETAILS,KAP12_DETAILS
        ids=['E0B3']
        old={'views/E0B3-'+v for v in VIEWS|{'control'}}|KAP12_DETAILS
        extra={'views/E0B2-'+v for v in VIEWS|{'control'}}|KAP14_DETAILS
        self.assertEqual(len(extra),30)
        self.assertEqual(new_baselines(old,old|extra,ids,['E0B2']),sorted(extra))
        for key in extra:
            with self.assertRaises(ValueError):new_baselines(old,(old|extra)-{key},ids,['E0B2'])
        with self.assertRaises(ValueError):new_baselines(old-KAP12_DETAILS,old|extra,ids,['E0B2'])

    def test_kapitulna12(self):
        from historic_check import KAP12_DETAILS,KAP10_DETAILS
        ids=['DC66']
        old={'views/DC66-'+v for v in VIEWS|{'control'}}|KAP10_DETAILS
        extra={'views/E0B3-'+v for v in VIEWS|{'control'}}|KAP12_DETAILS
        self.assertEqual(len(extra),22)
        self.assertEqual(new_baselines(old,old|extra,ids,['E0B3']),sorted(extra))
        for key in extra:
            with self.assertRaises(ValueError):new_baselines(old,(old|extra)-{key},ids,['E0B3'])
        with self.assertRaises(ValueError):new_baselines(old-KAP10_DETAILS,old|extra,ids,['E0B3'])

    def test_kapitulna10(self):
        from historic_check import KAP8_DETAILS,KAP10_DETAILS
        ids=['E0B4']
        old={'views/E0B4-'+v for v in VIEWS|{'control'}}|KAP8_DETAILS
        extra={'views/DC66-'+v for v in VIEWS|{'control'}}|KAP10_DETAILS
        self.assertEqual(len(extra),24)
        self.assertEqual(new_baselines(old,old|extra,ids,['DC66']),sorted(extra))
        for key in extra:
            with self.assertRaises(ValueError):new_baselines(old,(old|extra)-{key},ids,['DC66'])
        with self.assertRaises(ValueError):new_baselines(old-KAP8_DETAILS,old|extra,ids,['DC66'])

    def test_front20(self):
        from historic_check import KAP9_DETAILS,SQUARE20_DETAILS
        ids=['D7CD']
        old={'views/D7CD-'+v for v in VIEWS|{'control'}}|KAP9_DETAILS
        current=old|SQUARE20_DETAILS
        self.assertEqual(len(current)-len(old),21)
        self.assertEqual(new_baselines(old,current,ids,[],market20=True),sorted(SQUARE20_DETAILS))
        for key in SQUARE20_DETAILS:
            with self.assertRaises(ValueError):new_baselines(old,current-{key},ids,[],market20=True)
        with self.assertRaises(ValueError):new_baselines(old-KAP9_DETAILS,current,ids,[],market20=True)
        with self.assertRaises(ValueError):new_baselines(current,current,ids,[],market20=True)

    def test_balconies8(self):
        from historic_check import KAP8_DETAILS,GALLERY8_DETAILS
        ids=['E0B4']
        old={'views/E0B4-'+v for v in VIEWS|{'control'}}|KAP8_DETAILS
        current=old|GALLERY8_DETAILS
        self.assertEqual(len(current)-len(old),3)
        self.assertEqual(new_baselines(old,current,ids,[],gallery=True),sorted(GALLERY8_DETAILS))
        for key in GALLERY8_DETAILS:
            with self.assertRaises(ValueError):new_baselines(old,current-{key},ids,[],gallery=True)
        with self.assertRaises(ValueError):new_baselines(old-KAP8_DETAILS,current,ids,[],gallery=True)
        with self.assertRaises(ValueError):new_baselines(current,current,ids,[],gallery=True)

    def test_kapitulna8(self):
        from historic_check import KAP8_DETAILS,KAP9_DETAILS
        ids=['D7CD']
        old={'views/D7CD-'+v for v in VIEWS|{'control'}}|KAP9_DETAILS
        extra={'views/E0B4-'+v for v in VIEWS|{'control'}}|KAP8_DETAILS
        self.assertEqual(len(extra),34)
        self.assertEqual(new_baselines(old,old|extra,ids,['E0B4']),sorted(extra))
        for key in extra:
            with self.assertRaises(ValueError):new_baselines(old,(old|extra)-{key},ids,['E0B4'])
        with self.assertRaises(ValueError):new_baselines(old-KAP9_DETAILS,old|extra,ids,['E0B4'])

    def test_kapitulna9(self):
        from historic_check import KAP9_DETAILS,KAP11_DETAILS
        ids=['D72C']
        old={'views/D72C-'+v for v in VIEWS|{'control'}}|KAP11_DETAILS
        extra={'views/D7CD-'+v for v in VIEWS|{'control'}}|KAP9_DETAILS
        self.assertEqual(len(extra),22)
        self.assertEqual(new_baselines(old,old|extra,ids,['D7CD']),sorted(extra))
        for key in extra:
            with self.assertRaises(ValueError):new_baselines(old,(old|extra)-{key},ids,['D7CD'])
        with self.assertRaises(ValueError):new_baselines(old-KAP11_DETAILS,old|extra,ids,['D7CD'])

    def test_kapitulna11(self):
        from historic_check import KAP11_DETAILS,KAP13_DETAILS,WING15_DETAILS
        ids=['DDB4','D7CC']
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}|WING15_DETAILS|KAP13_DETAILS
        extra={'views/D72C-'+v for v in VIEWS|{'control'}}|KAP11_DETAILS
        self.assertEqual(len(extra),22)
        self.assertEqual(new_baselines(old,old|extra,ids,['D72C']),sorted(extra))
        for key in extra:
            with self.assertRaises(ValueError):new_baselines(old,(old|extra)-{key},ids,['D72C'])
        with self.assertRaises(ValueError):new_baselines(old-KAP13_DETAILS,old|extra,ids,['D72C'])

    def test_kapitulna13_wing(self):
        from historic_check import KAP13_DETAILS,WING15_DETAILS
        ids=['DDB4']
        old={'views/DDB4-'+v for v in VIEWS|{'control'}}|WING15_DETAILS
        extra={'views/D7CC-'+v for v in VIEWS|{'control'}}|KAP13_DETAILS
        self.assertEqual(len(extra),19)
        self.assertEqual(new_baselines(old,old|extra,ids,['D7CC']),sorted(extra))
        for key in extra:
            with self.assertRaises(ValueError):new_baselines(old,(old|extra)-{key},ids,['D7CC'])
        with self.assertRaises(ValueError):new_baselines(old-WING15_DETAILS,old|extra,ids,['D7CC'])

    def test_stara_wing_and_previous_views_required(self):
        from historic_check import WING15_DETAILS,SCHOOL_DETAILS,RYBNY9_DETAILS,PHARMACY_DETAILS,PIEKARSKA_DETAILS
        ids=['E08E','D76E','E08C','E08B']
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}
        old.update(SCHOOL_DETAILS|RYBNY9_DETAILS|PHARMACY_DETAILS|PIEKARSKA_DETAILS)
        extra={'views/DDB4-'+v for v in VIEWS|{'control'}}|WING15_DETAILS
        self.assertEqual(len(extra),28)
        self.assertEqual(new_baselines(old,old|extra,ids,['DDB4']),sorted(extra))
        for key in extra:
            with self.assertRaises(ValueError):new_baselines(old,(old|extra)-{key},ids,['DDB4'])
        with self.assertRaises(ValueError):new_baselines(old-SCHOOL_DETAILS,old|extra,ids,['DDB4'])

    def test_school_all_directions_required(self):
        from historic_check import SCHOOL_DETAILS,C182_DETAILS
        ids=['DD17','DDE6','DDB2']
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}|C182_DETAILS
        extra={'views/E08E-'+v for v in VIEWS|{'control'}}|SCHOOL_DETAILS
        self.assertEqual(len(extra),25)
        self.assertEqual(new_baselines(old,old|extra,ids,['E08E']),sorted(extra))
        for key in extra:
            with self.assertRaises(ValueError):new_baselines(old,(old|extra)-{key},ids,['E08E'])

    def test_piekarska_all_directions_required(self):
        from historic_check import PIEKARSKA_DETAILS,C182_DETAILS
        ids=['DD17','DDE6','DDB2']
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}|C182_DETAILS
        extra={'views/E08B-'+v for v in VIEWS|{'control'}}|PIEKARSKA_DETAILS
        self.assertEqual(len(extra),34)
        self.assertEqual(new_baselines(old,old|extra,ids,['E08B']),sorted(extra))
        for key in extra:
            with self.assertRaises(ValueError):new_baselines(old,(old|extra)-{key},ids,['E08B'])

    def test_both_rybny9_facades_required(self):
        from historic_check import RYBNY9_DETAILS,C182_DETAILS
        ids=['DD17','DDE6','DDB2']
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}|C182_DETAILS
        extra={'views/D76E-'+v for v in VIEWS|{'control'}}|RYBNY9_DETAILS
        self.assertEqual(len(extra),23)
        self.assertEqual(new_baselines(old,old|extra,ids,['D76E']),sorted(extra))
        for key in extra:
            with self.assertRaises(ValueError):new_baselines(old,(old|extra)-{key},ids,['D76E'])

    def test_pharmacy_needs_all_views_and_stara(self):
        from historic_check import PHARMACY_DETAILS,C182_DETAILS
        ids=['DD17','DDE6','DDB2']
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}|C182_DETAILS
        extra={'views/E08C-'+v for v in VIEWS|{'control'}}|PHARMACY_DETAILS
        self.assertEqual(len(extra),19)
        self.assertEqual(new_baselines(old,old|extra,ids,['E08C']),sorted(extra))
        for key in old|extra:
            with self.assertRaises(ValueError):new_baselines(old,(old|extra)-{key},ids,['E08C'])
        with self.assertRaises(ValueError):new_baselines(old,old|extra,ids[:-1],['E08C'])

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

    def test_garden_retires_one_camera_without_granting_a_pair(self):
        from historic_check import GARDEN_DOOR, C125_DETAILS, garden_transition
        keep={'views/BP4-front','views/E092-left'}
        old=keep|{GARDEN_DOOR}
        updated=old|C125_DETAILS
        required=sorted(C125_DETAILS|{GARDEN_DOOR})
        self.assertEqual(new_baselines(old,updated,['BP4'],[],garden=True),required)
        for key in updated:
            with self.assertRaises(ValueError):
                new_baselines(old,updated-{key},['BP4'],[],garden=True)
        for ids in (['BP4','E092'],['E092'],[]):
            with self.assertRaises(ValueError):
                new_baselines(old,updated,ids,[],garden=True)
        with self.assertRaises(ValueError):
            new_baselines(updated,updated,['BP4'],[],garden=True)
        def image(x,z,fov=43.,profile=2):
            return {GARDEN_DOOR:(b'',[[x,5.,z],[],fov,profile])}
        a=image(381.738,-122.195)
        b=image(368.189,-141.67)
        garden_transition(a,b)
        for bad in [a,{},image(368.19,-141.67),image(368.189,-141.67,52.),image(368.189,-141.67,43.,1)]:
            with self.assertRaises(ValueError):
                garden_transition(a,bad)

    def test_street_returns_extend_existing_sets_once(self):
        from historic_check import C126_DETAILS
        ids=['DCF3','DC36','E092']
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}
        images=old|C126_DETAILS
        self.assertEqual(new_baselines(old,images,ids,[],returns=True),sorted(C126_DETAILS))
        for key in images:
            with self.assertRaises(ValueError):
                new_baselines(old,images-{key},ids,[],returns=True)
        for subset in [ids[:2],ids[1:],ids[::2]]:
            with self.assertRaises(ValueError):new_baselines(old,images,subset,[],returns=True)
        with self.assertRaises(ValueError):new_baselines(images,images,ids,[],returns=True)

    def test_waska_retains_every_street_and_bima_pair(self):
        from historic_check import C127_DETAILS,C126_DETAILS
        ids=['DB72','D7A6','DB73','DB74','DCF3','DC36','E092']
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}
        old.update({'historic-Waska-west','historic-E7C8-close'})
        extra=C127_DETAILS|C126_DETAILS
        self.assertEqual(new_baselines(old,old|extra,ids,[],returns=True,waska=True),sorted(extra))
        for key in old|extra:
            with self.assertRaises(ValueError):
                new_baselines(old,(old|extra)-{key},ids,[],returns=True,waska=True)
        with self.assertRaises(ValueError):
            new_baselines(old,old|extra,ids[1:],[],returns=True,waska=True)

    def test_skwer_preserves_alley_and_neighbours(self):
        from historic_check import C137_DETAILS as extra
        ids=["E090","E08F","E091","E7C8","DD16"]
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}
        base={'views/DCF7-'+v for v in VIEWS|{'control'}}
        self.assertEqual(len(extra),25)
        self.assertEqual(new_baselines(old,old|extra|base,ids,['DCF7'],skwer=True),sorted(extra|base))
        for key in old|extra|base:
            with self.assertRaises(ValueError):
                new_baselines(old,(old|extra|base)-{key},ids,['DCF7'],skwer=True)
        for opts in [dict(skwer=True,passage=True),{}]:
            with self.assertRaises(ValueError):new_baselines(old,old|extra,ids,[],**opts)
        with self.assertRaises(ValueError):new_baselines(old,old|extra,ids[:-1],[],skwer=True)

    def test_distinguish_surveys_with_legacy_z8_tag(self):
        from routes8 import paths,ZAK,ZYD
        a,b=([[0]*n for n in group] for group in (ZAK,ZYD))
        for expected,record in ((ZAK,a),(ZYD,b)):
            self.assertIs(paths([record],expected,True),record)
            for pair in ([a,b],[b,a]):
                self.assertIs(paths(pair,expected,False),record)
                with self.assertRaises(ValueError):paths(pair,expected,True)
            for bad in ([],[a,b,record],[a[:-1],b],[a,b[:-1]],[record,record]):
                with self.assertRaises(ValueError):paths(bad,expected,False)

    def test_stara_requires_retained_zydowska_and_all_three_lots(self):
        from historic_check import C174_DETAILS,C182_DETAILS
        ids=['D828','DCFA','DCF9','DCF8']
        lots=['DD17','DDE6','DDB2']
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}|C174_DETAILS
        extra={'views/'+pid+'-'+v for pid in lots for v in VIEWS|{'control'}}|C182_DETAILS
        self.assertEqual(len(extra),75)
        self.assertEqual(new_baselines(old,old|extra,ids,lots,stara=True),sorted(extra))
        for key in old|extra:
            with self.assertRaises(ValueError):new_baselines(old,(old|extra)-{key},ids,lots,stara=True)
        for key in C174_DETAILS:
            with self.assertRaises(ValueError):new_baselines(old-{key},(old|extra)-{key},ids,lots,stara=True)
        with self.assertRaises(ValueError):new_baselines(old,old|extra,ids,lots)
        with self.assertRaises(ValueError):new_baselines(old,old|extra,ids[:-1],lots,stara=True)
        with self.assertRaises(ValueError):new_baselines(old,old|extra,ids,lots[:-1],stara=True)

    def test_zydowska_needs_four_new_lots_and_retained_zakatna(self):
        from historic_check import C169_DETAILS,C174_DETAILS
        ids=['DCF7']
        lots=['D828','DCFA','DCF9','DCF8']
        old={'views/DCF7-'+v for v in VIEWS|{'control'}}|C169_DETAILS
        extra={'views/'+pid+'-'+v for pid in lots for v in VIEWS|{'control'}}|C174_DETAILS
        self.assertEqual(len(extra),114)
        self.assertEqual(new_baselines(old,old|extra,ids,lots,bima_row=True),sorted(extra))
        for key in old|extra:
            with self.assertRaises(ValueError):new_baselines(old,(old|extra)-{key},ids,lots,bima_row=True)
        for key in C169_DETAILS:
            with self.assertRaises(ValueError):new_baselines(old-{key},(old|extra)-{key},ids,lots,bima_row=True)
        with self.assertRaises(ValueError):new_baselines(old,old|extra,ids,lots)
        with self.assertRaises(ValueError):new_baselines(old,old|extra,[],lots,bima_row=True)
        with self.assertRaises(ValueError):new_baselines(old,old|extra,ids,lots[:-1],bima_row=True)

    def test_rear_requires_retained_fronts_and_sightlines(self):
        from historic_check import C158_DETAILS,C163_DETAILS,C169_DETAILS
        ids=['DCEF','DCF0','DCF1','DCF2']
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}|C158_DETAILS|C163_DETAILS
        images=old|C169_DETAILS
        self.assertEqual(len(C169_DETAILS),54)
        self.assertEqual(new_baselines(old,images,ids,[],rear=True),sorted(C169_DETAILS))
        for key in images:
            with self.assertRaises(ValueError):new_baselines(old,images-{key},ids,[],rear=True)
        for key in C158_DETAILS|C163_DETAILS:
            with self.assertRaises(ValueError):new_baselines(old-{key},images-{key},ids,[],rear=True)
        with self.assertRaises(ValueError):new_baselines(old,images,ids[:-1],[],rear=True)

    def test_corner_needs_four_new_lots_and_retained_sightlines(self):
        from historic_check import C157_DETAILS,C158_DETAILS,C163_DETAILS
        ids=['D9A4','DC39','DC38','DC37','DCF6']
        lots=['DCEF','DCF0','DCF1','DCF2']
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}|C157_DETAILS
        extra={'views/'+pid+'-'+v for pid in lots for v in VIEWS|{'control'}}|C158_DETAILS|C163_DETAILS
        self.assertEqual(len(extra),97)
        opts=dict(sightlines=True,corner=True)
        self.assertEqual(new_baselines(old,old|extra,ids,lots,**opts),sorted(extra))
        for key in old|extra:
            with self.assertRaises(ValueError):
                new_baselines(old,(old|extra)-{key},ids,lots,**opts)
        for changes in [dict(sightlines=False),dict(corner=False),dict(bibi=True)]:
            with self.assertRaises(ValueError):new_baselines(old,old|extra,ids,lots,**(opts|changes))

    def test_zakatna_keeps_all_existing_views(self):
        from historic_check import C157_DETAILS as extra
        ids=['DC38','DC37','E6DF','D9A4','DC39','DCF7']
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}
        self.assertEqual(len(extra),90)
        self.assertEqual(new_baselines(old,old|extra,ids,[],zakatna=True),sorted(extra))
        for key in old|extra:
            with self.assertRaises(ValueError):
                new_baselines(old,(old|extra)-{key},ids,[],zakatna=True)
        for opts in [dict(zakatna=True,bibi=True),{}]:
            with self.assertRaises(ValueError):new_baselines(old,old|extra,ids,[],**opts)
        with self.assertRaises(ValueError):new_baselines(old,old|extra,ids[:-1],[],zakatna=True)

    def test_bibi_keeps_all_existing_views(self):
        from historic_check import C151_DETAILS as extra
        ids=['DCF3','DCF4','DCF5','D9A4','DC39','DCF7']
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}
        self.assertEqual(len(extra),64)
        self.assertEqual(new_baselines(old,old|extra,ids,[],bibi=True),sorted(extra))
        for key in old|extra:
            with self.assertRaises(ValueError):
                new_baselines(old,(old|extra)-{key},ids,[],bibi=True)
        for opts in [dict(bibi=True,weks=True),{}]:
            with self.assertRaises(ValueError):new_baselines(old,old|extra,ids,[],**opts)
        with self.assertRaises(ValueError):new_baselines(old,old|extra,ids[:-1],[],bibi=True)

    def test_wekslarska_is_a_complete_baseline_only(self):
        from historic_check import C146_DETAILS
        ids=['E6DF','E094','DC35','DC36','BP4','DCF3']
        new=['DC94','DCF4','DCF5','D9A4','DC39','DC38','DC37']
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}
        extra={'views/'+pid+'-'+v for pid in new for v in VIEWS|{'control'}}|C146_DETAILS
        self.assertEqual(len(extra),96)
        self.assertEqual(new_baselines(old,old|extra,ids,new,weks=True),sorted(extra))
        for key in old|extra:
            with self.assertRaises(ValueError):
                new_baselines(old,(old|extra)-{key},ids,new,weks=True)
        for opts in [dict(weks=True,hotel=True),{}]:
            with self.assertRaises(ValueError):new_baselines(old,old|extra,ids,new,**opts)
        with self.assertRaises(ValueError):new_baselines(old,old|extra,ids,new[:-1],weks=True)

    def test_hotel_keeps_original_pairs(self):
        from historic_check import C143_DETAILS as extra
        ids=["E6DF","E094","DC35","DC36","BP4","DCF3"]
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}
        self.assertEqual(len(extra),38)
        self.assertEqual(new_baselines(old,old|extra,ids,[],hotel=True),sorted(extra))
        for key in old|extra:
            with self.assertRaises(ValueError):
                new_baselines(old,(old|extra)-{key},ids,[],hotel=True)
        for opts in [dict(hotel=True,skwer=True),{}]:
            with self.assertRaises(ValueError):new_baselines(old,old|extra,ids,[],**opts)
        with self.assertRaises(ValueError):new_baselines(old,old|extra,ids[:-1],[],hotel=True)

    def test_heritage_keeps_original_pairs(self):
        from historic_check import C139_DETAILS as extra
        ids=["E08D","DCF7","E7C8","DCF6","DCF3","E08F","DD16"]
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}
        self.assertEqual(len(extra),31)
        self.assertEqual(new_baselines(old,old|extra,ids,[],heritage=True),sorted(extra))
        for key in old|extra:
            with self.assertRaises(ValueError):
                new_baselines(old,(old|extra)-{key},ids,[],heritage=True)
        for opts in [dict(heritage=True,skwer=True),{}]:
            with self.assertRaises(ValueError):new_baselines(old,old|extra,ids,[],**opts)
        with self.assertRaises(ValueError):new_baselines(old,old|extra,ids[:-1],[],heritage=True)

    def test_passage_keeps_all_pairs(self):
        from historic_check import C134_DETAILS as extra
        ids=["E091","DD16","DCF6","DCF3","E092","DC35","DC36"]
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}
        self.assertEqual(len(extra),18)
        self.assertEqual(new_baselines(old,old|extra,ids,[],passage=True),sorted(extra))
        for key in old|extra:
            with self.assertRaises(ValueError):
                new_baselines(old,(old|extra)-{key},ids,[],passage=True)
        for opts in [dict(passage=True,court=True),{}]:
            with self.assertRaises(ValueError):new_baselines(old,old|extra,ids,[],**opts)

    def test_court_keeps_old_angles(self):
        from historic_check import C131_DETAILS as extra
        ids=['DB73','E7C8','DC35','DC36']
        old={'views/'+pid+'-'+v for pid in ids for v in VIEWS|{'control'}}
        old.update({'historic-Waska-bima','historic-DB73-gallery'})
        self.assertEqual(len(extra),14)
        self.assertEqual(new_baselines(old,old|extra,ids,[],court=True),sorted(extra))
        for key in old|extra:
            with self.assertRaises(ValueError):
                new_baselines(old,(old|extra)-{key},ids,[],court=True)
        for opts in [dict(court=True,waska=True),dict(court=True,returns=True),{}]:
            with self.assertRaises(ValueError):new_baselines(old,old|extra,ids,[],**opts)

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
