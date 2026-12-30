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
    side,x,y,span=one('TW_19_SIDE ')
    grid=[2.702,5.596,7.711,10.197]
    expected=[[level,i,c,h,w,t] for level,(h,w,t) in enumerate([(5.581,1.293,1.946),(9.491,1.174,2.088),(13.305,1.174,1.951)]) for i,c in enumerate(grid) if level or i!=3]
    if side!=expected or x!=grid[3] or not 11.77<span<11.78:
        raise ValueError('incorrect side elevation')
    lanes=one('TW_19_APPROACH ')
    if [v[0] for v in lanes]!=grid or not all(0<=miss<.002 and len(samples)==3 and all(2.8<z<4.2 for z in samples) for _,miss,samples in lanes):
        raise ValueError('sidewalk or collision')
    if not abs(lanes[-1][-1][0]-y)<.036:
        raise ValueError('threshold offset')
    return dict(bays=len(BAYS),probes=len(walk),rise_m=round(walk[-1][2]-walk[0][2],4),
                side_windows=len(side),door=x,grade_m=round(y,4),capsules=12)

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
