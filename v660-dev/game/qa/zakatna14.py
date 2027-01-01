"""Courtyard return of Wekslarska 13 at Zakatna 14."""
import json
import math
import sys
from pathlib import Path

ENTRY=[364.654938,-70.159981,6.705424,2.481153]
HEIGHTS=[5.462606,5.456021,5.449681]
FIT=[[9.446,-.085,1.091,.279645],5.464847,2.481153]
BAYS=[[0,0,False,361.645325,-69.22676,7.244,1.24,1.89],
      [0,2,False,367.664581,-71.0932,7.244,1.24,1.89],
      [1,0,False,361.645325,-69.22676,10.745,1.24,1.89],
      [1,1,False,364.654938,-70.159981,10.745,1.24,1.89],
      [1,2,False,368.02179,-71.203964,10.541,1.539,2.192],
      [0,1,True,*ENTRY[:3],1.51,ENTRY[3]]]
COUNTS=[91]*3+[17]*3
STOPS=[(5.545299,5.271736),(5.541391,5.260408),(5.537221,5.24801),
       (5.468136,5.450304),(5.460023,5.440782),(5.451141,5.430592)]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'DC38':4},{'DC39':9}]:raise ValueError('roofs')
    (slab,low,h),=data('TW_Z14 ')
    if not math.dist(slab+[low,h],FIT[0]+FIT[1:])<.001:raise ValueError('balcony')
    bays=[v[2:] for v in data('TW660 bay ') if v[:2]==['DC38',0]]
    if len(bays)!=6 or any(a[:3]!=b[:3] or not math.dist(a[3:],b[3:])<.001
                          for a,b in zip(sorted(bays),sorted(BAYS))):raise ValueError('courtyard')
    edge,=[r for r in data('TW660 door paving ') if r[:2]==['DC38',0]]
    if edge[1:3]!=[0,1] or len(edge[4])!=5 or not all(
            t and abs(t[0])<.013 and t[1]>.99 and t[3]==[] and 0<=t[2]<len(edge[3]) for t in edge[4]):
        raise ValueError('threshold')
    path,=[v for v in data('TW660 access path ') if v[0]=='DC38' and v[2]>-81.]
    if not math.dist(path[1:5],ENTRY)<.001 or len(path[-1])!=3:raise ValueError('approach')
    for (height,node,miss,wall),ref in zip(path[-1],HEIGHTS):
        if not (height is not None and abs(height-ref)<.004 and node and miss is not None
                and 0<=miss<.002 and wall.endswith('/Lot_DC38')):raise ValueError('paving')
    tracks,=data('TW_Z14_FOOT ')
    if list(map(len,tracks))!=COUNTS or any(
            not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.006
            for t,(a,b) in zip(tracks,STOPS)):raise ValueError('routes')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.009:raise ValueError('step')
    return dict(rear=6,approaches=3,thresholds=5,
                capsules=sum(map(len,tracks)),max_step=round(step,6))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
