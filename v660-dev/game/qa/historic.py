"""Reproducible inventory of the C109 study area. Coordinates are Godot X/Z in metres."""
import argparse
import csv
import json
import math
import re
import xml.etree.ElementTree as ET
from collections import Counter, defaultdict
from pathlib import Path

GAME = Path(__file__).resolve().parents[1]
DOC = GAME / 'docs/v660'
ASSETS = GAME / 'v660'
# World (x,z) -> image (u,v), approximate points picked from the supplied 936x663 crop.
ANCHORS = {
    'Ratusz': (239.03, -81.47, 486, 377),
    'Katedra': (149.41, -144.41, 303, 237),
    'Rybna / Wałowa': (281.031, -240.384, 584, 49),
    'Bima': (327.57, -177.61, 691, 172),
    'Szeroka / Wałowa': (419.39, -124.501, 877, 307),
    'Taras': (221.839, 23.713, 439, 619),
    'Rynek NW': (193.806, -105.227, 390, 328),
    'Rynek SW': (215.308, -46.058, 431, 451),
    'Basteja': (207.96, -215.43, 431, 95),
    'Kupiecka': (354.77, -221.30, 748, 88),
}
SECTORS = dict(A='Rynek', B='Katedra', C='Dzielnica żydowska', D='Wałowa',
               E='Wielkie Schody', F='Sobieskiego', G='Burek i Targowa')
LIMITS = {'A+': 90, 'A': 85, 'B': 80, 'C': 70}
EXTRA = {
    'DABB': ('Wałowa 30', 'D', 'A', 'Kadr z 24.09.2015. Rytm 2+1+4+1+2, cztery kartusze, brązowa stolarka, falisty szczyt, czerwona blacha. Zweryfikować stan po remoncie.', []),
    'DABA': ('Wałowa 32', 'D', 'A', 'Kadr z 24.09.2015. Rytm 2+1+1+2+2, narożnik z blendami, jasny tynk w pasy, fryz arkadkowy i szary dach.', []),
    'E7C8': ('Bima Starej Synagogi', 'C', 'A+', 'Cztery ceglane podpory, łuki, fragmenty stiuku. Odrębny dach z 1987 r. na smukłych słupach.',
             ['https://www.openstreetmap.org/node/4960518857', 'https://www.it.tarnow.pl/object/bima/',
              'https://visitmalopolska.pl/obiekt/-/poi/tarnow-bima', 'https://neshomaproject.org/about',
              'https://ricardo1.flog.pl/wpis/12304908/bima-synagogi-starej-w-tarnowie']),
    'D7D1': ('Ratusz • Rynek 1', 'A', 'A+', '18 m do attyki, wieża 30 m, 28 blend, 14 maszkaronów. Kamienne wsporniki ganku i Pogoń na szczycie.',
             ['https://www.it.tarnow.pl/atrakcje/tarnow/zabytki-i-atrakcje/tarnow-renesansowy/',
              'https://www.tarnow.pl/Turystyka-i-sport/Zapraszamy-do-Tarnowa/Wybrane-tarnowskie-zabytki/Obiekty-zabytkowe-w-Starym-Miescie/Ratusz']),
    'D719': ('Bazylika Katedralna', 'B', 'A+', 'Przypory, maswerki, schodkowy szczyt, arkadki pod zegarem.', []),
}
MARKET = {'E3B3', 'E3B4', 'E424', 'E2B5', 'DDC3'}
BASTEJA = [213.57, -234.47]
MARKET_POINT = [160, 125]
BUFFER = 12  # m, >2 times the landmark RMS

def read(path):
    return json.loads(path.read_bytes())

def rows(path):
    with path.open(encoding='utf-8-sig', newline='') as f:
        yield from csv.DictReader(f)

