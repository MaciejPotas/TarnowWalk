"""Audit the five windows and the sloping pavement on the return at Wekslarska 19."""
from pathlib import Path
import json
import sys

CENTERS=[1.436,4.245,6.949]
BAYS=[[0,i,x,5.581,1.293,1.946] for i,x in enumerate(CENTERS)]+[
    [1,0,4.245,9.491,1.174,2.088],[2,0,4.245,13.305,1.174,1.951]]

def check(log):
    def one(name):
        item,=[json.loads(line[len(name):]) for line in log.splitlines() if line.startswith(name)]
        return item
    if one('TW_19_BAYS ')!=BAYS:
        raise ValueError('incorrect return')
    walk=one('TW_19_WALK ')
    if [v[0] for v in walk]!=CENTERS or not all(0<=miss<.002 and 3.32<y<3.6 for _,miss,y in walk):
        raise ValueError('pavement or wall')
    if not all(a[2]<b[2]<a[2]+.16 for a,b in zip(walk,walk[1:])):
        raise ValueError('pavement grade')
    return dict(bays=len(BAYS),probes=len(walk),rise_m=round(walk[-1][2]-walk[0][2],4))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
