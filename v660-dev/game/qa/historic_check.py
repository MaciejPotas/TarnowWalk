"""Validate captured historical district evidence, independently of visual scores."""
import argparse
import hashlib
import json
from pathlib import Path
from statistics import median
import engine660
import historic_report
import entry_checks
from test_burek import market_probe
from test_walowa27 import audit
from historic import VIEWS

def ensure(ok, why):
    if not ok:
        raise ValueError(why)

def startup_market(folder, survey):
    """Use complete startup gesture measurements only for a missing survey sample."""
    root=folder.resolve().parent
    ensure(folder.resolve()==root/'captures' and root.name=='unpacked','release layout')
    ensure(not any(line.startswith('TW660 Burek animated') for line in survey.splitlines()),
           'validate existing survey sample directly')
    manifest=json.loads((root.parent/'manifest.json').read_bytes())
    ensure(manifest['revision']==root.parent.name,'revision mismatch')
    for name in ('TarnowWalk.exe','TarnowWalk.pck'):
        with (root/name).open('rb') as binary:
            ensure(hashlib.file_digest(binary,'sha256').hexdigest()==manifest['files'][name],name)
    ensure((root/'historic.log').read_bytes()==(folder/'historic.log').read_bytes(),'survey mismatch')
    startup=(root/'menu.log').read_text('utf-8-sig')
    rows=startup.splitlines()
    expected=84 if 'v660/moscickiego/route_test.gd' in manifest.get('source',{}) else 75
    ensure([r for r in rows if r.startswith('TW_START END')]==[f'TW_START END {expected} failures []'],'startup failed')
    ensure(not any(r.startswith(('ERROR:', 'SCRIPT ERROR:', 'QA FAIL', 'NO FLOOR')) for r in rows),'startup errors')
    def scene(log):
        return [r for r in log.splitlines() if r.startswith(('TW660 Burek customers','TW_MARKET '))]
    ensure(scene(startup)==scene(survey),'market scenes differ')
    return dict(**market_probe(startup),source='menu.log',survey_animation_sample=False,
                pck_sha256=manifest['files']['TarnowWalk.pck'])

# These supplementary views are never substituted for paired survey views.
C121_DETAILS = frozenset(["historic-DAC2-walowa","historic-DAC2-gate","historic-DAC2-corner","historic-DAC2-dormer","historic-DBAB-sign","historic-BP4-corner","historic-BP4-front","historic-BP4-plan"])

OLD_JUNCTION='historic-twL02-junction'
NEW_JUNCTION=OLD_JUNCTION+'-east'

GARDEN_DOOR='views/E092-detail'
C125_DETAILS=frozenset('historic-'+name for name in (
    'Waska-west', 'Waska-east', 'Waska-bima', 'DCF3-east', 'DCF3-door',
    'DCF3-corner', 'DC36-corner', 'E6DF-west', 'E6DF-entry', 'DDB3-street',
    'DDB3-corner', 'E092-garden', 'E092-leaf', 'E092-bench', 'E092-gate',
    'E092-gable', 'E092-street', 'E092-entry', 'E092-side', 'E092-plan',
    'BP4-west', 'BP4-roof', 'BP4-door', 'BP4-walk', 'BP4-lamps'))

C126_DETAILS=frozenset('historic-'+name for name in (
    'E092-upper','E092-portal','E092-plaster','DCF3-red','DCF3-south',
    'DCF3-upper','DCF3-steps','DC36-blends','DC36-upper','DC36-lantern'))

C127_DETAILS=frozenset('historic-'+name for name in (
    'DB72-gallery','D7A6-gallery','DB73-gallery','DB74-gallery','Waska-walk',
    'Waska-roof','DB72-yard','D7A6-yard','DB73-yard','DB74-yard',
    'E7C8-lane','E7C8-approach','E7C8-stairs','E7C8-north'))

C131_DETAILS=frozenset('historic-'+name for name in (
    'E7C8-portal','E7C8-risers','E7C8-landing','DC35-street','DC35-sign','DC35-roof','DC35-join',
    'DC36-side','DC36-awning','DC36-lamp','Waska-upper','DB73-lane','E7C8-benches','E7C8-court'))

C134_DETAILS=frozenset('historic-'+name for name in (
    'DCF6-shop','DCF6-entry','DCF6-street','DCF6-upper','DCF6-north','DCF6-drain','DCF6-walk',
    'DD16-sign','DD16-portal','DD16-street','DD16-roof','DD16-north',
    'E091-front','E091-grille','E091-arch','E091-return','E091-roof','DD16-join'))

KAP14_DETAILS=frozenset('historic-E0B2-'+v for v in
    'front14 shop14 panel14 door14 frame14 top14 join14 lamp14 stone14 angle14 back14 square2 edge2 ground2 gate2 iron2 blind2 rail2 middle2 right2 roof2 toward2 name2'.split())
KAP12_DETAILS=frozenset('historic-E0B3-'+v for v in
    'front12 toward12 back12 left12 right12 gate12 lamp12 panel12 pipe12 frame12 green12 vents12 cornice12 base12 join12'.split())
