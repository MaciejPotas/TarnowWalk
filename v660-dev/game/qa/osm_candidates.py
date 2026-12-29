"""Link unidentified GUGiK outlines to local OSM address candidates for photo searches.

Supply the geodata folder with the game's original OSM extracts. Keep matches
as leads for human review, never as independent confirmation of a facade.
"""
import csv
import hashlib
import json
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

DOCS = Path(__file__).resolve().parents[1] / "docs" / "v660"


def project(lon, lat):
    # Local tangent approximation at the game origin, including convergence.
    # Only for searching, not for modifying the terrain or survey.
    x = (lon - 20.985) * 71630.
    z = (50.0118 - lat) * 111146.
    return (x*.99965+z*.02655, z*.99965-x*.02655)


def load_data(paths):
    nodes, ways = {}, {}
    for path in paths:
        root = ET.parse(path).getroot()
        for n in root.findall('node'):
            nodes[n.get('id')] = project(float(n.get('lon')), float(n.get('lat')))
        for w in root.findall('way'):
            tags = {t.get('k'): t.get('v') for t in w.findall('tag')}
            if tags.get('building') in (None,'no') or not tags.get('addr:housenumber') or not tags.get('addr:street'):
                continue
            keys = [t.get('ref') for t in w.findall('nd')]
            if len(keys) >= 4 and keys[0] == keys[-1]:
                ways[w.get('id')] = keys[:-1], tags['addr:street']+' '+tags['addr:housenumber']
    for code,(keys,addr) in ways.items():
        if all(k in nodes for k in keys):
            yield code,[nodes[k] for k in keys],addr


def bbox(poly):
    xs,zs = zip(*poly)
    return min(xs),min(zs),max(xs),max(zs)


def overlap(a,b):
    # Compare both interiors on the same grid, including concavities.
    x,z,u,v = bbox(a+b)
    n = 48
    def mask(poly):
        edges = list(zip(poly,poly[1:]+poly[:1]))
        pixels = 0
        for row in range(n):
            pos = z+(v-z)*(row+.5)/n
            hits = sorted(i+(k-i)*(pos-j)/(l-j) for (i,j),(k,l) in edges if (j>pos)!=(l>pos))
            for left,right in zip(hits[::2],hits[1::2]):
                start,end = round(n*(left-x)/(u-x)),round(n*(right-x)/(u-x))
                pixels |= ((1 << (end-start))-1) << (row*n+start)
        return pixels
    m,p = mask(a),mask(b)
    return (m & p).bit_count()/max(1,(m | p).bit_count())


def inside_unique(point, ring, margin=.65):
    # A house number on a shared entrance is ambiguous. Only use internal
    # address nodes that clear the nearest cadastral edge.
    x,z = point
    hits = 0
    for (a,b),(c,d) in zip(ring, ring[1:]+ring[:1]):
        u,v = c-a,d-b
        q = max(0.,min(1.,((x-a)*u+(z-b)*v)/max(1e-12,u*u+v*v)))
        if (x-a-u*q)**2+(z-b-v*q)**2 < margin**2:
            return False
        if (b>z)!=(d>z) and x<a+u*(z-b)/v:
            hits += 1
    return hits%2==1


def address_points(paths):
    result = {}
    for path in paths:
        for node in ET.parse(path).getroot().findall('node'):
            tags = {t.get('k'): t.get('v') for t in node.findall('tag')}
            if not tags.get('addr:housenumber') or not tags.get('addr:street'):
                continue
            code=node.get('id')
            entry = (project(float(node.get('lon')), float(node.get('lat'))),
                     tags['addr:street']+' '+tags['addr:housenumber'])
            if code in result and result[code]!=entry:
                result[code]=None
            else:
                result[code]=entry
    return [(code,*data) for code,data in result.items() if data]


def point_matches(points, outlines):
    matches={}
    for code,(x,z),name in points:
        possible = [(key,ring) for key,ring,(a,b,c,d) in outlines if a<x<c and b<z<d
                    and inside_unique((x,z),ring,0)]
        if len(possible)!=1:
            continue
        key,ring=possible[0]
        if inside_unique((x,z),ring):
            matches.setdefault(key,{}).setdefault(name,[]).append(code)
    return {k:(next(iter(v)),min(next(iter(v.values())))) for k,v in matches.items() if len(v)==1}


def match(folder):
    sources = sorted(folder.rglob('*.osm'))
    if not sources:
        raise FileNotFoundError('missing OSM extracts')
    ways = [(i,p,addr,bbox(p)) for i,p,addr in load_data(sources)]
    with (DOCS/'building_inventory.csv').open(encoding='utf-8-sig',newline='') as f:
        inventory = list(csv.DictReader(f))
    rings = {r['physical_id']:json.loads(r['footprint_xz']) for r in inventory if r['source']!='OSM'}
    inside = point_matches(address_points(sources), [(k,v,bbox(v)) for k,v in rings.items()])
    proposed = {}
    controls = []
    conflicts = []
    for r in inventory:
        key = r['physical_id']
        if key in proposed or r['source']=='OSM':
            continue
        a = json.loads(r['footprint_xz'])
        x,z,u,v = bbox(a)
        options = sorted(((overlap(a,p),i,addr) for i,p,addr,(l,t,h,b) in ways
                          if l<u and t<v and h>x and b>z), reverse=True)
        if not options or options[0][0]<.24:
            if key in inside and not r['address']:
                address,code=inside[key]
                proposed[key]=(key,address,'','','https://www.openstreetmap.org/node/'+code)
            continue
        if options[0][0]<.74 or (len(options)>1 and options[1][0]>.24):
            continue
        score,i,addr = options[0]
        if key in inside and inside[key][0]!=addr:
            node_addr,code=inside[key]
            conflicts.append([key,addr,'https://www.openstreetmap.org/way/'+i,
                              node_addr,'https://www.openstreetmap.org/node/'+code])
        if r['address']:
            if r['reference'].startswith('https://www.openstreetmap.org/way/'):
                controls.append(r['reference'].split('/')[-1]==i)
            continue
        if key in inside and inside[key][0]!=addr:
            continue
        proposed[key] = (key,addr,i,round(score,4),'https://www.openstreetmap.org/way/'+i)
    used = [row[4] for row in proposed.values()]
    results = [r for r in proposed.values() if used.count(r[4])==1]
    out = DOCS/'osm_address_candidates.csv'
    with out.open('w',encoding='utf8',newline='') as f:
        writer=csv.writer(f,lineterminator='\n')
        writer.writerow(['physical_id','candidate','osm_way','estimated_iou','reference'])
        writer.writerows(sorted(results))
    with (DOCS/'osm_address_conflicts.csv').open('w',encoding='utf8',newline='') as f:
        writer=csv.writer(f,lineterminator='\n')
        writer.writerow(['physical_id','way_address','way_link','node_address','node_link'])
        writer.writerows(sorted(conflicts))
    print(len(results),'candidates. Known OSM IDs matched',sum(controls),'of',len(controls))
    for src in sources:
        print(src.relative_to(folder),hashlib.sha256(src.read_bytes()).hexdigest())


if __name__ == '__main__':
    match(Path(sys.argv[1]))
