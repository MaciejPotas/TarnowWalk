"""Read floor counts from the Tarnów BDOT10k OT_BUBD_A layer (Shapely 2).

Run after survey.py as python qa/moscickiego/bdot.py PATH/TO/BDOT1263.zip.
The way ID and its projected outline/level tag are already in INVENTORY.csv.
Confidence describes how buildings were matched, not their current condition.
"""
import csv
import hashlib
import json
import sys
import xml.etree.ElementTree as ET
import zipfile
from collections import Counter
from pathlib import Path

from shapely import Polygon, STRtree, box

from survey import DOC, ORIGIN

SOURCE = 'https://opendata.geoportal.gov.pl/bdot10k/12/1263_GML.zip'
DIGEST = '1b508cbf4fccd6f9a162bca1c8ee0b00e580845671592dda9e9d402d0b6b3e45'


def buildings(archive, area):
    with zipfile.ZipFile(archive) as z:
        layer, = [name for name in z.namelist() if name.endswith('__OT_BUBD_A.xml')]
        with z.open(layer) as stream:
            for _, obj in ET.iterparse(stream):
                if not obj.tag.endswith('}OT_BUBD_A'):
                    continue
                # Ignore nested EGiB references. The object itself shares its UUID
                # with the earlier CityGML where the identity has been retained.
                uuid = obj.findtext('./{*}idIIP/{*}BT_Identyfikator/{*}lokalnyId')
                levels = obj.findtext('./{*}liczbaKondygnacji')
                usage = obj.findtext('./{*}funSzczegolowaBudynku')
                for exterior in obj.findall('.//{*}exterior//{*}posList'):
                    values = list(map(float, exterior.text.split()))
                    x, z = values[0] - ORIGIN[0], ORIGIN[1] - values[1]
                    if not (area[0] < x < area[2] and area[1] < z < area[3]):
                        continue
                    poly = Polygon([(e - ORIGIN[0], ORIGIN[1] - n)
                                    for e, n in zip(values[::2], values[1::2])])
                    if uuid and poly.is_valid and levels and int(levels) > 0:
                        yield 'ID-1263-' + uuid, (levels, usage), poly
                obj.clear()


def assign(rows, records):
    by_id = {uid: values for uid, values, _ in records}
    tree = STRtree([shape for _, _, shape in records])
    for row in rows:
        key = row['id']
        direct = by_id.get(row['source'])
        if direct:
            levels, usage = direct
            confidence = 'bdot-id'
        else:
            levels, usage = row['levels'], ''
            confidence = 'osm-tag' if levels else 'unknown'
            if row['osm']:
                # Some way outlines include a smaller annex. Require a unique
                # majority intersection in BOTH directions to avoid borrowing
                # floors from a neighbour or an adjacent wing.
                way = Polygon(json.loads(row['outline']))
                hits = []
                for i in tree.query(way):
                    _, attrs, poly = records[i]
                    if way.intersection(poly).area >= 0.6 * max(way.area, poly.area):
                        hits.append(attrs)
                if len(hits) == 1:
                    (levels, usage), = hits
                    confidence = 'bdot-overlap'
        if row['levels'] and row['levels'] != levels:
            raise ValueError(f"{key} conflicting counts, OSM {row['levels']} and BDOT {levels}")
        # Dated street view in references/skrzyzowania.md. Only a
        # fallback for a structure without OSM or BDOT floor counts.
        if key=='osm-906074649' and not levels:
            levels, confidence='1', 'photo-2021'
        yield key, levels, usage, confidence


def main(archive):
    if hashlib.sha256(archive.read_bytes()).hexdigest() != DIGEST:
        raise ValueError(f'Unexpected BDOT10k snapshot. Check {SOURCE} and version before updating.')
    with (DOC / 'INVENTORY.csv').open(encoding='utf8', newline='') as f:
        rows = list(csv.DictReader(f))
    if not rows or len({r['id'] for r in rows}) != len(rows):
        raise ValueError('Missing survey or duplicate IDs')
    xs = [float(r['x']) for r in rows]
    zs = [float(r['z']) for r in rows]
    region = box(min(xs), min(zs), max(xs), max(zs)).buffer(150).bounds
    results = list(assign(rows, list(buildings(archive, region))))
    with (DOC / 'levels.csv').open('w', encoding='utf8', newline='') as f:
        writer = csv.writer(f, lineterminator='\n')
        writer.writerow(['id', 'levels', 'usage', 'confidence'])
        writer.writerows(results)
    print(len(results), dict(Counter(r[3] for r in results)))


if __name__ == '__main__':
    main(Path(sys.argv[1]))