KAP10_DETAILS=frozenset('historic-DC66-'+v for v in
    'row10 east10 west10 main10 end10 shop10 door10 gate10 post10 bars10 grille10 step10 pipe10 light10 upper10 attic10 roof10'.split())
SQUARE20_DETAILS=frozenset('historic-D7CD-'+v for v in
    'square20 ground20 portal20 gate20 fan20 vent20 paint20 grid20 vault20 walk20 return20 left20 dress20 right20 elephant20 upper20 sash20 crest20 attic20 end20 start20'.split())
GALLERY8_DETAILS=frozenset('historic-E0B4-'+v for v in ('tiers8','return8','tiles8'))
KAP8_DETAILS=frozenset('historic-E0B4-'+v for v in
    'front8 row8 left8 right8 shop8 number8 grille8 steps8 first8 top8 pair8 end8 angle8 gallery8 gold8 rail8 high8 south8 north8 toward8 back8 box8 window8 east8 west8 lamp8 paving8'.split())
KAP9_DETAILS=frozenset('historic-D7CD-'+v for v in
    'front9 grid9 middle9 high9 pipe9 step9 gate9 crown9 wall9 walk9 back9 join11 corner9 pitch9 entry9'.split())
KAP11_DETAILS=frozenset('historic-D72C-'+v for v in
    'front11 arc11 niche11 last11 sill11 window11 shield11 gable11 arch11 lion11 tile11 join13 join9 from13 from9'.split())
KAP13_DETAILS=frozenset('historic-D7CC-'+v for v in
    'front13 arch13 door13 blind13 rail13 crown13 rose13 attic13 east13 west13 low13 side13'.split())
SQUARE19_DETAILS=frozenset('historic-D7CC-'+v for v in
    'square19 ground19 lamp19 windows19 lion19 dates19 brick19 gold19 crest19 line19 finial19 pier19 vault19 door19 angle19 ends19 return19 side19 sidewin19 walk19 join19'.split())
SQUARE15_DETAILS=frozenset('historic-DDB4-'+v for v in
    'square15 ground15 artes15 pub15 panel15 bar15 ironwork15 balcony15 sill15 pipes15 frieze15 oblique15'.split())
WING15_DETAILS=frozenset('historic-DDB4-'+v for v in
    'south15 north15 door15 step15 lamp15 lit15 bays15 iron15 joint15 attic15 from9 gable15 end15 yard15 high15 gate15 post15 lane15 back15 sign15 map15'.split())
SCHOOL_DETAILS=frozenset('historic-E08E-'+v for v in
    'school8 ground8 door8 step8 tile8 shade8 iron8 lamp8 logo8 light8 east8 pipe8 roof8 west8 attic8 right8 corner8 ties8'.split())
PIEKARSKA_DETAILS=frozenset('historic-E08B-'+v for v in
                            'opt2 leaf2 sign2 counter2 mem2 levels2 from4 from1 steps2 ryb10 pipe10 joint10 entry10 left10 right10 upper10 roof10 north3 west3 south3 upper3 east3 mid1 upper1 bend1 end10 lower10'.split())
RYBNY9_DETAILS=frozenset('historic-D76E-'+v+'4' for v in
                         'south front shop door foot level east cap north square iron fan step pane upper drain'.split())
PHARMACY_DETAILS=frozenset('historic-E08C-'+v+'6' for v in
                          'front west east door sign iron bars side step top roof pipe'.split())