def fit():
    pts = [(complex(x,z), complex(u,v)) for x,z,u,v in ANCHORS.values()]
    m, n = [sum(a)/len(a) for a in zip(*pts)]
    ratio = sum((x-m).conjugate()*(y-n) for x,y in pts)/sum(abs(x-m)**2 for x,y in pts)
    offset = n-m*ratio
    error = math.sqrt(sum(abs(ratio*x+offset-y)**2 for x,y in pts)/len(pts))/abs(ratio)
    corners = [(p-offset)/ratio for p in (0j,936,936+663j,663j)]
    return dict(corners=[[round(x.real,3), round(x.imag,3)] for x in corners],
                rms_m=round(error,3), px_per_m=round(abs(ratio),4), anchors=ANCHORS)

BOUNDS = fit()
def box(poly):
    xs,zs = zip(*poly)
    return min(xs), min(zs), max(xs), max(zs)

def overlap(a,b):
    return a[0]<=b[2] and a[1]<=b[3] and b[0]<=a[2] and b[1]<=a[3]

def inside(p,poly):
    x,z = p
    return sum((b>z)!=(d>z) and x < a+(c-a)*(z-b)/(d-b)
               for (a,b),(c,d) in zip(poly,poly[1:]+poly[:1]))%2 == 1

def scope(poly):
    a,b,c,d = box(BOUNDS['corners'])
    bounds = box(poly)
    return (overlap(bounds, (a-BUFFER,b-BUFFER,c+BUFFER,d+BUFFER)) or
            overlap(bounds, (44, -30, 225, 77)) or overlap(bounds, (93, 73, 240, 178)))

def line_distance(p,a,b):
    dx,dz = b[0]-a[0], b[1]-a[1]
    t = min(1,max(0, ((p[0]-a[0])*dx + (p[1]-a[1])*dz)/(dx*dx+dz*dz or 1)))
    return math.hypot(p[0]-a[0]-t*dx,p[1]-a[1]-t*dz)

def district(x,z,label,near):
    if label.startswith('Rynek'): return 'A'
    if label.startswith(('Rybna', 'Stara', 'Żydowska', 'Szeroka', 'Wekslarska', 'Kręta', 'Zakątna', 'Wąska')): return 'C'
    if label.startswith('Katedralna'): return 'F'
    if 'Katedralny' in label or 'Kapitulna' in label: return 'B'
    if 'Bernardyńska' in label or 'Wielkie Schody' in label: return 'E'
    if label.startswith('Targowa'): return 'G'
    if 'Wałowa' in label or label=='Basteja' or near<=11: return 'D'
    if z>70 and 82<x<=240 or (z>0 and 50<x<194): return 'G'
    if z>68 and x>240: return 'E'
    if z>30-0.27*(x-90) and x>179: return 'E'
    if z<-198 or (x>360 and z<-150) or (x<135 and z< -155) or x>402 and z<-100: return 'D'
    if 171<x<310 and -153<z<-32: return 'A'
    if x>=270: return 'C'
    if z< -115 or z< -63 and 98<x<198: return 'B'
    return 'F'

def project(n):
    x = (float(n.get('lon'))-20.985)*71648.9
    y = (float(n.get('lat'))-50.0118)*111175
    return [round(.9992*x-.02653*y,3), round(-.9992*y-.02653*x,3)]

