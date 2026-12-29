"""Adversarial checks on copies of a genuine run. Never write into a capture."""
from pathlib import Path
import argparse
import hashlib
import json
import assess

AB0 = '42c931de783c1e449f0051cdb0c61b8e6ec2ffec6a1a7d56c23a6de55be43624'


def verify(folder, expected):
    manifest = json.loads((folder/'manifest.json').read_bytes())
    original = json.loads((folder/'assessment.json').read_bytes())
    raw = (folder/'scene.json').read_bytes()
    if (expected!=manifest['production_pck'] or expected!=original['production_pck']
            or hashlib.sha256(raw).hexdigest()!=original['data_sha256']):
        raise ValueError('Run identity or capture digest mismatch')
    baseline = assess.assess(json.loads(raw))
    failed = {k for k,v in baseline['checks'].items() if not v}
    if expected==AB0:
        if failed!={'roof_collision','roof_underside'} or baseline['canopy']['roof_hits']!=0:
            raise AssertionError('AB0 did not detect the missing physical roof')
    elif failed:
        raise AssertionError('Use a successful v2 capture for fault injection: '+str(failed))
    print('Baseline rejected on', sorted(failed)) if failed else print('Baseline accepted')
    passed = []

    def reject(name, check, change, walk_check=None):
        data = json.loads(raw)
        change(data)
        result = assess.assess(data)
        if result['ok'] or result['checks'][check] or check in failed:
            raise AssertionError('Undetected fault: '+name)
        if walk_check and result['walks'][0]['checks'][walk_check]:
            raise AssertionError('Wrong cause for '+name)
        passed.append(name)

    def buried(data):
        p = data['steps'][-1]['samples'][1]
        layer = next(h for h in p['layers'] if '/Public_' in h['body'])
        layer['y'] = p['mesh'][1]+.06
        p['layers'].sort(key=lambda h:-h['y'])

    def erase_contact(data):
        identity = baseline['levels'][4]['body']
        for f in data['walks'][0]['frames']:
            f['contacts'] = [p for p in f['contacts'] if p!=identity]

    def erase_support(data):
        identity = baseline['levels'][6]['body']
        for f in data['walks'][0]['frames']:
            if f['under'].get('body')==identity:
                f['under'] = {}

    reject('buried lower tread','exposed',buried)
    reject('missing step triangle','geometry',
           lambda d:d['steps'][13]['samples'][0].update(mesh=None))
    reject('step face 12 mm too far forward','geometry',
           lambda d:d['steps'][0]['nose']['physics'].update(z=2.194))
    reject('duplicate lateral sample','geometry',lambda d:d['steps'][0].update(x=0.))
    reject('missing leaf','panels',lambda d:d['leaves'].pop())
    reject('door depth','closure',lambda d:d['doors'][0]['physics'].update(z=1.073))
    reject('post sticking through roof','posts',lambda d:d['posts'][0].update(cap=[-1.057]*2))
    reject('roof seam hole','roof',lambda d:d['roof'][3].update(mesh=None))
    reject('low clearance','headroom',lambda d:d['clearance'][0].update(mesh=[0,-3.6,0]))
    reject('missing frame','walks',lambda d:d['walks'][0]['frames'].pop(120))
    reject('missing approach','walks',lambda d:d['walks'].pop())
    reject('lost contact on one step','walks',erase_contact,'ascending')
    reject('missed support on one step','walks',erase_support,'ascending')
    reject('different capsule','walks',
           lambda d:d['walks'][0]['capsule_end']['shapes'][0].update(radius=.28),'capsule')
    for fault, key in [({'jump':True},'input'),({'forward':False},'input'),
                       ({'floor':False},'grounded'),({'physics_tick':-1},'clock')]:
        reject('bad tick '+str(fault),'walks',
               lambda d:d['walks'][0]['frames'][100].update(fault),key)
    if expected!=AB0:
        reject('one missing roof collision','roof_collision',lambda d:d['roof'][0].update(physics={}))
        reject('misaligned panel collision','roof_collision',
               lambda d:d['roof'][9]['physics'].update(y=d['roof'][9]['mesh'][1]+.01))
        reject('inverted roof normal','roof_collision',
               lambda d:d['roof'][6]['physics'].update(ny=-1))
        reject('missing underside','roof_underside',lambda d:d['clearance'][5].update(physics={}))
    if raw!=(folder/'scene.json').read_bytes():
        raise AssertionError('Capture changed')
    print('Detected',len(passed),'faults')
    for case in passed:
        print('  ',case)


if __name__=='__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('folder',type=Path)
    parser.add_argument('sha256')
    args = parser.parse_args()
    verify(args.folder,args.sha256.lower())