C182_DETAILS=frozenset('historic-'+name for name in (
    'D828-lantern9','D828-leaf9','DD17-front7','DD17-door7',
    'DD17-glass7','DD17-ledge7','DD17-attic7','DD17-corner7',
    'DD17-stara7','DD17-return7','DD17-side7','DD17-back7',
    'DD17-roof7','DD17-split7','DD17-reveal7','DDE6-front5',
    'DDE6-row5','DDE6-entry5','DDE6-step5','DDE6-windows5',
    'DDE6-door5','DDE6-above5','DDE6-attic5','DDE6-joint7',
    'DDE6-pipe7','DDE6-stara5','DDE6-west5','DDE6-yard5',
    'DDE6-roof5','DDE6-bracket5','DDE6-rake5','DDE6-recess5',
    'DDB2-front3','DDB2-row3','DDB2-step3','DDB2-entry3',
    'DDB2-mail3','DDB2-glass3','DDB2-utility3','DDB2-window3',
    'DDB2-lamp3','DDB2-upper3','DDB2-eave3','DDB2-angle3',
    'DDB2-east3','DDB2-join5','DDB2-roof5','DDB2-rear3',
    'DDB2-gable3','DDB2-whole3','DDB2-both3','DDB2-lip3',
    'DDB2-fixing3','DDB2-seam3',
))
C174_DETAILS=frozenset('historic-'+name for name in (
    'D828-front9','D828-row9','D828-left9','D828-middle9',
    'D828-right9','D828-rise9','D828-ridge9','D828-east9',
    'D828-west9','D828-lamp9','D828-wire9','D828-yard9',
    'D828-rear9','D828-sash9','D828-vent9','D828-high9',
    'D828-side9','D828-sidegate9','D828-lane9','D828-vents9',
    'D828-hinge9',
    'DCFA-front11','DCFA-door11','DCFA-shop11','DCFA-feet11',
    'DCFA-rise11','DCFA-roof11','DCFA-to911','DCFA-from911',
    'DCFA-joint11','DCFA-yard11','DCFA-grate11','DCFA-east11',
    'DCFA-west11','DCFA-balcony11','DCFA-rails11','DCFA-vents11',
    'DCFA-return11','DCFA-sash11','DCFA-corner11','DCFA-behind911',
    'DCFA-upper911',
    'DCF9-front13','DCF9-row13','DCF9-steps13','DCF9-wood13',
    'DCF9-case13','DCF9-sign13','DCF9-shop13','DCF9-rise13',
    'DCF9-eave13','DCF9-from1113','DCF9-to1113','DCF9-pipes13',
    'DCF9-roof1113','DCF9-yard13','DCF9-west13','DCF9-east13',
    'DCF9-grates13','DCF9-upper13','DCF9-ridge13','DCF9-seam13',
    'DCF9-sight13',
    'DCF8-front15','DCF8-doors15','DCF8-left15','DCF8-lamp15',
    'DCF8-sign15','DCF8-shop15','DCF8-rise15','DCF8-roof15',
    'DCF8-join15','DCF8-along15','DCF8-to1515','DCF8-yard15',
    'DCF8-grille15','DCF8-gate15','DCF8-stairs15','DCF8-sash15',
    'DCF8-ridge15','DCF8-seam15','DCF8-lane15','DCF8-end15',
    'DCF8-endroof15','DCF8-kreta15','DCF8-kroof15',
))

C169_DETAILS=frozenset('historic-'+name for name in (
    'DCEF-alley8','DCEF-base8','DCEF-slope8','DCEF-cap8','DCEF-west8',
    'DCEF-east8','DCEF-threshold8','DCEF-walk8','DCEF-return8','DCEF-ashlar8',
    'DCEF-frame8','DCEF-roof8','DCF0-alley6','DCF0-low6','DCF0-right6',
    'DCF0-left6','DCF0-balc6','DCF0-iron6','DCF0-truss6','DCF0-box6',
    'DCF0-west6','DCF0-east6','DCF0-planter6','DCF0-pipe6','DCF0-top6',
    'DCF0-tiers6','DCF0-cabinet6','DCF0-eave6','DCF1-alley4','DCF1-west4',
    'DCF1-east4','DCF1-window4','DCF1-walk4','DCF1-return4','DCF1-join4',
    'DCF1-upper4','DCF1-roof4','DCF1-sill4','DCF1-grade4','DCF1-eave4',
    'DCF1-toe4','DCF1-toe4e','DCF2-yard2','DCF2-unit2','DCF2-shutter2',
    'DCF2-lamp2','DCF2-turn2','DCF2-west2','DCF2-east2','DCF2-cellar2',
    'DCF2-detail2','DCF2-up2','DCF2-edge2','DCF2-roof2',
))
C163_DETAILS=frozenset('historic-'+name for name in (
    'DCEF-house','DCEF-gate','DCEF-shop','DCEF-iron','DCEF-upper7',
    'DCEF-roof7','DCEF-east7','DCEF-west7','DCEF-sill7','DCEF-step7',
    'DCEF-shield7','DCEF-dormers','DCF0-row5','DCF0-strata','DCF0-entry5',
    'DCF0-glass5','DCF0-flower5','DCF0-sill5','DCF0-cornice5','DCF0-plate5',
    'DCF0-attic5','DCF0-ridge5','DCF0-from7','DCF0-from3','DCF0-band5',
    'DCF0-flashing','DCF0-cheek','DCF0-ridgecap','DCF1-front3','DCF1-shop3',
    'DCF1-centre3','DCF1-right3','DCF1-bracket','DCF1-iron3','DCF1-upper3',
    'DCF1-from5','DCF1-from1','DCF1-base3','DCF1-threshold3','DCF1-roof3',
    'DCF1-unit3','DCF0-join7','DCF0-join3','DCF0-pipe7','DCF0-pipe3',
    'DCF2-front1','DCF2-gate1','DCF2-left1','DCF2-right1','DCF2-canopy',
    'DCF2-braces','DCF2-upper1','DCF2-ridge1','DCF2-from3','DCF2-corner1',
    'DCF2-handle1','DCF2-step1','DCF2-alley1','DCF2-lane1','DCF2-shutter1',
    'DCF2-down1','DCF2-window1','DCF2-shop1','DCF2-lamp1','DCF2-side1',
    'DCF2-grade1'))

C158_DETAILS=frozenset(('historic-DC38-inside14','historic-DC38-clear14','historic-DCF6-pavement'))