def osm_audit(gis):
    """Check independent OSM outlines against the combined project inventory.
    Numeric IDs with incomplete tags and non-building land uses are not buildings.
    An uncovered outline is only a candidate, never proof that a building is missing.
    """
    sources = {}
    address_nodes = {}
    for path in sorted(gis.rglob('*.osm')):
        tree = ET.parse(path)
        coords = {p.get('id'):project(p) for p in tree.findall('node')}
        for node in tree.findall('node'):
            tags = {t.get('k'):t.get('v') for t in node.findall('tag')}
            if tags.get('addr:street') and tags.get('addr:housenumber') and scope([coords[node.get('id')]]):
                address_nodes[node.get('id')] = [coords[node.get('id')],tags['addr:street']+' '+tags['addr:housenumber']]
        for way in tree.findall('way'):
            tags = {t.get('k'):t.get('v') for t in way.findall('tag')}
            if tags.get('building','no') in ('no','ruins','demolished') and tags.get('name')!='Burek':
                continue
            poly = [coords[n.get('ref')] for n in way.findall('nd') if n.get('ref') in coords]
            if len(poly)<4 or poly[-1]!=poly[0] or not scope(poly): continue
            key = way.get('id')
            row = dict(osm=key, poly=poly[:-1], stamp=way.get('timestamp',''),
                       label=' '.join(tags.get('addr:'+k,'') for k in ('street','housenumber')).strip(),
                       kind=tags.get('building',tags.get('amenity')))
            if row['stamp'] >= sources.get(key,{}).get('stamp',''):
                sources[key] = row
    parcels = [(k,p,box(p)) for k,p,*_ in read(ASSETS/'parcels.json') if k!='D647']
    result = dict(total=len(sources), unmatched=[], multiple={}, market=[], matched=0, reverse={},fringe=[])
    included = {k for k,p,_ in parcels if scope(p)}
    aliases = read(ASSETS/'aliases.json')
    reverse = defaultdict(list)
    for k,item in sorted(sources.items()):
        p = item['poly']
        if k=='1013386040':
            result['market']=p
            continue
        a,b,c,d = bounds = box(p)
        # 12 x 12 stratified interior samples, excluding exterior of concave outlines
        pts = [(a+(c-a)*(i+.5)/12,b+(d-b)*(j+.5)/12) for i in range(12) for j in range(12)]
        pts = [s for s in pts if inside(s,p)]
        matches = {}
        for pid,other,bounds2 in parcels:
            if not overlap(bounds,bounds2): continue
            frac = sum(inside(s,other) for s in pts)/(len(pts) or 1)
            owner = aliases.get(pid,pid)
            if frac>.12: matches[owner] = max(matches.get(owner,0),round(frac,2))
        if not matches:
            result['unmatched'].append(item)
        elif len(matches)>1:
            result['multiple'][k] = matches
        else:
            result['matched'] += 1
        for pid in matches: reverse[pid].append(k)
    result['nodes'] = {}
    for key,poly,bounds in parcels:
        if key in aliases: continue
        selected = {i:label for i,(pt,label) in address_nodes.items()
                    if overlap(box([pt]),bounds) and inside(pt,poly)}
        if selected: result['nodes'][key] = selected
    result['fringe'] = sorted(set(reverse)-included)
    result['reverse'] = {key:vals for key,vals in reverse.items() if len(vals)>1}
    return result


def route(ways):
    # Stay on Wałowa at the gallery, never enter the spur to the bastion.
    points = ways['173046745'][2][::-1] + ways['173042486'][2][-2::-1]
    a,b = next(
        (a,b) for a,b in zip(points,points[1:]) if a[0]<=213.57<=b[0])
    z = a[1]+(b[1]-a[1])*(213.57-a[0])/(b[0]-a[0])
    return [[213.57,round(z,3)]]+[p for p in points if p[0]>213.57]

def along(p,walk):
    at = 0
    best = None
    for a,b in zip(walk,walk[1:]):
        dx,dz = b[0]-a[0], b[1]-a[1]
        x,z = p[0]-a[0],p[1]-a[1]
        length = math.hypot(dx,dz)
        distance = line_distance(p,a,b)
        if best is None or distance<best[0]:
            best = (distance,round(at+min(length,max(0,(x*dx+z*dz)/length)),1),
                    'L' if dx*z-dz*x<0 else 'P')
        at += length
    return best

