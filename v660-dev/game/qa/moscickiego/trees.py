"""Prepare candidate stems from GUGiK LoD1 and OSM. Writes only to a private folder."""
import argparse
import csv
import hashlib
import json
import re
import xml.etree.ElementTree as ET
import zipfile
import zlib
from collections import Counter
from pathlib import Path
from urllib.request import Request, urlopen

import numpy as np
from shapely import LineString, Point, Polygon, STRtree

from survey import DOC, GAME, ORIGIN, OUT, project, tags

URL = 'https://opendata.geoportal.gov.pl/InneDane/Drzewa3D/LOD1/2023/12/1263.zip'
# Raw deflate offsets, compressed sizes and uncompressed ZIP CRC32s in this edition.
# Only these two sheets of the 867 MB county archive cover the selected corridor.
SHEETS = {
    '1263_M-34-66-D-d-4-3-2.gml': (387854674, 19826052, 1172879891),
    '1263_M-34-66-D-d-4-4-1.gml': (436869226, 16538980, 2544888535),
}
ROOT = GAME / 'v660'


def read_sheet(folder, name, download):
    start, size, crc = SHEETS[name]
    cache = folder / (name + '.deflate')
    if (folder / 'drzewa.zip').is_file():
        with zipfile.ZipFile(folder / 'drzewa.zip') as archive:
            xml = archive.read('1263/' + name)
    elif cache.exists():
        xml = zlib.decompress(cache.read_bytes(), -15)
    elif download:
        request = Request(URL, headers={'Range': f'bytes={start}-{start + size - 1}'})
        with urlopen(request, timeout=120) as response:
            if response.status != 206:
                raise ValueError('Server did not return a ZIP range. Supply drzewa.zip.')
            chunk = response.read(size + 1)
        if len(chunk) != size:
            raise ValueError(f'Truncated response for {name}')
        xml = zlib.decompress(chunk, -15)
        if zlib.crc32(xml) == crc:
            cache.write_bytes(chunk)
    else:
        raise FileNotFoundError('Supply drzewa.zip in the private folder or use --download')
    if zlib.crc32(xml) != crc:
        raise ValueError(f'Unexpected GUGiK edition for {name}')
    return xml


def measured(xml):
    # This edition stores a horizontal trunk base as the first polygon in each
    # member. Use its bounding box centre, not the first vertex on its perimeter.
    for block in xml.split(b'<core:cityObjectMember>')[1:]:
        data = block[:block.index(b'</gml:posList>')]
        # A companion object describes the crown. Either member can carry
        # the "-1" suffix, so select stems by polygon role instead.
        if b'root-ID_Veg-' not in data:
            continue
        if b'2023-09-06' not in data:
            raise ValueError('Unrecognised tree geometry or acquisition date')
        pts = list(map(float, data.split(b'<gml:posList>')[1].split()))
        ground = float(re.search(rb'name="h_nmt">\s*<gen:value>([^<]+)', data)[1])
        if any(z != ground for z in pts[2::3]):
            raise ValueError('Expected horizontal trunk base at h_nmt')
        east, north = pts[::3], pts[1::3]
        x = (min(east) + max(east)) / 2 - ORIGIN[0]
        z = ORIGIN[1] - (min(north) + max(north)) / 2
        if -1885 <= x <= -256 and -310 <= z <= 145:
            h = float(re.search(b'<veg:height uom="m">([^<]+)', data)[1])
            yield round(x, 2), round(z, 2), h


def terrain():
    def unpack(name):
        blob = (OUT / (name + '.deflate')).read_bytes()
        return np.frombuffer(zlib.decompress(blob[4:]), dtype='<f4')

    east = np.fromfile(ROOT / 'terrain.bin', dtype='<f4', offset=16)
    patches = unpack('join').reshape(-1, 4)
    for i, a, b, c in patches:
        east[int(i):int(i) + 3] = a, b, c
    east = east.reshape(1140, 1584, 3)
    west = unpack('west').reshape(577, 1057, 3)

    def usable(x, z):
        i, j = round(x), round(z)
        sample = west[j + 402, i + 1936] if x < -880 else east[j + 450, i + 880]
        return sample[1] <= -2.7 and sample[2] >= .95

    return usable