C157_DETAILS=frozenset('historic-'+name for name in (
    'DC39-lane','DC39-pub','DC39-step','DC39-glass',
    'DC39-sill','DC39-sky','DC39-east','DC39-west',
    'DC39-zakatna','DC39-low','DC39-gable','DC39-return',
    'DC39-seam','DC39-top','DC39-drain','DC39-stair',
    'DC39-ridge','DC38-street13','DC38-boutique','DC38-number',
    'DC38-rightdoor','DC38-sign','DC38-panes','DC38-grade',
    'DC38-crown','DC38-from15','DC38-from11','DC38-display',
    'DC38-step13','DC38-court','DC38-porch','DC38-return14',
    'DC38-east14','DC38-end14','DC38-green','DC38-balcony',
    'DC38-rail','DC38-tread','DC38-elbow','DC38-eaves',
    'DC38-yard14','DC37-row','DC37-herbs','DC37-health',
    'DC37-grocer','DC37-grate','DC37-sill15','DC37-middle',
    'DC37-right15','DC37-portal','DC37-lamp15','DC37-ac',
    'DC37-upper15','DC37-upperwest','DC37-loft','DC37-to13',
    'DC37-to17','DC37-store','DC37-goods','DC37-sidewalk',
    'DC37-alley','DC37-bars','DC37-grille15','DC37-hotel15',
    'DC37-plinth15','DC37-party','DC37-gable15','DC37-narrow',
    'DC37-turn15','DC37-inn','DC37-straight','DC37-bevel',
    'DC37-yard','DC37-canopy','DC37-basket','DC37-support',
    'DC37-dish','DC37-shaft','DC37-pergola','DC37-cedar',
    'DC37-service','DC37-ridge15','DC37-z16','DC37-yardgate',
    'DC37-west16','DC37-east16','DC37-bars16','DC37-attic16',
    'DC37-return16','DC37-south16',
))
C151_DETAILS=frozenset('historic-'+name for name in (
    'DCF4-court','DCF4-stairwell','DCF4-gallery','DCF4-loggia',
    'DCF4-vault','DCF4-bars','DCF4-courtroof','DCF4-bin',
    'DCF4-courteast','DCF4-survey','DCF4-flashing','DCF4-passage',
    'DCF4-coping','DCF4-rail','DCF4-way','DCF5-bibi',
    'DCF5-red','DCF5-pair','DCF5-plane','DCF4-bibi',
    'DCF4-line','DCF5-axes','DCF5-alley','DCF5-return',
    'DCF5-upperpair','DCF5-grille','DCF3-west','DCF3-elbow',
    'DCF3-lantern','DCF3-shallow','DCF3-attic','DCF3-oblique',
    'DCF3-seam','DCF3-courtwest','DCF3-bibi','D9A4-front',
    'D9A4-fornax','D9A4-entry','D9A4-east','D9A4-west',
    'D9A4-lettering','D9A4-basket','D9A4-upper','D9A4-lamp',
    'D9A4-roof','D9A4-grade','D9A4-cellar','D9A4-south',
    'D9A4-deck','D9A4-yellow','D9A4-grille','D9A4-garden',
    'D9A4-eastward','D9A4-westward','D9A4-coping','D9A4-trellis',
    'D9A4-soffit','D9A4-rearroof','D9A4-arch','D9A4-plaques',
    'D9A4-jamb','D9A4-arch7','D9A4-sconce','D9A4-overview',
))

C146_DETAILS=frozenset('historic-'+name for name in (
    'DC94-frontage','DC94-ticket','DC94-shade','DC94-entry',
    'DC94-stairs','DC94-handrail','DC94-upper','DC94-east',
    'DC94-west','DC94-back','DC94-attic','DC94-threshold',
    'DC94-day','DC94-crest','DCF4-front','DCF4-pyza',
    'DCF4-door','DCF4-shutters','DCF4-corner','DCF4-gable',
    'DCF4-end','DCF4-lane','DCF4-loft','DCF4-tile',
    'DCF4-yard','DCF4-steps','DCF4-numeral','DCF4-counter',
    'DCF4-menu','DCF4-north','DCF4-roof','DCF4-cross',
    'DCF5-front','DCF5-west','DCF5-east','DCF5-arch',
    'DCF5-door','DCF5-party','DCF5-upper','DCF5-tile',
    'DCF5-westwall','DCF5-back','DCF5-glass','DCF5-planks',
    'DCF5-stara','DCF5-gable','DCF5-service',
))
C143_DETAILS=frozenset('historic-'+name for name in (
    'E094-yard','E094-return','E6DF-upright',
    'E6DF-south','E6DF-link','E6DF-planters','E6DF-lettering','E6DF-sign',
    'E6DF-step','E6DF-shop','E6DF-dormer','E6DF-gable','E6DF-east',
    'E6DF-roof','E6DF-full','E6DF-facade','E6DF-portal','E6DF-annex',
    'E6DF-windows','E6DF-return','E094-north','E094-shop','E094-angle',
    'E094-szeroka','E094-cross','E094-gable','E094-passage','E094-rear',
    'E094-top','E094-cornice','E094-west','E094-long','E094-door',
    'E094-plate','E094-gate','E094-local','E094-relief','E094-dish',
))

