"""Audit only the Waska returns. Never award acceptance from a partial scene."""
import json
from pathlib import Path
import sys

# Grid counts per storey, deck heights, doors, supports, samples per lane, survey faces.
LOTS={
    'DB72':([3,5,1,0],[7.119],[8.712,13.338],10,75,6),
    'D7A6':([2,6,5,4],[7.019,10.965],[4.255],22,58,4),
    'DB73':([5,5,6,5],[6.654,10.526],[9.389,12.388],20,62,7),
    'DB74':([1,5,5,2],[6.465,10.364],[5.471],26,78,22),
}
SPANS={'DB72':[5.65,16.04],'D7A6':[.495,12.024],'DB73':[.328,11.505],'DB74':[1.887,15.872]}

def check(log,targets=None):
    def records(key):
        return [json.loads(line[len(key):]) for line in log.splitlines() if line.startswith(key)]
    requested=set(LOTS if targets is None else targets)
    if not requested or requested-set(LOTS):
        raise ValueError('unknown return')
    if targets is not None:
        slopes,=records('TW_WASKA_SLOPES ')
        if slopes!={k:LOTS[k][-1] for k in requested}:
            raise ValueError('incomplete local roof')
    def index(records_):
        data={k:fields for k,*fields in records_}
        if len(data)!=len(records_) or set(data)!=requested:
            raise ValueError('missing or duplicate building')
        return data
    if 'D7A6' in requested:
        (left,right,corbels),=records('TW_WASKA_STAIR ')
        if not (7.04<left<7.05 and 8.43<right<8.44 and len(corbels)==22):
            raise ValueError('stairwell or bracket count')
        for row in (corbels[:11],corbels[11:]):
            if not (row[6]+.12<left and row[7]-.12>right and all(.54<b-a<1.7 for a,b in zip(row,row[1:]))):
                raise ValueError('bracket intersects stair glazing')
    models=index(records('TW_WASKA '))
    probes=index(records('TW_WASKA_ACCESS '))
    result={}
    for key in sorted(requested):
        openings,floors,doors,brackets,n,_=LOTS[key]
        grid,decks,entries,supports=models[key]
        spec=[[*SPANS[key],f,brackets//len(floors)] for f in floors]
        if grid!=openings or decks!=spec or supports!=brackets or [row[0] for row in entries]!=doors:
            raise ValueError(key+' gallery layout')
        walk,heights,access=probes[key]
        if len(heights)!=3*len(floors) or any(not abs(y-floors[i//3])<.003 for i,y in enumerate(heights)):
            raise ValueError(key+' slab mismatch')
        if [t[0] for t in access]!=doors:
            raise ValueError(key+' entry order')
        for (_,miss,y),(_,floor) in zip(access,entries):
            if not (0<=miss<.013 and len(y)==3 and all(abs(v-floor)<.055 for v in y)):
                raise ValueError(key+' inaccessible door')
        if len(walk)!=2 or not all(len(row)==n and all(2.45<v<3.96 for v in row) for row in walk):
            raise ValueError(key+' incomplete path')
        largest=max(abs(x-y) for row in walk for x,y in zip(row,row[1:]))
        if largest>.045:
            raise ValueError(key+' unexpected grade')
        result[key]=dict(capsules=2*n,doors=len(doors),supports=brackets,decks=len(decks),slab_checks=len(heights),max_step=round(largest,4))
    return result

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
