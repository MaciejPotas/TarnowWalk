"""Recalculate the pedestrian gap and pass sequence from --rider traces."""
import argparse, hashlib, json, math
from pathlib import Path
from evidence import base

def evaluate(folder):
    assert folder.isdecimal()
    folder=base/'clearance'/folder
    manifest=json.loads((folder/'manifest.json').read_bytes())
    raw=(folder/'rider.jsonl').read_bytes()
    data=list(map(json.loads,raw.splitlines()))
    first=None
    approaching={}
    passed=set()
    nearest=math.inf
    for i,r in enumerate(data):
        assert r['tick']==i and not r['hit']
        if i:assert math.dist(r['xyz'],data[i-1]['xyz'])<.35
        if r['avoid'] and first is None:first=i
        for key,x,y,z,side,ahead,radius,escape,gap in r['neighbors']:
            # Reconstruct the two collision radii on the horizontal plane.
            separation=math.hypot(x-r['xyz'][0],z-r['xyz'][2])-.265-radius
            assert abs(separation-gap)<.00015 and separation>0.
            nearest=min(nearest,separation)
            if ahead<-.4 and escape>.05 and first is not None:approaching.setdefault(key,i)
            if ahead>.4 and key in approaching:passed.add(key)
    assert data[-1]['grounded'] and abs(data[-1]['speed'])<.035 and data[-1]['travel']>11.
    assert math.isfinite(nearest)
    result={'path':str(folder),'revision':manifest['revision'],'test':manifest['test'],
            'sha256':hashlib.sha256(raw).hexdigest(),'ticks':len(data),'first_request':first,
            'requests':data[-1]['avoid'],'passed':len(passed),'gap':nearest,'travel':data[-1]['travel']}
    print(json.dumps(result,ensure_ascii=False))
    return data,result

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('run')
    parser.add_argument('--negative',help='Earlier run with the same test and no advance request')
    args=parser.parse_args()
    current,out=evaluate(args.run)
    assert out['requests']>0 and out['passed']>0
    if args.negative:
        old,neg=evaluate(args.negative)
        assert not neg['requests'] and neg['test']==out['test']
        assert len(old)==len(current) and all(a['xyz']==b['xyz'] for a,b in zip(old,current))
        # Node suffixes are allocated at runtime. Match the complete sorted
        # set of physical measurements in each tick before the intervention.
        def state(r):return sorted(person[1:] for person in r['neighbors'])
        changed=next(i for i,(a,b) in enumerate(zip(old,current)) if state(a)!=state(b))
        assert changed==out['first_request']
        print('Identical player traces. First NPC change on request at tick',changed)
