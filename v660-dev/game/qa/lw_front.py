"""Check the front elevation and actual approach probes in local or release logs."""
import json
import math
from pathlib import Path
import sys

RING=next(r[1] for r in json.loads((Path(__file__).resolve().parents[1]/'v660/eastern.json').read_bytes()) if r[0]=='twL02')
A,B=RING[6],RING[5]
WIDTH=math.dist(A,B)
DX,DZ=[(b-a)/WIDTH for a,b in zip(A,B)]
DOORS=[(.144*WIDTH,.535),(.383*WIDTH,-1.055),(.813*WIDTH,.346)]


def record(log,tag):
    row,=[json.loads(line[len(tag):]) for line in log.splitlines() if line.startswith(tag)]
    return row


def check(log,local=True):
    if any(row.startswith(('ERROR:', 'SCRIPT ERROR:', 'QA FAIL', 'NO FLOOR')) for row in log.splitlines()):
        raise ValueError('engine error')
    width,axes,x,r,back,(start,span,face)=record(log,'TW_LWOWSKA_FRONT ')
    if abs(width-WIDTH)>.002 or math.dist(axes,[.15,.38,.60,.78,.88])>.03:
        raise ValueError('Lwowska axes')
    if math.dist((x,r,back),(.383*WIDTH,.084*WIDTH,-1.263))>.002:
        raise ValueError('gate depth or span')
    if not (.506-face>.08 and abs(start+span-.937*width)<.002 and abs(start-.62*width)<.002):
        raise ValueError('sign rail or drain')
    if local:
        samples=record(log,'TW_LW_APPROACH ')
    else:
        samples=[]
        for line in log.splitlines():
            if not line.startswith('TW660 access path ["twL02",'):continue
            _,u,v,y,h,nx,nz,hits=json.loads(line.split(' ',3)[3])
            if math.dist((nx,nz),(-DZ,DX))>.002:continue
            if len(hits)!=3 or h<2.1:raise ValueError('incomplete front door')
            for distance,(floor,_,miss,_) in zip((.46,.85,1.22),hits):
                if floor is None or miss is None:raise ValueError('missing support or collision')
                samples.append([(u-A[0])*DX+(v-A[1])*DZ,(v-A[1])*DX-(u-A[0])*DZ,
                                distance,y-h*.5-floor,miss])
    if len(samples)!=9:raise ValueError('front sample count')
    points=sorted(samples,key=lambda v:(round(v[0],2),v[2]))
    for i,(u,v,d,h,miss) in enumerate(points):
        expected=(*DOORS[i//3],(.46,.85,1.22)[i%3])
        if not (math.dist((u,v,d),expected)<.003 and abs(h)<.2 and 0<=miss<.01):
            raise ValueError(('door location or access',i,points[i]))
    return dict(front_entries=3,samples=len(points),max_rise=round(max(abs(v[3]) for v in points),4),
                gate_inset=round(.239-DOORS[1][1],3),drain_clearance=round(.506-face,3))


if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig'),'--local' in sys.argv))
