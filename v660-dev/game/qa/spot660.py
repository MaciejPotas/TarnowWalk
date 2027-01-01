"""Prepare a private local-scene test package. Never used by the game release."""
import argparse
import json
import re
import hashlib
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

GAME=Path(__file__).resolve().parents[1]
WORK=GAME.parent/'qa'/'spot'

def prepare(dst):
    dst=Path(dst).resolve()
    if dst.parent!=WORK.resolve() or dst.name.startswith('W660C'):
        raise ValueError('Expected a new local preview folder')
    dst.mkdir(parents=True,exist_ok=False)
    # Use the normal builder, with a different bootstrap in a disposable source tree.
    # No settings, logs, or changes to the playable game are carried into this copy.
    with tempfile.TemporaryDirectory(prefix='spot660-') as tmp:
        tmp=Path(tmp)
        for sub in ('k63','citylife','v660'):
            shutil.copytree(GAME/sub,tmp/sub)
        (tmp/'qa').mkdir()
        for name in ('build660.py','DIAGNOSTYKA.txt','Diagnostyka.cmd','qa/diag_geometry.cjs','qa/engine660.py','qa/render_queue660.py','qa/preview660.py','qa/diag_metrics.cjs'):
            shutil.copyfile(GAME/name,tmp/name)
        shutil.copyfile(GAME/'qa/spot660.gd',tmp/'v660/boot.gd')
        subprocess.run([sys.executable,'-B',str(tmp/'build660.py'),str(GAME.parent/'base'),str(dst)],check=True)

        source=fingerprint(tmp)
        if source!=fingerprint(GAME):
            raise ValueError('source changed while preparing')
        (dst/'spot.json').write_text(json.dumps(identity(dst,source)),'utf8')

def scopes():
    gd=(GAME/'qa/spot660.gd').read_text('utf8')
    data=json.loads(gd.split('const SCOPES=',1)[1].split('\nvar scene',1)[0])
    for key,(lots,_,views) in data.items():
        if not lots or not views or len(set(lots))!=len(lots) or len(set(views))!=len(views):
            raise ValueError('invalid scope '+key)
    return data

# Door-centre registration, collision face and the three approach heights.
# Catalogue values are rounded to the nearest millimetre. The common
# survey separately checks for missing support on the other entries.
STREET_DOORS={
    'mosgroup':{
        'D7D7':(-286.294,15.916,-7.772,3.228,-.235,.972),
        'E0D3':(-279.069,42.138,-7.593,2.710,-.164,-.986),
        'D6AD':(-309.872,12.951,-8.351,4.324,.067,.998)},
    'mosstar':{
        'D7F4':(-343.420,53.164,-9.712,3.126,-.973,.233),
        'DF80':(-363.427,39.763,-10.709,2.367,-.326,-.945),
        'DB29':(-383.040,31.878,-11.396,2.316,.333,.943)},
    'mosrail':{'osm-906074649':(-1827.978,-241.201,-14.706,2.050,.118,-.993)},
    'baysow':{'D7D4_shop':(-227.214,37.251,-5.3345,1.919,-.37,.929),
              'D7D4':(-213.439,30.083,-4.375,3.51,.975,-.222)},
    'bay4':{'E4BF':(-190.387,64.862,-3.7865,3.327,.428,-.904)},
    'bay6':{'E0D4':(-218.102,52.323,-4.920,2.176,.371,-.929)},
    'bay8':{'D760':(-224.557,50.480,-4.277,3.168,.366,-.931)}}


STREET_DOORS['baylas']={**STREET_DOORS['baysow'],
    'D7D3':(-215.708,19.982,-5.446,2.08,.979,-.204)}
STREET_DOORS['baytower']={**STREET_DOORS['bay4'],**STREET_DOORS['bay6'],
    'E4BE_Sajbazar':(-187.759,90.402,-4.3405,2.181,.518,.856),
    'E4BE_hall':(-183.638,87.851,-3.7495,3.237,.518,.856),
    'E4BE':(-175.486,81.869,-3.5645,3.097,.932,.364)}
STREET_DOORS['bay68']={**STREET_DOORS['bay6'],**STREET_DOORS['bay8']}


STREET_DOORS['bay468']={**STREET_DOORS['bay4'],**STREET_DOORS['bay68']}


def street_entries(log,area):
    if __package__:
        from . import entry_checks
    else:
        import entry_checks
    entry_checks.check(log,[] if area else None)
    pending=STREET_DOORS[area].copy() if area else {k:v for block in STREET_DOORS.values() for k,v in block.items()}
    for line in log.splitlines():
        if not line.startswith('TW660 access path '):continue
        key,x,z,y,h,nx,nz,scans=json.loads(line.removeprefix('TW660 access path '))
        if key=='D7D4' and nx<0:key='D7D4_shop'
        if key=='E4BE' and nx<.7:key='E4BE_Sajbazar' if x< -185 else 'E4BE_hall'
        if key not in pending:continue
        if not all(abs(u-v)<.004 for u,v in zip((x,z,y,h,nx,nz),pending[key])):continue
        for i,(g,support,miss,wall) in enumerate(scans):
            if (g is None or not support or miss is None or not 0<=miss<.002
                    or not wall.endswith('/MOS_Entry_'+key)):
                raise ValueError('wrong entrance contact '+key)
            offset=(-.186,-.351,-.364)[i] if key=='D760' else 0.
            limit=.015 if key=='D760' else .12
            if not abs(g-(y-h*.5)-offset)<limit:raise ValueError('wrong sill or step '+key)
        del pending[key]
    if pending:raise ValueError('missing registered door centres '+str(list(pending)))


