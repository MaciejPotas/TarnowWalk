"""Check the real city parcel scan, including the downhill D67B yard."""
import json
import math
import sys
from pathlib import Path


def require(condition, label):
    if not condition:
        raise ValueError(label)


def check(folder):
    lines=(folder/'inspect.log').read_text('utf-8-sig').splitlines()
    require(not any('ERROR:' in line or 'WARNING:' in line for line in lines),'city log')
    parcels={r['id']:r for r in map(json.loads,(folder/'parcels.jsonl').read_text('utf8').splitlines())}
    for key,n in [('DF7E',16),('DF7D',17),('DF7F',4),('D67B',12),('DF7C',10),('D67A',5),('DF37',9),('DA10',11),('DF7B',14),('D967',12),('DF79',6),('DF7A',8),('DF44',6),('E056',9),('DF43',4),('D74B',14),('E8F1',10),('E7E6',7),('DF78',4),('E191',8),('D6A9',13),('DF41',7),('DF77',15),('DEBC',5),('DEBD',5),('DEBE',5),('DA70',12),('E86B',9)]:
        row=parcels[key]
        require(not row['issues'] and not row['unverified_edges'] and
                row['direct_contacts']==row['ground']==row['samples']==n,key)
    require(parcels['DF7E']['verified_bodies'].get('OldTownEast/MOS_Entry_DF7E:profile')==1,
            'missing jamb and leaf profile')
    require(parcels['DF7D']['verified_bodies'].get('OldTownEast/MOS_Entry_DF7D:profile')==1,
            'missing garden portal profile')
    require(parcels['D967']['verified_bodies'].get('OldTownEast/D967_Entry:profile')==1 and
            abs(parcels['D967']['roof_measurement']['height']-12.19)<.01,'bank profile')
    require(parcels['DF79']['verified_bodies'].get('OldTownEast/DF79_Main:profile')==1,'house 26 and garage gates')
    trees=[line.split('(',1)[1].split(')',1)[0] for line in lines if line.startswith('TW_MOS tree26 ')]
    expected_trees=[(-466.978,-12.995,70.649),(-465.493,-12.486,97.845),(-457.188,-12.506,89.117)]
    require(len(trees)==3 and all(math.dist(tuple(map(float,entry.split(','))),point)<.01
                                  for entry,point in zip(trees,expected_trees)),'tree grades at 26')
    roofs=[json.loads(line.removeprefix('TW_MOS 120 ')) for line in lines if line.startswith('TW_MOS 120 ')]
    expected_roof=[(-498.663,99.07,-10.5503),(-498.286,102.773,-10.7544),
                   (-492.566,102.588,-10.783),(-492.722,98.879,-10.58)]
    require(len(roofs)==1 and len(roofs[0])==4 and all(math.dist(a,b)<.003
            for a,b in zip(roofs[0],expected_roof)),'120_BUD cap')
    require(sum(line.count('"osm-1036991611"') for line in lines
                if line.startswith('TW_MOS shells '))==1,'120_BUD shell')
    for name in ('Shop','Rent','Gate','East'):
        require(parcels['DF7C']['verified_bodies'].get('OldTownEast/DF7C_'+name+':profile')==1,
                'missing DF7C profile '+name)
    require(parcels['DF7B']['verified_bodies'].get('OldTownEast/DF7B_Main:profile')==1,
            'missing DF7B entry profile')
    for name in ('Main','West','Wing','Court'):
        require(parcels['DA10']['verified_bodies'].get('OldTownEast/DA10_'+name+':profile')==1,
                'missing DA10 profile '+name)
    for key in ('DF37','DA10'):
        require(parcels[key]['verified_bodies'].get('OldTownEast/Lot_DF37:passage')==1,
                key+' passage ownership')
    require(lines.count('TW_MOS passage21 40 20 20')==2,'lane cross sections')
    require(sum(line.startswith('TW_MOS tree21 ') for line in lines)==3,'trees at 21')
    prefix='TW660 grade openings '
    openings,=[json.loads(line[len(prefix):]) for line in lines if line.startswith(prefix)]
    for edge,n in [('e173',6),('e178',2),('e179',4)]:
        require(openings.get(edge+':D67B',0)>=n,'missing D67B openings '+edge)
    # Check the landing, approach heights and physical door owners. Last two
    # courtyard samples are on lower treads, not isolated single steps.
    trees=[line.split('(',1)[1].split(')',1)[0] for line in lines if line.startswith('TW_MOS tree28 ')]
    expected_trees=[(-483.83,-13.049,74.18),(-490.82,-13.119,75.47),(-499.3,-13.209,77.5)]
    require(len(trees)==3 and all(math.dist(tuple(map(float,entry.split(','))),point)<.01
                                  for entry,point in zip(trees,expected_trees)),'tree grades at 28')
    trees=[line.split('(',1)[1].split(')',1)[0] for line in lines if line.startswith('TW_MOS tree29 ')]
    expected_trees=[(-726.1,-13.764,77.23),(-716.4,-13.756,76.66),(-705.31,-13.759,77.23)]
    require(len(trees)==3 and all(math.dist(tuple(map(float,entry.split(','))),point)<.01
                                  for entry,point in zip(trees,expected_trees)),'tree grades at 29')
    require(parcels['DF43']['verified_bodies'].get('OldTownEast/DF43_Main:profile')==1 and
            abs(parcels['DF43']['roof_measurement']['top']+7.463)<.015,'DF43 ridge and doorway')
    trees=[line.split('(',1)[1].split(')',1)[0] for line in lines if line.startswith('TW_MOS tree30 ')]
    expected_trees=[(-507.1,-13.352,79.25),(-516.3,-13.391,81.),(-516.77,-13.214,107.12)]
    require(len(trees)==3 and all(math.dist(tuple(map(float,entry.split(','))),point)<.01
                                  for entry,point in zip(trees,expected_trees)),'tree grades at 30')
    require(parcels['D74B']['verified_bodies'].get('OldTownEast/D74B_Main:profile')==1 and
            lines.count('TW_MOS D74B profile 42')==1,'recessed doorway and western alcove')
    for key,crest in [('E7E6',-4.876),('E8F1',-4.936)]:
        require(abs(parcels[key]['roof_measurement']['top']-crest)<.006,key+' ALS ridge')
    require(parcels['E8F1']['source_edges']==4 and
            parcels['E8F1']['registered_wall']=='E8F1+229323022+ALS2025','31 street footprint')
    trees=[line.split('(',1)[1].split(')',1)[0] for line in lines if line.startswith('TW_MOS tree31 ')]
    expected_trees=[(-758.18,-13.683,76.83),(-744.17,-13.685,77.49),(-736.61,-13.808,71.69)]
    require(len(trees)==3 and all(math.dist(tuple(map(float,entry.split(','))),point)<.01
                                  for entry,point in zip(trees,expected_trees)),'tree grades at 31')
    require(lines.count('TW_MOS panes31B 26 1')==1 and lines.count('TW_MOS 31B 106 7')==1 and
            sum(line.count('"osm-1021606367"') for line in lines if line.startswith('TW_MOS shells '))==1,
            '31B missing shell or joinery')
    trees=[line.split('(',1)[1].split(')',1)[0] for line in lines if line.startswith('TW_MOS tree32 ')]
    expected_trees=[(-553.59,-13.419,85.88),(-540.58,-13.347,84.84)]
    require(len(trees)==2 and all(math.dist(tuple(map(float,entry.split(','))),point)<.01
                                  for entry,point in zip(trees,expected_trees)),'tree grades at 32')
    require(lines.count('TW_MOS DF78 71 1')==1 and
            parcels['E191']['verified_bodies'].get('OldTownEast/E191_Solid')==8,'32 and E191')
    trees=[line.split('(',1)[1].split(')',1)[0] for line in lines if line.startswith('TW_MOS tree33 ')]
    expected_trees=[(-778.71,-13.797,71.86),(-777.03,-13.851,69.98),
                    (-775.24,-13.889,64.84),(-776.04,-14.000,60.27)]
    require(len(trees)==4 and all(math.dist(tuple(map(float,entry.split(','))),point)<.01
                                  for entry,point in zip(trees,expected_trees)),'tree grades at 33')
    trees=[tuple(map(float,line.split('(',1)[1].split(')',1)[0].split(','))) for line in lines if line.startswith('TW_MOS tree34 ')]
    require(len(trees)==15 and math.dist(trees[0],(-580.81,-13.395,89.23))<.01,'corner tree at 34')
    for x,y,z in trees[1:]:
        t=.142839*(x+558.4)+.989746*(z-90.04)
        require(1.9<t<42 and abs(t-14.54)>3.4 and -13.6<y< -12.81,'clear entrance at 34')
    require(lines.count('TW_MOS DF42 14 1')==1 and
            sum(line.count('"DF42"') for line in lines if line.startswith('TW_MOS shells '))==1,'35 shell')
    trees=[tuple(map(float,line.split('(',1)[1].split(')',1)[0].split(','))) for line in lines if line.startswith('TW_MOS tree35 ')]
    require(len(trees)==1 and math.dist(trees[0],(-791.8,-13.826,76.32))<.01,'tree at 35')
    require(lines.count('TW_MOS DE7A 69 1')==1 and
            sum(line.count('"DE7A"') for line in lines if line.startswith('TW_MOS shells '))==1,'Pulaskiego 31 shell')
    require(lines.count('TW_MOS DC0E 180 3')==1 and
            sum(line.count('"DC0E"') for line in lines if line.startswith('TW_MOS shells '))==1,'Pulaskiego 30 shell')
    trees=[tuple(map(float,line.split('(',1)[1].split(')',1)[0].split(','))) for line in lines if line.startswith('TW_MOS tree730 ')]
    require(len(trees)==2 and all(math.dist(a,b)<.012 for a,b in zip(trees,[
            (-836.49,-13.825,75.57),(-826.74,-14.088,45.31)])),'trees by Pulaskiego 30')
    require(lines.count('TW_MOS DF14 8 1')==1 and
            sum(line.count('"DF14"') for line in lines if line.startswith('TW_MOS shells '))==1,'41 shell')
    trees=[tuple(map(float,line.split('(',1)[1].split(')',1)[0].split(','))) for line in lines if line.startswith('TW_MOS tree41 ')]
    require(len(trees)==2 and all(math.dist(a,b)<.012 for a,b in zip(trees,[
            (-879.41,-13.878,75.26),(-869.63,-13.878,75.24)])),'trees by 41')
    require(lines.count('TW_MOS DF13 320 5')==1 and
            sum(line.count('"DF13"') for line in lines if line.startswith('TW_MOS shells '))==1,'43 shell')
    trees=[tuple(map(float,line.split('(',1)[1].split(')',1)[0].split(','))) for line in lines if line.startswith('TW_MOS tree43 ')]
    require(len(trees)==4 and all(math.dist(a,b)<.012 for a,b in zip(trees,[
            (-889.255,-14.162,45.017),(-891.63,-14.127,47.498),(-903.23,-14.119,49.82),(-895.44,-14.030,55.33)])),'trees by 43')
    require(lines.count('TW_MOS DF12 3 3')==1 and
            sum(line.count('"DF12"') for line in lines if line.startswith('TW_MOS shells '))==1,'45 shell')
    require(lines.count('TW_MOS DF11 13 4')==1 and
            sum(line.count('"DF11"') for line in lines if line.startswith('TW_MOS shells '))==1,'47 shell')
    require(lines.count('TW_MOS D870 22 1')==1 and
            sum(line.count('"D870"') for line in lines if line.startswith('TW_MOS shells '))==1,'Wilsona 1 shell')
    require(lines.count('TW_MOS E0FE 18 2')==1 and
            sum(line.count('"E0FE"') for line in lines if line.startswith('TW_MOS shells '))==1,'Wilsona 2 shell')
    expected={
        'OldTownEast/E0FE_East':(-954.470,50.586,-14.094,.042,.043),
        'OldTownEast/E0FE_North':(-964.929,20.678,-14.110,.064,.084),
        'OldTownEast/D870_Landing':(-926.678,51.541,-12.159,0.,0.),
        'OldTownEast/DF11_Door0':(-926.146,67.643,-13.439,.365,.507),
        'OldTownEast/DF11_Door1':(-922.877,68.236,-13.445,.183,.36),
        'OldTownEast/DF11_Door2':(-915.586,70.337,-13.43,.182,.531),
        'OldTownEast/DF11_Door3':(-919.37,57.012,-13.592,.136,.42),
        'OldTownEast/DF12_Door0':(-906.176,70.814,-13.503,.154,.402),
        'OldTownEast/DF12_Door1':(-903.026,70.658,-13.516,.146,.293),
        'OldTownEast/DF12_Door2':(-906.440,61.515,-13.509,.182,.358),
        'OldTownEast/DF13_Gate0':(-893.694,36.92,-14.128,.048,.048),
        'OldTownEast/DF13_Gate1':(-894.633,24.155,-14.182,.048,.048),
        'OldTownEast/DF13_Gate2':(-895.601,10.99,-14.193,.037,.037),
        'OldTownEast/DF13_Gate3':(-896.543,-1.825,-14.182,.048,.048),
        'OldTownEast/DF13_Gate4':(-897.50,-14.84,-14.180,.050,.050),
        'OldTownEast/DF14_Entry':(-874.164,61.787,-13.45,.011,.011),
        'OldTownEast/DC0E_Gate0':(-860.725,55.928,-13.92,.032,.033),
        'OldTownEast/DC0E_Gate1':(-847.806,55.033,-13.934,.033,.033),
        'OldTownEast/DC0E_Gate2':(-834.947,54.142,-13.951,.030,.030),
        'OldTownEast/DE7A_Entry':(-812.862,61.658,-14.023,.0274,.0324),
        'OldTownEast/DEBC_Shop0':(-623.390,95.764,-13.509,.068,.069),
        'OldTownEast/DEBD_Shop0':(-631.616,93.905,-13.540,.137,.142),
        'OldTownEast/DEBD_Shop1':(-635.625,93.810,-13.540,.074,.078),
        'OldTownEast/DEBE_Shop0':(-643.107,93.639,-13.542,.080,.085),
        'OldTownEast/DF42_Entry':(-796.06,72.438,-13.394,.44,.44),
        'OldTownEast/DF77_Main':(-568.404,91.433,-13.342,.092,.092),
        'OldTownEast/DF77_Side':(-589.335,109.149,-13.023,.033,.033),
        'OldTownEast/DF41_Entry':(-786.136,56.864,-13.944,.064,.064),
        'OldTownEast/D6A9_Entry':(-781.149,54.671,-13.893,.113,.113),
        'OldTownEast/DF78_Entry':(-553.070,89.313,-13.254,.16,.16),
        'OldTownEast/Entry31B':(-764.069,62.944,-13.682,.078,.081),
        'OldTownEast/E7E6_Terrace':(-754.115,56.13,-12.306,0.,0.),
        'OldTownEast/E7E6_Drive':(-744.792,53.807,-12.306,0.,0.),
        'OldTownEast/E8F1_Entry':(-744.455,64.937,-13.761,.051,.074),
        'OldTownEast/D74B_Main':(-508.853,83.252,-13.318,.035,.035),
        'OldTownEast/DF43_Main':(-714.451,70.676,-13.878,.013,.010),
        'OldTownEast/E056_Main':(-492.157,81.343,-12.019,0.,0.),
        'OldTownEast/E056_Court':(-489.836,93.59,-12.078,0.,0.),
        'OldTownEast/DF44_Shop':(-691.617,64.153,-13.837,.16,.312),
        'OldTownEast/DF44_Vet':(-662.815,56.324,-13.854,.144,.296),
        'OldTownEast/DF79_Main':(-463.35,73.301,-12.769,.173,.179),
        'OldTownEast/D967_Entry':(-553.529,64.785,-13.167,.018,.018),
        'OldTownEast/DF7B_Main':(-453.881,71.213,-12.38,.148,.31),
        'OldTownEast/DA10_Main':(-503.09,65.029,-12.826,.253,.38),
        'OldTownEast/DA10_West':(-518.639,52.556,-12.386,.257,.385),
        'OldTownEast/DA10_Wing':(-508.855,46.562,-12.23,.029,.029),
        'OldTownEast/DA10_Court':(-505.469,52.903,-12.609,.146,.291),
        'OldTownEast/DF37_East':(-452.933,44.127,-12.882,.018,.018),
        'OldTownEast/DF37_North':(-453.564,41.502,-12.882,.018,.018),
        'OldTownEast/DF37_Court1':(-469.596,45.888,-12.865,.018,.018),
        'OldTownEast/DF37_Court2':(-483.897,49.705,-12.865,.018,.018),
        'OldTownEast/DF7C_East':(-419.761,60.189,-12.415,.183,.183),
        'OldTownEast/DF7C_Gate':(-427.518,62.205,-12.352,.323,.323),
        'OldTownEast/DF7C_Shop':(-432.728,64.115,-12.255,.313,.486),
        'OldTownEast/DF7C_Rent':(-433.742,70.621,-12.459,.214,.213),
        'OldTownEast/MOS_Entry_DF7D':(-401.986,65.596,-11.626,0.,.124),
        'OldTownEast/DF7D_Court':(-396.448,78.284,-11.354,.067,.117),
        'OldTownEast/MOS_Entry_DF7E':(-389.081,60.590,-11.584,.177,.177),
        'OldTownEast/DF7E_Link':(-367.975,60.933,-10.686,0,0),
        'OldTownEast/DF7E_Rear':(-363.761,66.753,-10.656,.139,.416),
        'OldTownEast/DF7E_Gallery':(-379.293,75.004,-10.611,.146,.438),
        'Krakowska/wall650_898/wall650_898_col':(-363.080,97.668,-11.229,.173,.198),
    }
    prefix='TW660 access path '
    for line in lines:
        if not line.startswith(prefix):
            continue
        key,x,z,y,h,_,_,scans=json.loads(line[len(prefix):])
        if key=='D67A':
            require(math.dist((x,z),(-410.47,80.34))>1.25,'door inside gable gap')
        if key not in ('E0FE','D870','DF11','DF12','DF13','DF14','DC0E','DE7A','DEBC','DEBD','DEBE','DF42','DF77','D6A9','DF41','DF78','osm-1021606367','E7E6','E8F1','D74B','DF43','E056','DF44','DF79','D967','DF7B','DA10','DF37','DF7C','DF7D','DF7E','D67B'):
            continue
        owner=scans[0][3]
        require(owner in expected and len(scans)==3 and
                all(s[3]==owner and abs(s[2])<.006 for s in scans),key+' obstruction')
        sill=y-h/2
        # The first sample on each DF7C approach falls on a lower tread.
        first_drop={'OldTownEast/DF13_Gate0':.048,'OldTownEast/DF13_Gate1':.048,
                    'OldTownEast/DF13_Gate2':.037,'OldTownEast/DF13_Gate3':.048,'OldTownEast/DF13_Gate4':.050,
                    'OldTownEast/DF14_Entry':.011,'OldTownEast/DC0E_Gate0':.032,'OldTownEast/DC0E_Gate1':.033,'OldTownEast/DC0E_Gate2':.030,
                    'OldTownEast/DE7A_Entry':.0233,'OldTownEast/DEBC_Shop0':.064,'OldTownEast/DEBD_Shop0':.124,
                    'OldTownEast/DEBD_Shop1':.062,'OldTownEast/DEBE_Shop0':.073,
                    'OldTownEast/DF42_Entry':.16,'OldTownEast/DF77_Main':.092,'OldTownEast/DF77_Side':.033,
                    'OldTownEast/DF41_Entry':.064,'OldTownEast/D6A9_Entry':.113,
                    'OldTownEast/DF78_Entry':.16,'OldTownEast/Entry31B':.073,'OldTownEast/E8F1_Entry':.027,'OldTownEast/D74B_Main':.035,'OldTownEast/DF43_Main':.017,'OldTownEast/DA10_Main':.127,'OldTownEast/DA10_West':.128,
                    'OldTownEast/DF7C_East':.047,'OldTownEast/DF7C_Gate':.163,
                    'OldTownEast/DF7C_Shop':.150,'OldTownEast/DF7C_Rent':.047}
        require(abs(sill-scans[0][0]-first_drop.get(owner,.018 if key in ("DF37","D967") else 0.))<.003 and
                math.dist((x,z,sill,sill-scans[1][0],sill-scans[2][0]),expected.pop(owner))<.006,
                key+' door shift')
    require(not expected,('missing doors',list(expected)))
    print('Corner and gardens: 257 edge checks, 62 doors, 186 approach samples')


if __name__=='__main__':
    check(Path(sys.argv[1]))
