"""Audit the local or integrated Żydowska 22 passage and garden."""
import json
from pathlib import Path
import sys

RAYS = [[1.617,True],[3.501,False],[3.993,False],[4.485,False],[6.435,True],[8.738,True]]

def check(log,local=False):
    def one(name):
        item,=[json.loads(line[len(name):]) for line in log.splitlines() if line.startswith(name)]
        return item
    if local and one('TW_22_LEGACY ') != [[22,42],40]:
        raise ValueError('incomplete E092 survey')
    x,z,bars,width,peak,vertices,tips=one('TW_22_GARDEN ')
    if not (abs(x-376.6882)<.001 and abs(z+128.36815)<.001 and
            [bars,width,peak,vertices,tips]==[3,1.339,21.414,64344,270]):
        raise ValueError('gate, silhouette or crown')
    bays,groups=one('TW_22_FACADE ')
    if [v[0] for v in bays]!=[1.149,2.994,5.541,7.442,9.382,11.921,13.719]:
        raise ValueError('front axes')
    if groups!=[[2.0715,3.5],[7.4615,5.496],[12.82,3.453]]:
        raise ValueError('cornice breaks')
    for i,(_,foot,portal) in enumerate(bays):
        if not (3.24<foot<3.56 and (abs(foot+portal-6.639)<.001 if i==4 else portal==0)):
            raise ValueError('portal and grade')
    rays,road,tree,props=one('TW_22_ACCESS ')
    if rays!=RAYS or tree!='GardenMaple' or props!=['OpenLeaf','GardenBench']:
        raise ValueError('gate, bench or trunk collisions')
    if len(road)!=130 or not all(3.28<y<3.76 for y in road):
        raise ValueError('missing or displaced walkway')
    step=max(abs(a-b) for a,b in zip(road,road[1:]))
    if step>.035:
        raise ValueError('discontinuous walkway')
    return dict(capsule=len(road), max_step=round(step,4), rays=len(rays), trunk=tree,
                obstacles=props, clear_width=width, tips=tips, portal=round(bays[4][2],3), cornices=len(groups))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