def inventory():
    ways = read(ASSETS/'ways.json')
    walk = route(ways)
    osm = read(DOC/'historic_osm.json')
    aliases = read(ASSETS/'aliases.json')
    profiles = {a['id']:a for a in rows(DOC/'building_policy.csv')}
    existing = {k:p for k,p,*_ in read(ASSETS/'parcels.json')}
    photos = defaultdict(list)
    for path in sorted(DOC.glob('architecture-*AT.csv')):
        for v in rows(path):
            photos[aliases.get(v['id'],v['id'])].extend(re.findall(r'https?://[^\s|]+', v['reference_urls']))
    items = {}
    groups = defaultdict(list)
    for row in rows(DOC/'building_inventory.csv'):
        groups[row['physical_id']].append(row)
    for pid,records in groups.items():
        if pid not in osm['fringe'] and not any(scope(json.loads(r['footprint_xz'])) for r in records): continue
        r = next(r for r in records if r['id'] not in aliases)
        poly = json.loads(r['footprint_xz'])
        x,z = float(r['x_east']),float(r['z_south'])
        near = min(line_distance(p,a,b) for key in ('173046744','173046745','173042486')
                   for a,b in zip(ways[key][2],ways[key][2][1:]) for p in poly)
        addr = next((v['address'] for v in records if v['address']), '')
        nodes = osm['nodes'].get(pid,{})
        addresses = sorted(set(nodes.values()),key=lambda label:(not label.startswith('Wałowa'),label))
        if not addr: addr = ' / '.join(addresses)
        sec = district(x,z,addr,near)
        tier = 'C' if profiles[pid]['approximation_eligible']=='True' else 'B'
        if sec=='A' or pid in MARKET or profiles[pid]['minimum']=='85' or addr.startswith('Wałowa') or near<9:
            tier = 'A'
        refs = [v['reference'] for v in records if v['reference'].startswith('http')] + photos[pid]
        refs.extend('https://www.openstreetmap.org/node/'+node for node in nodes)
        weks_numbers={'DCF2':1,'DCF1':3,'DCF0':5,'DCEF':7,'D9A4':9,'DC39':11,'DC38':13,'DC37':15}
        if pid in weks_numbers:
            # Municipal register, entries 781, 782, 784 and 786-790. Each lot has two addresses.
            number=weks_numbers[pid]
            addresses=list(dict.fromkeys([f'Wekslarska {number}',f'Zakątna {number+1}',*addresses]))
            addr=' / '.join(addresses[:2])
            refs.append('https://tarnow.pl/content/download/403412/file/POG_Tarn%C3%B3w_uzasadnienie.pdf#page=60')
        if pid=='DCF3':
            # Import label retained as a search alias for archived captures.
            addr='Kręta 10'
            addresses=[addr,'Wekslarska 10']
            refs.append('https://fotopolska.eu/1488/1488652/Tarnow_Kreta_10.jpg')
        if pid=='DC94':
            addr='Brama Pilzneńska 3'
            addresses=[addr]
            refs.append('https://komunikacja.tarnow.pl/kontakt/')
        if pid=='E094':
            addr='Brama Pilzneńska 5'
            addresses=[addr]
            refs.extend(['https://mzb.tarnow.pl/user_files/files/lokuz/ogloszenie_lu_2025_12_03.pdf',
                         'https://gabinetytarnow.pl/gabinety/przestrzen-biurowa/31-2/'])
        if pid=='E6DF':
            addr='Zakątna 19'
            addresses=[addr]
            refs.append('https://www.it.tarnow.pl/object/aparthotel-zakatna/')
        if pid=='E08D':
            # The imported node for no. 7 does not identify the centre's entrance.
            addresses=['Plac Rybny 5','Żydowska 8']
            addr=' / '.join(addresses)
            refs.extend(['https://kirkut-tarnow.pl/en/contact/', 'https://mzb.tarnow.pl/strona/39-zydowska'])
        details = r['facade']
        if pid in MARKET:
            refs.append('https://www.openstreetmap.org/way/1013386040')
            refs.append('https://www.inyourpocket.com/tarnow/burek-square_96044v')
            details = 'Burek. Stalowa kratownica, łukowy dach, drewniane blaty i ażurowe skrzynki. Pawilony z dachówką i pasiastymi markizami.'
            sec = 'G'
        if pid in EXTRA:
            addr,sec,tier,details,more = EXTRA[pid]
            refs.extend(more)
        warnings = []
        if pid not in existing: warnings.append('Brak obrysu w parcels.json')
        elif poly!=existing[pid]: warnings.append('Obrys różni się od parcels.json')
        if not r['scene_node']: warnings.append('Sprawdzić przypisanie geometrii do obrysu')
        if r['source']=='Aerial/plan estimate': warnings.append('Obrys szacowany z planu')
        if pid in osm['reverse']: warnings.append('Kilka obrysów OSM na jeden model • '+', '.join(osm['reverse'][pid]))
        for source,sites in osm['multiple'].items():
            if pid in sites: warnings.append('Jeden obrys OSM na kilka modeli • '+source)
        if not r['floors'] and pid not in ('D7D1','DABB','DABA','DBAB','E7C8'): warnings.append('Zweryfikować kondygnacje')
        dist,station,side = along((x,z),walk)
        path = [station,side] if min(along(p,walk)[0] for p in poly)<32 else None
        items[pid] = dict(id=pid, address=addr, addresses=addresses, area=sec, tier=tier, poly=poly, pos=[x,z], route=path,
                          ids=[v['id'] for v in records], source=r['source'], node=r['scene_node'],
                          height=float(r['height_m']) if r['height_m'] else None,
                          floors=2 if pid=='D7D1' else 3 if pid in ('DABA','DABB','DBAB') else int(r['floors']) if r['floors'] else None,
                          details=details, refs=list(dict.fromkeys(refs)), warnings=warnings,
                          legacy=r['issues'], kind='archive' if pid=='D647' else 'model')
    # Supplemental lot outside the frozen 985-record import.
    outline=BP4_OUTLINE
    items['BP4']=dict(id='BP4',address='Brama Pilzneńska 4',addresses=['Brama Pilzneńska 4'],
         area='D',tier='A',poly=outline,pos=[400.87,-134.22],route=list(along((400.87,-134.22),walk)),
         ids=['BP4'],source='Estimated fit to cadastral envelope 126301_1.0228.121_BUD',
         node='OldTownEast/Lot_BP4',height=15.1,floors=3,
         details='Dwie elewacje po pięć osi, zegar słoneczny i brama od strony Rynku.',
         refs=['https://gabinetytarnow.pl/zegar/',
               'https://gabinetytarnow.pl/wp-content/uploads/2025/04/Kamienica-z04-1024x768.jpg'],
         warnings=['Szacowany obrys, cofnięcie przy E092, dach, podwórze i pozycja furtki.'],
         legacy='',kind='model')
    for candidate in osm['unmatched']:
        p = candidate['poly']
        a,b,c,d = box(p)
        key = 'missing-'+candidate['osm']
        items[key] = dict(id=key,address=candidate['label'],area='D',tier='B',poly=p,
                          pos=[round((a+c)/2,3),round((b+d)/2,3)],route=None,
                          ids=['osm-'+candidate['osm']],source='OSM '+candidate['stamp'],node='',
                          height=None,floors=None,details='',legacy='',
                          refs=['https://www.openstreetmap.org/way/'+candidate['osm']],
                          warnings=['Brak pokrycia w parcels.json. Sprawdzić w scenie i na zdjęciu.'],
                          kind='candidate')
    return items

