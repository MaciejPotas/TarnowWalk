"""Kapitulna 8. Check both portals, the covered route and local walks."""
import json
import math
from edge_report import verify_passage

DEPTHS=[-.15,4.11,8.2,12.29,16.470312]
ROUTES=[(s,x) for s in (-1,1) for x in (-.62,0.,.62)]


def check(log,local=False,walking=False):
    lines=log.splitlines()
    def data(prefix):
        row,=[json.loads(line[len(prefix):]) for line in lines if line.startswith(prefix)]
        return row
    if local and data('TW660 access totals ')!=[13,52,2]:raise ValueError('Kapitulna scope')
    zs,vertices,lamp=data('TW_K8_RIBS ')
    if not (math.dist(zs,DEPTHS)<.001 and vertices==2160 and abs(lamp-12.018)<.001):
        raise ValueError('Basztowa arches')
    result=verify_passage(data('TW660 basztowa '))
    if walking:
        moves=data('TW_K8_WALK ')
        if len(moves)!=6:raise ValueError('missing walk')
        for (s,x),(direction,lane,across,finish,grounded) in zip(ROUTES,moves):
            if not ((s,x)==(direction,lane) and abs(across-x)<.08
                    and 9.01< -finish*s<9.5 and grounded==440):
                raise ValueError('Basztowa controller')
        result.update(crossings=len(moves))
    return result
