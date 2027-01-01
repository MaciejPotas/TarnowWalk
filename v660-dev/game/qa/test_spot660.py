import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import spot660

class SpotTest(unittest.TestCase):
    def test_outside_and_existing_folder(self):
        with tempfile.TemporaryDirectory() as tmp, patch.object(spot660,'WORK',Path(tmp)):
            with self.assertRaises(ValueError):spot660.prepare(Path(tmp)/'..'/'outside')
            with self.assertRaises(ValueError):spot660.prepare(Path(tmp)/'W660C999')
            seen=Path(tmp)/'existing'
            seen.mkdir()
            with self.assertRaises(FileExistsError):spot660.prepare(seen)

    def test_qa_boot_uses_copy(self):
        with tempfile.TemporaryDirectory() as tmp, patch.object(spot660,'WORK',Path(tmp)/'qa'),patch.object(spot660,'GAME',Path(tmp)/'game'):
            root=spot660.GAME
            for sub in ('qa','k63','citylife','v660'):(root/sub).mkdir(parents=True)
            for name in ('build660.py','DIAGNOSTYKA.txt','Diagnostyka.cmd','qa/diag_geometry.cjs','qa/engine660.py','qa/render_queue660.py','qa/preview660.py','qa/diag_metrics.cjs','v660/boot.gd'):
                (root/name).write_bytes(b'original')
            (root/'qa/spot660.gd').write_bytes(b'local')
            def inspect(cmd,check):
                self.assertTrue(check)
                for name in ('TarnowWalk.pck','TarnowWalk.exe'):
                    (Path(cmd[-1])/name).write_bytes(b'test')
                self.assertEqual((Path(cmd[2]).parent/'v660/boot.gd').read_bytes(),b'local')
                self.assertEqual((root/'v660/boot.gd').read_bytes(),b'original')
            with patch.object(spot660.subprocess,'run',side_effect=inspect) as call:
                spot660.prepare(spot660.WORK/'test')
                call.assert_called_once()

    def test_geometry_and_images(self):
        for area,(lots,_,views) in spot660.scopes().items():
            start=f'TW_SPOT begin {area} 100\nTW_SPOT built {json.dumps(lots)} 200\n'
            if area in spot660.STREET_DOORS:
                targets=spot660.STREET_DOORS[area]
                for key,(x,z,y,h,nx,nz) in targets.items():
                    offsets=(-.186,-.351,-.364) if key=='D760' else (0.,0.,0.)
                    paths=[[y-h*.5+o,'ground',.0001,'street/MOS_Entry_'+key] for o in offsets]
                    start+='TW660 access path '+json.dumps([key.split('_')[0] if key.startswith(('D7D4_', 'E4BE_')) else key,x,z,y,h,nx,nz,paths])+'\n'
                start+='TW660 access totals '+json.dumps([0,0,len(targets)])+'\n'
                for bad in (start.replace(str(y)+',',str(y-h*.5)+',',1),
                            start.replace('ground','',1),start.replace('MOS_Entry_','Lot_',1),
                            start.replace('0.0001','0.005',1),start.replace('TW660 access path','x',1)):
                    with self.assertRaises(ValueError):spot660.street_entries(bad,area)
            if area=='baylas':
                start+='TW_MOS roofD7D3 8 10\nTW_MOS las profile 316 172 [0.073,0.081,0.088]\n'
                start+='TW_MOS las approach sample\n'*6+'TW_MOS las visible 24\nTW_MOS las entries 6\n'
                for action in ('collisions','replacement'):
                    start+='TW_MOS las '+action+' {"wall650_600":2}\n'
            if area=='baytower':
                start+='TW_MOS tower hall 48 turns 144 clear 52 paving 11\n'
                start+='TW_MOS tower approach sample\n'*9+'TW_MOS tower entries 9\n'
                start+='TW_MOS tower profile 848 424 [0.094,0.09,0.087,0.078,0.074,0.071,0.064,0.061,0.059]\nTW_MOS roofE4BE 33 31\n'
                start+='TW_MOS tower collisions {"lime650_498":733,"lime650_499":1091,"wall650_498":1,"wall650_499":9}\n'
                start+='TW_MOS tower replacement {"lime650_498":733,"lime650_499":1091,"metal650_498":812,"metal650_499":942,"oak650_498":1924,"oak650_499":3200,"render650_498":7469,"render650_499":12028,"roof650_3":1258,"rooms650_498":52,"rooms650_499":116,"wall650_498":1,"wall650_499":9}\n'
            if area in ('baysow','baylas'):
                start+='TW_MOS parking 8 805 289 0.09737\n'
                if area=='baylas':start+='TW_MOS parked row 4 16 141\nTW_MOS van 1160 29.00017 0 0 0.03308\n'
                start+='TW_MOS sow approach sample\n'*9+'TW_MOS Sowinskiego grade 2870\nTW_MOS sow entries 9\nTW_MOS sow turns 64\nTW_MOS sow setback 70\n'
                start+='TW_MOS sow profile 549 366 [0.08,0.075,0.069,0.067,0.076,0.085]\nTW_MOS roofD7D4 17 17\n'
                for action in ('collisions','replacement'):
                    start+='TW_MOS sow '+action+' {"wall650_599":3,"wall650_600":5}\n'
            if area in ('bay4','bay468'):
                start+='TW_MOS four entries 6\n'+'TW_MOS four approach sample\n'*6
                start+='TW_MOS four collisions {"brick650_499":12,"lime650_499":282,"m4patina650_3":562,"wall650_499":4}\nTW_MOS four profile 455 182 [0.069,0.073,0.077,0.073,0.077,0.081]\nTW_MOS roof4 17 18\n'
                start+='TW_MOS four replacement {"brick650_499":12,"lime650_499":282,"m4patina650_3":562,"metal650_499":828,"oak650_499":1914,"render650_499":12518,"rooms650_499":48,"wall650_499":4}\n'
            if area in ('bay6','bay68','bay468'):
                start+='TW_MOS six collisions {"lime650_499":30,"lime650_599":82,"wall650_499":1,"wall650_599":1}\nTW_MOS six projections 12\nTW_MOS six profile 360 180 21 [0.072,0.077,0.081,0.056,0.06,0.063,0.068,0.072,0.076]\nTW_MOS roof6 19 20\n'
                start+='TW_MOS six replacement {"foliage650_3":1044,"lime650_499":30,"lime650_599":82,"metal650_599":588,"oak650_499":456,"oak650_599":707,"render650_499":680,"render650_599":2002,"rooms650_499":8,"rooms650_599":14,"wall650_499":1,"wall650_599":1}\n'
            if area in ('bay8','bay68','bay468'):
                start+='TW_MOS rear8 24\nTW_MOS gable 10\nTW_MOS eight 580 290 9 6.151\n'
                start+='TW_MOS eight approach x\n'*3+'TW_MOS eight entries 3\n'
                start+='TW660 D760 datum [-6.603,2.083,31,{"roof650_3":[14,0],"wall650_599":[20,20],"wall650_600":[4,4],"wall650_699":[11,11]}]\n'
            if area in ('bay25','bay8','bay6','bay68','bay4','bay468','baysow','baylas','baytower'):
                start+='TW_MOS bay 105 []\nTW_MOS bay edges 352 362\nTW_MOS bay supports 644 [-6.418,-6.435,-6.476,-6.493] -0.012 0.153\n'
                extra=('rear8 24','gable 10','580','290',' 9 ','6.151','entries 3','approach','-6.603','2.083','31','11,11') if area in ('bay8','bay68','bay468') else ()
                if area=='baylas':extra+=('van 1160','29.00017','0 0 0.03308','parked row 4 16 141','8 10','316 172','0.081','las approach','las entries 6','las visible 24','las collisions','las replacement')
                if area=='baytower':extra+=('hall 48','turns 144','clear 52','paving 11','approach','entries 9','848','424','0.094','33 31','collisions','1091','1258','replacement')
                if area in ('baysow','baylas'):extra+=('8 805 289','0.09737','approach','turns','setback 70','grade 2870','entries 9','549','366','0.067','17 17','collisions','wall650_600','replacement')
                if area in ('bay4','bay468'):extra+=('four entries','four approach','four collisions','455','182','0.081','17 18','m4patina','12518','282','rooms650')
                if area in ('bay6','bay68','bay468'):extra+=('six collisions','projections 12','360','180','21 [','0.068','19 20','1044','2002','metal650','rooms650')
                for token in ('bay 105','352','362','644','-6.435','-0.012','0.153')+extra:
                    with self.assertRaises(ValueError):
                        spot660.check_log(start.replace(token,'9')+'TW_SPOT geometry only 10\n',area,False)
            if area.startswith('mos'):
                count={'mos2a':5,'mosstar':5,'mos16':5,'moscorner':5,'mosfork':120,'moswest':71,'mosjoin':17,'moslife':17,'mos03':2,'moscross':4,'mosreverse':4,'mosrail':3,'mosblock':5,'mos7':4,'mos9':4,'mos10':3,'mos12':5,'mos15':1,'mosrow':1,'mos17':3,'mos18':1,'mos20':2,'mosgardens':1,'mos22':5,'mosortho':5,'mos21':2,'mos23':5,'mos24':6,'mos24group':6,'mos25':4,'mos120':6,'mos120group':6,'mos28':6,'mos28group':6,'mos31b':6,'mos31bgroup':6,'mos32':4,'mos32group':4,'mosw2':5,'mosw2group':5,'mosw1':5,'mosw1group':5,'mos47':7,'mos47group':7,'mos45':7,'mos45group':7,'mos43':6,'mos43group':6,'mos41':5,'mos41group':5,'mospu30':5,'mospu30group':5,'mospu31':7,'mospu31group':7,'mos86':3,'mos86group':3,'mos36':5,'mos36group':5,'mos35':7,'mos35group':7,'mos34':6,'mos34group':6,'mos33':4,'mos33group':4,'mos31':6,'mos31group':6,'mos30':5,'mos30group':5,'mos29':6,'mos29group':6,'mos27':4,'mos27group':4,'mos26':6,'mos26group':6,'mosbend':5,'mos13':5,'mos14':6,'mos112':4,'mosgroup':4}[area]
                start+=f'TW_MOS physical {count}\n'
                if area in ('mos2a','mosstar'):start+='TW_MOS wing 192 192 -12.36\nTW_MOS section 20.25 22.36 22.9\nTW_MOS attic2a 4\n'
                if area in ('mos16','moscorner'):start+='TW_MOS arc 48 0.15\nTW_MOS corner 256 256 14.42\nTW_MOS DF80 lights 10\n'
                if area=='moscorner':start+='TW_MOS party 32 64\n'
                if area in ('mos30','mos30group'):
                    start+='TW_MOS D74B 62 1\nTW_MOS D74B profile 42\nTW_MOS grade30 2178 0.01713 0.02938 (1,2,3)\n'
                    start+='TW_MOS seam30 584 0.11783 (1,2,3)\nTW_MOS slab30 198 0.000003\n'
                    start+='TW_MOS walk30 8 566 0.00785\nTW_MOS walk30 3 546 0.00108\nTW_MOS walk30 4 947 0.00112\n'
                if area in ('mosw2','mosw2group'):
                    start+='TW_MOS E0FE 18 2\nTW_MOS entryW2 154 0.05355 72 2.28123\nTW_MOS gradeW2 4200 0.08864\n'
                    start+='TW_MOS landing872 6 0.000336\nTW_MOS landing872 12 0.000340\nTW_MOS walk872 13 1809 0.05818\n'
                    start+='TW_MOS landing872 6 0.000336\nTW_MOS walk872 13 1810 0.02205\n'
                if area in ('mosw1','mosw1group'):
                    start+='TW_MOS D870 22 1\nTW_MOS entryW1 77 154 0.1672 0.17832 22 2.1925\n'
                    start+='TW_MOS gradeW1 852 0.01817 0.05123\n'
                    start+='TW_MOS landing871 4 0.000818\nTW_MOS walk871 5 325 0.18062\nTW_MOS walk871 5 316 0.05859\n'
                if area in ('mos47','mos47group'):
                    start+='TW_MOS DF11 13 4\nTW_MOS entry47 308 176 0.134 0.184\nTW_MOS grade47 3840 0.07012\n'
                    for i in [2,5,8,16,8,11,14]:
                        start+=f'TW_MOS landing47 {i} 0.000842\n'
                    start+='TW_MOS van47 160 160\n'
                    start+='TW_MOS walk47 17 1525 0.18706\nTW_MOS walk47 17 1525 0.18686\n'
                if area in ('mos45','mos45group'):
                    start+='TW_MOS DF12 3 3\nTW_MOS entry45 231 132 0.09506 0.182\nTW_MOS grade45 3840 0.0145\n'
                    for i in [2,5,13,8,11]:
                        start+=f'TW_MOS landing45 {i} 0.000842\n'
                    start+='TW_MOS walk45 14 1334 0.18547\nTW_MOS walk45 14 1334 0.15979\n'
                if area in ('mos43','mos43group'):
                    start+='TW_MOS DF13 320 5\nTW_MOS entry43 425 0.04999 85 2.17\nTW_MOS grade43 11898 0.04987 0.05409\n'
                    start+='TW_MOS walk431 17 2839 0.00467\nTW_MOS walk431 17 2839 0.00208\n'
                    start+='TW_MOS walk432 4 2350 0.00466\nTW_MOS walk432 4 2352 0.00064\n'
                if area in ('mos41','mos41group'):
                    start+='TW_MOS DF14 8 1\nTW_MOS seam41 120 0.0\nTW_MOS entry41 45 0.0911 0.157 77\n'
                    start+='TW_MOS grade41 3480 0.04311 0.02938\n'
                    start+='TW_MOS walk41 7 970 0.16125\nTW_MOS walk41 7 968 0.03469\n'
                if area in ('mospu30','mospu30group'):
                    start+='TW_MOS DC0E 180 3\nTW_MOS doorsDC 255 0.03353 51 2.03052 0.00465\nTW_MOS wallsDC 723 3357 0.04112\n'
                    start+='TW_MOS walk730 11 1419 0.00466\nTW_MOS walk730 11 1420 0.00256\n'
                    start+='TW_MOS walk734 7 786 0.00505\nTW_MOS walk734 7 786 0.00499\n'
                if area in ('mospu31','mospu31group'):
                    start+='TW_MOS DE7A 69 1\nTW_MOS gradeP 5064 0.04403 4.31205 485\n'
                    start+='TW_MOS driveP 360 360\nTW_MOS yardP 147 1.871 2.076 1.954 0.02367\n'
                    start+='TW_MOS walk732 8 450 0.00467\nTW_MOS walk732 8 445 0.00087\n'
                    start+='TW_MOS portalP 55 0.03551 0.01632\n'
                    start+='TW_MOS walk731 8 1054 0.00467\nTW_MOS walk731 8 1056 0.00321\n'
                if area in ('mos86','mos86group'):
                    start+='TW_MOS E86B felt 2 2\nTW_MOS grade86 1746 0.11454 0.03971 582\n'
                    start+='TW_MOS walk86 5 562 0.00467\nTW_MOS walk86 5 560 0.00178\n'
                    if area=='mos86group':
                        start+='TW_MOS walk861 4 358 0.00467\nTW_MOS walk861 4 358 0.00115\n'
                        start+='TW_MOS rail86 196\nTW_MOS walk860 5 332 0.00393\nTW_MOS walk860 5 330 0.00181\n'
                if area in ('mos36','mos36group'):
                    start+='TW_MOS DEBC 1\nTW_MOS DEBD 2\nTW_MOS DEBE 1\nTW_MOS DA70 0\n'
                    start+='TW_MOS grade36 3852 0.039072 0.04249 (1,2,3) 984 2.36817\n'
                    start+='TW_MOS canopy36 530 2.0063 1.9196\nTW_MOS walk360 4 826 0.00393\nTW_MOS walk360 4 824 0.00149\n'
                    start+='TW_MOS entry36 108 0.119907\n'
                    start+='TW_MOS walk36 18 1569 0.126792\nTW_MOS walk36 18 1568 0.126792\n'
                if area in ('mos35','mos35group'):
                    start+='TW_MOS DF42 14 1\nTW_MOS grade35 1899 0.01838 0.04838 (1,2,3)\n'
                    start+='TW_MOS entry35 63 0.146\nTW_MOS risers35 70 93 return\n'
                    start+='TW_MOS walk35 5 495 0.14941\nTW_MOS walk35 5 494 0.14925\n'
                    start+='TW_MOS walk350 5 373 0.16769\nTW_MOS walk350 5 368 0.03474\n'
                if area in ('mos34','mos34group'):
                    start+='TW_MOS DF77 160 2\nTW_MOS grade34 4228 0.07946 0.01535 (1,2,3)\n'
                    start+='TW_MOS doors34 30 0.168\nTW_MOS section34 162 3.22543 27\n'
                    start+='TW_MOS walk34 9 2679 0.17284\nTW_MOS walk34 9 2677 0.17285\nTW_MOS drive34 800 800\n'
                if area in ('mos33','mos33group'):
                    start+='TW_MOS wall33 148\nTW_MOS walk330 5 535 0.006614\n'
                    start+='TW_MOS DF41 3 1\nTW_MOS D6A9 14 1\nTW_MOS grade33 4235 0.04214 0.017846 (1,2,3)\n'
                    start+='TW_MOS doors33 30 0.11308\nTW_MOS walk33 8 668 0.00466\nTW_MOS walk33 8 669 0.00189\nTW_MOS drive33 360 360\n'
                if area in ('mos32','mos32group'):
                    start+='TW_MOS DF78 71 1\nTW_MOS grade32 2057 0.0922 (1,2,3) 1173 3.5178\n'
                    start+='TW_MOS width32 30 3.423 6 3.5156\nTW_MOS passage32 32 15 0.160376\n'
                    start+='TW_MOS walk32 5 395 0.00466\nTW_MOS walk32 4 775 0.00454\nTW_MOS drive32 400 400\n'
                    if area=='mos32group':start+='TW_MOS E191foot 33\n'
                if area in ('mos31b','mos31bgroup'):
                    start+='TW_MOS court31B 24 49\nTW_MOS panes31B 26 1\nTW_MOS 31B 106 7\nTW_MOS grade31B 8733 15 201.172 201.176 0.044598 0.073231 (1,2,3)\n'
                    start+='TW_MOS walk310 7 938 0.004666\nTW_MOS drive31B 420 420\n'
                if area in ('mos31','mos31group'):
                    start+='TW_MOS E7E6 15 2\nTW_MOS E8F1 13 1\nTW_MOS grade31 2541 0.10231 0.10109 (1,2,3)\n'
                    start+='TW_MOS rails31 6 0.0731\nTW_MOS stairs31 185\nTW_MOS walk31 9 869 0.16381\nTW_MOS walk31 10 1600 0.15837\nTW_MOS drive31 580 580\n'
                if area in ('mos29','mos29group'):
                    start+='TW_MOS DF43 16 1\nTW_MOS datum29 15 7 0.03599 (1,2,3)\nTW_MOS grade29 4235 0.1088 (1,2,3)\n'
                    start+='TW_MOS walk29 7 743 0.0047\nTW_MOS walk29 5 883 0.0027\nTW_MOS drive29 0 811 3244\nTW_MOS drive29 1 811 3244\n'
                if area in ('mos120','mos120group'):
                    start+='TW_MOS apron120 33 999 0.10312 0.03435 (1,2,3)\nTW_MOS drive120 400 1600\n'
                if area in ('mos120group','mos28','mos28group'):
                    start+='TW_MOS step28 170 0.16691\nTW_MOS E056 65 2\nTW_MOS back28 12\nTW_MOS walkways28 30 972 0.1074 (1,2,3)\n'
                    start+='TW_MOS ramp28 455 0.00001 0.10979\nTW_MOS walk28 5 431 0.032\nTW_MOS walk28 5 424 0.16\n'
                    start+='TW_MOS walk28 8 738 0.002\nTW_MOS walk28 3 180 0.15526\n'
                if area in ('mos27','mos27group'):
                    start+='TW_MOS DF44 44 2\nTW_MOS grade27 30 1332 0.057 (1,2,3)\nTW_MOS parking27 1815 0.077 (1,2,3)\n'
                    start+='TW_MOS edge27 1239 0.091 (1,2,3)\n'
                    start+='TW_MOS seam27 1562 0.083 (1,2,3)\n'
                    start+='TW_MOS walk27 5 267 0.164\nTW_MOS walk27 3 739 0.0013\nTW_MOS walk27 5 349 0.165\nTW_MOS drive27 560 2240\n'
                if area in ('mos26','mos26group'):
                    start+='TW_MOS DF79 23 1\nTW_MOS DF7A 0 0\nTW_MOS front26 15 497 0.03685\nTW_MOS gates26 6\n'
                    start+='TW_MOS apron26 1458 0.0463 (1,2,3)\n'
                    start+='TW_MOS walk26 3 130 0.177\nTW_MOS walk26 5 938 0.0026\nTW_MOS garage26 382 1528\n'
                if area=='mos25':
                    start+='TW_MOS D967 26 1\nTW_MOS bank25 21 2 630 0.083\nTW_MOS walk25 3 184 0.005\nTW_MOS walk25 5 575 0.011\nTW_MOS walk25 4 422 0.006\n'
                if area in ('mos24','mos24group'):
                    start+='TW_MOS landing24 0.020 0.186 (1,2,3)\n'*2
                    start+='TW_MOS corner24 763 0.0014\nTW_MOS DF7B 42 1\nTW_MOS DF7B profile 15\nTW_MOS paving24 852 0.056 0.016\n'
                    start+='TW_MOS walk24 0.010 0.167 (1,2,3)\n'*2
                if area=='mos23':
                    start+='TW_MOS DA10 46 4\nTW_MOS visits23 4\nTW_MOS descent23 128 0.046 0.042\n'
                    for index,name in zip([10,0,2,3],['Main','West','Wing','Court']):
                        start+=f'TW_MOS DA10 profile {index} 15\nTW_MOS walk23 {name} 0.012 0.165 (0,0,0)\n'
                if area in ('mos21','mos23'):start+='TW_MOS DF37 112 4\nTW_MOS passage21 40 20 20\nTW_MOS lane21 6 720 2880\n'
                if area=='mosfork':start+='TW_MOS refuge 384 200\n'
                if area=='moswest':start+='TW_MOS footways 270\n'
                if area in ('mos12','mosgroup','mos112'):
                    start+='TW_MOS access 160\nTW_MOS rear 15 0.06 (-313,-10,38)\nTW_MOS kana 7 80 true\n'
                    start+='TW_MOS plinth 40 0.274 0.52\nTW_MOS plinth 40 0.217 0.408\n'
                    for token in ('plinth 40','0.274','0.408'):
                        with self.assertRaises(ValueError):
                            spot660.check_log(start.replace(token,'0')+'TW_SPOT geometry only 10\n',area,False)
                if area in ('mos15','mosrow'):start+='TW_MOS shutters 128 128 8.81\n'
                if area=='mosrow':start+='TW_MOS gap 20 64 2.83\n'
                if area in ('mos13','mosbend'):start+='TW_MOS dormer_glass 5\nTW_MOS tower 256 256 5 5 26.45\n'
                if area=='mos14':start+='TW_MOS ridge 23.25\nTW_MOS clinic 256 256\n'
                if area=='mos112':start+='TW_MOS yard 54 36\nTW_MOS crossfall 9 0.002\nTW_MOS screen 2 96\n'
                if area=='mosrail':start+='TW_MOS hut_clearance 28\n'
                if area in ('moscross','mosreverse'):start+='TW_MOS yielding 2 2 2 1.6\nTW_MOS crossing 1620 1 152 1.5 true true\n'
                if area in ('moslife','mos03'):
                    key='T44' if area=='mos03' else '4958532749'
                    start+=f'TW_MOS shelter_users 1 200\nTW_MOS shelter_paths {key} 80 80\nTW_MOS motion 4 1.1 3.2\n'
                if area=='mosortho':
                    start+='TW_MOS route22 2 51 0.002\nTW_MOS route22 6 1055 0.005\n'
                    start+='TW_MOS pavement22 560 0.157\nTW_MOS shed22 154 2.018\n'
                    start+='TW_MOS gap22 17 17\n'
                if area in ('mos22','mosortho'):
                    start+='TW_MOS DF7C 22 4\nTW_MOS entrances22 4 60 468 0.016 0.054\n'
                    for door in ('East','Gate','Shop','Rent'):
                        start+=f'TW_MOS walk22 {door} (0,0,0) 0.176\n'
                if area in ('mos20','mosgardens','mosortho'):
                    start+='TW_MOS roof20 [2, 7, 5] 42 0.049\n'
                    if area=='mosgardens':
                        start+='TW_MOS garage20 {"roof650_5":2,"wall650_898":2,"wall650_998":2,"wall650_999":4}\n'
                        start+='TW_MOS seams20 41 36\n'
                    start+='TW_MOS edges20 [[202.62,0.04],[202.62,0],[203.32,0],[203.32,0]]\n'
                    start+='TW_MOS drive20 1215 0.168 0.027\nTW_MOS width20 101 93\nTW_MOS entrances20 2 15\nTW_MOS DF7D 27 2\n'
                    start+='TW_MOS walk20 11.1 (0,0,0) 0.131\nTW_MOS walk20 7.51 (0,0,0) 0.017\n'
                if area in ('mos18','moscorner','mosgardens'):
                    start+='TW_MOS wall18 5 3\nTW_MOS court18 140 0.06\nTW_MOS gate18 697 0.139 0.0245\nTW_MOS entrances18 5 82\nTW_MOS DF7E 61 4\n'
                    for s,n in [(9.769,0),(16.625,2),(6.68,12),(13.724,12),(4.493,12)]:
                        start+=f'TW_MOS walk18 {s} (0,0,0) 0.18 {n}\n'
                if area in ('mos17','mosrow'):start+='TW_MOS rail17 81\nTW_MOS court17 48 16 3\n'
                if area in ('mos7','mos9','mos10','mosrail','mos14','mos15','mosrow','mos16','moscorner','mos17'):
                    start+=f'TW_MOS approach {lots[0]} 0.01 true\n'
            if area in ('lwfront','lwshop'):
                import lw_front as lw
                w=lw.WIDTH
                start+='TW_LWOWSKA_FRONT '+json.dumps([w,[.148,.381,.597,.767,.895],.383*w,.084*w,
                    -1.263,[.62*w,.317*w,.4145]])+'\n'
                start+='TW_LW_APPROACH '+json.dumps([[x,z,k,.06,0.] for x,z in lw.DOORS for k in (.46,.85,1.22)])+'\n'
            if area.startswith('dac2'):
                import gold_gate as g
                start+='TW660 survey tile replacement {"DAC2":3}\nTW_GATE_CLEARED 3\n'
                start+='TW_GOLD_GATE '+json.dumps(g.GATE)+'\n'
                start+='TW_GOLD_STEPS '+json.dumps([[f, s, h, 0.] for f, s, h in g.STEPS])+'\n'
                start+='TW660 additional lots 1 surveyed shells 1\nTW_GOLDHAMMERA ["Goldhammera1_DAC2"]\n'
            if area in ('dbab','dbabsign'):
                import rybna29 as r
                start+='TW_29_BAY '+json.dumps(r.BAY)+'\n'
                start+='TW_29_APPROACH '+json.dumps([list(p)+[.1,0.] for p in r.PROBES])+'\n'
            if area.startswith('waska'):
                import waska as w
                if 'D7A6' in lots:
                    row=[.584,1.719,2.854,3.989,5.124,6.259,6.899,8.581,9.665,10.8,11.935]
                    start+='TW_WASKA_STAIR '+json.dumps([7.0415,8.4325,row*2])+'\n'
                roofs={key:w.LOTS[key][-1] for key in lots}
                start+='TW_WASKA_SLOPES '+json.dumps(roofs)+'\n'
                for key in lots:
                    grid,floors,doors,supports,n,_=w.LOTS[key]
                    decks=[[*w.SPANS[key],f,supports//len(floors)] for f in floors]
                    entries=[[x,3.3] for x in doors]
                    start+='TW_WASKA '+json.dumps([key,grid,decks,entries,supports])+'\n'
                    logrow=[key,[[3.2]*n]*2,[y for y in floors for _ in range(3)],[[x,.003,[3.32]*3] for x in doors]]
                    start+='TW_WASKA_ACCESS '+json.dumps(logrow)+'\n'
                if 'D7A6' in lots:
                    with self.assertRaises(ValueError):w.check(start.replace('6.899','7.396',1),lots)
                for token in ('3.32','0.003','3.2, 3.2',str(floors[0]),str(doors[0]),'TW_WASKA_SLOPES','TW_WASKA_ACCESS'):
                    with self.assertRaises(ValueError):w.check(start.replace(token,'9',1),lots)
            if 'E7C8' in lots:
                import bima_court as w
                start+='TW_COURT '+json.dumps(w.MODEL)+'\n'
                for key,x,count in w.LANES:
                    limits=[4.65,4.68] if key=='lip' else [2.94,4.68]
                    start+='TW_COURT_WALK '+json.dumps([key,x,count,.008,*limits])+'\n'
                start+='TW_COURT_SEATS [5.9,5.9,6.1,6.1,6.4,9.3]\n'
                start+='TW_COURT_STEPS '+json.dumps([4.68-(i//3+.5)*.158 for i in range(30)])+'\n'
                for token in ('0.158','4.65','338','TW_COURT_STEPS','0.79','cross','west','portal'):
                    with self.assertRaises(ValueError):w.check(start.replace(token,'0',1))
                for bad in (start+start,start.replace('.008','.109'),start.replace('4.601','3.998',1)):
                    with self.assertRaises(ValueError):w.check(bad)
            if {'DC35','DC36'}.intersection(lots):
                import entry_checks
                n=0
                for (key,i),(x,z,y) in entry_checks.WEKS.items():
                    if key not in lots:continue
                    n+=1
                    paths=[[y-1.42,'paving',.0001,'street/Lot_'+key]]*3
                    start+='TW660 access path '+json.dumps([key,x,z,y,2.84,-.97,.22,paths])+'\n'
                    hits=[[.013,.998,0,[]]]*5
                    start+='TW660 door paving '+json.dumps([key,3,i,['paving'],hits])+'\n'
                start+='TW660 access totals '+json.dumps([10,28,n])+'\n'
                for bad in (start.replace('0.013','0.14',1),start.replace('0.998','0.81',1),
                            start.replace('street/Lot_','street/other_',1),
                            start.replace('TW660 access path','missing',1),
                            start.replace('TW660 door paving','missing',1),
                            start.replace('TW660 access totals','missing',1),
                            start.replace('paving"','"',1).replace('paving"','"',2)):
                    with self.assertRaises(ValueError):entry_checks.check(bad,lots)
            if 'DC35' in lots:
                import wekslarska17 as w
                roofs={key:dict(DC35=6,DC36=4)[key] for key in lots}
                start+='TW_17_SLOPES '+json.dumps(roofs)+'\n'
                grid=[]
                for i,x in enumerate(w.GROUND):
                    grid.append([1,i,w.UPPER[i],1.266,7.678 if i==1 else 8.462,10.872,False])
                    grid.append([0,i,x,w.WIDTH[i],3.54 if i in (1,3) else 4.443,6.389,i in (1,3)])
                start+='TW_17_BAYS '+json.dumps([grid,[[3.488,3.54],[8.017,3.54]],9.33468])+'\n'
                start+='TW_17_WALK '+json.dumps([[[3.54]*47]*2,[[x,.001,3.54] for x in w.GROUND]])+'\n'
                for token in ('7.678','1.046','1.403','4.443','3.488','TW_17_WALK','TW_17_SLOPES','9.33468'):
                    with self.assertRaises(ValueError):w.check(start.replace(token,'0',1),lots)
            if 'DC36' in lots:
                import wekslarska19 as w
                mark=len(start)
                start+='TW_19_BAYS '+json.dumps(w.BAYS)+'\n'
                start+='TW_19_WALK '+json.dumps([[x,.00001,y] for x,y in zip(w.CENTERS,[3.37,3.41,3.546])])+'\n'
                side=[2.702,5.596,7.711,10.197]
                windows=[[level,i,x,h,b,t] for level,(h,b,t) in enumerate([(5.581,1.293,1.946),(9.491,1.174,2.088),(13.305,1.174,1.951)]) for i,x in enumerate(side) if level or i!=3]
                start+='TW_19_SIDE '+json.dumps([windows,10.197,3.54,11.7729])+'\n'
                start+='TW_19_APPROACH '+json.dumps([[x,.001,[3.54]*3] for x in side])+'\n'
                for token in ('13.305','2.088','1.436','9.491','3.41','3.546','10.197','3.54','11.7729','TW_19_APPROACH'):
                    with self.assertRaises(ValueError):w.check(start[mark:].replace(token,'0',1))
            if area=='weks1':
                import wekslarska1 as w1
                fixture='TW_W1_SURVEY 123 sample\n'
                for (side,k),positions in w1.BAYS.items():
                    for i,axis in enumerate(positions):
                        entry=k==0 and (side,i) in w1.DOORS
                        profile,hs=w1.DOORS[side,i] if entry else ([10.,1.,2.],[])
                        fixture+='TW660 bay '+json.dumps(['DCF2',side,k,i,entry,*axis,*profile])+'\n'
                        if not entry:continue
                        fixture+='TW660 door paving '+json.dumps(['DCF2',side,i,['road'],[[.004,1.,0,[]]]*5])+'\n'
                        fixture+='TW660 door clearance '+json.dumps(['DCF2',side,i,[],[None]*15])+'\n'
                        samples=[[v,'road',.00018,'Rynek/Survey DCF2/Survey DCF2_col'] for v in hs]
                        fixture+='TW660 access path '+json.dumps(['DCF2',*axis,profile[0],profile[2],-.34,-.94,samples])+'\n'
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,(a,b) in zip(w1.COUNTS,w1.STOPS)]
                fixture+='TW_W1_FOOT '+json.dumps(tracks)+'\n'
                integrated=fixture.replace('Rynek/Survey DCF2/Survey DCF2_col','Rynek/Market walls')
                self.assertEqual(w1.check(integrated)['approaches'],6)
                for bad in (fixture,integrated.replace('null','[0,0.2,1]',1),integrated.replace('Market walls','Market floor',1)):
                    with self.assertRaises(ValueError):w1.check(bad)
                for token in ('TW_W1_FOOT','5.661298','1.418','5.080254','0.004','0.00018','/Survey DCF2/','TW_W1_SURVEY'):
                    with self.assertRaises(ValueError):w1.check(fixture.replace(token,'99',1),True)
                start+=fixture
            if area in ('weks5','weks357'):
                import wekslarska5 as w5
                fixture='TW_ARCH_SLOPES {"DCF0":14}\n'
                for i,axis in enumerate(w5.AXES):
                    for k,level in enumerate(w5.LEVELS):
                        entry=k==0 and i==1
                        b=['DCF0',7 if i==3 else 0,k,i,entry,*axis,*(w5.DOOR if entry else level)]
                        fixture+='TW660 bay '+json.dumps(b)+'\n'
                fixture+='TW660 door paving '+json.dumps(['DCF0',0,1,['road'],[[.004,1.,0,[]]]*5])+'\n'
                samples=[[y,'road',.00152,'town/Lot_DCF0'] for y in w5.GROUND]
                fixture+='TW660 access path '+json.dumps(['DCF0',*w5.AXES[1],7.185,2.68,-.292,-.956,samples])+'\n'
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,(a,b) in zip(w5.COUNTS,w5.STOPS)]
                fixture+='TW_W5_FOOT '+json.dumps(tracks)+'\n'
                for token in ('TW_W5_FOOT','5.800444','1.374','5.841117','0.004','0.00152','Lot_DCF0','TW_ARCH_SLOPES'):
                    with self.assertRaises(ValueError):w5.check(fixture.replace(token,'99',1),True)
                start+=fixture
            if area in ('weks3','weks357'):
                import wekslarska3 as w3
                fixture='TW_ARCH_SLOPES {"DCF1":6}\n'
                for i,b in enumerate(w3.BAYS):
                    fixture+='TW660 bay '+json.dumps(['DCF1',0,i//5,i%5,i<3,*b])+'\n'
                    if i>=3:continue
                    fixture+='TW660 door paving '+json.dumps(['DCF1',0,i,['road'],[[.004,1.,0,[]]]*5])+'\n'
                    samples=[[y,'road',0.,'town/Lot_DCF1'] for y in w3.GROUND[i]]
                    fixture+='TW660 access path '+json.dumps(['DCF1',*b[:3],b[-1],-.303,-.953,samples])+'\n'
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,(a,b) in zip(w3.COUNTS,w3.STOPS)]
                fixture+='TW_W3_FOOT '+json.dumps(tracks)+'\n'
                for token in ('TW_W3_FOOT','5.80258','1.055','5.777019','0.004','Lot_DCF1','TW_ARCH_SLOPES'):
                    with self.assertRaises(ValueError):w3.check(fixture.replace(token,'99',1),True)
                start+=fixture
            if area=='zak2':
                import zakatna2 as z2
                fixture='TW_W1_SURVEY 123 sample\n'
                for s,k,i,*ref in z2.WINDOWS:
                    fixture+='TW660 bay '+json.dumps(['DCF2',s,k,i,False,*ref])+'\n'
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,a,b in z2.TRACKS]
                fixture+='TW_Z2_GRADES [5.009764,5.023096,5.038139,5.090371,5.101881,5.110178]\n'
                fixture+='TW_Z2_FOOT '+json.dumps(tracks)+'\n'
                for token in ('TW_Z2_FOOT','5.110178','309.337341','1.407','4.834074','5.085521','TW_W1_SURVEY','false'):
                    with self.assertRaises(ValueError):z2.check(fixture.replace(token,'99',1),True)
                with self.assertRaises(ValueError):z2.check(fixture+'TW660 access path ["DCF2",309,-47]\n')
                start+=fixture
            if area in ('zyd15','kreta6'):
                import zydowska15 as z15
                fixture='TW_ARCH_SLOPES {"DCF7":20,"DCF8":15,"DCF9":13}\n'
                if area=='kreta6':fixture=fixture.replace(',"DCF9":13','')
                fixture+='TW_DCF8_STEP '+json.dumps([[5.244,5.067,y,.110501] for y in [4.94655,4.929,4.908025]])+'\n'
                for key,v in z15.PROFILES.items():
                    fixture+='TW_DCF8_'+key+' '+json.dumps(v)+'\n'
                tracks=[[a+(b-a)*j/47 for j in range(48)] for a,b in z15.TRACKS]
                fixture+='TW_DCF8_FOOT '+json.dumps(tracks)+'\n'
                if area=='kreta6':
                    walk=fixture+'TW_DCF8_WALK '+json.dumps([[v,v,.422,5.244,4,26] for v in [-.223,0.,.223]])+'\n'
                    z15.check(walk,True,True,True)
                    for bad in (fixture,walk.replace('0.422','0.55'),walk.replace('4, 26','0, 26')):
                        with self.assertRaises(ValueError):z15.check(bad,True,True,True)
                for token in ('0.110501','5.067','5.244','4.908025','4.945744','9.947342','11.21','4.783434','4.858175','TW_DCF8_FOOT','"DCF7":20'):
                    with self.assertRaises(ValueError):z15.check(fixture.replace(token,'99',1),True,gate=area=="kreta6")
                start+=walk if area=='kreta6' else fixture
            if area in ('zyd13','kreta4'):
                import zydowska13 as z13
                fixture='TW_ARCH_SLOPES {"DCFA":21,"DCF9":13}\n'
                if area=='kreta4':fixture=fixture.replace('"DCFA":21,','')
                for key,v in z13.PROFILES.items():
                    if area=='kreta4' and key=='JOIN':continue
                    fixture+='TW_DCF9_'+key+' '+json.dumps(v)+'\n'
                tracks=[[a+(b-a)*j/107 for j in range(108)] for a,b in z13.TRACKS]
                fixture+='TW_DCF9_FOOT '+json.dumps(tracks)+'\n'
                for token in ('0.963355','8.849556','4.982642','4.984805','TW_DCF9_FOOT','"DCF9":13'):
                    if area=='kreta4' and token=='0.963355':continue
                    with self.assertRaises(ValueError):z13.check(fixture.replace(token,'99',1),True,single=area=='kreta4')
                start+=fixture
            if area=='kapstreet':
                import kapstreet
                posts=[]
                for i in range(27):
                    x=217.02+1.977*i
                    posts.append([x,-174.681-.136*(x-215),0,.957])
                posts.extend([[269.82,-182.39,0,.957],[271.07,-183.97,0,.957],[271.02,-185.91,0,.957]])
                for i in range(17):
                    x=229.35+1.96*i
                    posts.append([x,-171.639-.172*(x-229),0,2.93 if i==10 else .957])
                routes=[[a+(b-a)*j/(n-1) for j in range(n)] for n,a,b in kapstreet.SIDE]
                fixture='TW660 access totals [49,225,19]\nTW_KAP_POSTS '+json.dumps(posts)+'\nTW_KAP_SIDE '+json.dumps(routes)+'\n'
                moves=[[v,v,.03,.04] for v in (1241,1241,746,746)]
                walk=fixture+'TW_KAP_LONG '+json.dumps(moves)+'\n'
                self.assertEqual(kapstreet.check(walk,True)['capsules'],2589)
                for token in ('0.957','2.93','TW_KAP_SIDE','9.65831','1241, 1241','TW_KAP_LONG','269.82'):
                    with self.assertRaises(ValueError):kapstreet.check(walk.replace(token,'99',1),True)
                with self.assertRaises(ValueError):kapstreet.check(walk+'Kapitulna_Post_24',True)
                start+=walk
            if area=='kap14':
                import kap14
                fixture='TW660 access totals [25,164,11]\n'
                fixture+='TW660 bay ["E0B1",10,3,1,false,267.38747,-198.41506,18.991,0.817,1.053]\n'
                for tile in kap14.TILES:fixture+='TW_KAP_TILE '+json.dumps(tile)+'\n'
                for edge,(x,z,y,w,h,nx,nz) in kap14.GATES.items():
                    for level in range(3):
                        for i in (range(3) if edge==6 else range(1,5) if level else range(2)):
                            opening=[268.84952,-195.97816,8.25485,1.673,3.33630] if (edge,level,i)==(1,0,1) else [x,z,y,w,h]
                            fixture+='TW660 bay '+json.dumps(['E0B2',edge,level,i,not level and not i,*opening])+'\n'
                    samples=[[y-h*.5,'floor',0,'test/E0B2_Face_'+str(edge)]]*3
                    fixture+='TW660 access path '+json.dumps(['E0B2',x,z,y,h,nx,nz,samples])+'\n'
                    for key,v in [('grid',[None]*9),('clearance',[None]*15),('stance',[[]]*5),('paving',[[0,1,0,[]]]*5)]:
                        fixture+='TW660 door '+key+' '+json.dumps(['E0B2',edge,0,['floor'] if key=='paving' else [],v])+'\n'
                moves=[[u,v,v,.665,y,12] for u,y in [(1.817,7.616),(7.273,6.759),(11.203,6.583)] for v in (-.25,0,.25)]
                walk=fixture+'TW_E0B2_WALK '+json.dumps(moves)+'\n'
                kap14.check(walk,True,True)
                for key in ('3.3363','18.991','11.203','1.817','7.273','E0B2_Face_1','E0B2_Face_6','TW660 door paving','TW_KAP_TILE','TW660 bay'):
                    with self.assertRaises(ValueError):kap14.check(walk.replace(key,'0',1),True,True)
                start+=walk
            if area=='kap12':
                import kap12
                fixture='TW660 access totals [25,162,14]\n'
                for level in range(2):
                    for i,u in enumerate((1.611,3.966,7.175,10.367,12.761)):
                        door=not level and i==2
                        values=kap12.GATE if door else [247.22+u*.990818+.0288,-181.23-u*.135206+.211,
                                                           14.226 if level else 10.061,1.169,2.369 if level else 2.094]
                        fixture+='TW660 bay '+json.dumps(['E0B3',0,level,i,door,*values])+'\n'
                x,z,y,w,h=kap12.GATE
                top='test/E0B3_Tread'
                samples=[[grade,support,0,'test/Lot_E0B3'] for grade,support in
                         [(8.12439,top),(7.997,'ground'),(7.999,'ground')]]
                fixture+='TW660 access path '+json.dumps(['E0B3',x,z,y,h,.135206,.990818,samples])+'\n'
                for label,v in [('grid',[None]*9),('clearance',[None]*15),('stance',[[]]*5),('paving',[[0,1,0,[]]]*5)]:
                    fixture+='TW660 door '+label+' '+json.dumps(['E0B3',0,2,[top] if label=='paving' else [],v])+'\n'
                moves=[[7.175,v,v,.313,8.12439,15] for v in (-.25,0,.25)]
                walk=fixture+'TW_K12_WALK '+json.dumps(moves)+'\n'
                for key in ('7.175','E0B3_Tread','Lot_E0B3','TW660 door paving','1.531','TW660 bay'):
                    with self.assertRaises(ValueError):kap12.check(walk.replace(key,'0',1),True,True)
                start+=walk
            if area=='kap10':
                import kap10
                fixture='TW660 access totals [31,137,12]\nTW_DC66_STREET [0,960]\n'
                for level in range(2):
                    for i in range(5):
                        door=not level and i in (1,2,4)
                        x,z,y,w,h=kap10.expected(level,i)
                        fixture+='TW660 bay '+json.dumps(['DC66',12,level,i,door,x,z,y,w,h])+'\n'
                        if not door:continue
                        top='test/DC66_Step_2'
                        owner=top if i==4 else 'ground'
                        samples=[[y-h*.5,'ground',0,'test/Lot_DC66'] for _ in range(3)]
                        if i==4:
                            for r,delta,support in zip(samples,(0,.234,.403),(top,'test/DC66_Step_0','ground')):
                                r[0]-=delta
                                r[1]=support
                        fixture+='TW660 access path '+json.dumps(['DC66',x,z,y,h,.134579,.990903,samples])+'\n'
                        for label,v in [('clearance',[None]*15),('stance',[[]]*5),('paving',[[0,1,0,[]]]*5)]:
                            fixture+='TW660 door '+label+' '+json.dumps(['DC66',12,i,[owner],v])+'\n'
                moves=[[18.309,v,v,.313,8.819466,15] for v in (-.25,0,.25)]
                walk=fixture+'TW_K10_WALK '+json.dumps(moves)+'\n'
                for conflict in ('[1,960]','[0,0]'):
                    with self.assertRaises(ValueError):kap10.check(walk.replace('[0,960]',conflict),True,True)
                for key in ('18.309','DC66_Step_2','Lot_DC66','TW660 door paving','0.916','TW660 bay'):
                    with self.assertRaises(ValueError):kap10.check(walk.replace(key,'0',1),True,True)
                start+=walk
            if area=='kap8':
                import kap8
                fixture='TW660 access totals [27,97,10]\nTW_K8_PORTALS [4,5,11,12]\nTW_K8_BARS [30,30]\n'
                for face,levels in [(2,[[],[0,1],[0,1]]),(4,[[],[0],[0]]),(8,[[],[],[0]]),
                                    (11,[[0,1]]*3),(12,[[0,1],[2,3,4],[2,3,4]])]:
                    for level,indices in enumerate(levels):
                        for i in indices:
                            door=level==0 and (face,i) in [(11,1),(12,0)]
                            dims=[0,0,0,1,2]
                            if face==8:dims=[215.7043,-195.42218,19.067,1.398,1.797]
                            if face==4 or (face==2 and i==1):dims=[0,0,14.861+(level-1)*4.23,1,2.487]
                            fixture+='TW660 bay '+json.dumps(['E0B4',face,level,i,door,*dims])+'\n'
                for row in kap8.ENTRIES:
                    edge,index,x,z,grade,w=row
                    fixture+='TW_K8_ENTRY '+json.dumps(row)+'\n'
                    casts=[[grade,'floor',.0006,f'/Basztowa_{edge}_jamb']]*3
                    path=['E0B4',x,z,grade+1.3155,2.631,.136935,.99058,casts]
                    fixture+='TW660 access path '+json.dumps(path)+'\n'
                    for k,v in [('grid',[None]*9),('clearance',[None]*15),('stance',[[]]*5),
                                ('paving',[[.001,.9999,0,[]]]*5)]:
                        fixture+='TW660 door '+k+' '+json.dumps(['E0B4',edge,index,[],v])+'\n'
                moves=[[s,x,x,-9.17*s,440] for s,x in kap8.ROUTES]
                tracks=[[[9.,1.,3.7,[True,True]]]*3]*19
                fixture+='TW660 basztowa '+json.dumps(tracks)+'\n'
                fixture+='TW_K8_RIBS '+json.dumps([kap8.DEPTHS,2160,12.018])+'\n'
                fixture+='TW_K8_WALK '+json.dumps(moves)+'\n'
                self.assertEqual(kap8.check(fixture,True,True)['crossings'],6)
                for token in ('1.797','2.487','0.62','4.11','12.018','2160','440','TW660 bay','TW_K8_WALK','218.705017','Basztowa_12','0.9999','TW_K8_PORTALS','TW_K8_BARS','null'):
                    with self.assertRaises(ValueError,msg=token):kap8.check(fixture.replace(token,'99',1),True,True)
                start+=fixture
            if area=='kap9':
                import kap9
                fixture='TW660 access totals [0,0,0]\nTW_ANNEX_D7CD planes=6 walls=9\n'
                routes=[[a+(b-a)*j/(n-1) for j in range(n)] for n,a,b in kap9.PATHS]
                moves=[[s,x,x,-1.96*s,98] for s,x in kap9.CROSSINGS]
                for k,v in [('GATE',kap9.GATE),('FOOT',routes),('WALK',moves)]:
                    fixture+='TW_K9_'+k+' '+json.dumps(v)+'\n'
                self.assertEqual(kap9.check(fixture,True,True)['capsules'],543)
                for token in ('planes=6','0.147','0.023','-1.96','8.959085','9.564758','TW_K9_FOOT','98]'):
                    with self.assertRaises(ValueError):kap9.check(fixture.replace(token,'99',1),True,True)
                start+=fixture
            if area=='kap11':
                import kap11
                fixture='TW660 access totals [11,42,4]\nTW_K11 clay 36/36\n'
                routes=[[a+(b-a)*j/(n-1) for j in range(n)] for n,a,b in kap11.PATHS]
                moves=[[kap11.AXIS,x,x,.469,kap11.TREAD,20] for x in [-.25,0.,.25]]
                for k,v in [('STEP',[kap11.AXIS,kap11.TREAD]),('ARCH',kap11.ARCH),('FOOT',routes),('WALK',moves)]:
                    fixture+='TW_K11_'+k+' '+json.dumps(v)+'\n'
                self.assertEqual(kap11.check(fixture,True,True)['capsules'],348)
                for token in ('36/36','0.3205','0.133','0.159','0.469','8.56181','9.038978','TW_K11_FOOT'):
                    with self.assertRaises(ValueError):kap11.check(fixture.replace(token,'99',1),True,True)
                start+=fixture
            if area=='kap13':
                import kap13
                wall=dict(coverage=72.345,edges=[3,18,19,0],openings=10,roof_planes=2,wall_panels=9)
                fixture='TW660 market wings '+json.dumps({'D7CC':wall})+'\n'
                routes=[[a+(b-a)*j/(n-1) for j in range(n)] for n,a,b in kap13.PATHS]
                fixture+='TW_K13_CORNER 0.444711\nTW_K13_ARCH '+json.dumps([.035]*3+[.106]*3)+'\nTW_K13_FOOT '+json.dumps(routes)+'\n'
                self.assertEqual(kap13.check(fixture,True)['capsules'],306)
                for token in ('72.345','0.035','0.106','0.444711','8.270319','8.468277','TW_K13_FOOT'):
                    with self.assertRaises(ValueError):kap13.check(fixture.replace(token,'99',1),True)
                start+=fixture
            if area=='square20':
                start+='TW_R20_PIERS '+json.dumps([.545,.5695,.177,.2595,.177]*9)+'\n'
                start+='TW_R20_PROFILE '+json.dumps([[-3.436]*9+[-3.494]*18+[-3.352]*3+[-3.47]*3,[30]*3+[19]*6])+'\n'
            if area=='square19':
                slopes=[2.515-2.288*y/4.748 for y in (.34,.95,1.67,2.38,3.54,4.27)]*3
                start+='TW_R19_PROFILE '+json.dumps([slopes,[-3.51]*3+[-3.791]*3+[-3.567]*3,[True]*4])+'\n'
            if area=='square15':
                profiles=[[.29 if 6<=i<9 else .37]*3 for i in range(15)]
                start+='TW_R15_PROFILE '+json.dumps(profiles)+'\n'
            if area=='wing15':
                import stara15 as rear
                wall=dict(coverage=161.956,edges=list(range(1,9)),openings=26,roof_planes=5,wall_panels=11)
                fixture='TW660 market wings '+json.dumps({'DDB4':wall})+'\n'
                probes=[[rear.TREAD,h,*([rear.DEPTH]*3)] for h in rear.GROUND]
                walks=[[rear.AXIS,s,s,rear.DEPTH+.31,rear.TREAD,19] for s in [-.25,0.,.25]]
                routes=[[a+(b-a)*j/(n-1) for j in range(n)] for n,a,b in rear.ROUTES]
                for k,v in [('STEP',[rear.AXIS,rear.TREAD]),('PORTALS',probes),('FOOT',routes),('WALK',walks)]:
                    fixture+='TW_DDB4_'+k+' '+json.dumps(v)+'\n'
                lane=[[a+(b-a)*j/(n-1) for j in range(n)] for n,a,b in rear.LANE]
                fixture+='TW_STARA_RAIL '+json.dumps([.048]*5)+'\nTW_STARA_FOOT '+json.dumps(lane)+'\n'
                rear.check(fixture,True,True)
                for token in ('TW_STARA_FOOT','5.759541','0.048','161.956','TW_DDB4_STEP','5.67481','TW_DDB4_WALK','9.487357',str(rear.DEPTH)):
                    with self.assertRaises(ValueError):rear.check(fixture.replace(token,'99',1),True,True)
                start+=fixture
            if area=='school8':
                import school8
                fixture='TW_ARCH_SLOPES {"E08E":7}\nTW_E08E_STEP [6.858417,6.837748]\n'
                fixture+='TW_E08E_BACKING triangle\n'*3
                fixture+='TW_E08E_TAPER 720\n'
                crossing=[[d,v,4.78,.001,0] for d in [1.419,1.641,1.841] for v in [-1,1]]
                fixture+='TW_E08E_CROSS '+json.dumps(crossing)+'\n'
                probes=[[lip,h,.4185,.4185,.4185] for lip,h in school8.STEPS]
                walks=[[6.858417,s,s,.73,6.837748,25] for s in [-.25,0.,.25]]
                routes=[[a+(b-a)*j/(n-1) for j in range(n)] for n,a,b in school8.ROUTES]
                for k,v in [('PORTALS',probes),('FOOT',routes),('WALK',walks)]:
                    fixture+='TW_E08E_'+k+' '+json.dumps(v)+'\n'
                for token in ('0.4185','TW_E08E_BACKING','TW_E08E_STEP','4.78','TAPER 720','1.419','7.165804','6.858417','TW_E08E_WALK','"E08E":7'):
                    with self.assertRaises(ValueError):school8.check(fixture.replace(token,'99',1),True,True)
                start+=fixture
            if area in ('zyd2','zyd4','zyd6'):
                start+='TW_RYBNY_SNOW (1024.0, 768.0)\n'
            if area=='zyd2':
                import zydowska2 as z2
                fixture='TW_ARCH_SLOPES {"D76E":9}\nTW_E08B_RIM 84\nTW_E08B_SURVEY 138 box\n'
                probes=[]
                walks=[]
                for (axis,top,width),depth in zip(z2.STEPS,z2.DEPTH):
                    fixture+='TW_E08B_STEP '+json.dumps([0,0,axis,top,width])+'\n'
                    for s in [-.25,0.,.25]:
                        probes.append([top,top-.123,depth,depth,depth])
                        walks.append([axis,s,s,depth+.31,top,24])
                crossing=[[d,v,2.64,.001,0] for d in [1.419,1.641,1.841] for v in [-1,1]]
                routes=[[7.11]*n for n in z2.ROUTES]
                for k,v in [('PORTALS',probes),('FOOT',routes),('WALK',walks),('CROSS',crossing)]:
                    fixture+='TW_E08B_'+k+' '+json.dumps(v)+'\n'
                for token in ('0.51','TW_E08B_STEP','7.11','2.64','1.419','TW_E08B_WALK','RIM 84','0.3575'):
                    with self.assertRaises(ValueError):z2.check(fixture.replace(token,'99',1),True,True)
                start+=fixture
            if area=='zyd4':
                import zydowska4 as z4
                fixture='TW_ARCH_SLOPES {"D76E":9}\n'+'TW_FOUR_WALL triangle\n'*13
                tracks=[[a+(b-a)*i/(n-1) for i in range(n)] for n,a,b in z4.ROUTES]
                fixture+='TW_D76E_FOOT '+json.dumps(tracks)+'\n'
                fixture+='TW_D76E_PORTALS '+json.dumps([[a,b,.4185,.4185,.4185] for a,b in z4.STEPS])+'\n'
                trials=[[axis,t,t,.73,h,24] for axis,h in [(1.091,6.900205),(1.372,7.103122)] for t in [-.25,0.,.25]]
                fixture+='TW_D76E_WALK '+json.dumps(trials)+'\n'
                for token in ('0.4185','6.826862','6.745157','TW_FOUR_WALL','"D76E":9','0.73','TW_D76E_WALK'):
                    with self.assertRaises(ValueError):z4.check(fixture.replace(token,'99',1),True,True)
                start+=fixture
            if area=='zyd6':
                import zydowska6 as z6
                fixture='TW_ARCH_SLOPES {"E08C":2}\n'
                fixture+=''.join('TW660 cell '+json.dumps(['E08C',i])+'\n' for i in range(4))
                tracks=[[a+(b-a)*i/(n-1) for i in range(n)] for n,a,b in z6.TRACKS]
                for key,values in [('ENTRY',[z6.ENTRY]),('IRON',z6.IRON),('DEPTH',[[.349]*9]),
                                   ('DORMER',[[8.433,16.764,-2.079]]),('FOOT',[tracks])]:
                    fixture+=''.join('TW_E08C_'+key+' '+json.dumps(v)+'\n' for v in values)
                for token in ('0.349','6.627162','7.587247','8.433','TW_E08C_DEPTH','"E08C":2','TW660 cell'):
                    with self.assertRaises(ValueError):z6.check(fixture.replace(token,'99',1),True)
                with self.assertRaises(ValueError):z6.check(fixture+'TW660 bay ["E08C",0]\n',True)
                start+=fixture
            if area in ('zyd3','zyd5','zyd7'):
                import zydowska7 as z7
                fixture='TW_ARCH_SLOPES {"DD17":7}\n'
                if area!='zyd3':fixture+='TW_DD17_SNOW (1024.0, 768.0)\n'+'TW_DD17_BACKING survey triangle\n'*2
                for s,k,i,*ref in z7.WINDOWS:
                    fixture+='TW660 bay '+json.dumps(['DD17',s,k,i,k==i==0,*ref])+'\n'
                fixture+='TW660 door paving '+json.dumps(['DD17',1,0,['road'],[[.012,1.,0,[]]]*5])+'\n'
                samples=[[v,'road',.00018,'town/Lot_DD17'] for v in z7.GROUND]
                fixture+='TW660 access path '+json.dumps(['DD17',312.706909,-138.227615,7.421,2.658,-.246926,-.969034,samples])+'\n'
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,a,b in z7.TRACKS]
                fixture+='TW_DD17_FOOT '+json.dumps(tracks)+'\n'
                for token in ('TW_DD17_FOOT','312.706909','2.658','16.775','5.868792','6.093624','0.012','0.00018','Lot_DD17','false','-0.246926','"DD17":7'):
                    with self.assertRaises(ValueError):z7.check(fixture.replace(token,'99',1),True)
                if area in ('zyd3','zyd5'):
                    import zydowska5 as z5
                    fixture=fixture.replace('{"DD17":7}','{"DD17":7,"DDE6":7}')
                    for record in z5.RECESS:fixture+='TW_DDE6_RECESS '+json.dumps(record)+'\n'
                    fixture+='TW_DDE6_STEPS '+json.dumps(z5.STEPS)+'\n'
                    tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,a,b in z5.TRACKS]
                    fixture+='TW_DDE6_FOOT '+json.dumps(tracks)+'\n'
                    fixture+='TW660 door paving '+json.dumps(['DDE6',4,2,['road'],[[.011,1.,0,[]]]*5])+'\n'
                    samples=[[v,'road',.00017,'town/Lot_DDE6'] for v in [6.401661,6.399975,6.397832]]
                    fixture+='TW660 access path '+json.dumps(['DDE6',303.821655,-125.111336,7.661494,2.52,.254829,.966986,samples])+'\n'
                    walks=[[x,s,s,.49,h,30] for x,h in [(1.193,6.370294),(8.522,6.590455)] for s in [-.223,0.,.223]]
                    fixture+='TW_DDE6_WALK '+json.dumps(walks)+'\n'
                    for token in ('TW_DDE6_WALK','0.49','0.011','0.00017','Lot_DDE6','6.399975'):
                        with self.assertRaises(ValueError):z5.check(fixture.replace(token,'99',1),True,True)
                    for token in ('TW_DDE6_FOOT','6.370294','6.412425','0.18','6.191634','"DDE6":7'):
                        with self.assertRaises(ValueError):z5.check(fixture.replace(token,'99',1),True)
                    with self.assertRaises(ValueError):z5.check(fixture+'TW660 bay ["DDE6",6]\n',True)
                if area=='zyd3':
                    import zydowska3 as z3
                    fixture=fixture.replace('{"DD17":7,"DDE6":7}','{"DDB2":6,"DDE6":7}')
                    fixture+='TW_DDB2_ENTRY [6.88925,6.732501,7.903194]\n'
                    fixture+='TW_DDB2_STEPS '+json.dumps(z3.STEPS)+'\n'
                    fixture+='TW660 door paving '+json.dumps(['DDB2',4,1,['road'],[[.0104,1.,0,[]]]*5])+'\n'
                    samples=[[v,'road',.00016,'town/Lot_DDB2'] for v in [6.496928,6.492909,6.489045]]
                    fixture+='TW660 access path '+json.dumps(['DDB2',296.335022,-123.062996,7.75633,2.52,.259209,.965821,samples])+'\n'
                    walks=[[x,s,s,.491,h,29]+([[6,6,5]] if x<5 else []) for x,s,h in z3.LANES]
                    fixture+='TW_DDB2_WALK '+json.dumps(walks)+'\n'
                    tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,a,b in z3.TRACKS]
                    fixture+='TW_DDB2_FOOT '+json.dumps(tracks)+'\n'
                    for token in ('TW_DDB2_WALK','6, 6, 5','0.0104','0.00016','Lot_DDB2','6.492909','6.421879','6.5915','7.903194','"DDB2":6'):
                        with self.assertRaises(ValueError):z3.check(fixture.replace(token,'99',1),True,True)
                start+=fixture
            if area in ('zyd9','zyd9detail','zyd11'):
                import zydowska9 as z9
                fixture='TW_ARCH_SLOPES {"D828":7}\n'
                for s,k,i,*ref in z9.WINDOWS:
                    fixture+='TW660 bay '+json.dumps(['D828',s,k,i,(s,k,i) in z9.ENTRIES,*ref])+'\n'
                    if (s,k,i) in z9.ENTRIES:
                        fixture+='TW660 door paving '+json.dumps(['D828',s,i,['road'],[[.012,1.,0,[]]]*5])+'\n'
                        samples=[[v,'road',.00018,'town/Lot_D828'] for v in z9.GROUND[z9.ENTRIES.index((s,k,i))]]
                        fixture+='TW660 access path '+json.dumps(['D828',*ref[:3],ref[-1],0.,1.,samples])+'\n'
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,a,b in z9.TRACKS]
                fixture+='TW_D828_FOOT '+json.dumps(tracks)+'\n'
                for token in ('TW_D828_FOOT','321.961823','2.45','2.14','5.696053','5.866096','5.713218','0.012','0.00018','Lot_D828','false'):
                    with self.assertRaises(ValueError):z9.check(fixture.replace(token,'99',1),True)
                if area=='zyd11':
                    import zydowska11 as z11
                    fixture=fixture.replace('{"D828":7}','{"D828":7,"DCFA":21}')
                    for key,v in z11.PROFILES.items():
                        fixture+='TW_DCFA_'+key+' '+json.dumps(v)+'\n'
                    tracks=[[a+(b-a)*j/58 for j in range(59)] for a,b in z11.TRACKS]
                    fixture+='TW_DCFA_FOOT '+json.dumps(tracks)+'\n'
                    for token in ('0.588426','12.414','8.051403','-0.962216','5.446486','5.35103','TW_D828_FOOT','"DCFA":21'):
                        with self.assertRaises(ValueError):z11.check(fixture.replace(token,'99',1),True)
                start+=fixture
            if area=='zak4':
                import zakatna4 as z4
                fixture='TW_ARCH_SLOPES {"DCF1":6}\n'
                for s,k,i,*ref in z4.WINDOWS:
                    fixture+='TW660 bay '+json.dumps(['DCF1',s,k,i,(s,k,i)==(4,0,0),*ref])+'\n'
                fixture+='TW660 door paving '+json.dumps(['DCF1',4,0,['road'],[[.012,1.,0,[]]]*5])+'\n'
                samples=[[v,'road',.00018,'town/Lot_DCF1'] for v in z4.GROUND]
                fixture+='TW660 access path '+json.dumps(['DCF1',320.908325,-50.951332,6.589,2.52,.289,.957,samples])+'\n'
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,a,b in z4.TRACKS]
                fixture+='TW_Z4_FOOT '+json.dumps(tracks)+'\n'
                for token in ('TW_Z4_FOOT','315.861023','2.52','5.087328','5.366576','0.012','5.322571','0.00018','Lot_DCF1','false'):
                    with self.assertRaises(ValueError):z4.check(fixture.replace(token,'99',1),True)
                start+=fixture
            if area=='zak6':
                import zakatna6 as z6
                fixture='TW_ARCH_SLOPES {"DCF0":14}\n'
                for s,k,i,*ref in z6.WINDOWS:
                    fixture+='TW660 bay '+json.dumps(['DCF0',s,k,i,False,*ref])+'\n'
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,a,b in z6.TRACKS]
                fixture+='TW_Z6_FOOT '+json.dumps(tracks)+'\n'
                for token in ('TW_Z6_FOOT','326.013336','2.411','5.544602','5.590755','14','false'):
                    with self.assertRaises(ValueError):z6.check(fixture.replace(token,'99',1),True)
                with self.assertRaises(ValueError):z6.check(fixture+'TW660 access path ["DCF0",326,-53]\n')
                start+=fixture
            if area=='zak8':
                import zakatna8 as z8
                fixture='TW_ARCH_SLOPES {"DCEF":19}\n'
                for s,k,i,*ref in z8.WINDOWS:
                    fixture+='TW660 bay '+json.dumps(['DCEF',s,k,i,False,*ref])+'\n'
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,a,b in z8.TRACKS]
                fixture+='TW_Z8_FOOT '+json.dumps(tracks)+'\n'
                for token in ('TW_Z8_FOOT','335.66394','1.278','5.61002','5.628967','19','false'):
                    with self.assertRaises(ValueError):z8.check(fixture.replace(token,'99',1),True)
                with self.assertRaises(ValueError):z8.check(fixture+'TW660 access path ["DCEF",342,-57]\n')
                start+=fixture
            if area in ('weks7','weks357'):
                import wekslarska7 as w7
                fixture='TW_ARCH_SLOPES {"DCEF":19}\n'
                for i,b in enumerate(w7.BAYS):
                    fixture+='TW660 bay '+json.dumps(['DCEF',2,i//3,i%3,i<3,*b])+'\n'
                    if i>=3:continue
                    fixture+='TW660 door paving '+json.dumps(['DCEF',2,i,['road'],[[.004,1.,0,[]]]*5])+'\n'
                    samples=[[y,'road',0.,'town/Lot_DCEF'] for y in w7.GROUND[i]]
                    fixture+='TW660 access path '+json.dumps(['DCEF',*b[:3],b[-1],-.273,-.962,samples])+'\n'
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,(a,b) in zip(w7.COUNTS,w7.STOPS)]
                fixture+='TW_W7_FOOT '+json.dumps(tracks)+'\n'
                for token in ('TW_W7_FOOT','5.710876','1.248','5.778582','0.004','Lot_DCEF','TW_ARCH_SLOPES'):
                    with self.assertRaises(ValueError):w7.check(fixture.replace(token,'99',1),True)
                start+=fixture
            if area=='zak16':
                import zakatna16 as z16
                def add16(key,value):
                    return key+' '+json.dumps(value)+'\n'
                fixture='TW_ARCH_SLOPES {"DC37":24}\nTW_ARCH_SLOPES {"DC38":4}\n'
                steps=[]
                for i,(entry,heights) in z16.DOORS.items():
                    samples=[[y,'road',0.,'town/Lot_DC37'] for y in heights]
                    fixture+=add16('TW660 access path',['DC37',*entry,.29,.956,samples])
                    a,b=z16.ENDS[i]
                    step=(b-a)/8
                    steps.append([i,[[a+j*step,a+(j+1)*step,.026] for j in range(8)]])
                    points=[[a+(4+2*j*(1-.62/1.284))*step-entry[2]+entry[3]*.5,1.,0,[]] for j in range(-2,3)]
                    fixture+=add16('TW660 door paving',['DC37',i,0,['road'],points])
                fixture+=add16('TW_Z16',[z16.BAYS,steps,z16.DECK,z16.GLASS])
                fixture+=add16('TW_Z16_CLEAR',[.0995,.0665,.165])
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,(a,b) in zip(z16.COUNTS,z16.STOPS)]
                fixture+=add16('TW_Z16_FOOT',tracks)
                for token in ('TW_Z16_FOOT','6.408869','0.0665','0.165','5.240445','15.763','1.846','0.026','town/Lot_DC37',
                              '4.207903','-69.732323','TW660 door paving','"DC37":24','7.628','12.0925','4.076157'):
                    with self.assertRaises(ValueError,msg=token):z16.check(fixture.replace(token,'0',1),True)
                start+=fixture
            if area=='pass15':
                import passage15 as lane
                def add_lane(key,value):
                    return key+' '+json.dumps(value)+'\n'
                fixture='TW_ARCH_SLOPES {"DC37":24}\nTW_ARCH_SLOPES {"E6DF":6}\n'
                fixture+=add_lane('TW_W15_SIDE',lane.SIDE)
                fixture+=add_lane('TW_W15_SILL',.062784)
                fixture+=add_lane('TW660 bay',['DC37',8,0,0,False,*lane.BAY])
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,(a,b) in zip(lane.COUNTS,lane.STOPS)]
                fixture+=add_lane('TW_W15_LANE',tracks)
                for token in ('TW_W15_LANE','0.062784','5.629','2.554','3.317063','3.622671','3.724746','"E6DF":6'):
                    with self.assertRaises(ValueError,msg=token):lane.check(fixture.replace(token,'0',1),True)
                with self.assertRaises(ValueError):lane.check(fixture+add_lane('TW660 door paving',['DC37',8]),True)
                start+=fixture
            if area=='weks15':
                import wekslarska15 as w15
                def add15(key,value):
                    return key+' '+json.dumps(value)+'\n'
                fixture='TW_ARCH_SLOPES {"DC37":24}\nTW_ARCH_SLOPES {"DC38":4}\n'
                steps=[]
                for i,(entry,heights) in w15.DOORS.items():
                    samples=[[y,'road',0.,'town/Lot_DC37'] for y in heights]
                    fixture+=add15('TW660 access path',['DC37',*entry,-.307,-.952,samples])
                    a,b=w15.ENDS[i]
                    step=(b-a)/8
                    steps.append([i,[[a+j*step,a+(j+1)*step,.026] for j in range(8)]])
                    points=[[a+(4+2*j*(1-.62/w15.WIDTHS[i]))*step-entry[2]+entry[3]*.5,1.,0,[]] for j in range(-2,3)]
                    fixture+=add15('TW660 door paving',['DC37',1,i,['road'],points])
                fixture+=add15('TW_W15',[w15.BAYS,w15.LABELS,steps])
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,(a,b) in zip(w15.COUNTS,w15.STOPS)]
                fixture+=add15('TW_W15_FOOT',tracks)
                for token in ('TW_W15_FOOT','6.403513','4.129819','16.374','1.858','3.772202','0.026','town/Lot_DC37',
                              '5.153245','-84.961601','TW660 door paving','"DC37":24','PAZURKI','0.445','5.112333'):
                    with self.assertRaises(ValueError,msg=token):w15.check(fixture.replace(token,'0',1),True)
                start+=fixture
            if area=='zak14':
                import zakatna14 as z14
                def add14(key,value):
                    return key+' '+json.dumps(value)+'\n'
                fixture='TW_ARCH_SLOPES {"DC38":4}\nTW_ARCH_SLOPES {"DC39":9}\n'
                for bay in z14.BAYS:
                    fixture+=add14('TW660 bay',['DC38',0,*bay])
                samples=[[y,'road',0.,'town/Lot_DC38'] for y in z14.HEIGHTS]
                fixture+=add14('TW660 access path',['DC38',*z14.ENTRY,.296,.955,samples])
                fixture+=add14('TW660 door paving',['DC38',0,1,['road'],[[0.,1.,0,[]]]*5])
                fixture+=add14('TW_Z14',z14.FIT)
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,(a,b) in zip(z14.COUNTS,z14.STOPS)]
                fixture+=add14('TW_Z14_FOOT',tracks)
                for token in ('TW_Z14_FOOT','6.705424','9.446','1.091','2.192','5.545299','2.481153','town/Lot_DC38',
                              '5.449681','-70.159981','TW660 door paving','"DC39":9','0.279645','5.430592'):
                    with self.assertRaises(ValueError,msg=token):z14.check(fixture.replace(token,'0',1),True)
                start+=fixture
            if area=='weks13':
                import wekslarska13 as w13
                def add13(key,value):
                    return key+' '+json.dumps(value)+'\n'
                fixture='TW_ARCH_SLOPES {"DC38":4}\n'
                for i,(entry,heights) in w13.DOORS.items():
                    samples=[[y,'road',0.,'town/Lot_DC38'] for y in heights]
                    fixture+=add13('TW660 access path',['DC38',*entry,-.287,-.958,samples])
                    fixture+=add13('TW660 door paving',['DC38',2,i,['road'],[[0.,1.,0,[]]]*5])
                fixture+=add13('TW_W13_FIT',[[0.,.0165]]*4)
                fixture+=add13('TW_W13',[w13.BAYS,w13.LABELS])
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,(a,b) in zip(w13.COUNTS,w13.STOPS)]
                fixture+=add13('TW_W13_FOOT',tracks)
                for token in ('TW_W13_FOOT','0.0165','6.398965','3.68','1.632','5.206566','1.996356','town/Lot_DC38',
                              '5.501909','-82.177307','TW660 door paving','"DC38":4','Mon imag','0.393','8.13','5.442064'):
                    with self.assertRaises(ValueError,msg=token):w13.check(fixture.replace(token,'0',1),True)
                for side in [['DC38',1],['DC38',3],['DC37',2]]:
                    with self.assertRaises(ValueError):w13.check(fixture+add13('TW660 bay',side),True)
                start+=fixture
            if area=='weks11':
                import wekslarska11 as w11
                def add11(key,value):
                    return key+' '+json.dumps(value)+'\n'
                fixture='TW_ARCH_SLOPES {"DC39":9}\n'
                samples=[[y,'road',0.,'town/Lot_DC39'] for y in w11.HEIGHTS]
                fixture+=add11('TW660 access path',['DC39',*w11.ENTRY,-.283,-.959,samples])
                fixture+=add11('TW660 door paving',['DC39',2,1,['road'],[[0.,1.,0,[]]]*5])
                fixture+=add11('TW_W11_FIT',[[[2,.03,.028]]*2+[[7,.0255,.031]]*8,13.0185,13.3155])
                fixture+=add11('TW_W11',[w11.BAYS,w11.LABELS])
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,(a,b) in zip(w11.COUNTS,w11.STOPS)]
                fixture+=add11('TW_W11_FOOT',tracks)
                for token in ('TW_W11_FOOT','0.0255','13.0185','13.3155','3.64','1.581','1.927','5.510077','2.30942','town/Lot_DC39',
                              '5.56746','-80.768478','TW660 door paving','"DC39":9','RESPECT','0.305','8.47','5.532043'):
                    with self.assertRaises(ValueError,msg=token):w11.check(fixture.replace(token,'0',1),True)
                for side in [['DC39',8],['DC38',3],['DC39',7,0,1,True]]:
                    with self.assertRaises(ValueError):w11.check(fixture+add11('TW660 bay',side),True)
                start+=fixture
            if area in ('weks9','weks9return'):
                import wekslarska9 as w9
                def add9(key,value):
                    return key+' '+json.dumps(value)+'\n'
                fixture='TW_ARCH_SLOPES {"D9A4":22}\n'
                for i,(entry,heights) in w9.DOORS.items():
                    samples=[[y,'road',0.,'town/Lot_D9A4'] for y in heights]
                    fixture+=add9('TW660 access path',['D9A4',*entry,-.284,-.959,samples])
                    fixture+=add9('TW660 door paving',['D9A4',2,i,['road'],[[0.,1.,0,[]]]*5])
                fixture+=add9('TW_W9_CLEAR',[.0975,.0201,0.])
                fixture+=add9('TW_W9_REAR',w9.REAR)
                bays=[[0,0,3.107,7.4115,1.415,1.925,False],[0,1,6.016,7.02356,1.168,2.70087,True],
                      [0,2,8.615,7.4115,1.415,1.925,False]]
                bays+=[[0,3,.934,6.887526,1.177,2.550949,True],[0,4,10.969,6.943433,1.177,2.439135,True]]
                bays+=[[1,i,x,11.102,1.069,1.951,False] for i,x in enumerate(w9.AXES[1])]
                fixture+=add9('TW_W9',[bays,w9.LABELS])
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,(a,b) in zip(w9.COUNTS,w9.STOPS)]
                fixture+=add9('TW_W9_FOOT',tracks)
                for token in ('TW_W9_FOOT','6.016','11.02','1.951','5.585773','2.70087','town/Lot_D9A4',
                              '5.64945','-78.58265','TW660 door paving','"D9A4":22','PIZZA','0.367','"11"','"9"','10.969','5.60409','1.863','5.536002','0.0975','0.0201','TW_W9_CLEAR'):
                    with self.assertRaises(ValueError,msg=token):w9.check(fixture.replace(token,'0',1),True)
                with self.assertRaises(ValueError):w9.check(fixture+add9('TW660 bay',['D9A4',8]),True)
                start+=fixture
            if area in ('weks4','weks46','bibi'):
                import wekslarska4 as w4
                fixture='TW_ARCH_SLOPES {"DCF5":30}\n'
                def add4(key,value):
                    return key+' '+json.dumps(value)+'\n'
                doors=[]
                for (s,i),(x,b,y,h) in w4.DOORS.items():
                    doors.append([s,i,x,b,y,h])
                    paths=[[y-h*.5-delta,'road',0,'town/Lot_DCF5'] for delta in w4.DROP[s,i]]
                    fixture+=add4('TW660 access path',['DCF5',x,b,y,h,0,1,paths])
                    fixture+=add4('TW660 door paving',['DCF5',s,i,['road'],[[0,1,0,[]]]*5])
                bays=[]
                for (s,k),row in w4.AXES.items():
                    for i,x in enumerate(row):
                        door=not k and (s,i) in w4.DOORS
                        y,h=(11.5 if k else 7.3),2.1
                        if door:y,h=w4.DOORS[s,i][2:]
                        w=w4.ARCHES[i-1][2]*2 if door and s==0 else 1.3
                        if s==2 and k==0 and i in (0,1):y,w,h=w4.GRILLES[i]
                        bays.append([s,k,i,x,y,w,h,door])
                fixture+=add4('TW_W4',[bays,doors,w4.ARCHES])
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,(a,b) in zip(w4.COUNTS,w4.STOPS)]
                fixture+=add4('TW_W4_FOOT',tracks)
                for token in ('TW_W4_FOOT','7.8145','2.714634','4.739','332.776886','5.45464','1.383','14.555','town/Lot_DCF5','5.15659',
                              '337.37735','TW660 door paving','"DCF5":30','11.574'):
                    with self.assertRaises(ValueError,msg=token):w4.check(fixture.replace(token,'0',1),True)
                start+=fixture.split('\n',1)[1] if area in ('weks46','bibi') else fixture
            if area in ('weks6','weks46','weksyard','bibi'):
                import wekslarska6 as w6
                fixture='TW_ARCH_SLOPES {"DCF4":31}\n'
                def add6(key,value):
                    return key+' '+json.dumps(value)+'\n'
                doors=[]
                for (s,i),(x,b,y,h) in w6.DOORS.items():
                    doors.append([s,i,x,b,y,h])
                    paths=[]
                    for j,delta in enumerate(w6.DROP[s,i]):
                        node='town/W6Stairs'+str(s) if (s,i) in w6.STAIRS and (j==0 or s==5) else 'road'
                        paths.append([y-h*.5-delta,node,0,'town/Lot_DCF4'])
                    fixture+=add6('TW660 access path',['DCF4',x,b,y,h,0,1,paths])
                    node='town/W6Landing'+str(s) if (s,i) in w6.STAIRS else 'road'
                    fixture+=add6('TW660 door paving',['DCF4',s,i,[node],[[0,1,0,[]]]*5])
                bays=[]
                for s,row in w6.AXES.items():
                    for i,x in enumerate(row):
                        for k in range(2):
                            if (s,k,i)==(5,1,0):continue
                            door=k==0 and (s,i) in w6.DOORS
                            y=w6.UPPER[s] if k else 6.93
                            h=2.1
                            if door:y,h=w6.DOORS[s,i][2:]
                            bays.append([s,k,i,x,y,1.3,h,door])
                for (s,k,i),params in w6.COURT.items():
                    bays.append([s,k,i,*params,(s,k,i)==(11,0,0)])
                fixture+=add6('TW_W6_YARD',[w6.VAULT,w6.BINS])
                fixture+=add6('TW_W6_BIN',w6.BIN_HITS)
                fixture+=add6('TW_W6_EDGE',w6.EDGE)
                fixture+=add6('TW_W6_RAIL',w6.RAIL)
                fixture+=add6('TW_W6',[bays,doors,w6.TREADS])
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,(a,b) in zip(w6.COUNTS,w6.STOPS)]
                fixture+=add6('TW_W6_FOOT',tracks)
                for token in ('TW_W6_FOOT','W6Bin4','2.447','W6Edge3','354.483','4.82653','7.682','5.20408','2.651','355.81638','11.169','4.79392','19.472','town/Lot_DCF4','5.5149',
                              'W6Stairs5','W6Landing3','1.097','TW660 door paving','"DCF4":31','354.38025'):
                    with self.assertRaises(ValueError,msg=token):w6.check(fixture.replace(token,'0',1),True)
                if area in ('weks46','bibi'):
                    fixture=fixture.replace('"DCF4":31','"DCF4":31,"DCF5":30')
                    fixture+=add6('TW660 bay',['DCF4',3])+add6('TW660 bay',['DCF5',0])
                    for old,new in (('"DCF5":30','"DCF5":29'),('"DCF5", 0','"DCF5", 1'),('"DCF4", 3','"DCF4", 2')):
                        with self.assertRaises(ValueError):w6.joint(fixture.replace(old,new),True)
                start+=fixture
            if area=='tickets':
                import pilznenska3 as bp3
                fixture='TW_ARCH_SLOPES {"DC94":5}\n'
                def add3(key,value):
                    return key+' '+json.dumps(value)+'\n'
                doors=[]
                for (s,i),(x,b,y,h) in bp3.DOORS.items():
                    doors.append([s,i,x,b,y,h])
                    paths=[]
                    for j,delta in enumerate(bp3.DROP[s,i]):
                        node='town/BP3Stair'+str(i) if s==2 and (j==0 or i==0) else 'road'
                        paths.append([y-h*.5-delta,node,0,'town/Lot_DC94'])
                    fixture+=add3('TW660 access path',['DC94',x,b,y,h,0,1,paths])
                    node='town/BP3Landing'+str(i) if s==2 else 'road'
                    fixture+=add3('TW660 door paving',['DC94',s,i,[node],[[0,1,0,[]]]*5])
                bays=[]
                for s,row in bp3.AXES.items():
                    for i,x in enumerate(row):
                        for k in range(3):
                            door=k==0 and (s,i) in bp3.DOORS
                            y=[5.336,8.897,12.048][k] if s==2 else 4.582+3.702*k
                            h=2.1
                            if door:y,h=bp3.DOORS[s,i][2:]
                            bays.append([s,k,i,x,y,1.3,h,door])
                fixture+=add3('TW_BP3',[bays,doors,bp3.TREADS])
                fixture+=add3('TW_BP3_RAIL',[.766,.766])
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,(a,b) in zip(bp3.COUNTS,bp3.STOPS)]
                fixture+=add3('TW_BP3_FOOT',tracks)
                for token in ('TW_BP3_FOOT','12.048','3.53956','5.386','town/Lot_DC94','3.2341',
                              'BP3Stair0','BP3Landing2','0.766','TW660 door paving','"DC94":5','394.60156'):
                    with self.assertRaises(ValueError,msg=token):bp3.check(fixture.replace(token,'0',1),True)
                start+=fixture
            if area=='bp5':
                import pilznenska5 as bp
                fixture='TW_ARCH_SLOPES {"E094":41}\n'
                def add5(key,value):
                    return key+' '+json.dumps(value)+'\n'
                doors=[]
                for (s,i),(x,b,y,h) in bp.DOORS.items():
                    doors.append([s,i,x,b,y,h])
                    paths=[[y-h*.5,'road',0,'town/Lot_E094']]*3
                    fixture+=add5('TW660 access path',['E094',x,b,y,h,0,1,paths])
                    fixture+=add5('TW660 door paving',['E094',s,i,['road'],[[0,1,0,[]]]*5])
                bays=[]
                for s,row in bp.AXES.items():
                    for i,x in enumerate(row):
                        for k in range(3):
                            if s==1 and k==0:x1=[2.783,6.263,9.411,12.971][i]
                            else:x1=x
                            door=k==0 and (s,i) in bp.DOORS
                            y=[4.5,8.492,12.027][k] if s in (0,1,22,23) else 4.639+3.713*k
                            h=2.1
                            if door:y,h=bp.DOORS[s,i][2:]
                            bays.append([s,k,i,x1,y,1.3,h,door])
                fixture+=add5('TW_BP5',[bays,doors])
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,(a,b) in zip(bp.COUNTS,bp.STOPS)]
                fixture+=add5('TW_BP5_FOOT',tracks)
                for token in ('TW_BP5_FOOT','12.971','8.492','5.257','town/Lot_E094','3.2317',
                              '2.516','TW660 door paving','"E094":41','402.10196','4.639'):
                    with self.assertRaises(ValueError,msg=token):bp.check(fixture.replace(token,'0',1),True)
                start+=fixture
            if area=='hotel':
                import zakatna19 as hotel
                fixture='TW_ARCH_SLOPES {"E6DF":6}\n'
                def add19(key,value):
                    return key+' '+json.dumps(value)+'\n'
                x,y,b,h=hotel.DOOR
                paths=[[y-h*.5,'road',0,'town/Lot_E6DF']]*3
                fixture+=add19('TW660 access path',['E6DF',x,b,y,h,0,1,paths])
                fixture+=add19('TW660 door paving',['E6DF',3,4,['road'],[[0,1,0,[]]]*5])
                bays=[[3,0,4,5.389,y,1.39,h,True]]
                for k,v in enumerate([5.055,9.418,13.211]):
                    for i,t in enumerate(hotel.WEST):
                        bays.append([3,k,i,t,v,1.1,1.8,False])
                    for i in range(2):
                        t=([3.05484,4.80684] if k==2 else [2.10684,5.75484])[i]
                        bays.append([4,k,i,t,[4.96,9.218,12.832][k],1.1,1.8,False])
                        if k<2:bays.append([0,k,i,[4.471,6.199][i],[5.031,9.257][k],1.1,1.8,False])
                pots=[[.438+1.515*j,v] for j,v in enumerate(hotel.GROUND)]
                fixture+=add19('TW_HOTEL',[bays,hotel.DOOR,pots])
                fixture+=add19('TW_HOTEL_WALK',[[a+(b-a)*j/(n-1) for j in range(n)] for n,a,b in hotel.STOPS])
                fixture+=add19('TW_HOTEL_ACCESS',[.968,[0,0,0]])
                for token in ('TW_HOTEL_WALK','3.05484','5.389','9.418','town/Lot_E6DF','3.49744',
                              '3.571','TW660 door paving','"E6DF":6','0.968','386.55844'):
                    with self.assertRaises(ValueError,msg=token):hotel.check(fixture.replace(token,'0',1),True)
                start+=fixture
            if area=='gate17':
                import zydowska17 as z
                fixture='TW_ARCH_SLOPES {"DCF7":20}\n'
                fixture+='TW_Z17_CORNER Lot_DCF3\n'
                def add17(key,value):
                    return key+' '+json.dumps(value)+'\n'
                bays=[]
                doors=[]
                for (s,i),(x,b,lo,hi) in z.DOORS.items():
                    y=(lo+hi)*.5
                    doors.append([s,i,x,b,y,hi-lo])
                    bays.append([s,0,i,z.LOWER[i] if s<6 else 1.7539,y,2.228 if s==6 else 1.124,hi-lo,True])
                    paths=[[lo,'road',0,'town/Lot_DCF7']]*3
                    fixture+=add17('TW660 access path',['DCF7',x,b,y,hi-lo,0,1,paths])
                    fixture+=add17('TW660 door paving',['DCF7',s,i,['road'],[[0,1,0,[]]]*5])
                for i,s in enumerate([2,2,3,3,3,4,4]):
                    for k in range(3):
                        if k or (s,i) not in z.DOORS:
                            bays.append([s,k,i,(z.UPPER if k else z.LOWER)[i],[6.1,9.395,12.837][k],1.1,1.8,False])
                bays.append([6,1,0,1.7539,11.526,1.197,2.284,False])
                bays.extend([s,k,i,i+1,6+k*2.7,.969,1.589,False] for s in (10,12) for k in range(4) for i in range(2))
                fixture+=add17('TW_Z17',[bays,doors,[[1.117,15.743],[8.202,15.721]]])
                tracks=[[a+(b-a)*j/(n-1) for j in range(n)] for n,a,b in z.ROUTES]
                fixture+=add17('TW_Z17_FOOT',tracks)
                for token in ('TW_Z17_CORNER','Lot_DCF3','TW_Z17_FOOT','15.721','9.395','3.952','2.228','town/Lot_DCF7','10.711',
                              '4.66481','TW660 door paving','"DCF7":20'):
                    with self.assertRaises(ValueError,msg=token):z.check(fixture.replace(token,'0',1),True)
                start+=fixture
            if area=='heritage':
                import zydowska8 as z8
                fixture='TW_ARCH_SLOPES {"E08D":16}\n'
                def add8(key,value):
                    return key+' '+json.dumps(value)+'\n'
                bays=[]
                doors=[]
                for (s,k),xs in z8.AXES.items():
                    for i,x in enumerate(xs):
                        entry=k==0 and (s,i) in z8.DOORS
                        if not entry:
                            bays.append([s,k,i,x,10,1,1.8,False])
                            continue
                        a,b,lo,hi=z8.DOORS[s,i]
                        y=(lo+hi)*.5
                        bays.append([s,k,i,x,y,1,hi-lo,True])
                        doors.append([s,i,a,b,y,hi-lo])
                        road='town/RybnyTerrace' if s==1 else 'town/road'
                        paths=[[lo,road,.001,'town/Lot_E08D']]*3
                        if (s,i)==(9,2):
                            paths=[[lo-.147*j,'town/Z8Step'+str(j),0,'town/Lot_E08D'] for j in range(3)]
                        fixture+=add8('TW660 access path',['E08D',a,b,y,hi-lo,0,1,paths])
                        fixture+=add8('TW660 door paving',['E08D',s,i,[road],[[0,1,0,[]]]*5])
                fixture+=add8('TW_Z8',[bays,doors,[[0,.369,6.37085],[1,.733,6.22385]]])
                panels=[[i,(i+.5)*13.641/7,6.162,7.261] for i in range(7)]
                fixture+=add8('TW_TERRACE8',[panels,7.329,6.489,19.772,1.472,.354,.162])
                def segment(a,b,n):
                    return [a+(b-a)*i/n for i in range(n)]
                tracks=[segment(a,5.334,18)+segment(5.334,b,10)+[b] if n==29 else segment(a,b,n-1)+[b]
                        for n,a,b in z8.TRACKS]
                fixture+=add8('TW_Z8_FOOT',tracks)
                for token in ('TW_Z8_FOOT','5.334','7.261','19.772','1.586','town/Lot_E08D','town/Z8Step1',
                              '6.22385','TW660 door paving','"E08D":16','4.657'):
                    with self.assertRaises(ValueError,msg=token):z8.check(fixture.replace(token,'0',1),True)
                start+=fixture
            if area in ('gable12','lanepair'):
                import zydowska12 as z12
                holes=[]
                for i,x in enumerate(z12.WEST):
                    side=2 if i<2 else 4
                    for k in range(4):
                        if (i,k)==(5,0):continue
                        y=[7.216,11.602,13.498,15.192][k] if i==3 else 6.1+k*3.
                        holes.append([side,i,k,x-(0 if i<2 else 5.240016),y,1.1,1.5,k==0 and i!=3,False])
                for i in range(2):holes.append([4,4+i,4,9.861+i*2.507,17.274,.936,1.582,False,False])
                for i,x in enumerate(z12.FRONT):
                    for k in range(4):
                        holes.append([5,i,k,x,6.188+k*3.,1.1,1.5,k==0 and i!=1,k==0 and i==1])
                for i in range(3):
                    for k in (1,2):holes.append([11,i,k,.991+i*1.613,8.5+k*3.,1.1,1.5,False,False])
                paths=[[4.886,"road",.0001,"town/Lot_E08F"]]*3
                fixture='TW660 access path '+json.dumps(["E08F",339.9769,-149.54552,6.188,2.604,.117,.993,paths])+'\n'
                fixture+='TW660 door paving '+json.dumps(["E08F",5,1,["road"],[[0,1,0,[]]]*5])+'\n'
                fixture+='TW_Z12 '+json.dumps([holes,[339.9769,6.188,-149.54552]])+'\n'
                fixture+='TW_Z12_FOOT '+json.dumps([[4.754]*n for n in z12.COUNTS])+'\n'
                fixture+='TW_ARCH_SLOPES {"E08F":27}\n'
                for token in ('7.216','1.409','4.754','TW_Z12_FOOT','town/Lot_E08F','TW660 door paving','"E08F":27'):
                    with self.assertRaises(ValueError,msg=token):z12.check(fixture.replace(token,'0',1),True)
                start+=fixture
            if area in ('inn','innroof','lanepair'):
                import zydowska16 as z
                import skwer
                west=[[6,0,2.211,8.574,1.091,1.943],[6,1,2.211,12.048,1.117,1.893],[6,2,2.211,14.525,.411,.719]]
                start+='TW_INN_WEST '+json.dumps([west,35.361585])+'\n'
                start+='TW_INN_PATH '+json.dumps([[4.061]*149]*3)+'\n'
                for bad in ['TW_INN_PATH','35.361585','2.211','4.061']:
                    with self.assertRaises(ValueError,msg=bad):skwer.check(start.replace(bad,'0',1))
                with self.assertRaises(ValueError):skwer.check(start+'TW660 door paving ["E090",6,1,[],[]]\n')
                bays=[[i,x,8.688,10.758,1.239,False] for i,x in enumerate(z.AXES)]
                doors=[]
                checks=[]
                for i,x in enumerate(z.GATES):
                    top=[6.537,7.739][i]
                    y=3.78
                    px,pz=355.66+.994397*x,-150.33-.105709*x
                    doors.append([px,pz,y])
                    bays.append([i,x,y,top,[1.282,2.586][i],True])
                    checks.extend([[x,off,.0001] for off in [-.394,0.,.394]])
                    paths=[[y,"road",.0001,"town/Lot_E090"]]*3
                    start+='TW660 access path '+json.dumps(["E090",px,pz,(y+top)/2,top-y,.106,.994,paths])+'\n'
                    start+='TW660 door paving '+json.dumps(["E090",7,i,["road"],[[0,1,0,[]]]*5])+'\n'
                start+='TW_16 '+json.dumps([bays,doors])+'\n'
                start+='TW_16_LANES '+json.dumps([[[3.731]*52]*2,checks])+'\n'
                start+='TW_ARCH_SLOPES {"E090":36}\n'
                for token in ('1.863','1.731','0.394','TW_16_LANES','3.731','TW660 door paving','"E090":36','1.239','town/Lot_E090'):
                    with self.assertRaises(ValueError,msg=token):z.check(start.replace(token,'0'),True)
            if 'DD16' in lots:
                import florence as f
                start+='TW_ARCH_SLOPES {"DD16":67,"E091":6}\n'
                if 'E092' in lots:
                    start+='TW_22_JOIN '+json.dumps([[0]*7,[[2.0715,3.5],[7.4615,5.496],[12.82,3.453]]])+'\n'
                doors=[]
                bays=[[key,edge,1,i,x,9.,1.,1.7,False] for (key,edge),axes in f.AXES.items() for i,x in enumerate(axes)]
                for key,edge,x,z in f.DOORS:
                    doors.append([key,edge,x,z,3.27])
                    bays.append([key,edge,0,0,1.3,4.67,1.,2.8,True])
                    paths=[[3.27,"road",.0001,"town/Lot_"+key]]*3
                    start+='TW660 access path '+json.dumps([key,x,z,4.67,2.8,.97,-.23,paths])+'\n'
                    start+='TW660 door paving '+json.dumps([key,edge,0,["road"],[[0,1,0,[]]]*5])+'\n'
                bays.extend([['E091',0,0,i,2.+i,5.,1.,1.6,False] for i in range(10)])
                start+='TW_FLORENCE '+json.dumps([bays,doors,f.ARC])+'\n'
                start+='TW_ARCH_WALK '+json.dumps([[[3.164]*75]*3,[4.11,4.12,4.13]])+'\n'
                for token in ('0.557','2.497','TW_ARCH_WALK','3.164','4.12','371.271','TW660 door paving','67'):
                    with self.assertRaises(ValueError,msg=token):f.check(start.replace(token,'0',1),area)
                with self.assertRaises(ValueError):f.check(start+'TW660 bay ["E092",3]\n',area)
            if 'DCF6' in lots:
                import zydowska19 as z
                bays=[[level,i,x,y,1.177,1.963,False] for level,y in [(1,9.244),(2,12.417)] for i,x in enumerate(z.UPPER)]
                steps=[]
                tracks=[]
                for i,x in enumerate(z.DOORS):
                    count=z.STEPS[i]
                    top=3.78+.139*count
                    steps.append([i,x,1.47,count,3.78,top])
                    bays.append([0,i,x,top+1.3,1.17,2.6,True])
                    tracks.extend([[i,offset,[3.78+.139*k for k in range(count+1)]] for offset in [-.364,0.,.364]])
                    hits=[[.0,1.,0,[]]]*5
                    path=[[top,"road",.0001,"town/Lot_DCF6"]]*3
                    start+='TW660 access path '+json.dumps(["DCF6",369.05-.235377*x,-130.38-.971904*x,top+1.3,2.6,.97,-.23,path])+'\n'
                    start+='TW660 door paving '+json.dumps(["DCF6",7,i,["road"],hits])+'\n'
                bays.extend([[0,3,3.444,5.5,2.158,2.7,False],[0,4,8.959,5.388,.773,.834,False]])
                start+='TW_Z19 '+json.dumps([bays,steps])+'\n'
                start+='TW_Z19_TRACES '+json.dumps([tracks,[3.77]*78])+'\n'
                for token in ('0.364','11.771','3.444','1.747','TW_Z19_TRACES','3.77','TW660 door paving','town/Lot_DCF6'):
                    with self.assertRaises(ValueError,msg=token):z.check(start.replace(token,'0',1))
            if 'DCF3' in lots:
                import kreta10 as k
                mark=len(start)
                steps=[[s,i,k.AXES[s][i],4.,4.+.149*n,n] for (s,i),n in k.STEPS.items()]
                bays=[]
                for s,xs in enumerate(k.AXES):
                    for i,x in enumerate(xs):
                        count=k.STEPS.get((s,i))
                        bays.append([s,0,i,bool(count),x,(4.+.149*count+7.319)*.5 if count else 6.036])
                        bays.append([s,1,i,False,x,10.386])
                samples=[[s,i,[4.+.149*j for j in range(n+1)],0.] for (s,i),n in k.STEPS.items()]
                start+='TW_K10 '+json.dumps([bays,steps,k.VENTS])+'\n'
                start+='TW_K10_ACCESS '+json.dumps(samples)+'\n'
                lanes=[[s,i,t,path] for s,i,path,_ in samples for t in (-.39,0.,.39)]
                start+='TW_K10_LANES '+json.dumps(lanes)+'\n'
                west=[]
                for s,levels in k.WEST_AXES.items():
                    for level,xs in enumerate(levels):
                        for i,x in enumerate(xs):
                            kind=k.WEST_TYPES[s][level][i]
                            small=s==8 and i>=2
                            y=10.13 if level else (6.773 if small else 6.561)
                            w,h=(.761,.911) if small else (.965,1.912)
                            if kind=='door':y,w,h=6.18746,1.287,2.75108
                            if level==2:y,w,h=13.043,(.849 if kind=='niche' else .323),.454
                            west.append([s,level,i,x,y,w,h,kind])
                start+='TW_K10_PIPE [0.0301,0.0271]\n'
                start+='TW_K10_WEST '+json.dumps(west)+'\n'
                for s,level,i,x,z in [(7,0,1,351.04617,-122.74781),(7,1,0,350.86261,-124.16497),
                        (7,1,1,351.08548,-122.44434),(7,1,2,351.30615,-120.74058),
                        (8,1,0,352.81381,-118.32152),(8,1,1,354.34576,-116.85172)]:
                    dims=[10.13,.965,1.912] if level else [6.18746,1.287,2.75108]
                    start+='TW660 bay '+json.dumps(['DCF3',s,level,i,not level,x,z,*dims])+'\n'
                paving=['DCF3',7,1,['road'],[[0.,1.,0,[]]]*5]
                start+='TW660 door paving '+json.dumps(paving)+'\n'
                path=['DCF3',351.04617,-122.74781,6.18746,2.75108,-.992,.128,[[4.81,'road',0.,'town/Lot_DCF3']]*3]
                start+='TW660 access path '+json.dumps(path)+'\n'
                for extra in ['TW660 door paving '+json.dumps(['DCF3',8,2,*paving[3:]]),
                              'TW660 bay '+json.dumps(['DCF3',8,0,2,True,359.,-112.,6.,1.5,2.5])]:
                    with self.assertRaises(ValueError):k.check(start+extra+'\n')
                for token in ('TW_K10_WEST','0.0301','0.0271','2.785','niche','-122.74781','4.81'):
                    with self.assertRaises(ValueError):k.check(start[mark:].replace(token,'999'))
                for bad in [lanes[:-1],lanes+lanes[:1],[[0,0,-.39,[4.,4.31,4.298]]]+lanes[1:]]:
                    with self.assertRaises(ValueError):k.check(start.replace(json.dumps(lanes),json.dumps(bad)))
                for token in ('10.386','14.206','2.464','11.891','4.149','8.071','12.866','true'):
                    with self.assertRaises(ValueError):k.check(start[mark:].replace(token,'0',1))
            if area in ('z22','garden','bp4join'):
                import ogrod22 as g
                start+='TW_22_LEGACY [[22,42],40]\n'
                start+='TW_22_GARDEN [376.6882,-128.36815,3,1.339,21.414,64344,270]\n'
                bays=[[x,3.45,3.189 if x==9.382 else 0] for x in [1.149,2.994,5.541,7.442,9.382,11.921,13.719]]
                start+='TW_22_FACADE '+json.dumps([bays,[[2.0715,3.5],[7.4615,5.496],[12.82,3.453]]])+'\n'
                start+='TW_22_ACCESS '+json.dumps([g.RAYS,[3.49]*130,'GardenMaple',['OpenLeaf','GardenBench']])+'\n'
                for token in ('22,42','376.6882','1.339','21.414','64344','3.501','5.496','9.382','3.189','GardenMaple','OpenLeaf','GardenBench','3.49, 3.49'):
                    with self.assertRaises(ValueError):g.check(start.replace(token,'0',1),local=True)
                for bad in (start+start,start.replace('3.49, 3.49','3.49',1),start.replace('3.49','3.55',1)):
                    with self.assertRaises(ValueError):g.check(bad)
            if area in ('bp4','bp4join','bp4west','garden'):
                import pilznenska4 as bp
                start+='TW_BP4_SHELL '+json.dumps([bp.RING,14.32,18.15,29,3.0745,17.546,60,957])+'\n'
                start+='TW_BP4_ACCESS '+json.dumps([[[x,3.082,0] for x in [.46,.85,1.22]],bp.FENCE,[[2.4]*13,[3.2]*132,[2.32]*28,[2.53]*46]])+'\n'
                for token in ('0.46','0.58','17.546','14.32','1.22','3.082','2.4, 2.4','3.2, 3.2'):
                    with self.assertRaises(ValueError):bp.check(start.replace(token,'0',1))
            if area in ('shop47','roof47'):
                import shop47 as sw
                start+='TW_47_SHOP '+json.dumps([sw.WIDTH,3.,5.098,6.,sw.OPENINGS])+'\n'
                start+='TW_47_STEPS '+json.dumps([[n,j,.147*j,0.] for n in (3,1) for j in range(n+1)])+'\n'
            if area=='roof47':
                start+='TW_47_TILE_COUNT 8\nTW_47_SOUTH [16.1349,13.7841,18.6541,13.6541,9]\n'
                start+='TW_47_EAVES [2,13.53,5.12,[0.538,0.538,0.538,0.538]]\n'
            head=start+f'TW_SPOT geometry only {len(views)}'
            self.assertEqual(spot660.check_log(head,area,False),[])
            if area.startswith('mos'):
                with self.assertRaises(ValueError):
                    spot660.check_log(head.replace('TW_MOS physical','omitted'),area,False)
            if 'TW_MOS approach' in head:
                for value in ('0.2 true','0.01 false','nan true'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace('0.01 true',value),area,False)
            if area in ('moslife','mos03'):
                for token in ('80 80','1 200','motion'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'missing'),area,False)
            if area in ('mos15','mosrow'):
                with self.assertRaises(ValueError):
                    spot660.check_log(head.replace('128 128 8.81','128 128 9.55'),area,False)
            if area in ('mos30','mos30group'):
                for token in ('62 1','profile 42','2178','0.01713','0.02938','584','0.11783','198','0.000003','8 566','3 546','4 947','0.00112'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mosw2','mosw2group'):
                for token in ['E0FE','0.05355','2.28123','4200','0.08864','0.000336','0.000340','1809','0.02205']:
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mosw1','mosw1group'):
                for token in ['D870','77 154','0.1672','0.17832','22 2.1925','0.000818','852','0.01817','0.05123','325','0.18062','316','0.05859']:
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mos47','mos47group'):
                for token in ['DF11','308','176','0.134','0.184','3840','0.07012','1525','landing47 16','0.000842','160 160','0.18706','0.18686']:
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mos45','mos45group'):
                for token in ['DF12','231','132','0.09506','0.182','3840','0.0145','landing45 13','0.000842','1334','0.18547','0.15979']:
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mos43','mos43group'):
                for token in ['DF13','425','0.04999','85 2.17','11898','0.04987','0.05409','2839','0.00208','2350','2352','0.00064']:
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mos41','mos41group'):
                for token in ['DF14','120 0.0','45 0.0911','0.157','77','3480','0.04311','0.02938','970','968','0.03469']:
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mospu30','mospu30group'):
                for token in ['180 3','255','0.03353','2.03052','0.00465','723','3357','0.04112','1419','0.00256','786','0.00499']:
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mospu31','mospu31group'):
                for token in ['DE7A 69','5064','0.04403','4.31205','485','55 0.03551','0.01632','1054','1056','0.00467','360 360','147 1.871','0.02367','445','0.00087']:
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mos86','mos86group'):
                samples=['E86B felt','1746','0.11454','0.03971','582','562','560','0.00467']
                if area=='mos86group':
                    samples+=['196','332','330','0.00393','358','0.00115']
                for token in samples:
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mos36','mos36group'):
                for token in ('DEBD 2','DEBC 1','DA70 0','DEBE 1','3852','0.039072','0.04249','984','2.36817','108','0.119907','1569','1568','0.126792','530','2.0063','1.9196','826','824','0.00393'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mos35','mos35group'):
                for token in ('DF42 14 1','1899','0.01838','0.04838','63 0.146','risers35 70 93 return','495','494','373','368','0.03474'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mos34','mos34group'):
                for token in ('160 2','4228','0.07946','0.01535','0.168','162','3.22543',' 27\n','2679','2677','0.17285','800 800'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mos33','mos33group'):
                for token in ('wall33 148','5 535','0.006614','DF41 3 1','14 1','4235','0.04214','0.017846','30 0.11308','8 668','669','0.00189','360 360'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mos32','mos32group'):
                for token in ('71 1','2057','1173','0.0922','3.5178','30 3.423','3.5156','32 15','0.160376','5 395','4 775','0.00454','400 400'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area=='mos32group':
                with self.assertRaises(ValueError):
                    spot660.check_log(head.replace('E191foot 33','E191foot 20'),area,False)
            if area in ('mos31b','mos31bgroup'):
                for token in ('26 1','24 49','106 7','8733 15','201.172','201.176','0.044598','0.073231','7 938','0.004666','420 420'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mos31','mos31group'):
                for token in ('15 2','13 1','rails31 6','0.0731','2541','0.10231','0.10109','185','9 869','10 1600','0.16381','0.15837','580 580'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mos29','mos29group'):
                for token in ('16 1','15 7','0.03599','4235','0.1088','7 743','5 883','0.0027','0 811','1 811','3244'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mos120','mos120group'):
                for token in ('33 999','0.10312','0.03435','400 1600'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mos120group','mos28','mos28group'):
                for token in ('170 0.16691','65 2','back28 12','972','0.1074','455','0.00001','0.10979','5 431','5 424','8 738','3 180','0.15526'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mos27','mos27group'):
                for token in ('44 2','1332','0.057','1815','0.077','1239','0.091','1562','0.083','5 267','3 739','5 349','0.165','2240'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mos26','mos26group'):
                for token in ('23 1','0 0','497','0.03685','0.0463','1458','gates26 6','3 130','5 938','0.177','1528'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area=='mos25':
                for token in ('26 1','630','0.083','3 184','5 575','4 422','0.006'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mos24','mos24group'):
                for token in ('0.020','0.186','763','0.0014','42 1','profile 15','852','0.056','0.016','0.010','0.167'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area=='mos23':
                for token in ('46 4','visits23 4','descent23 128','0.046','0.042','profile 3 15','walk23 Wing','0.012','0.165'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'nan'),area,False)
            if area in ('mos21','mos23'):
                for token in ('112 4','40 20 20','6 720 2880'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'0'),area,False)
            if area=='mosortho':
                for a,b in [('154 2.018','154 1.82'),('560 0.157','560 0.281'),('6 1055','6 799')]:
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(a,b),area,False)
                with self.assertRaises(ValueError):
                    spot660.check_log(head.replace('gap22 17 17','gap22 17 16'),area,False)
            if area in ('mos22','mosortho'):
                for a,b in [('22 4 60 468','22 4 59 468'),('walk22 Rent','walk22 Gate'),
                            ('0.016 0.054','0.088 0.054'),('0.176','0.192'),('DF7C 22 4','DF7C 22 3')]:
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(a,b),area,False)
            if area in ('mos20','mosgardens','mosortho'):
                if area=='mosgardens':
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace('wall650_999','wall650_000'),area,False)
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace('41 36','40 36'),area,False)
                for a,b in [('202.62,0.04','202.62,0.49'),('203.32,0','203.22,0'),('42 0.049','42 0.34'),('1215 0.168','1215 0.208'),('101 93','101 90'),('2 15','2 14'),
                            ('walk20 11.1','walk20 7.51'),('DF7D 27 2','DF7D 27 1')]:
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(a,b),area,False)
            if area in ('mos18','moscorner','mosgardens'):
                for a,b in [('wall18 5 3','wall18 0 3'),('140 0.06','140 0.888'),('697 0.139','697 0.734'),('5 82','4 82'),('61 4','61 3'),
                            ('walk18 16.625','walk18 9.786'),('0.18 12','0.24 12')]:
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(a,b),area,False)
            if area in ('mos17','mosrow'):
                for line in ['rail17 81','court17 48 16 3']:
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(line,line+'0'),area,False)
            if area=='mosrow':
                with self.assertRaises(ValueError):
                    spot660.check_log(head.replace('20 64 2.83','20 64 2.2'),area,False)
            if area in ('mos13','mosbend'):
                with self.assertRaises(ValueError):
                    spot660.check_log(head.replace('dormer_glass 5','dormer_glass 4'),area,False)
                for label in ('256 256 4 5 26.45','256 256 5 5 27.1'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace('256 256 5 5 26.45',label),area,False)
            if area=='mos14':
                with self.assertRaises(ValueError):
                    spot660.check_log(head.replace('clinic 256 256','clinic 192 192'),area,False)
                with self.assertRaises(ValueError):
                    spot660.check_log(head.replace('ridge 23.25','ridge 23.86'),area,False)
            if area=='mos112':
                with self.assertRaises(ValueError):
                    spot660.check_log(head.replace('yard 54 36','yard 53 36'),area,False)
            if area=='mosrail':
                with self.assertRaises(ValueError):
                    spot660.check_log(head.replace('clearance 28','clearance 27'),area,False)
            if area in ('moscross','mosreverse'):
                for bad in ('2 2 1 1.6','1 2 2 1.6','2 2 2 1.49'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace('2 2 2 1.6',bad),area,False)
                start=start.replace('2 2 2 1.6','2 2 0 1.6')
                for bad in ('1620 0 152 1.5 true true','1620 1 152 0.3 true true','1620 1 152 1.5 true false'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace('1620 1 152 1.5 true true',bad),area,False)
                start=start.replace('1620 1 152 1.5 true true','405 0 121 1.6 true false')
            if area=='roof47':
                for token in ('COUNT 8','18.6541','0.538','TW_47_SOUTH'):
                    with self.assertRaises(ValueError):
                        spot660.check_log(head.replace(token,'0',1),area,False)
            log=start+''.join(f'TW_SPOT shot {name} {300+i}\n' for i,name in enumerate(views))
            log+=f'TW_SPOT preview only {len(views)}'
            self.assertEqual(len(spot660.check_log(log,area,True)),len(views))
            if area in ('zyd7','zyd5'):
                with self.assertRaisesRegex(ValueError,'shelter texture'):
                    spot660.check_log(log.replace('TW_DD17_SNOW','missing'),area,True)
            for bad in [log+'\nTW_BOOT ready_ms=78420', log+'\nSCRIPT ERROR: bad',
                        log.replace(json.dumps(lots),json.dumps(lots[1:])),
                        log.replace('begin '+area,'begin wrong'), log+'\n'+log.splitlines()[-1],
                        log.replace(views[0]+' 300','wrong 300'),head]:
                with self.assertRaises(ValueError):spot660.check_log(bad,area,True)
            with self.assertRaises(ValueError):spot660.check_log(log,area,False)

    def test_verified_local_evidence(self):
        from PIL import Image,ImageDraw
        with tempfile.TemporaryDirectory() as tmp,patch.object(spot660,'check_package'):
            d=Path(tmp)
            (d/'isolation.json').write_text(json.dumps(dict(preview=True,exit=0,foreground_samples=10,
                 secondary_verified=True,no_activate=True,hidden_samples=1,game_focused=False,seconds=1)))
            start='TW_SPOT begin dd15 100\nTW_SPOT built ["DD15"] 200\n'
            head=d/'headless-dd15.log'
            head.write_text(start+'TW_SPOT geometry only 2')
            (d/'probe.json').write_text(json.dumps(dict(area='dd15',log=spot660.digest(head))))
            (d/'preview-dd15.log').write_text(start+'TW_SPOT shot DD15-end 300\nTW_SPOT shot DD15-chamfer 330\nTW_SPOT preview only 2')
            folder=d/'spot-dd15'
            folder.mkdir()
            im=Image.new('RGB',(1280,720))
            for x,name in enumerate(['end','chamfer']):
                ImageDraw.Draw(im).rectangle((0,0,320+200*x,720),'white')
                im.save(folder/f'DD15-{name}.jpg')
            self.assertTrue(spot660.verify(d,'dd15')['local_only'])
            im.save(folder/'DD15-end.jpg')
            with self.assertRaisesRegex(ValueError,'duplicate'):spot660.verify(d,'dd15')
            head.write_text('TW_BOOT')
            with self.assertRaisesRegex(ValueError,'headless'):spot660.verify(d,'dd15')
            (d/'isolation.json').write_text('{}')
            with self.assertRaisesRegex(ValueError,'window'):spot660.verify(d,'dd15')