def geometry():
    ways = read(ASSETS/'ways.json')
    lines = [[s,t,q] for s,t,q,*_ in ways.values() if overlap(box(q),(-20,-320,485,210))]
    return dict(bounds=BOUNDS, roads=lines, walk=route(ways), bastion=BASTEJA, burek=MARKET_POINT,
                osm=read(DOC/'historic_osm.json'), areas=SECTORS, limits=LIMITS)


STATE = DOC/'historic_state.json'
CRITERIA = dict(shape=20, facade=20, openings=15, roof=10, ground=10,
                materials=10, details=5, surroundings=5, technical=5)
VIEWS = {'front','left','right','pedestrian','detail','street'}

def require(condition,message):
    if not condition: raise ValueError(message)

def evaluate(tier,event):
    """The reviewer must explicitly declare blockers even when the score is high."""
    scores = event['scores']
    require(scores.keys()==CRITERIA.keys(),'incomplete scorecard')
    require(all(type(v) is int and 0<=v<=CRITERIA[k] for k,v in scores.items()),'invalid rating')
    require(isinstance(event['blockers'],list),'provide blockers as an explicit list')
    total = sum(scores.values())
    passed = event['decision']=='PASS' and not event['blockers'] and total>=LIMITS[tier]
    require(event['decision'] in ('PASS','FAIL'),'decision')
    return total,passed