def check_log(log,area,preview):
    if area in STREET_DOORS:street_entries(log,area)
    lots,_,ids=scopes()[area]
    if re.search(r'ERROR:|TW_BOOT|TW_START|TW660 sectors loaded|QA FAIL',log):
        raise ValueError('engine error or full game launched')
    if area=='baylas':
        steps=re.findall(r'^TW_MOS las profile 316 172 (.+)$',log,re.M)
        if (len(steps)!=1 or log.count('TW_MOS roofD7D3 8 10')!=1 or
                log.count('TW_MOS las visible 24')!=1 or
                log.count('TW_MOS las entries 6')!=1 or log.count('TW_MOS las approach ')!=6):
            raise ValueError('incomplete Łasuch frontage')
        values=json.loads(steps[0])
        if len(values)!=3 or not all(abs(v-y)<.004 for v,y in zip(values,(.073,.081,.088))):
            raise ValueError('unexpected height at Łasuch')
        for action in ('collisions','replacement'):
            parts=re.findall(r'^TW_MOS las '+action+r' (.+)$',log,re.M)
            if len(parts)!=1 or json.loads(parts[0])!={'wall650_600':2}:
                raise ValueError('legacy facade at Łasuch')
    if area=='baytower':
        profile=re.findall(r'^TW_MOS tower profile 848 424 (.+)$',log,re.M)
        if (len(profile)!=1 or log.count('TW_MOS roofE4BE 33 31')!=1 or
                log.count('TW_MOS tower hall 48 turns 144 clear 52 paving 11')!=1 or
                log.count('TW_MOS tower entries 9')!=1 or log.count('TW_MOS tower approach ')!=9):
            raise ValueError('incomplete tower approaches or roof survey')
        steps=json.loads(profile[0])
        if len(steps)!=9 or not all(abs(v-y)<.005 for v,y in zip(steps,(.094,.09,.087,.078,.074,.071,.064,.061,.059))):
            raise ValueError('unexpected height at Krakowska 13')
        cuts=re.findall(r'^TW_MOS tower collisions (.+)$',log,re.M)
        if len(cuts)!=1 or json.loads(cuts[0])!={'wall650_499':9,'wall650_498':1,'lime650_498':733,'lime650_499':1091}:
            raise ValueError('legacy tower collisions')
        parts=re.findall(r'^TW_MOS tower replacement (.+)$',log,re.M)
        if len(parts)!=1 or json.loads(parts[0])!={**json.loads(cuts[0]),'metal650_498':812,
                'metal650_499':942,'oak650_498':1924,'oak650_499':3200,'render650_498':7469,
                'render650_499':12028,'roof650_3':1258,'rooms650_498':52,'rooms650_499':116}:
            raise ValueError('legacy tower meshes')
    if area in ('baysow','baylas'):
        row=re.findall(r'^TW_MOS parking 8 805 289 ([0-9.]+)$',log,re.M)
        if (len(row)!=1 or not 0<float(row[0])<.127 or
                (area=='baylas' and log.count('TW_MOS parked row 4 16 141')!=1)):
            raise ValueError('Sowinskiego parking geometry or fleet')
        if area=='baylas':
            run=re.findall(r'^TW_MOS van 1160 ([0-9.]+) 0 0 ([0-9.]+)$',log,re.M)
            if len(run)!=1 or abs(float(run[0][0])-29.)>=.012 or not 0<float(run[0][1])<.081:
                raise ValueError('Sowinskiego van travel or camber')
        profile=re.findall(r'^TW_MOS sow profile 549 366 (.+)$',log,re.M)
        if (len(profile)!=1 or log.count('TW_MOS roofD7D4 17 17')!=1 or
                log.count('TW_MOS sow entries 9')!=1 or log.count('TW_MOS sow approach ')!=9 or
                log.count('TW_MOS Sowinskiego grade 2870')!=1 or
                log.count('TW_MOS sow turns 64')!=1 or log.count('TW_MOS sow setback 70')!=1):
            raise ValueError('incomplete corner, roof or approach at Sowińskiego')
        steps=json.loads(profile[0])
        if len(steps)!=6 or not all(abs(v-y)<.005 for v,y in zip(steps,(.08,.075,.069,.067,.076,.085))):
            raise ValueError('unexpected height at Sowińskiego')
        for action in ('collisions','replacement'):
            parts=re.findall(r'^TW_MOS sow '+action+r' (.+)$',log,re.M)
            if len(parts)!=1 or json.loads(parts[0])!={'wall650_599':3,'wall650_600':5}:
                raise ValueError('legacy walls at Sowińskiego')
    if area in ('bay4','bay468'):
        profile=re.findall(r'^TW_MOS four profile 455 182 (.+)$',log,re.M)
        if log.count('TW_MOS four entries 6')!=1 or log.count('TW_MOS four approach ')!=6:
            raise ValueError('incomplete school or canopy approach')
        if len(profile)!=1 or log.count('TW_MOS roof4 17 18')!=1:
            raise ValueError('incomplete Mościckiego 4 walk, wall or roof')
        steps=json.loads(profile[0])
        if len(steps)!=6 or not all(abs(v-y)<.005 for v,y in zip(steps,(.069,.073,.077,.073,.077,.081))):
            raise ValueError('unexpected height at number four')
        cuts=re.findall(r'^TW_MOS four collisions (.+)$',log,re.M)
        if len(cuts)!=1 or json.loads(cuts[0])!={'brick650_499':12,'lime650_499':282,'m4patina650_3':562,'wall650_499':4}:
            raise ValueError('unexpected legacy collisions at number four')
        tiles=re.findall(r'^TW_MOS four replacement (.+)$',log,re.M)
        if len(tiles)!=1 or json.loads(tiles[0])!={**json.loads(cuts[0]),
                'metal650_499':828,'oak650_499':1914,'render650_499':12518,'rooms650_499':48}:
            raise ValueError('unexpected frontage or return at number four')
    if area in ('bay6','bay68','bay468'):
        profile=re.findall(r'^TW_MOS six profile 360 180 21 (.+)$',log,re.M)
        if (len(profile)!=1 or log.count('TW_MOS roof6 19 20')!=1 or
                log.count('TW_MOS six projections 12')!=1):
            raise ValueError('incomplete Mościckiego 6 gate or roof')
        cuts=re.findall(r'^TW_MOS six collisions (.+)$',log,re.M)
        if len(cuts)!=1 or json.loads(cuts[0])!={'lime650_499':30,'lime650_599':82,
                                                'wall650_499':1,'wall650_599':1}:
            raise ValueError('retired storefront collision did not match the mesh')
        steps=json.loads(profile[0])
        heights=(.072,.077,.081,.056,.060,.063,.068,.072,.076)
        if len(steps)!=9 or not all(abs(v-y)<.005 for v,y in zip(steps,heights)):
            raise ValueError('unexpected height at number six')
        tiles=re.findall(r'^TW_MOS six replacement (.+)$',log,re.M)
        if len(tiles)!=1 or json.loads(tiles[0])!={
                'foliage650_3':1044,'lime650_499':30,'lime650_599':82,'metal650_599':588,
                'oak650_499':456,'oak650_599':707,'render650_499':680,'render650_599':2002,
                'rooms650_499':8,'rooms650_599':14,'wall650_499':1,'wall650_599':1}:
            raise ValueError('unexpected shop frontage triangles')
    if area in ('bay8','bay68','bay468'):
        evidence=re.findall(r'^TW_MOS eight 580 290 9 ([0-9.]+)$',log,re.M)
        if (len(evidence)!=1 or abs(float(evidence[0])-6.151)>.005 or
                log.count('TW_MOS gable 10')!=1 or log.count('TW_MOS rear8 24')!=1):
            raise ValueError('incomplete Mościckiego 8 wall or access test')
        if log.count('TW_MOS eight entries 3')!=1 or log.count('TW_MOS eight approach ')!=3:
            raise ValueError('incomplete stair trial')
        topo=re.findall(r'^TW660 D760 datum (.*)$',log,re.M)
        if len(topo)!=1:raise ValueError('missing survey for number eight')
        grade,lift,corners,parts=json.loads(topo[0])
        if (abs(grade+6.603)>.003 or abs(lift-2.083)>.003 or corners!=31 or
                parts!={'roof650_3':[14,0],'wall650_599':[20,20],
                        'wall650_600':[4,4],'wall650_699':[11,11]}):
            raise ValueError('unexpected original mesh at number eight')
    if area in ('bay25','bay8','bay6','bay68','bay4','bay468','baysow','baylas','baytower'):
        hits=re.findall(r'^TW_MOS bay supports 644 (\[.*\]) (-?[0-9.]+) ([0-9.]+)$',log,re.M)
        if len(hits)!=1 or log.count('TW_MOS bay 105 ')!=1 or log.count('TW_MOS bay edges 352 362')!=1:
            raise ValueError('incomplete Sowinskiego parking survey')
        levels,tilt,step=hits[0]
        heights=json.loads(levels)
        expected=(-6.418,-6.435,-6.476,-6.493)
        if (len(heights)!=4 or not all(abs(y-ref)<.012 for y,ref in zip(heights,expected))
                or abs(float(tilt))>.03 or not .1<float(step)<.19):
            raise ValueError('wheel contact or pavement step')
    if area.startswith('mos'):
        samples=[row for row in log.splitlines() if row.startswith('TW_MOS physical')]
        expected={'mos2a':5,'mosstar':5,'mos16':5,'moscorner':5,'mosfork':120,'moswest':71,'mosjoin':17,'moslife':17,'mos03':2,'moscross':4,'mosreverse':4,'mosrail':3,'mosblock':5,'mos7':4,'mos9':4,'mos10':3,'mos12':5,'mos15':1,'mosrow':1,'mos17':3,'mos18':1,'mos20':2,'mosgardens':1,'mos22':5,'mosortho':5,'mos21':2,'mos23':5,'mos24':6,'mos24group':6,'mos25':4,'mos120':6,'mos120group':6,'mos28':6,'mos28group':6,'mos31b':6,'mos31bgroup':6,'mos32':4,'mos32group':4,'mosw2':5,'mosw2group':5,'mosw1':5,'mosw1group':5,'mos47':7,'mos47group':7,'mos45':7,'mos45group':7,'mos43':6,'mos43group':6,'mos41':5,'mos41group':5,'mospu30':5,'mospu30group':5,'mospu31':7,'mospu31group':7,'mos86':3,'mos86group':3,'mos36':5,'mos36group':5,'mos35':7,'mos35group':7,'mos34':6,'mos34group':6,'mos33':4,'mos33group':4,'mos31':6,'mos31group':6,'mos30':5,'mos30group':5,'mos29':6,'mos29group':6,'mos27':4,'mos27group':4,'mos26':6,'mos26group':6,'mosbend':5,'mos13':5,'mos14':6,'mos112':4,'mosgroup':4}
        if samples!=['TW_MOS physical '+str(expected[area])]:
            raise ValueError('incomplete street samples')
        if area in ('mos2a','mosstar'):
            grade=re.findall(r'^TW_MOS wing 192 192 (-[0-9.]+)$',log,re.M)
            profile=re.findall(r'^TW_MOS section ([0-9.]+) ([0-9.]+) ([0-9.]+)$',log,re.M)
            if len(profile)!=1 or any(abs(float(y)-ref)>.06 for y,ref in zip(profile[0],(20.28,22.36,22.90))):
                raise ValueError('incomplete E013 roof')
            if len(grade)!=1 or abs(float(grade[0])+12.36)>.06 or log.count('TW_MOS attic2a 4')!=1:
                raise ValueError('incomplete E013 frontage')
        if area in ('mos16','moscorner'):
            step=re.findall(r'^TW_MOS arc 48 ([0-9.]+)$',log,re.M)
            if len(step)!=1 or not .09<float(step[0])<.19:
                raise ValueError('missing DF80 arc or invalid doorstep')
            ridge=re.findall(r'^TW_MOS corner 256 256 ([0-9.]+)$',log,re.M)
            if len(ridge)!=1 or abs(float(ridge[0])-14.42)>.025 or log.count('TW_MOS DF80 lights 10')!=1:
                raise ValueError('incomplete corner house')
        if area=='moscorner' and re.findall(r'^TW_MOS party (.*)$',log,re.M)!=['32 64']:
            raise ValueError('incomplete DF80 party wall')
        if area=='mosfork' and re.findall(r'^TW_MOS refuge (.*)$',log,re.M)!=['384 200']:
            raise ValueError('incomplete island or turn clearance')
        if area=='moswest' and re.findall(r'^TW_MOS footways (.*)$',log,re.M)!=['270']:
            raise ValueError('incomplete crossing clearance')
        if area in ('mos12','mosgroup','mos112') and re.findall(r'^TW_MOS kana (.*)$',log,re.M)!=['7 80 true']:
            raise ValueError('incomplete KANA evidence')
        if area in ('mos12','mosgroup','mos112'):
            profile=re.findall(r'^TW_MOS plinth 40 ([0-9.]+) ([0-9.]+)$',log,re.M)
            if len(profile)!=2 or not all(.19<float(low)<float(high)<.56 for low,high in profile):
                raise ValueError('check KANA stonework against the paving')
            landing=re.findall(r'^TW_MOS rear 15 ([0-9.]+) ',log,re.M)
            if re.findall(r'^TW_MOS access (.*)$',log,re.M)!=['160'] or len(landing)!=1 or float(landing[0])>.16:
                raise ValueError('incomplete rear approach')
        if area in ('mos15','mosrow'):
            ridge=re.findall(r'^TW_MOS shutters 128 128 ([0-9.]+)$',log,re.M)
            if len(ridge)!=1 or not abs(float(ridge[0])-8.81)<.09:
                raise ValueError('incomplete no. 15 evidence')
            gap=re.findall(r'^TW_MOS gap 20 64 ([0-9.]+)$',log,re.M)
            if area=='mosrow' and (len(gap)!=1 or not 2.7<float(gap[0])<3.):
                raise ValueError('incomplete driveway')
        if area in ('mos13','mosbend'):
            if re.findall(r'^TW_MOS dormer_glass (.*)$',log,re.M)!=['5']:
                raise ValueError('missing dormer panes')
            height=re.findall(r'^TW_MOS tower 256 256 5 5 ([0-9.]+)$',log,re.M)
            if len(height)!=1 or not abs(float(height[0])-26.45)<.08:
                raise ValueError('incomplete corner evidence')
        if area=='mos14':
            ridge=re.findall(r'^TW_MOS ridge ([0-9.]+)$',log,re.M)
            if len(ridge)!=1 or abs(float(ridge[0])-23.25)>.07:
                raise ValueError('invalid D7F4 ridge')
        if area=='mos14' and re.findall(r'^TW_MOS clinic (.*)$',log,re.M)!=['256 256']:
            raise ValueError('incomplete clinic evidence')
        if area=='mos112':
            slope=re.findall(r'^TW_MOS crossfall 9 ([0-9.]+)$',log,re.M)
            if len(slope)!=1 or float(slope[0])>.032:raise ValueError('bad crossfall')
        if area=='mos112' and re.findall(r'^TW_MOS screen (.*)$',log,re.M)!=['2 96']:
            raise ValueError('incomplete enclosure evidence')
        if area=='mos112' and re.findall(r'^TW_MOS yard (.*)$',log,re.M)!=['54 36']:
            raise ValueError('incomplete yard evidence')
        if area=='mosrail' and re.findall(r'^TW_MOS hut_clearance (.*)$',log,re.M)!=['28']:
            raise ValueError('incomplete hut clearance')
        if area in ('moscross','mosreverse'):
            yields=re.findall(r'^TW_MOS yielding (.*)$',log,re.M)
            count='0' if preview else '2'
            hit=re.fullmatch(r'2 2 '+count+r' ([0-9.]+)',yields[0]) if len(yields)==1 else None
            if not hit or float(hit[1])<1.50:
                raise ValueError('missing lane evidence')
            lines=re.findall(r'^TW_MOS crossing (\d+) (\d+) (\d+) ([0-9.]+) (true|false) (true|false)$',log,re.M)
            if len(lines)!=1:
                raise ValueError('crossing evidence')
            frames,done,brakes,gap,stop,resume=lines[0]
            if (int(frames)!=(405 if preview else 1620) or not int(brakes) or float(gap)<.35 or
                    stop!='true' or (not preview and (not int(done) or resume!='true'))):
                raise ValueError('failed yield')
        if area in ('moslife','mos03'):
            key='T44' if area=='mos03' else '4958532749'
            if re.findall(r'^TW_MOS shelter_paths (.*)$',log,re.M)!=[key+' 80 80']:
                raise ValueError('incomplete shelter routes')
            if re.findall(r'^TW_MOS shelter_users (.*)$',log,re.M)!=['1 200']:
                raise ValueError('missing passenger or footway conflict')
            motion=re.findall(r'^TW_MOS motion (\d+) ([0-9.]+) ([0-9.]+)$',log,re.M)
            if len(motion)!=1 or int(motion[0][0])<3 or float(motion[0][1])<.7 or float(motion[0][2])<2:
                raise ValueError('incomplete motion test')
        if area=='mosortho':
            route=re.findall(r'^TW_MOS route22 ([26]) (\d+) ([0-9.]+)$',log,re.M)
            paving=re.findall(r'^TW_MOS pavement22 560 ([0-9.]+)$',log,re.M)
            canopy=re.findall(r'^TW_MOS shed22 154 ([0-9.]+)$',log,re.M)
            if ([r[0] for r in route]!=['2','6'] or any(not 0<=float(r[2])<.19 for r in route)
                    or int(route[0][1])<48 or int(route[1][1])<1000
                    or len(paving)!=1 or not 0<=float(paving[0])<.18
                    or len(canopy)!=1 or not 1.91<float(canopy[0])<2.25):
                raise ValueError('DF7C corner walk incomplete')
        if area=='mosortho' and re.findall(r'^TW_MOS gap22 (.*)$',log,re.M)!=['17 17']:
            raise ValueError('DF7D/D67A boundary')
        if area in ('mos30','mos30group'):
            offsets=re.findall(r'^TW_MOS grade30 2178 (\S+) (\S+) ',log,re.M)
            slope=re.findall(r'^TW_MOS seam30 584 (\S+) ',log,re.M)
            slabs=re.findall(r'^TW_MOS slab30 198 (\S+)$',log,re.M)
            travel=re.findall(r'^TW_MOS walk30 (\d+) (\d+) (\S+)$',log,re.M)
            if (len(offsets)!=1 or not 0<=float(offsets[0][0])<.071 or not 0<=float(offsets[0][1])<.12 or
                len(slope)!=1 or not 0<=float(slope[0])<.12 or
                len(slabs)!=1 or not 0<=float(slabs[0])<.003 or
                any(log.splitlines().count('TW_MOS '+line)!=1 for line in ('D74B 62 1','D74B profile 42')) or
                [r[0] for r in travel]!=['8','3','4'] or
                any(not (int(steps)>=minimum and 0<=float(peak)<.19)
                    for (_,steps,peak),minimum in zip(travel,(551,532,924)))):
                raise ValueError('D74B street elevations or recessed entrance')
        if area in ('mosw2','mosw2group'):
            entry=re.findall(r'^TW_MOS entryW2 154 (\S+) 72 (\S+)$',log,re.M)
            slope=re.findall(r'^TW_MOS gradeW2 4200 (\S+)$',log,re.M)
            if (log.splitlines().count('TW_MOS E0FE 18 2')!=1 or len(entry)!=1 or
                not 0<float(entry[0][0])<.075 or not 2.26<float(entry[0][1])<2.31 or
                len(slope)!=1 or not 0<float(slope[0])<.109):
                raise ValueError('Wilsona 2 doors, locker, canopy or grade')
            contacts=re.findall(r'^TW_MOS landing872 (\d+) (\S+)$',log,re.M)
            trips=re.findall(r'^TW_MOS walk872 13 (\d+) (\S+)$',log,re.M)
            if ([int(i) for i,_ in contacts]!=[6,12,6] or any(not abs(float(d))<.012 for _,d in contacts)
                or len(trips)!=2 or any(int(n)<1750 or not 0<=float(d)<.19 for n,d in trips)):
                raise ValueError('Wilsona 2 sill contact')
        if area in ('mosw1','mosw1group'):
            entry=re.findall(r'^TW_MOS entryW1 77 154 (\S+) (\S+) 22 (\S+)$',log,re.M)
            contact=re.findall(r'^TW_MOS landing871 4 (\S+)$',log,re.M)
            if (log.splitlines().count('TW_MOS D870 22 1')!=1 or len(entry)!=1 or
                not .145<float(entry[0][0])<.17 or not .17<float(entry[0][1])<.19 or
                not 2.14<float(entry[0][2])<2.24 or len(contact)!=1 or not abs(float(contact[0]))<.012):
                raise ValueError('Wilsona 1 treads, landing or canopy')
            grade=re.findall(r'^TW_MOS gradeW1 852 (\S+) (\S+)$',log,re.M)
            if (len(grade)!=1 or not 0<=float(grade[0][0])<.05 or not 0<=float(grade[0][1])<.09):
                raise ValueError('Wilsona 1 garden or approach')
            trips=re.findall(r'^TW_MOS walk871 5 (\d+) (\S+)$',log,re.M)
            if len(trips)!=2 or any(int(n)<300 or not 0<=float(d)<.19 for n,d in trips):
                raise ValueError('Wilsona 1 stairs')
        if area in ('mos47','mos47group'):
            entry=re.findall(r'^TW_MOS entry47 308 176 (\S+) (\S+)$',log,re.M)
            grade=re.findall(r'^TW_MOS grade47 3840 (\S+)$',log,re.M)
            if (log.splitlines().count('TW_MOS DF11 13 4')!=1 or len(entry)!=1 or
                not .11<float(entry[0][0])<.15 or not .16<float(entry[0][1])<.19 or
                len(grade)!=1 or not 0<=float(grade[0])<.092):
                raise ValueError('Moscickiego 47 treads, doors or grade')
            contacts=re.findall(r'^TW_MOS landing47 (\d+) (\S+)$',log,re.M)
            if ([i for i,_ in contacts]!=['2','5','8','16','8','11','14'] or
                any(not abs(float(err))<.012 for _,err in contacts) or
                log.splitlines().count('TW_MOS van47 160 160')!=1):
                raise ValueError('Moscickiego 47 upper treads or driveway')
            trips=re.findall(r'^TW_MOS walk47 17 (\d+) (\S+)$',log,re.M)
            if len(trips)!=2 or any(int(n)<1500 or not 0<=float(d)<.19 for n,d in trips):
                raise ValueError('Moscickiego 47 street, driveway and back door')
        if area in ('mos45','mos45group'):
            entry=re.findall(r'^TW_MOS entry45 231 132 (\S+) (\S+)$',log,re.M)
            grade=re.findall(r'^TW_MOS grade45 3840 (\S+)$',log,re.M)
            if (log.splitlines().count('TW_MOS DF12 3 3')!=1 or len(entry)!=1 or
                not .08<float(entry[0][0])<.12 or not .16<float(entry[0][1])<.19 or
                len(grade)!=1 or not 0<=float(grade[0])<.04):
                raise ValueError('Moscickiego 45 treads, doors or grade')
            contacts=re.findall(r'^TW_MOS landing45 (\d+) (\S+)$',log,re.M)
            if ([i for i,_ in contacts]!=['2','5','13','8','11'] or
                any(not abs(float(err))<.012 for _,err in contacts)):
                raise ValueError('Moscickiego 45 top landings')
            trips=re.findall(r'^TW_MOS walk45 14 (\d+) (\S+)$',log,re.M)
            if len(trips)!=2 or any(int(n)<1300 or not 0<=float(d)<.19 for n,d in trips):
                raise ValueError('Moscickiego 45 street, shed and back door')
        if area in ('mos43','mos43group'):
            entry=re.findall(r'^TW_MOS entry43 425 (\S+) 85 (\S+)$',log,re.M)
            grade=re.findall(r'^TW_MOS grade43 11898 (\S+) (\S+)$',log,re.M)
            if (log.splitlines().count('TW_MOS DF13 320 5')!=1 or len(entry)!=1 or
                not 0<=float(entry[0][0])<.071 or not 2.1<float(entry[0][1])<2.22 or
                len(grade)!=1 or not 0<=float(grade[0][0])<.12 or not 0<=float(grade[0][1])<.079):
                raise ValueError('Moscickiego 43 canopies, doors or grade')
            for path,minimum in [('431 17',2800),('432 4',2320)]:
                trips=re.findall(r'^TW_MOS walk'+path+r' (\d+) (\S+)$',log,re.M)
                if len(trips)!=2 or any(int(n)<minimum or not 0<=float(d)<.19 for n,d in trips):
                    raise ValueError('Moscickiego 43 walk '+path)
        if area in ('mos41','mos41group'):
            entry=re.findall(r'^TW_MOS entry41 45 (\S+) (\S+) 77$',log,re.M)
            wall=re.findall(r'^TW_MOS grade41 3480 (\S+) (\S+)$',log,re.M)
            trips=re.findall(r'^TW_MOS walk41 7 (\d+) (\S+)$',log,re.M)
            if (log.splitlines().count('TW_MOS DF14 8 1')!=1 or log.splitlines().count('TW_MOS seam41 120 0.0')!=1 or
                len(entry)!=1 or not .064<float(entry[0][0])<float(entry[0][1])<.18 or
                len(wall)!=1 or not 0<=float(wall[0][0])<.13 or not 0<=float(wall[0][1])<.091 or
                len(trips)!=2 or any(int(n)<940 or not 0<=float(d)<.19 for n,d in trips)):
                raise ValueError('Moscickiego 41 seam, grade, entrance or walk')
        if area in ('mospu30','mospu30group'):
            entry=re.findall(r'^TW_MOS doorsDC 255 (\S+) 51 (\S+) (\S+)$',log,re.M)
            wall=re.findall(r'^TW_MOS wallsDC 723 3357 (\S+)$',log,re.M)
            if (log.splitlines().count('TW_MOS DC0E 180 3')!=1 or len(entry)!=1 or
                not 0<=float(entry[0][0])<.071 or not 2.01<float(entry[0][1])<2.1 or
                not 0<=float(entry[0][2])<.046 or len(wall)!=1 or not 0<=float(wall[0])<.13):
                raise ValueError('Pulaskiego 30 thresholds, canopy height, walls or terrain')
            for path,minimum in [('730 11',1400),('734 7',771)]:
                trips=re.findall(r'^TW_MOS walk'+path+r' (\d+) (\S+)$',log,re.M)
                if len(trips)!=2 or any(int(n)<minimum or not 0<=float(d)<.19 for n,d in trips):
                    raise ValueError('Pulaskiego 30 walk '+path)
        if area in ('mospu31','mospu31group'):
            ground=re.findall(r'^TW_MOS gradeP 5064 (\S+) (\S+) (\d+)$',log,re.M)
            entry=re.findall(r'^TW_MOS portalP 55 (\S+) (\S+)$',log,re.M)
            trip=re.findall(r'^TW_MOS walk731 8 (\d+) (\S+)$',log,re.M)
            yard=re.findall(r'^TW_MOS yardP 147 (\S+) (\S+) (\S+) (\S+)$',log,re.M)
            back=re.findall(r'^TW_MOS walk732 8 (\d+) (\S+)$',log,re.M)
            if (log.splitlines().count('TW_MOS driveP 360 360')!=1 or len(yard)!=1 or
                not all(1.81<float(z)<2.35 for z in yard[0][:3]) or not 0<=float(yard[0][3])<.08 or
                len(back)!=2 or any(int(n)<420 or not 0<=float(d)<.19 for n,d in back)):
                raise ValueError('Pulaskiego 31 courtyard, balconies or van')
            if (len(ground)!=1 or not 0<=float(ground[0][0])<.12 or not 2.65<float(ground[0][1])<4.37 or
                int(ground[0][2])<450 or len(entry)!=1 or not 0<=float(entry[0][0])<.162 or
                not 0<=float(entry[0][1])<.08 or log.splitlines().count('TW_MOS DE7A 69 1')!=1 or
                len(trip)!=2 or any(int(n)<1030 or not 0<=float(d)<.19 for n,d in trip)):
                raise ValueError('Pulaskiego 31 portal, two facades or balcony clearance')
        if area in ('mos86','mos86group'):
            ground=re.findall(r'^TW_MOS grade86 1746 (\S+) (\S+) 582$',log,re.M)
            trip=re.findall(r'^TW_MOS walk86 5 (\d+) (\S+)$',log,re.M)
            if (len(ground)!=1 or not 0<=float(ground[0][0])<.12 or not 0<=float(ground[0][1])<.08 or
                log.splitlines().count('TW_MOS E86B felt 2 2')!=1 or
                len(trip)!=2 or any(int(n)<550 or not 0<=float(d)<.19 for n,d in trip)):
                raise ValueError('E86B wall or bus stop')
            if area=='mos86group':
                yard=re.findall(r'^TW_MOS walk860 5 (\d+) (\S+)$',log,re.M)
                if (log.splitlines().count('TW_MOS rail86 196')!=1 or
                    len(yard)!=2 or any(int(n)<320 or not 0<=float(d)<.19 for n,d in yard)):
                    raise ValueError('DA70 inner guard or courtyard')
                middle=re.findall(r'^TW_MOS walk861 4 (\d+) (\S+)$',log,re.M)
                if len(middle)!=2 or any(int(n)<350 or not 0<=float(d)<.19 for n,d in middle):
                    raise ValueError('DA70 central passage')
        if area in ('mos36','mos36group'):
            ground=re.findall(r'^TW_MOS grade36 3852 (\S+) (\S+) .* 984 (\S+)$',log,re.M)
            step=re.findall(r'^TW_MOS entry36 108 (\S+)$',log,re.M)
            trip=re.findall(r'^TW_MOS walk36 18 (\d+) (\S+)$',log,re.M)
            rear=re.findall(r'^TW_MOS canopy36 530 (\S+) (\S+)$',log,re.M)
            yard=re.findall(r'^TW_MOS walk360 4 (\d+) (\S+)$',log,re.M)
            if (len(rear)!=1 or not 1.91<float(rear[0][0])<2.2 or not 1.83<float(rear[0][1])<2.1 or
                len(yard)!=2 or any(int(n)<780 or not 0<=float(d)<.19 for n,d in yard) or
                len(ground)!=1 or not 0<=float(ground[0][0])<.12 or not 0<=float(ground[0][1])<.08 or
                not 2.12<float(ground[0][2])<2.6 or len(step)!=1 or not 0<=float(step[0])<.16 or
                any(log.splitlines().count('TW_MOS '+line)!=1 for line in ('DEBC 1','DEBD 2','DEBE 1','DA70 0')) or
                len(trip)!=2 or any(int(n)<1500 or not 0<=float(d)<.19 for n,d in trip)):
                raise ValueError('shops at Sikorskiego, canopy, thresholds or walks')
        if area in ('mos35','mos35group'):
            ground=re.findall(r'^TW_MOS grade35 1899 (\S+) (\S+) .*$',log,re.M)
            step=re.findall(r'^TW_MOS entry35 63 (\S+)$',log,re.M)
            trip=re.findall(r'^TW_MOS walk(35|350) 5 (\d+) (\S+)$',log,re.M)
            if (len(ground)!=1 or not 0<=float(ground[0][0])<.12 or not 0<=float(ground[0][1])<.08 or
                len(step)!=1 or not .14<float(step[0])<.176 or
                any(log.splitlines().count('TW_MOS '+line)!=1 for line in ('DF42 14 1','risers35 70 93 return')) or
                [r[0] for r in trip]!=['35','35','350','350'] or
                any(not (int(steps)>=minimum and 0<=float(peak)<.19)
                    for (_,steps,peak),minimum in zip(trip,(476,476,354,354)))):
                raise ValueError('DF42 steps, frontage or landing')
        if area in ('mos34','mos34group'):
            ground=re.findall(r'^TW_MOS grade34 4228 (\S+) (\S+) .*$',log,re.M)
            step=re.findall(r'^TW_MOS doors34 30 (\S+)$',log,re.M)
            passage=re.findall(r'^TW_MOS section34 162 (\S+) 27$',log,re.M)
            trip=re.findall(r'^TW_MOS walk34 9 (\d+) (\S+)$',log,re.M)
            if (len(ground)!=1 or not 0<=float(ground[0][0])<.12 or not 0<=float(ground[0][1])<.083 or
                len(step)!=1 or not .15<float(step[0])<.19 or
                len(passage)!=1 or not 3.12<float(passage[0])<3.36 or
                any(log.splitlines().count('TW_MOS '+line)!=1 for line in ('DF77 160 2','drive34 800 800')) or
                len(trip)!=2 or any(not (int(steps)>=2640 and .129<float(peak)<.19) for steps,peak in trip)):
                raise ValueError('DF77 steps, galleries, roadway or door access')
        if area in ('mos33','mos33group'):
            rear=re.findall(r'^TW_MOS walk330 5 (\d+) (\S+)$',log,re.M)
            if (log.splitlines().count('TW_MOS wall33 148')!=1 or len(rear)!=1 or
                not (int(rear[0][0])>=523 and 0<=float(rear[0][1])<.19)):
                raise ValueError('DF41 wall or garden walk')
            ground=re.findall(r'^TW_MOS grade33 4235 (\S+) (\S+) .*$',log,re.M)
            step=re.findall(r'^TW_MOS doors33 30 (\S+)$',log,re.M)
            trip=re.findall(r'^TW_MOS walk33 8 (\d+) (\S+)$',log,re.M)
            if (len(ground)!=1 or not 0<=float(ground[0][0])<.12 or not 0<=float(ground[0][1])<.083 or
                len(step)!=1 or not 0<float(step[0])<.19 or
                any(log.splitlines().count('TW_MOS '+line)!=1 for line in ('DF41 3 1','D6A9 14 1','drive33 360 360')) or
                len(trip)!=2 or any(not (int(steps)>=650 and 0<=float(peak)<.19) for steps,peak in trip)):
                raise ValueError('33 driveway, grade or door access')
        if area in ('mos32','mos32group'):
            ground=re.findall(r'^TW_MOS grade32 2057 (\S+) .* 1173 (\S+)$',log,re.M)
            width=re.findall(r'^TW_MOS width32 30 (\S+) 6 (\S+)$',log,re.M)
            step=re.findall(r'^TW_MOS passage32 32 15 (\S+)$',log,re.M)
            trip=re.findall(r'^TW_MOS walk32 (\d+) (\d+) (\S+)$',log,re.M)
            if (len(ground)!=1 or not 0<=float(ground[0][0])<.12 or not 3.44<float(ground[0][1])<3.86 or
                len(width)!=1 or not 3.41<float(width[0][0])<3.55 or not 3.44<float(width[0][1])<3.86 or
                len(step)!=1 or not 0<float(step[0])<.19 or
                (area=='mos32group' and log.splitlines().count('TW_MOS E191foot 33')!=1) or
                any(log.splitlines().count('TW_MOS '+line)!=1 for line in ('DF78 71 1','drive32 400 400')) or
                [r[0] for r in trip]!=['5','4'] or
                any(not (int(steps)>=minimum and 0<=float(peak)<.19)
                    for (_,steps,peak),minimum in zip(trip,(381,764)))):
                raise ValueError('DF78 overhead clearance, lane or approach')
        if area in ('mos31b','mos31bgroup'):
            stats=re.findall(r'^TW_MOS grade31B 8733 15 (\S+) (\S+) (\S+) (\S+) ',log,re.M)
            trip=re.findall(r'^TW_MOS walk310 7 (\d+) (\S+)$',log,re.M)
            if (len(stats)!=1 or len(trip)!=1 or
                not 201.10<=float(stats[0][0])<=float(stats[0][1])<=201.44 or
                not 0<=float(stats[0][2])<.12 or not abs(float(stats[0][3]))<.11 or
                not (int(trip[0][0])>=910 and 0<=float(trip[0][1])<.19) or
                any(log.splitlines().count('TW_MOS '+line)!=1 for line in
                    ('panes31B 26 1','court31B 24 49','31B 106 7','drive31B 420 420'))):
                raise ValueError('31B court, drive or street entrance')
        if area in ('mos31','mos31group'):
            rails=re.findall(r'^TW_MOS rails31 6 (\S+)$',log,re.M)
            if len(rails)!=1 or not 0<=float(rails[0])<.09:
                raise ValueError('31 stair return or terrace safety')
            values=re.findall(r'^TW_MOS grade31 2541 (\S+) (\S+) ',log,re.M)
            travel=re.findall(r'^TW_MOS walk31 (\d+) (\d+) (\S+)$',log,re.M)
            if (len(values)!=1 or not 0<=float(values[0][0])<.12 or not 0<=float(values[0][1])<.16 or
                any(log.splitlines().count('TW_MOS '+line)!=1 for line in
                    ('E7E6 15 2','E8F1 13 1','stairs31 185','drive31 580 580')) or
                [r[0] for r in travel]!=['9','10'] or
                any(not (int(steps)>=minimum and 0<=float(peak)<.19)
                    for (_,steps,peak),minimum in zip(travel,(850,1550)))):
                raise ValueError('31 driveway, doors, terrace or stairs')
        if area in ('mos29','mos29group'):
            offsets=re.findall(r'^TW_MOS datum29 15 7 (\S+) ',log,re.M)
            slope=re.findall(r'^TW_MOS grade29 4235 (\S+) ',log,re.M)
            travel=re.findall(r'^TW_MOS walk29 (\d+) (\d+) (\S+)$',log,re.M)
            if (len(offsets)!=1 or not 0<=float(offsets[0])<.068 or
                len(slope)!=1 or not 0<=float(slope[0])<.12 or
                any(log.splitlines().count('TW_MOS '+line)!=1 for line in
                    ('DF43 16 1','drive29 0 811 3244','drive29 1 811 3244')) or
                [r[0] for r in travel]!=['7','5'] or
                any(not (int(steps)>=minimum and 0<=float(peak)<.19)
                    for (_,steps,peak),minimum in zip(travel,(725,865)))):
                raise ValueError('DF43 datum, approach or yard turn')
        if area in ('mos120','mos120group'):
            drive=re.findall(r'^TW_MOS apron120 33 999 (\S+) (\S+) ',log,re.M)
            if (len(drive)!=1 or not 0<=float(drive[0][0])<.12 or
                not 0<=float(drive[0][1])<.09 or log.splitlines().count('TW_MOS drive120 400 1600')!=1):
                raise ValueError('120_BUD gate and van')
        if area in ('mos120group','mos28','mos28group'):
            stairs=re.findall(r'^TW_MOS step28 170 (\S+)$',log,re.M)
            if len(stairs)!=1 or not 0<float(stairs[0])<.18:
                raise ValueError('E056 final step')
            yard=re.findall(r'^TW_MOS walkways28 30 972 (\S+) ',log,re.M)
            ramp=re.findall(r'^TW_MOS ramp28 455 (\S+) (\S+)$',log,re.M)
            travel=re.findall(r'^TW_MOS walk28 (\d+) (\d+) (\S+)$',log,re.M)
            if (len(yard)!=1 or not 0<=float(yard[0])<.12 or
                len(ramp)!=1 or not 0<=float(ramp[0][0])<.005 or not .1097<float(ramp[0][1])<.111 or
                any(log.splitlines().count('TW_MOS '+line)!=1 for line in ('E056 65 2','back28 12')) or
                [r[0] for r in travel]!=['5','5','8','3'] or
                any(not (int(steps)>=minimum and 0<=float(peak)<.19)
                    for (_,steps,peak),minimum in zip(travel,(415,410,720,172)))):
                raise ValueError('E056 stairs, ramp or courtyard')
        if area in ('mos27','mos27group'):
            front=re.findall(r'^TW_MOS grade27 30 1332 (\S+) ',log,re.M)
            drives=re.findall(r'^TW_MOS parking27 1815 (\S+) ',log,re.M)
            travel=re.findall(r'^TW_MOS walk27 (\d+) (\d+) (\S+)$',log,re.M)
            road=re.findall(r'^TW_MOS seam27 1562 (\S+) ',log,re.M)
            edge=re.findall(r'^TW_MOS edge27 1239 (\S+) ',log,re.M)
            if (len(front)!=1 or not 0<=float(front[0])<.12 or
                len(edge)!=1 or not 0<=float(edge[0])<.12 or
                len(road)!=1 or not 0<=float(road[0])<.12 or
                len(drives)!=1 or not 0<=float(drives[0])<.12 or
                any(log.splitlines().count('TW_MOS '+line)!=1 for line in
                    ('DF44 44 2','drive27 560 2240')) or
                [r[0] for r in travel]!=['5','3','5'] or
                any(not (int(steps)>=minimum and 0<=float(peak)<.19)
                    for (_,steps,peak),minimum in zip(travel,(255,718,330)))):
                raise ValueError('DF44 doorway, grade or clearance')
        if area in ('mos26','mos26group'):
            slope=re.findall(r'^TW_MOS front26 15 497 (\S+)$',log,re.M)
            travel=re.findall(r'^TW_MOS walk26 (\d+) (\d+) (\S+)$',log,re.M)
            apron=re.findall(r'^TW_MOS apron26 1458 (\S+) ',log,re.M)
            if (len(slope)!=1 or not 0<=float(slope[0])<.12 or
                len(apron)!=1 or not 0<=float(apron[0])<.12 or
                any(log.splitlines().count('TW_MOS '+line)!=1 for line in
                    ('DF79 23 1','DF7A 0 0','gates26 6','garage26 382 1528')) or
                [r[0] for r in travel]!=['3','5'] or
                any(not (int(steps)>=minimum and 0<=float(peak)<.19)
                    for (_,steps,peak),minimum in zip(travel,(124,920)))):
                raise ValueError('DF79 doorway or garage drive')
        if area=='mos25':
            apron=re.findall(r'^TW_MOS bank25 21 2 630 (\S+)$',log,re.M)
            visits=re.findall(r'^TW_MOS walk25 (\d+) (\d+) (\S+)$',log,re.M)
            if (re.findall(r'^TW_MOS D967 (.*)$',log,re.M)!=['26 1'] or
                len(apron)!=1 or not 0<=float(apron[0])<.12 or
                [r[0] for r in visits]!=['3','5','4'] or
                any(not (int(steps)>=minimum and 0<=float(peak)<.19)
                    for (_,steps,peak),minimum in zip(visits,(176,540,410)))):
                raise ValueError('D967 kiosk or entrance')
        if area in ('mos24','mos24group'):
            trips24=re.findall(r'^TW_MOS landing24 (\S+) (\S+) ',log,re.M)
            if len(trips24)!=2 or any(not (0<=float(gap)<.04 and 0<=float(peak)<.19) for gap,peak in trips24):
                raise ValueError('DF7B courtyard landing')
            bends=re.findall(r'^TW_MOS corner24 (\d+) (\S+)$',log,re.M)
            if len(bends)!=1 or not (int(bends[0][0])>700 and 0<=float(bends[0][1])<.19):
                raise ValueError('DF7B corner traversal')
            road=re.findall(r'^TW_MOS paving24 852 (\S+) (\S+)$',log,re.M)
            trips=re.findall(r'^TW_MOS walk24 (\S+) (\S+) ',log,re.M)
            if (len(road)!=1 or not 0<=float(road[0][0])<.18 or not 0<=float(road[0][1])<=.062 or
                len(trips)!=2 or any(not (0<=float(gap)<.041 and 0<=float(peak)<.19) for gap,peak in trips) or
                re.findall(r'^TW_MOS DF7B (.*)$',log,re.M)!=['42 1','profile 15']):
                raise ValueError('DF7B steps and pavement')
        if area=='mos23':
            runs=re.findall(r'^TW_MOS descent23 (\d+) (\S+) (\S+)$',log,re.M)
            if len(runs)!=1 or not (int(runs[0][0])>=112 and 0<=float(runs[0][1])<=.19 and 0<=float(runs[0][2])<=.055):
                raise ValueError('DA10 landing descent')
            profiles=re.findall(r'^TW_MOS DA10 profile (.*)$',log,re.M)
            walks=re.findall(r'^TW_MOS walk23 (\w+) (\S+) (\S+) ',log,re.M)
            if (profiles!=['10 15','0 15','2 15','3 15'] or
                [w[0] for w in walks]!=['Main','West','Wing','Court'] or
                any(not (0<=float(gap)<.045 and 0<=float(peak)<.19) for _,gap,peak in walks) or
                re.findall(r'^TW_MOS visits23 (.*)$',log,re.M)!=['4'] or
                re.findall(r'^TW_MOS DA10 (\d+ \d+)$',log,re.M)!=['46 4']):
                raise ValueError('DA10 doors or steps')
        if area in ('mos21','mos23'):
            for key,expected21 in [('DF37','112 4'),('passage21','40 20 20'),('lane21','6 720 2880')]:
                if re.findall('^TW_MOS '+key+' (.*)$',log,re.M)!=[expected21]:
                    raise ValueError('DF37 '+key)
        if area in ('mos22','mosortho'):
            doors=re.findall(r'^TW_MOS entrances22 4 60 468 ([0-9.]+) ([0-9.]+)$',log,re.M)
            route=re.findall(r'^TW_MOS walk22 (\w+) (.*) ([0-9.]+)$',log,re.M)
            if (re.findall(r'^TW_MOS DF7C (.*)$',log,re.M)!=['22 4']
                    or len(doors)!=1 or not 0<=float(doors[0][0])<.065 or not 0<=float(doors[0][1])<.18
                    or [r[0] for r in route]!=['East','Gate','Shop','Rent']
                    or any(not 0<=float(r[2])<.19 for r in route)):
                raise ValueError('DF7C thresholds, controller or grade mismatch')
        if area in ('mos20','mosgardens','mosortho'):
            roof=re.findall(r'^TW_MOS roof20 \[2, 7, 5\] 42 ([0-9.]+)$',log,re.M)
            if len(roof)!=1 or not 0<=float(roof[0])<.065:
                raise ValueError('DF7D roof slopes')
            if area=='mosgardens':
                garage=re.findall(r'^TW_MOS garage20 (.*)$',log,re.M)
                if len(garage)!=1 or json.loads(garage[0])!={'roof650_5':2,'wall650_898':2,'wall650_998':2,'wall650_999':4}:
                    raise ValueError('garage shell mismatch')
                if re.findall(r'^TW_MOS seams20 (.*)$',log,re.M)!=['41 36']:
                    raise ValueError('incomplete seam or garage collision test')
            edges=re.findall(r'^TW_MOS edges20 (.*)$',log,re.M)
            samples=json.loads(edges[0]) if len(edges)==1 else []
            if len(samples)!=4 or any(abs(y-target)>.07 or not 0<=slope<.19
                                     for (y,slope),target in zip(samples,[202.62,202.62,203.32,203.32])):
                raise ValueError('DF7D unstable ground near the rear wall or DF7C')
            drive=re.findall(r'^TW_MOS drive20 1215 ([0-9.]+) ([0-9.]+)$',log,re.M)
            if (len(drive)!=1 or not 0<=float(drive[0][0])<.19 or not 0<=float(drive[0][1])<.055
                    or re.findall(r'^TW_MOS width20 101 (.*)$',log,re.M)!=['93']
                    or re.findall(r'^TW_MOS entrances20 (.*)$',log,re.M)!=['2 15']
                    or re.findall(r'^TW_MOS DF7D (.*)$',log,re.M)!=['27 2']):
                raise ValueError('DF7D width, door or court mismatch')
            route=re.findall(r'^TW_MOS walk20 ([0-9.]+) (.*) ([0-9.]+)$',log,re.M)
            if ([float(row[0]) for row in route]!=[11.1,7.51] or any(not 0<=float(row[2])<.19 for row in route)):
                raise ValueError('incomplete DF7D approach')
        if area in ('mos18','moscorner','mosgardens'):
            gate=re.findall(r'^TW_MOS gate18 697 ([0-9.]+) ([0-9.]+)$',log,re.M)
            court=re.findall(r'^TW_MOS court18 140 ([0-9.]+)$',log,re.M)
            if (len(court)!=1 or not 0<=float(court[0])<=.127
                    or len(gate)!=1 or not 0<=float(gate[0][0])<.15 or not 0<=float(gate[0][1])<.05
                    or re.findall(r'^TW_MOS wall18 (.*)$',log,re.M)!=['5 3']
                    or re.findall(r'^TW_MOS entrances18 (.*)$',log,re.M)!=['5 82']
                    or re.findall(r'^TW_MOS DF7E (.*)$',log,re.M)!=['61 4']):
                raise ValueError('DF7E court, grade or door mismatch')
            route=re.findall(r'^TW_MOS walk18 ([0-9.]+) (.*) ([0-9.]+) (\d+)$',log,re.M)
            if ([float(row[0]) for row in route]!=[9.769,16.625,6.68,13.724,4.493]
                    or any(not 0<=float(row[2])<=.19 or int(row[3])<minimum
                           for row,minimum in zip(route,(0,1,6,4,4)))):
                raise ValueError('incomplete DF7E walk')
        if area in ('mos17','mosrow') and re.findall(r'^TW_MOS rail17 (.*)$',log,re.M)!=['81']:
            raise ValueError('unguarded E00F landing')
        if area in ('mos17','mosrow') and re.findall(r'^TW_MOS court17 (.*)$',log,re.M)!=['48 16 3']:
            raise ValueError('incomplete E00F court checks')
        if area in ('mos7','mos9','mos10','mosrail','mos14','mos15','mosrow','mos16','moscorner','mos17'):
            checks=[row for row in log.splitlines() if row.startswith('TW_MOS approach')]
            match=re.fullmatch(r'TW_MOS approach '+re.escape(lots[0])+r' ([0-9.]+) true',checks[0]) if len(checks)==1 else None
            if not match or not 0<=float(match[1])<=.19:
                raise ValueError('unverified entrance')
    if area in ('lwfront','lwshop'):
        if __package__:
            from . import lw_front
        else:
            import lw_front
        lw_front.check(log)
    if area.startswith('dac2'):
        if __package__:
            from . import gold_gate
        else:
            import gold_gate
        gold_gate.check(log)
    if area in ('dbab','dbabsign'):
        if __package__:
            from . import rybna29
        else:
            import rybna29
        rybna29.check(log)
    if area.startswith('waska'):
        if __package__:
            from . import waska
        else:
            import waska
        waska.check(log,lots)
    if 'E7C8' in lots:
        if __package__:
            from . import bima_court
        else:
            import bima_court
        bima_court.check(log)
    if {'DC35','DC36'}.intersection(lots):
        if __package__:
            from . import entry_checks
        else:
            import entry_checks
        entry_checks.check(log,lots)
    if 'DC35' in lots:
        if __package__:
            from . import wekslarska17
        else:
            import wekslarska17
        wekslarska17.check(log,lots)
    if 'DC36' in lots:
        if __package__:
            from . import wekslarska19
        else:
            import wekslarska19
        wekslarska19.check(log)
    if area=='weks1':
        try:
            from . import wekslarska1
        except ImportError:
            import wekslarska1
        wekslarska1.check(log,True)
    if area=='weks357':
        roofs=[json.loads(line.split(' ',1)[1]) for line in log.splitlines() if line.startswith('TW_ARCH_SLOPES ')]
        if sorted(roofs,key=lambda row:sorted(row))!=[{'DCEF':19},{'DCF0':14},{'DCF1':6}]:
            raise ValueError('incomplete Wekslarska roof set')
    if area in ('weks5','weks357'):
        try:
            from . import wekslarska5
        except ImportError:
            import wekslarska5
        wekslarska5.check(log,area!='weks357')
    if area in ('weks3','weks357'):
        try:
            from . import wekslarska3
        except ImportError:
            import wekslarska3
        wekslarska3.check(log,area!='weks357')
    if area=='zak2':
        if __package__:
            from . import zakatna2
        else:
            import zakatna2
        zakatna2.check(log,True)
    if area in ('zyd15','kreta6'):
        if __package__:
            from . import zydowska15
        else:
            import zydowska15
        zydowska15.check(log,True,gate=area=="kreta6",walking=area=="kreta6" and not preview)
    if area in ('zyd13','kreta4'):
        if __package__:
            from . import zydowska13
        else:
            import zydowska13
        zydowska13.check(log,True,single=area=="kreta4")
    if area=='zyd11':
        if __package__:
            from . import zydowska11
        else:
            import zydowska11
        zydowska11.check(log,True)
    if area in ('zyd2','zyd4','zyd6') and log.splitlines().count('TW_RYBNY_SNOW (1024.0, 768.0)')!=1:
        raise ValueError('missing roof shelter mask')
    if area=='square20':
        piers,=[json.loads(line.split('TW_R20_PIERS ')[1]) for line in log.splitlines() if line.startswith('TW_R20_PIERS ')]
        if len(piers)!=45 or not all(abs(v-t)<.002 for v,t in zip(piers,[.545,.5695,.177,.2595,.177]*9)):
            raise ValueError('Rynek 20 pier contacts')
        record,=[json.loads(line.split('TW_R20_PROFILE ')[1]) for line in log.splitlines() if line.startswith('TW_R20_PROFILE ')]
        rear,clear=record
        expected=[-3.436]*9+[-3.494]*18+[-3.352]*3+[-3.47]*3
        if (len(rear)!=len(expected) or clear!=[30]*3+[19]*6
                or not all(abs(v-t)<.002 for v,t in zip(rear,expected))):
            raise ValueError('Rynek 20 arcade')
    if area=='square19':
        record,=[json.loads(line.split('TW_R19_PROFILE ')[1]) for line in log.splitlines() if line.startswith('TW_R19_PROFILE ')]
        slopes,rear,clear=record
        expected=[2.515-2.288*y/4.748 for y in (.34,.95,1.67,2.38,3.54,4.27)]*3
        if (len(slopes)!=18 or len(rear)!=9 or clear!=[True]*4
                or not all(abs(v-e)<=.008 for v,e in zip(slopes,expected))
                or not all(abs(v-(-3.51,-3.791,-3.567)[i//3])<=.002 for i,v in enumerate(rear))):
            raise ValueError('Rynek 19 contacts')
    if area=='square15':
        profiles,=[json.loads(line.split('TW_R15_PROFILE ')[1]) for line in log.splitlines() if line.startswith('TW_R15_PROFILE ')]
        if len(profiles)!=15 or any(len(row)!=3 or not all(abs(v-(.29 if 6<=i<9 else .37))<.003 for v in row)
                                    for i,row in enumerate(profiles)):
            raise ValueError('Rynek 15 contacts')
    if area=='kapstreet':
        if __package__:
            from . import kapstreet
        else:
            import kapstreet
        kapstreet.check(log,not preview)
    if area=='kap14':
        try:
            from . import kap14
        except ImportError:
            import kap14
        kap14.check(log,True,not preview)
    if area=='kap12':
        if __package__:
            from . import kap12
        else:
            import kap12
        kap12.check(log,True,not preview)
    if area=='kap10':
        if __package__:
            from . import kap10
        else:
            import kap10
        kap10.check(log,True,not preview)
    if area=='kap8':
        if __package__:
            from . import kap8
        else:
            import kap8
        kap8.check(log,True,not preview)
    if area=='kap9':
        if __package__:
            from . import kap9
        else:
            import kap9
        kap9.check(log,True,not preview)
    if area=='kap11':
        if __package__:
            from . import kap11
        else:
            import kap11
        kap11.check(log,True,not preview)
    if area=='kap13':
        if __package__:
            from . import kap13
        else:
            import kap13
        kap13.check(log,True)
    if area=='wing15':
        if __package__:
            from . import stara15
        else:
            import stara15
        stara15.check(log,True,not preview)
    if area=='school8':
        if __package__:
            from . import school8
        else:
            import school8
        school8.check(log,True,not preview)
    if area=='zyd2':
        if __package__:
            from . import zydowska2
        else:
            import zydowska2
        zydowska2.check(log,True,not preview)
    if area=='zyd4':
        if __package__:
            from . import zydowska4
        else:
            import zydowska4
        zydowska4.check(log,True,not preview)
    if area=='zyd6':
        if __package__:
            from . import zydowska6
        else:
            import zydowska6
        zydowska6.check(log,True)
    if area in ('zyd5','zyd7'):
        if __package__:
            from . import zydowska7
        else:
            import zydowska7
        if log.splitlines().count('TW_DD17_SNOW (1024.0, 768.0)')!=1:
            raise ValueError('DD17 shelter texture missing or unexpected size')
        if sum(s.startswith('TW_DD17_BACKING ') for s in log.splitlines())!=2:
            raise ValueError('missing survey wall behind Stara glazing')
        zydowska7.check(log,area=='zyd7')
    if area=='zyd3':
        if __package__:
            from . import zydowska3
        else:
            import zydowska3
        zydowska3.check(log,True,walking=not preview)
    if area in ('zyd3','zyd5'):
        if __package__:
            from . import zydowska5
        else:
            import zydowska5
        zydowska5.check(log,area=="zyd5",walking=area=="zyd5" and not preview)
    if area in ('zyd9','zyd9detail'):
        if __package__:
            from . import zydowska9
        else:
            import zydowska9
        zydowska9.check(log,True)
    if area=='zak4':
        if __package__:
            from . import zakatna4
        else:
            import zakatna4
        zakatna4.check(log,True)
    if area=='zak6':
        if __package__:
            from . import zakatna6
        else:
            import zakatna6
        zakatna6.check(log,True)
    if area=='zak8':
        if __package__:
            from . import zakatna8
        else:
            import zakatna8
        zakatna8.check(log,True)
    if area in ('weks7','weks357'):
        try:
            from . import wekslarska7
        except ImportError:
            import wekslarska7
        wekslarska7.check(log,area!='weks357')
    if area=='zak16':
        try:
            from . import zakatna16
        except ImportError:
            import zakatna16
        zakatna16.check(log,True)
    if area=='pass15':
        try:
            from . import passage15
        except ImportError:
            import passage15
        passage15.check(log,True)
    if area=='weks15':
        try:
            from . import wekslarska15
        except ImportError:
            import wekslarska15
        wekslarska15.check(log,True)
    if area=='zak14':
        try:
            from . import zakatna14
        except ImportError:
            import zakatna14
        zakatna14.check(log,True)
    if area=='weks13':
        try:
            from . import wekslarska13
        except ImportError:
            import wekslarska13
        wekslarska13.check(log,True)
    if area=='weks11':
        try:
            from . import wekslarska11
        except ImportError:
            import wekslarska11
        wekslarska11.check(log,True)
    if area in ('weks9','weks9return'):
        if __package__:
            from . import wekslarska9
        else:
            import wekslarska9
        wekslarska9.check(log,True)
    if area in ('weks4','weks46','bibi'):
        if __package__:
            from . import wekslarska4
        else:
            import wekslarska4
        wekslarska4.check(log,area=='weks4')
    if area in ('weks6','weks46','weksyard','bibi'):
        if __package__:
            from . import wekslarska6
        else:
            import wekslarska6
        wekslarska6.check(log,area not in ('weks46','bibi'))
        if area in ('weks46','bibi'):wekslarska6.joint(log,True)
    if area=='tickets':
        if __package__:
            from . import pilznenska3
        else:
            import pilznenska3
        pilznenska3.check(log,True)
    if area=='bp5':
        if __package__:
            from . import pilznenska5
        else:
            import pilznenska5
        pilznenska5.check(log,True)
    if area=='hotel':
        if __package__:
            from . import zakatna19
        else:
            import zakatna19
        zakatna19.check(log,True)
    if area=='gate17':
        if __package__:
            from . import zydowska17
        else:
            import zydowska17
        zydowska17.check(log,True)
    if area=='heritage':
        if __package__:
            from . import zydowska8
        else:
            import zydowska8
        zydowska8.check(log,True)
    if area in ('gable12','lanepair'):
        if __package__:
            from . import zydowska12
        else:
            import zydowska12
        zydowska12.check(log,True)
    if area in ('inn','innroof','lanepair'):
        if __package__:
            from . import zydowska16
        else:
            import zydowska16
        zydowska16.check(log,True)
        if __package__:
            from . import skwer
        else:
            import skwer
        skwer.check(log)
    if 'DD16' in lots:
        if __package__:
            from . import florence
        else:
            import florence
        florence.check(log,area)
    if 'DCF6' in lots:
        if __package__:
            from . import zydowska19
        else:
            import zydowska19
        zydowska19.check(log)
    if 'DCF3' in lots:
        if __package__:
            from . import kreta10
        else:
            import kreta10
        kreta10.check(log)
    if area in ('z22','garden','bp4join'):
        if __package__:
            from . import ogrod22
        else:
            import ogrod22
        ogrod22.check(log,local=True)
    if area in ('bp4','bp4join','bp4west','garden'):
        if __package__:
            from . import pilznenska4
        else:
            import pilznenska4
        pilznenska4.check(log)
    if area in ('shop47','roof47'):
        if __package__:
            from . import shop47
        else:
            import shop47
        shop47.check(log.splitlines(),True)
        if area=='roof47':
            shop47.check_roof(log.splitlines(),True)
    lines=[line for line in log.splitlines() if line.startswith('TW_SPOT ')]
    if len(lines)!=(3+len(ids) if preview else 3):
        raise ValueError('incomplete or repeated run')
    if not re.fullmatch('TW_SPOT begin '+re.escape(area)+r' \d+',lines[0]):
        raise ValueError('wrong area')
    built=re.fullmatch(r'TW_SPOT built (\[.*\]) \d+',lines[1])
    if not built or sorted(json.loads(built[1]))!=sorted(lots):
        raise ValueError('unexpected geometry')
    mode='preview' if preview else 'geometry'
    if lines[-1]!=f'TW_SPOT {mode} only {len(ids)}':
        raise ValueError('wrong end marker')
    shots=re.findall(r'^TW_SPOT shot (\S+) (\d+)$',log,re.M)
    if preview and [pair[0] for pair in shots]!=ids:
        raise ValueError('incomplete local preview')
    times=[int(t) for _,t in shots]
    if times!=sorted(times):
        raise ValueError('unordered shots')
    return shots

def digest(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f,'sha256').hexdigest()

def fingerprint(root):
    h=hashlib.sha256()
    paths=[root/'build660.py']+[p for sub in ('k63','citylife','v660')
           for p in (root/sub).rglob('*') if p.is_file()]
    for p in sorted(paths):
        source=GAME/'qa/spot660.gd' if root==GAME and p==GAME/'v660/boot.gd' else p
        h.update(p.relative_to(root).as_posix().encode()+b'\0'+digest(source).encode())
    return h.hexdigest()

def identity(dst,source=None):
    return {'source':source or fingerprint(GAME),'pck':digest(dst/'TarnowWalk.pck'),'exe':digest(dst/'TarnowWalk.exe')}

def check_package(dst):
    if identity(dst)!=json.loads((dst/'spot.json').read_bytes()):
        raise ValueError('different local package or sources')

def check_headless(dst,head,area):
    log=head.read_text('utf-8-sig')
    check_log(log,area,False)
    if area=='zyd4':
        import zydowska4
        zydowska4.survey(dst,log)


def probe(dst,area):
    prepare(dst)
    check_package(dst)
    name=f'headless-{area}.log'
    subprocess.run([sys.executable,'-B',str(GAME/'qa/engine660.py'),'--mode','headless',
                    '--timeout','65',str(dst),'--log-file',name,'--quit-after','13000' if area in ('mos43','mos43group') else '9000' if area in ('kapstreet','mos41','mos41group','mospu30','mospu30group','mospu31','mospu31group','mos86','mos86group','mos36','mos36group','mos34','mos34group') else '4800' if area in ('kap8','mosw2','mosw2group','mos47','mos47group','mos45','mos45group','mos35','mos35group','mos33','mos33group','mos32','mos32group','mos31b','mos31bgroup','mos31','mos31group','mos30','mos30group','mos29','mos29group','mos120','mos120group','mos28','mos28group','mos27','mos27group','mos26','mos26group','mos25','mos24','mos24group','mosgardens','mosortho','mos21','mos23') else '2200' if area in ('mosw1','mosw1group','mos18','moscorner','mos20','mos22','zyd2','school8') else '1200' if area in ('kap14','baylas','mos17','mosrow') else '600',
                    *(['--fixed-fps','60'] if area in ('mosw2','mosw2group','mosw1','mosw1group','mos47','mos47group','mos45','mos45group','mos43','mos43group','mos41','mos41group','mospu30','mospu30group','mospu31','mospu31group','mos86','mos86group','mos36','mos36group','mos35','mos35group','mos34','mos34group','mos33','mos33group','mos32','mos32group','mos31b','mos31bgroup','mos31','mos31group','mos30','mos30group','mos29','mos29group','mos120','mos120group','mos28','mos28group','mos27','mos27group','mos26','mos26group','mos25','mos24','mos24group','mos23','kapstreet','kap8','kap9','kap11','wing15','school8','zyd2','zyd3','zyd4','zyd5','bay468','baytower','baysow','baylas') else []),
                    '--','--spot660','--area='+area],check=True)
    check_headless(dst,dst/name,area)
    (dst/'probe.json').write_text(json.dumps({'area':area,'log':digest(dst/name)}),'utf8')
    print('Local geometry verified',area)

def verify(dst,area):
    """Report preview timings only. These images never qualify for historic_check."""
    from PIL import Image, ImageStat
    if __package__:
        from . import engine660
    else:
        import engine660
    if area not in scopes():
        raise ValueError('area')
    isolation=json.loads((dst/'isolation.json').read_bytes())
    if not isolation.get('preview') or not engine660.focus_test(isolation):
        raise ValueError('preview window')
    check_package(dst)
    head=dst/f'headless-{area}.log'
    if json.loads((dst/'probe.json').read_bytes())!={'area':area,'log':digest(head)}:
        raise ValueError('missing headless receipt')
    check_headless(dst,head,area)
    log=(dst/f'preview-{area}.log').read_text('utf-8-sig')
    shots=check_log(log,area,True)
    hashes=set()
    for name,_ in shots:
        p=dst/('spot-'+area)/(name+'.jpg')
        with Image.open(p) as im:
            if im.size!=(1280,720) or ImageStat.Stat(im.convert('L')).stddev[0]<=3:
                raise ValueError('invalid image '+name)
        hashes.add(hashlib.sha256(p.read_bytes()).digest())
    if len(hashes)!=len(shots):
        raise ValueError('duplicate local shots')
    return dict(local_only=True,area=area,frames=len(shots),first_ms=int(shots[0][1]),
                last_ms=int(shots[-1][1]),seconds=round(isolation['seconds'],3))

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('name')
    mode=p.add_mutually_exclusive_group(required=True)
    mode.add_argument('--verify',choices=scopes())
    mode.add_argument('--probe',choices=scopes())
    args=p.parse_args()
    if not re.fullmatch('[a-zA-Z0-9_-]+',args.name):
        p.error('invalid preview name')
    if args.verify:
        print(verify(WORK/args.name,args.verify))
    else:
        probe(WORK/args.name,args.probe)
