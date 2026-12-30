"""Checks for the surveyed western roof slope, four upper bays and shop approaches."""
import json
from pathlib import Path
import sys

UPPER=[1.046,3.486,6.016,8.021]
GROUND=[1.061,3.488,6.137,8.017]
WIDTH=[1.403,1.253,2.185,1.091]

def check(log,targets=None):
    def one(name):
        item,=[json.loads(line[len(name):]) for line in log.splitlines() if line.startswith(name)]
        return item
    if targets is not None:
        if one('TW_17_SLOPES ')!={k:dict(DC35=6,DC36=4)[k] for k in targets}:
            raise ValueError('incomplete Wekslarska roof')
    bays,doors,span=one('TW_17_BAYS ')
    lanes,checks=one('TW_17_WALK ')
    if len(bays)!=8 or not 9.33<span<9.34 or [d[0] for d in doors]!=[3.488,8.017]:
        raise ValueError('frontage or entry grid')
    if [v[0] for v in checks]!=GROUND:
        raise ValueError('incomplete survey')
    for i,(x,miss,y) in enumerate(checks):
        if not (0<=miss<.002 and 3.38<y<3.75):
            raise ValueError('pavement grade or wall')
        if bays[2*i]!=[1,i,UPPER[i],1.266,7.678 if i==1 else 8.462,10.872,False]:
            raise ValueError('balcony or upper window')
        lower=bays[2*i+1]
        door=i in (1,3)
        if lower[:4]!=[0,i,x,WIDTH[i]] or lower[5:]!=[6.389,door] or not abs(lower[4]-y-(0 if door else .903))<.021:
            raise ValueError('shop opening')
        if door and not abs(doors[i//2][1]-y)<.021:
            raise ValueError('door grade')
    if len(lanes)!=2 or not all(len(row)==47 and all(3.38<v<3.75 for v in row) for row in lanes):
        raise ValueError('incomplete approach')
    step=max(abs(a-b) for row in lanes for a,b in zip(row,row[1:]))
    if step>.04:
        raise ValueError('pavement step')
    return dict(bays=len(bays),doors=len(doors),capsules=94,max_step_m=round(step,5))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