C139_DETAILS=frozenset('historic-'+name for name in (
    'E08D-heritage','E08D-side','E08D-wall','E08D-sign','E08D-front',
    'E08D-entry','E08D-shutters','E08D-street','E08D-roof','E08D-plaque',
    'E08D-terrace','E08D-north','E08D-centre','E08D-steps','E08D-plinth',
    'E08D-landing','E08D-overhead','DCF7-east','DCF7-gate','DCF7-centre',
    'DCF7-shop','DCF7-west','DCF7-north','DCF7-crest','DCF7-roof',
    'DCF7-arch','DCF7-wing','DCF7-rear','DCF7-oblique','DCF7-yard',
    'DCF7-yardroof'))

C137_DETAILS=frozenset('historic-'+name for name in (
    'E090-doors','E090-hinges','E090-plaque','E090-front','E090-roof','E090-link','E090-west',
    'E08F-bima','E08F-stair','E08F-grille','E08F-north','E08F-roof','E08F-front','E08F-entry','E08F-lane',
    'E08F-gallery','E08F-view','E08F-eaves','E08F-back',
    'E090-wing','E090-gable','E090-alley','E090-join','E090-path','E08F-side'))

def garden_transition(original,images):
    # The old door is now inside the garden wall. Only this one camera moves.
    for index,x,z in [(original,381.738,-122.195),(images,368.189,-141.67)]:
        ensure(GARDEN_DOOR in index,'missing garden detail')
        fields=index[GARDEN_DOOR][1]
        point=fields[0]
        ensure(abs(point[0]-x)<.0001 and abs(point[2]-z)<.0001 and
               4.65<point[1]<5.6 and fields[2]==43.,'unexpected garden camera')
    ensure(original[GARDEN_DOOR][1][3:]==images[GARDEN_DOOR][1][3:],'garden profile changed')

