"""Rebuild the MOS survey from the two private downloads. Requires Shapely 2."""
import csv
import hashlib
import json
import sys
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path
from shapely import LineString, Point, Polygon, STRtree
from shapely.ops import substring

GAME = Path(__file__).resolve().parents[2]
DOC = GAME / 'docs/v660/moscickiego'
OUT = GAME / 'v660/moscickiego'
NAME = 'Ignacego Mościckiego'
ORIGIN = 642176.7146213592, 240167.35196226742, 214.67590379491807
SOURCE = {
    'survey.osm': 'https://api.openstreetmap.org/api/0.6/map?bbox=20.9560,50.0100,20.9840,50.0170',
    '1263.zip': 'https://opendata.geoportal.gov.pl/InneDane/Budynki3D/LOD2/1263_gml.zip',
}


def save(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, separators=(',', ':'))+'\n', 'utf8')


def project(n):
    x = (float(n.get('lon'))-20.985)*71648.9
    y = (float(n.get('lat'))-50.0118)*111175
    return [round(.9992*x-.02653*y, 3), round(-.9992*y-.02653*x, 3)]


def tags(n):
    return {e.get('k'): e.get('v') for e in n.findall('tag')}


def streets(osm):
    nodes = {n.get('id'): project(n) for n in osm.findall('node')}
    ways = {w.get('id'): ([n.get('ref') for n in w.findall('nd')], tags(w))
            for w in osm.findall('way')}
    first = ways['255877872'][0][0]
    route = [first]
    parts = []
    used = set()
    while route[-1] != '2151934879':
        options = [(i, ns, t) for i, (ns, t) in ways.items()
                   if t.get('name') == NAME and 'highway' in t and i not in used
                   and route[-1] in (ns[0], ns[-1])]
        if len(options) != 1:
            raise ValueError(('ambiguous junction', route[-1], options))
        i, ns, t = options[0]
        used.add(i)
        direction = 1 if ns[0] == route[-1] else -1
        segment = ns[::direction]
        if i == '833077265':
            segment = segment[:segment.index('2151934879')+1]
        parts.append([i, len(route)-1, len(route)+len(segment)-2, t['highway'],
                      int(t.get('lanes', 2)), direction if t.get('oneway') == 'yes' else 0])
        route.extend(segment[1:])
    axis = LineString([nodes[k] for k in route])
    junctions = set(route)
    links = []
    paths = []
    buildings = {}
    features = []
    walk_area = axis.buffer(16).union(LineString([(-1856,-322),(-1856,-260),(-1894,-267)]).buffer(12))
    # The return past the one-way fork needs the footway at the stop line.
    walk_area=walk_area.union(LineString([(-1606,-174),(-1616,-254),(-1592,-257)]).buffer(15))
    for i, (ns, t) in ways.items():
        p = [nodes[n] for n in ns]
        if len(p) < 2:
            continue
        if 'building' in t and len(p) > 3:
            shape = Polygon(p).buffer(0)
            if shape.distance(axis) <= 68 and not shape.is_empty:
                buildings[i] = shape, t
        if i in used or 'highway' not in t or t.get('area') == 'yes':
            continue
        if t['highway'] in ('footway','path','cycleway'):
            clip = LineString(p).intersection(walk_area)
            for path in getattr(clip,'geoms',[clip]):
                if path.geom_type=='LineString' and path.length>.5:
                    paths.append([i,[[round(x,3),round(z,3)] for x,z in path.coords]])
        shared = junctions.intersection(ns)
        if i=='1214613206':
            shared={'1838930843'}
        if not shared:
            continue
        road = LineString(p)
        if road.length == 0:
            continue
        positions = [road.project(Point(nodes[n])) for n in shared]
        reach = 68 if t.get('name') == 'Hodowlana' else 20
        # The short return along Szujskiego closes the block between
        # nodes 74 and 82. The direct link from 82 to 80 is eastbound.
        if i in ('173067542','173066536'):
            reach = road.length
        elif i=='209936981':
            # Only the visible frontage of 2 and 2a.
            reach=39
        elif i=='1214613206':
            reach=29
        piece = substring(road, max(0, min(positions)-reach), min(road.length, max(positions)+reach))
        links.append([i, t.get('name', ''), t['highway'],
                      [[round(x, 3), round(z, 3)] for x, z in piece.coords], t.get('oneway', '')])
    # Retain the short visible continuation through the junction.
    for i in ('833077265','173453652'):
        ns = ways[i][0]
        if i=='833077265':
            ns=ns[:ns.index(route[-1])+1]
        else:
            ns=ns[-3:]
        links.append([i, NAME, 'tertiary', [nodes[k] for k in ns], ''])
    addresses = []
    for n in osm.findall('node'):
        t = tags(n)
        if not t:
            continue
        i = n.get('id')
        p = Point(nodes[i])
        if axis.distance(p) > 90:
            continue
        if 'addr:housenumber' in t:
            addresses.append((p, t))
        if (t.get('highway') in ('bus_stop','crossing','traffic_signals','street_lamp')
                or t.get('natural') == 'tree' or t.get('amenity') in ('bench', 'waste_basket')):
            if axis.distance(p) <= 16:
                features.append([i, nodes[i], t.get('highway') or t.get('natural') or t.get('amenity'),
                                 t.get('name',''), t.get('crossing','')])
    # Municipal stop no. 44 has no bus_stop node in this OSM extract.
    features.append(['T44',[-1018.9,57.0],'bus_stop','Mościckiego 03 - Rolnicza',''])
    save(OUT/'roads.json', dict(axis=list(axis.coords), parts=parts, links=links, paths=paths, features=features))
    return axis, buildings, addresses