def exclusions(osm, roads, axis):
    nodes = {n.get('id'): project(n) for n in osm.findall('node')}
    paths, drives, parking, tracks, walls, streets = [], [], [], [], [], []
    for way in osm.findall('way'):
        t = tags(way)
        pts = [nodes[n.get('ref')] for n in way.findall('nd')]
        if len(pts) < 2:
            continue
        line = LineString(pts)
        if line.distance(axis) > 40:
            continue
        kind = t.get('highway')
        area = len(pts) > 3 and pts[0] == pts[-1]
        if area and ('building' in t or 'building:part' in t):
            walls.append(Polygon(pts).buffer(0))
        elif area and t.get('amenity') in ('parking', 'parking_space'):
            parking.append(Polygon(pts).buffer(0))
        elif t.get('railway') == 'rail':
            tracks.append(line)
        elif kind in ('footway', 'path', 'cycleway', 'steps', 'pedestrian'):
            paths.append(Polygon(pts).buffer(0) if area and t.get('area') == 'yes' else line)
        elif kind in ('service', 'living_street', 'track'):
            drives.append(line)
        elif kind:
            streets.append(line)
    with (DOC / 'INVENTORY.csv').open(encoding='utf8') as src:
        walls.extend(Polygon(json.loads(r['outline'])) for r in csv.DictReader(src))
    features = roads['features']
    junctions = [LineString(pts).intersection(axis) for _, name, _, pts, _ in roads['links'] if name]
    return [
        ('existing', STRtree([Point(r[:2]) for r in json.loads((ROOT / 'groves.json').read_bytes())]), 3.5),
        ('building', STRtree(walls), 2.6),
        ('parking', STRtree(parking), 1.0),
        ('rail', STRtree(tracks), 5.0),
        ('footway', STRtree(paths), 2.15),
        ('driveway', STRtree(drives), 3.6),
        ('street', STRtree(streets), 5.6),
        ('junction', STRtree(junctions), 7.0),
        ('stop', STRtree([Point(r[1]) for r in features if r[2] == 'bus_stop']), 5.0),
        ('crossing', STRtree([Point(r[1]) for r in features if r[2] == 'crossing']), 7.5),
        ('fixture', STRtree([Point(r[1]) for r in features if r[2] != 'tree']), 1.8),
    ]


def select(candidates, osm, roads):
    usable = terrain()
    axis = LineString(roads['axis'])
    masks = exclusions(osm, roads, axis)
    counts = Counter()
    seen = []
    # Keep a measured tree first. OSM positions fill only remaining gaps.
    rows = sorted(candidates, key=lambda row: -row[2])
    rows.extend((x, z, 0.) for _, (x, z), kind, *_ in roads['features'] if kind == 'tree')
    for x, z, height in rows:
        point = Point(x, z)
        if x > -256 or x < -1885 or point.distance(axis) > 18:
            continue
        counts['ALS' if height else 'OSM'] += 1
        if not usable(x, z):
            counts['terrain'] += 1
            continue
        reason = next((name for name, mask, radius in masks
                       if mask.query(point, predicate='dwithin', distance=radius).size), None)
        if reason:
            counts[reason] += 1
            continue
        if any((u - x)**2 + (v - z)**2 < 3.5**2 for u, v, *_ in seen):
            counts['duplicate'] += 1
            continue
        scale = round(max(.58, min(1.8, height / 9)), 3) if height else 1.
        seen.append([x, z, scale, 7 if height else 6, height or None])
    print(dict(counts), 'kept', dict(Counter(r[3] for r in seen)))
    return sorted(seen, reverse=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('folder', type=Path)
    parser.add_argument('--download', action='store_true', help='Fetch the two verified ZIP ranges')
    args = parser.parse_args()
    folder = args.folder.resolve()
    if folder == GAME or GAME in folder.parents:
        parser.error('Choose a private folder outside game')
    raw = (folder / 'survey.osm').read_bytes()
    if hashlib.sha256(raw).hexdigest() != json.loads((DOC / 'sources.json').read_bytes())['survey.osm'][1]:
        raise ValueError('Use the recorded survey.osm snapshot')
    rows = []
    for name in SHEETS:
        rows.extend(measured(read_sheet(folder, name, args.download)))
    result = select(rows, ET.fromstring(raw), json.loads((OUT / 'roads.json').read_bytes()))
    if not result:
        raise ValueError('No trees in selected corridor')
    blob = (json.dumps(result, separators=(',', ':')) + '\n').encode()
    (folder / 'groves.json').write_bytes(blob)
    print(len(result), hashlib.sha256(blob).hexdigest())


if __name__ == '__main__':
    main()