def next_step(item,history):
    """Replay the append-only review trail. Never infer approval from a successful probe."""
    status = 'PENDING_REFERENCE'
    current, best, last = None, None, None
    references = set()
    reviews, fixes, outstanding = [], [], []
    seen = set()
    plateau = 0
    baseline = None
    for event in history:
        action = event['action']
        require(event['note'].strip(),'empty note')
        if action=='research':
            references.update(event['refs'])
            require(all(isinstance(link,str) and link.startswith('https://') for link in references),'refs')
            status = 'PENDING_VISUAL'
        elif action=='baseline':
            require(event['evidence'].strip(),'baseline')
            baseline = event['evidence']
            status = 'IN_PROGRESS'
        elif action=='finding':
            require(event['reviewer'].strip() and event['evidence'].strip(),'reviewer and renders')
            require(event['decision'] in ('FAIL','PENDING_REFERENCE','PENDING_VISUAL','PENDING_REVIEW'),'no approval from incomplete evidence')
            total = evaluate(item['tier'],event)[0] if event.get('scores') else None
            status = event['decision']
            last = dict(score=total,revision=event['revision'],reviewer=event['reviewer'],
                        decision=status,note=event['note'],blockers=event['blockers'],evidence=event['evidence'])
            reviews.append(last)
            outstanding.extend(event['blockers'])
        elif action=='change':
            require(baseline and event['author'].strip() and event['revision'].strip(),'baseline, author or revision missing')
            require(event['revision'] not in seen,'identical revision')
            require(plateau<3 or event.get('strategy','').strip(),'change the reconstruction strategy')
            if event.get('strategy'): plateau = 0
            seen.add(event['revision'])
            current = event
            fixes.append(event['note'])
            status = 'PENDING_TECHNICAL'
        elif action in ('test','render','review'):
            require(current and event['revision']==current['revision'],'stale evidence')
            require(event['evidence'].strip(),'missing evidence')
            if action=='test':
                require(status=='PENDING_TECHNICAL' and type(event['ok']) is bool,'test out of order')
                status = 'PENDING_VISUAL' if event['ok'] else 'FAIL'
                if not event['ok']: outstanding.append(event['note'])
            elif action=='render':
                require(status=='PENDING_VISUAL' and event['matched'] is True,'unmatched cameras')
                require(VIEWS.issubset(event['views']),'incomplete views')
                status = 'PENDING_REVIEW' if references else 'PENDING_REFERENCE'
            else:
                require(status=='PENDING_REVIEW','missing visual/technical/reference evidence')
                require(event['reviewer'].strip() and event['reviewer'].strip().casefold()!=current['author'].strip().casefold(),'self review')
                total,passed = evaluate(item['tier'],event)
                last = dict(score=total,revision=event['revision'],reviewer=event['reviewer'],
                            decision='PASS' if passed else 'FAIL',note=event['note'],
                            blockers=event['blockers'], evidence=event['evidence'])
                plateau = plateau+1 if reviews and total<=max((r['score'] or 0) for r in reviews) else 0
                reviews.append(last)
                status = last['decision']
                if passed:
                    outstanding = []
                    if not best or total>best['score']: best = last
                else:
                    outstanding.extend(event['blockers'] or [event['note']])
        elif action=='invalidate':
            outstanding.append(event['note'])
            status = 'IN_PROGRESS'
            current = None
        else: raise ValueError(action)
    if status in ('PENDING_VISUAL','IN_PROGRESS') and not references: status = 'PENDING_REFERENCE'
    return dict(status=status, iterations=len(fixes), fixes=fixes, refs=sorted(references),
                reviews=reviews, score=last['score'] if last and status in ('FAIL','PASS') else None,
                best=best, baseline=baseline, open=outstanding, strategy=plateau>=3,
                last_revision=current['revision'] if current else None)

