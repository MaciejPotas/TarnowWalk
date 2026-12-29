"""Regression checks using copies of an E193 scene in memory only."""
import argparse
import hashlib
import json
from pathlib import Path
import assess
from survey import plan


def verify(folder,sha):
    m = json.loads((folder/'manifest.json').read_bytes())
    original = json.loads((folder/'assessment.json').read_bytes())
    raw = (folder/'scene.json').read_bytes()
    if (m['production_pck']!=sha or original['production_pck']!=sha
            or original['data_sha256']!=hashlib.sha256(raw).hexdigest()):
        raise ValueError('Capture hash mismatch')
    source = plan()
    if not assess.assess(json.loads(raw),source)['ok']:
        raise ValueError('Expected a positive baseline')
    rejected = []

    def reject(tag,part,change,label):
        data = json.loads(raw)
        change(data['sides'][tag])
        result = assess.assess(data,source)
        if result['ok'] or result['faces'][tag][part]['ok']:
            raise AssertionError('Undetected fault: '+label)
        rejected.append(label)

    def lift(row):
        # A consistent five metre displacement of BOTH terrain and collider.
        # Merely comparing their heights must not be enough to pass.
        for p in row['ground'][-18:]:
            p['mesh'] = {name:y+5 for name,y in p['mesh'].items()}
            for hit in p['layers']:
                if '/Public_' in hit['body']:
                    hit['y']+=5

    def shift(row):
        p = row['ground'][0]
        for h in p['layers']:
            if '/Public_' in h['body']:
                h['y']-=.01

    def missing_casement(row):
        u,y,w,h,_ = source['faces']['W']['openings'][0]
        row['rectangles'] = [p for p in row['rectangles'] if not assess.match(p,[u,y,.3885,w,h])]

    for tag in ('E','S','W'):
        reject(tag,'ground',lift,'5 m embankment '+tag)
        reject(tag,'ground',shift,'1 cm collision drift '+tag)
        reject(tag,'ground',lambda r:r['ground'][4].update(mesh={}),'mesh hole '+tag)
    reject('S','ground',lambda r:r['ground'].pop(),'missing station')
    reject('S','ground',lambda r:r['ground'][0]['layers'].insert(0,
           dict(body='Other/terrain',y=-6.1)), 'false surface')
    reject('E','wall',lambda r:r['walls'][0].update(low=[]),'missing wall collision')
    reject('W','windows',missing_casement,'ground floor casement removed')
    reject('E','windows',lambda r:r['windows'][0]['jambs'][0].update(layers=[]),'no ground below jamb')
    reject('W','portals',lambda r:r['doors'][0]['landing']['layers'][0].update(y=-8.),
           'floating threshold')
    def scrub(row):
        p = row['ground'][-1]
        p['legacy'] = {}
        p['layers'] = [h for h in p['layers'] if '/Public_' in h['body']]

    reject('S','ground',scrub,'missing old mesh and collider')
    reject('S','ground',lambda r:r['ground'][-1]['legacy'].clear(),'missing old mesh')
    reject('S','ground',lambda r:r['ground'][-1]['legacy'].update({'Krakowska/ground650650_6':-11.18}),
           'misaligned old mesh')
    data = json.loads(raw)
    lift(data['northeast'])
    if assess.assess(data,source)['northeast']['ok']:
        raise AssertionError('Undetected fault by NE return')
    rejected.append('5 m embankment NE')
    print('Rejected',len(rejected),'faults')
    for problem in rejected:
        print('  ',problem)


if __name__=='__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('folder',type=Path)
    parser.add_argument('sha256')
    args = parser.parse_args()
    verify(args.folder,args.sha256.lower())
