"""Validate Brama Pilznenska 4 in local and integrated scenes."""
import json
import math
from pathlib import Path
import sys

RING=[[0,0],[17.74,0],[17.74,-15.29],[.95,-15.29],[.95,-13.19],[0,-13.19]]
FENCE=[[-1.57,True],[-.58,False],[0,False],[.58,False],[1.57,True]]

def check(log):
    def one(name):
        item,=[json.loads(line[len(name):]) for line in log.splitlines() if line.startswith(name)]
        return item
    ring,h,ridge,windows,sill,length,faces,roof=one('TW_BP4_SHELL ')
    if ring!=RING or [h,ridge,windows,faces,roof]!=[14.32,18.15,29,60,909] or not abs(length-17.546)<.002:
        raise ValueError('incomplete building, roof or arch')
    door,gate,streets=one('TW_BP4_ACCESS ')
    if [v[0] for v in door]!=[.46,.85,1.22] or not abs(sill-3.0745)<.004:
        raise ValueError('entrance probes')
    if not all(abs(y-sill)<.055 and 0<=delta<.002 for _,y,delta in door):
        raise ValueError('recess or grade')
    if gate!=FENCE or [len(v) for v in streets]!=[13,132,28,46]:
        raise ValueError('fence or traversal')
    for heights in streets:
        if not all(2.21<y<3.86 for y in heights) or max(abs(a-b) for a,b in zip(heights,heights[1:]))>.05:
            raise ValueError('uneven pavement')
    return dict(windows=windows, approach=len(door), gate=len(streets[0]),yard_doors=sum(map(len,streets[2:])), street=len(streets[1]),
                max_step=round(max(abs(a-b) for a,b in zip(streets[1],streets[1][1:])),4))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