def new_baselines(original,images,ids,new_ids,details=False,relocate=False,garden=False,returns=False,waska=False,court=False,passage=False,skwer=False,heritage=False,hotel=False,weks=False,bibi=False,zakatna=False,sightlines=False,corner=False,rear=False,bima_row=False,stara=False,fronts=False,gallery=False,market20=False):
    """Only allow complete, explicitly requested baseline sets on new lots."""
    ensure(not set(ids).intersection(new_ids),'baseline-only lot cannot receive a review')
    ensure(len(new_ids)==len(set(new_ids)) and all(key.isalnum() for key in new_ids),'baseline-only ids')
    additions={'views/'+pid+'-'+view for pid in new_ids for view in VIEWS|{'control'}}
    if 'E0B2' in new_ids:
        ensure('E0B3' in new_ids or ('E0B3' in ids and KAP12_DETAILS<=set(original)),
               'keep Kapitulna 12 before adding 14')
        additions.update(KAP14_DETAILS)
    if 'E0B3' in new_ids:
        ensure('DC66' in new_ids or ('DC66' in ids and KAP10_DETAILS<=set(original)),
               'keep Kapitulna 10 before adding 12')
        additions.update(KAP12_DETAILS)
    if 'DC66' in new_ids:
        ensure('E0B4' in ids and KAP8_DETAILS<=set(original),'keep Kapitulna 8 before adding 10')
        additions.update(KAP10_DETAILS)
    if 'E0B4' in new_ids:
        ensure('D7CD' in new_ids or ('D7CD' in ids and KAP9_DETAILS<=set(original)),
               'keep Kapitulna 9 before adding 8')
        additions.update(KAP8_DETAILS)
    if 'D7CD' in new_ids:
        ensure('D72C' in new_ids or ('D72C' in ids and KAP11_DETAILS<=set(original)),
               'keep Kapitulna 11 before adding 9')
        additions.update(KAP9_DETAILS)
    if 'D72C' in new_ids:
        ensure({'DDB4','D7CC'}<=set(ids) and (KAP13_DETAILS|WING15_DETAILS)<=set(original),
               'keep C194 before adding Kapitulna 11')
        additions.update(KAP11_DETAILS)
    if 'D7CC' in new_ids:
        ensure('DDB4' in new_ids or ('DDB4' in ids and WING15_DETAILS<=set(original)),
               'keep Stara before adding Kapitulna')
        additions.update(KAP13_DETAILS)
    if 'DDB4' in new_ids:
        ensure({'E08E','D76E','E08C','E08B'}<=set(ids) and
               (SCHOOL_DETAILS|RYBNY9_DETAILS|PHARMACY_DETAILS|PIEKARSKA_DETAILS)<=set(original),
               'keep C189 views before adding Stara')
        additions.update(WING15_DETAILS)
    if 'E08E' in new_ids:
        ensure({'DD17','DDE6','DDB2'}<=set(ids) and C182_DETAILS<=set(original),
               'keep Zydowska 3 to 7 before adding Rybny 8')
        additions.update(SCHOOL_DETAILS)
    if 'E08B' in new_ids:
        ensure({'DD17','DDE6','DDB2'}<=set(ids) and C182_DETAILS<=set(original),
               'keep Zydowska 3 to 7 before adding Piekarska')
        additions.update(PIEKARSKA_DETAILS)
    if 'D76E' in new_ids:
        ensure({'DD17','DDE6','DDB2'}<=set(ids) and C182_DETAILS<=set(original),
               'keep Zydowska 3 to 7 before adding Rybny 9')
        additions.update(RYBNY9_DETAILS)
    if 'E08C' in new_ids:
        ensure({'DD17','DDE6','DDB2'}<=set(ids) and C182_DETAILS<=set(original),
               'keep Zydowska 3 to 7 before adding pharmacy')
        additions.update(PHARMACY_DETAILS)
    if market20:
        ensure('D7CD' in ids and KAP9_DETAILS<=set(original),'retain Kapitulna 9 before adding the front')
        additions.update(SQUARE20_DETAILS)
    if gallery:
        ensure('E0B4' in ids and KAP8_DETAILS<=set(original),'retain passage and first balcony')
        additions.update(GALLERY8_DETAILS)
    if fronts:
        ensure({'DDB4','D7CC'}<=set(ids) and (KAP13_DETAILS|WING15_DETAILS)<=set(original),
               'preserve both rear wings before adding the square')
        additions.update(SQUARE15_DETAILS|SQUARE19_DETAILS)
    if stara:
        ensure(not any((details,relocate,garden,returns,waska,court,passage,skwer,heritage,hotel,weks,bibi,zakatna,sightlines,corner,rear,bima_row))
               and set(new_ids)=={'DD17','DDE6','DDB2'} and {'D828','DCFA','DCF9','DCF8'}<=set(ids)
               and C174_DETAILS<=set(original),'retain Zydowska 9 to 15 before adding 3 to 7')
        additions.update(C182_DETAILS)
    if bima_row:
        ensure(not any((details,relocate,garden,returns,waska,court,passage,skwer,heritage,hotel,weks,bibi,zakatna,sightlines,corner,rear))
               and set(new_ids)=={'D828','DCFA','DCF9','DCF8'} and 'DCF7' in ids
               and C169_DETAILS<=set(original),'retain Zakatna and no. 17 before adding Zydowska 9 to 15')
        additions.update(C174_DETAILS)
    if rear:
        ensure(not new_ids and not any((details,relocate,garden,returns,waska,court,passage,skwer,heritage,hotel,weks,bibi,zakatna,sightlines,corner))
               and {'DCEF','DCF0','DCF1','DCF2'}<=set(ids)
               and (C163_DETAILS|C158_DETAILS)<=set(original),
               'retain Wekslarska fronts before adding the Zakatna returns')
        additions.update(C169_DETAILS)
    if corner:
        ensure(sightlines and not any((details,relocate,garden,returns,waska,court,passage,skwer,heritage,hotel,weks,bibi,zakatna))
               and {'D9A4','DC39','DC38','DC37','DCF6'}<=set(ids)
               and set(new_ids)=={'DCEF','DCF0','DCF1','DCF2'},
               'retain C157 pairs and add four Wekslarska baselines')
        additions.update(C163_DETAILS)
    if sightlines:
        ensure({'DC37','DC38','DCF6'}<=set(ids) and C157_DETAILS<=set(original),
               'supplemental views require C157 and both courtyard lots plus DCF6')
        additions.update(C158_DETAILS)
    if zakatna:
        ensure(not any((details,relocate,garden,returns,waska,court,passage,skwer,heritage,hotel,weks,bibi,new_ids)) and
               {"D9A4","DC39","DC38","DC37","E6DF","DCF7"}<=set(ids),
               'retain adjoining pairs along Wekslarska and the hotel passage')
        additions.update(C157_DETAILS)
    if bibi:
        ensure(not any((details,relocate,garden,returns,waska,court,passage,skwer,heritage,hotel,weks,new_ids)) and
               {"DCF3","DCF4","DCF5","D9A4","DC39","DCF7"}<=set(ids),
               'require retained pairs on both sides of the lane and Wekslarska')
        additions.update(C151_DETAILS)
    if weks:
        ensure(not any((details,relocate,garden,returns,waska,court,passage,skwer,heritage,hotel)) and
               {"E6DF","E094","DC35","DC36","BP4","DCF3"}<=set(ids) and
               set(new_ids)=={'DC94','DCF4','DCF5','D9A4','DC39','DC38','DC37'},
               'require all seven new lots and the retained pairs at Brama Pilznenska')
        additions.update(C146_DETAILS)
    if hotel:
        ensure(not any((details,relocate,garden,returns,waska,court,passage,skwer,heritage,new_ids)) and
               {"E6DF","E094","DC35","DC36","BP4","DCF3"}<=set(ids),
               'the hotel and corner need matched views of both streets and neighbours')
        additions.update(C143_DETAILS)
    if heritage:
        ensure(not any((details,relocate,garden,returns,waska,court,passage,skwer)) and
               {"E08D","DCF7","E7C8","DCF6","DCF3","E08F","DD16"}<=set(ids),
               'the walls of the centre and the arch need original pairs on both streets')
        additions.update(C139_DETAILS)
    if skwer:
        ensure(not any((details,relocate,garden,returns,waska,court,passage)) and
               {"E090","E08F","E091","E7C8","DD16"}<=set(ids),
               'the approach from the synagogue square needs its original pairs')
        additions.update(C137_DETAILS)
    if passage:
        ensure(not any((details,relocate,garden,returns,waska,court)) and
               {"E091","DD16","DCF6","DCF3","E092","DC35","DC36"}<=set(ids),
               'the passage survey must retain neighbours and the three Wekslarska entries')
        additions.update(C134_DETAILS)
    if court:
        ensure(not any((details,relocate,garden,returns,waska)) and {'DB73','E7C8','DC35','DC36'}<=set(ids),
               'court and Wekslarska views require the C129 pairs')
        additions.update(C131_DETAILS)
    if waska:
        ensure(not any((details,relocate,garden)) and {'DB72','D7A6','DB73','DB74'}<=set(ids),
               'gallery views need all four existing sets')
        additions.update(C127_DETAILS)
    if returns:
        ensure(not any((details,relocate,garden)) and {'DCF3','DC36','E092'}<=set(ids),
               'street returns need all three original pairs')
        additions.update(C126_DETAILS)
    if garden:
        ensure(not details and not relocate and 'E092' not in ids and 'E092' not in new_ids
               and 'BP4' in ids and GARDEN_DOOR in original,'garden migration scope')
        original=set(original)-{GARDEN_DOOR}
        additions.update(C125_DETAILS|{GARDEN_DOOR})
    if relocate:
        ensure(not details and 'BP4' in new_ids and OLD_JUNCTION in original and OLD_JUNCTION not in images,
               'junction migration only when introducing BP4')
        original=set(original)-{OLD_JUNCTION}
        additions.add(NEW_JUNCTION)
    if details:
        additions.update(C121_DETAILS)
    ensure(not additions.intersection(original),'baseline already exists')
    ensure(set(images)==set(original)|additions,'missing or unexpected camera(s)')
    return sorted(additions)