def lod2(path, axis):
    with zipfile.ZipFile(path) as archive:
        for name in sorted(archive.namelist()):
            if not name.endswith('.gml'):
                continue
            with archive.open(name) as f:
                for _, obj in ET.iterparse(f):
                    if not obj.tag.endswith('}Building'):
                        continue
                    full_id = obj.get('{http://www.opengis.net/gml}id')
                    def ring(face):
                        result = []
                        for pos in face.findall('.//{*}exterior//{*}pos'):
                            x, y, z = map(float, pos.text.split())
                            result.append([round(x-ORIGIN[0], 2), round(ORIGIN[1]-y, 2), round(z-ORIGIN[2], 3)])
                        return result[:-1] if result and result[0] == result[-1] else result
                    floor = obj.find('.//{*}GroundSurface')
                    p = ring(floor) if floor is not None else []
                    if p and -2110 < p[0][0] < -40 and -450 < p[0][1] < 280:
                        footprint = Polygon([v[:2] for v in p]).buffer(0)
                        if footprint.distance(axis) <= 65 and footprint.geom_type == 'Polygon':
                            faces = [[kind, ring(f)] for kind in ('Wall','Roof')
                                     for f in obj.findall('.//{*}'+kind+'Surface')]
                            yield full_id, footprint, p[0][2], faces
                    obj.clear()


def inventory(folder):
    axis, buildings, addresses = streets(ET.parse(folder/'survey.osm'))
    def load(name):
        return json.loads((GAME/'v660'/(name+'.json')).read_bytes())
    existing = {k: Polygon(p).buffer(0) for k,p,*_ in load('parcels') if len(p) >= 3}
    for group in ('blocks','infill','extended','repairs','rebase','west_fill'):
        for row in load(group):
            k, p = (row[0] if isinstance(row[0],list) else row)[:2]
            if len(p) >= 3:
                existing[k] = Polygon(p).buffer(0)
    def overlaps(p, q):
        return p.intersection(q).area / max(.1, min(p.area, q.area))
    ids = list(buildings)
    tree = STRtree([buildings[i][0] for i in ids])
    covered = set()
    rows = []
    shells = {}
    def add(key, poly, base, faces, osm_id, source):
        t = buildings.get(osm_id, (None, {}))[1]
        assigned = [a for p,a in addresses if poly.covers(p)]
        if 'addr:housenumber' in t:
            assigned.append(t)
        address = ' / '.join(sorted(set((a.get('addr:street','')+' '+a['addr:housenumber']).strip() for a in assigned)))
        point = poly.centroid
        s = axis.project(point)
        x, z = axis.interpolate(s).coords[0]
        dx, dz = axis.interpolate(min(axis.length,s+1)).coords[0]
        if s == axis.length:
            dx, dz = x, z
            x, z = axis.interpolate(s-1).coords[0]
        side = 'N' if (dx-x)*(point.y-z)-(dz-z)*(point.x-x)>0 else 'S'
        distance = poly.distance(axis)
        if distance > 42 and NAME not in address:
            return
        if (s == 0 and point.x > -152 or s == axis.length and point.x < -1896) and NAME not in address:
            return
        sector = 1+sum(s > axis.project(Point(x,z)) for x,z in
                       [(-354,29),(-612,84),(-819,83),(-1154,46),(-1475,-102),(-1797,-244)])
        heights = [v[2] for kind,ring in faces if kind == 'Roof' for v in ring]
        h = round(max(heights)-base,2) if heights else ''
        shell = 'existing' if key in existing else 'survey' if heights else 'outline'
        ring = list(poly.exterior.coords)[:-1]
        rows.append([key,address,sector,side,round(s,2),round(distance,2),round(point.x,2),round(point.y,2),
                     t.get('building',''),t.get('building:levels',''),base,h,shell,osm_id,source,json.dumps(ring,separators=(',',':'))])
        # DC72 is already on the horizon. DF0E is absent in both the
        # 2025 surface scan and cadastral data. Keep it in the ledger.
        # D6AD is for isolated QA only.
        if (shell == 'survey' and key not in ('DC72','DF0E')) or key == 'D6AD':
            shells[key] = [base, faces]
    for full, poly, base, faces in lod2(folder/'1263.zip',axis):
        matches = [(overlaps(poly,buildings[ids[i]][0]),ids[i]) for i in tree.query(poly)]
        covered.update(i for ratio,i in matches if ratio > .48)
        ratio, osm_id = max(matches, default=(0,''))
        key = full.split('-')[3]
        add(key,poly,base,faces,osm_id if ratio>.48 else '',full)
    for i,(p,t) in buildings.items():
        if i not in covered and p.geom_type=='Polygon':
            add('osm-'+i,p,'',[],i,'OSM')
    rows.sort(key=lambda r:r[4])
    if len(set(r[0] for r in rows)) != len(rows):
        raise ValueError('conflicting survey IDs')
    with (DOC/'INVENTORY.csv').open('w',encoding='utf8',newline='') as f:
        writer=csv.writer(f,lineterminator='\n')
        writer.writerow('id address sector side station gap x z type levels base height geometry osm source outline'.split())
        writer.writerows(rows)
    save(OUT/'shells.json',shells)
    print(round(axis.length,2),len(rows),len(shells))


if __name__ == '__main__':
    folder = Path(sys.argv[1])
    save(DOC/'sources.json',{k:[url,hashlib.sha256((folder/k).read_bytes()).hexdigest()] for k,url in SOURCE.items()})
    inventory(folder)