BP4_OUTLINE=[[393.78,-124.89],[411.134,-128.571],[407.961,-143.528],
             [391.537,-140.044],[391.973,-137.99],[391.043,-137.793]]

def snapshot(state):
    items = inventory()
    all_events = defaultdict(list)
    for event in state['events']:
        for pid in event['ids']:
            require(pid in items and items[pid]['kind']!='archive', 'unknown or archived '+pid)
            all_events[pid].append(event)
    for k,item in items.items():
        progress = next_step(item,all_events[k])
        item['refs'] = list(dict.fromkeys(item['refs']+progress.pop('refs')))
        item.update(progress)
        if item['kind']=='archive': item['status']='ARCHIVE'
    priority = {'FAIL':0, 'PENDING_REVIEW':1, 'PENDING_TECHNICAL':2,
                'IN_PROGRESS':3, 'PENDING_VISUAL':4, 'PENDING_REFERENCE':5}
    def rank(k):
        x = items[k]
        return (priority[x['status']],-LIMITS[x['tier']],x['area'],
                (x['route'] or [999])[0],x['address'] or 'Ω',k)
    pending = sorted((k for k,x in items.items() if x['status'] in priority),key=rank)
    deferred = [k for k in pending if k in state.get('blocked',{})]
    pending = [k for k in pending if k not in deferred]+deferred
    active = state.get('active')
    issues = Counter(s for item in items.values() for s in item['open'])
    return dict(registry=items, queue=pending, deferred=deferred,
                next=active if active in pending and active not in deferred else next(iter(pending),None),
                repeated={k:v for k,v in issues.items() if v>1})

def atomic_json(path,content):
    text = json.dumps(content,ensure_ascii=False,indent=2)+'\n'
    temp = path.with_suffix('.tmp')
    temp.write_text(text,encoding='utf-8')
    temp.replace(path)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--gis',type=Path,help='refresh the OSM audit from ref/TarnowWalk/geodata')
    parser.add_argument('--record',type=Path,help='append a JSON batch of independent checks')
    parser.add_argument('--state',type=Path,default=STATE)
    parser.add_argument('--report',type=Path)
    parser.add_argument('--export',type=Path,help='expanded inventory and next actions (optional)')
    parser.add_argument('--before',type=Path)
    parser.add_argument('--after',type=Path)
    parser.add_argument('--commit')
    parser.add_argument('--version')
    args=parser.parse_args()
    if args.gis:
        data = osm_audit(args.gis)
        require(data['market'] and data['total']>0,'missing OSM sources')
        atomic_json(DOC/'historic_osm.json',data)
    state = read(args.state)
    if args.record:
        events = read(args.record)
        require(isinstance(events,list),'expected a list')
        for event in events:
            require(event['ids'] and event not in state['events'],'duplicate or empty event')
            state['events'].append(event)
    result = snapshot(state)
    if args.record: atomic_json(args.state,state)
    result.update(map=geometry(), state=state, commit=args.commit or state['published'],
                  version=args.version or read(GAME/'manifest660.json')['revision'])
    if args.export: atomic_json(args.export,result)
    if args.report:
        if __package__:
            from .historic_report import render
        else:
            from historic_report import render
        render(result,args.report,args.before,args.after)
    print('Queue',len(result['queue']),'Next',result['next'],'Repeated',result['repeated'])
    print(dict(Counter(s['status'] for s in result['registry'].values())))

if __name__=='__main__': main()