def evidence(folder, before, ids, use_startup=False, baseline_only=(), details=False, relocate=False, garden=False, returns=False, waska=False, court=False, passage=False, skwer=False, heritage=False, hotel=False, weks=False,bibi=False,zakatna=False,sightlines=False,corner=False,rear=False,bima_row=False,stara=False,fronts=False,gallery=False,market20=False):
    from PIL import Image, ImageStat
    isolation=json.loads((folder/"isolation.json").read_bytes())
    ensure(engine660.focus_test(isolation),"window isolation")
    log=(folder/"historic.log").read_text("utf-8-sig")
    errors=[line[:140] for line in log.splitlines() if line.startswith(("ERROR:", "SCRIPT ERROR:", "NO FLOOR", "QA FAIL"))]
    ensure(not errors,errors[:8])
    ensure('"E7C8": 20' in log and "TW_BIMA perimeter 84 blocked []" in log,"retired survey or perimeter")
    entries=entry_checks.check(log)
    images=historic_report.cameras(folder)
    original=historic_report.cameras(before)
    additions=new_baselines(original,images,ids,baseline_only,details,relocate,garden,returns,waska,court,passage,skwer,heritage,hotel,weks,bibi,zakatna,sightlines,corner,rear,bima_row,stara,fronts,gallery,market20)
    retired=[OLD_JUNCTION] if relocate else []
    if garden:
        garden_transition(original,images)
        retired.append(GARDEN_DOOR)
    rows=[json.loads(line) for line in (folder/'view-0000.jsonl').read_text('utf-8-sig').splitlines() if line]
    ensure(len(rows)==len(images),"log entries")
    seen=set()
    missing=[]
    unmatched={}
    matched=[]
    for row in rows:
        key=row['id']
        ensure(engine660.valid_display(row) and row['isolated'],key)
        with Image.open(folder/(key+'.jpg')) as im:
            ensure(im.size==(1920,1080),key)
            stats=ImageStat.Stat(im.convert('L'))
            minimum=12 if key in C143_DETAILS or key in C146_DETAILS or key in C151_DETAILS or key in C157_DETAILS or key in C158_DETAILS or key in C163_DETAILS or key in C169_DETAILS or key in C174_DETAILS or key in KAP14_DETAILS or key in KAP12_DETAILS or key in KAP10_DETAILS or key in GALLERY8_DETAILS or key in KAP8_DETAILS or key in KAP9_DETAILS or key in KAP11_DETAILS or key in KAP13_DETAILS or key in SQUARE15_DETAILS or key in SQUARE20_DETAILS or key in SQUARE19_DETAILS or key in WING15_DETAILS or key in SCHOOL_DETAILS or key in PIEKARSKA_DETAILS or key in RYBNY9_DETAILS or key in PHARMACY_DETAILS or key in C182_DETAILS or (stara and key in ('views/DDE6-pedestrian','views/DD17-pedestrian')) else 3
            ensure(4<stats.mean[0]<249 and stats.stddev[0]>minimum,'flat frame '+key)
        code=hashlib.sha256(images[key][0]).hexdigest()
        ensure(code not in seen,'duplicate frame '+key)
        seen.add(code)
        if key in original and key not in retired:
            delta=[field for field,a,b in zip(historic_report.CAMERA_FIELDS,original[key][1],images[key][1]) if a!=b or b is None]
            if delta: unmatched[key]=delta
            else: matched.append(key)
    for pid in ids:
        for view in sorted(VIEWS):
            key='views/'+pid+'-'+view
            if key not in images:missing.append(key)
    return dict(access=entries,frames=len(rows),baseline_only=additions,baseline=len(original),retired=retired,matched=len(matched),mismatches=unmatched,
                missing=missing,public_views={pid:sorted(k for k in VIEWS if 'views/'+pid+'-'+k in matched) for pid in ids},
                isolation_samples=isolation['foreground_samples'],seconds=round(isolation['seconds'],2),
                bima_perimeter=84,market=startup_market(folder,log) if use_startup else market_probe(log),walowa=audit(log),
                median_draw_calls=median(r['draw_calls'] for r in rows),
                median_triangles=median(r['triangles'] for r in rows))

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('folder',type=Path)
    parser.add_argument('before',type=Path)
    parser.add_argument('ids',help='Comma-separated lot IDs')
    parser.add_argument('--output',type=Path)
    parser.add_argument('--startup-market',action='store_true',help='Use unpacked/menu.log for gestures when absent from the capture run')
    parser.add_argument('--baseline-only',default='',help='Extra lots for the next comparison only, seven views per ID')
    parser.add_argument('--c121-details',action='store_true',help='First complete supplemental set for DAC2, DBAB, BP4')
    parser.add_argument('--bp4-junction',action='store_true',help='Retire the view inside BP4 and start the east junction baseline')
    parser.add_argument('--c125-garden',action='store_true',help='Start garden detail and new street baselines after C124')
    parser.add_argument('--c126-returns',action='store_true',help='First street-level views of DCF3, DC36 and E092')
    parser.add_argument('--c127-waska',action='store_true',help='First detailed galleries and Bima paths')
    parser.add_argument('--c131-court',action='store_true',help='First detailed upper landing, gallery and Wekslarska views')
    parser.add_argument('--c134-passage',action='store_true',help='First detailed views at Zydowska 18-20')
    parser.add_argument('--c137-skwer',action='store_true',help='First detailed views at Zydowska 12 and 16')
    parser.add_argument('--market20',action='store_true',help='First front views of Rynek 20')
    parser.add_argument('--kap-gallery',action='store_true',help='First views of both balconies at Kapitulna 8')
    parser.add_argument('--market-fronts',action='store_true',help='First street views of retained market wings')
    parser.add_argument('--c182-stara',action='store_true',help='First views of Zydowska 3 to 7 plus two details at 9')
    parser.add_argument('--c174-bima-row',action='store_true',help='First views of Zydowska 9 through 15')
    parser.add_argument('--c169-rear',action='store_true',help='First views at Zakatna 2, 4, 6 and 8')
    parser.add_argument('--c163-corner',action='store_true',help='First integrated views at Wekslarska 1, 3, 5 and 7')
    parser.add_argument('--c158-sightlines',action='store_true',help='Retain earlier pairs and add three unobstructed checks')
    parser.add_argument('--c157-zakatna',action='store_true',help='Wekslarska 11 to 15 and the hotel passage')
    parser.add_argument('--c151-bibi',action='store_true',help='First courtyard, Bibi Sary and Fornax details')
    parser.add_argument('--c146-weks',action='store_true',help='First views at Wekslarska and the ticket office')
    parser.add_argument('--c143-hotel',action='store_true',help='First detailed views at Zakatna 19 and Brama Pilznenska 5')
    parser.add_argument('--c139-heritage',action='store_true',help='First detailed views at Zydowska 8 and 17')
    opt=parser.parse_args()
    report=evidence(opt.folder,opt.before,opt.ids.split(','),opt.startup_market,
                    opt.baseline_only.split(',') if opt.baseline_only else [], opt.c121_details,opt.bp4_junction,opt.c125_garden,opt.c126_returns,opt.c127_waska,opt.c131_court,opt.c134_passage,opt.c137_skwer,opt.c139_heritage,opt.c143_hotel,opt.c146_weks,opt.c151_bibi,opt.c157_zakatna,opt.c158_sightlines,opt.c163_corner,opt.c169_rear,opt.c174_bima_row,opt.c182_stara,opt.market_fronts,opt.kap_gallery,opt.market20)
    print({k:v for k,v in report.items() if k!='public_views'})
    if opt.output:opt.output.write_text(json.dumps(report,indent=2)+'\n','utf8')
    ensure(not report['missing'],'missing view(s)')
    ensure(not report['mismatches'],'camera settings changed')
    ensure(report['matched']==report['frames']-len(report['baseline_only'])==report['baseline']-len(report['retired'])>0,'unpaired camera(s)')
