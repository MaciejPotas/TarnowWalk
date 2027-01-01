"""Wekslarska 11 and its return on Zakatna, including the corner of no. 13."""
import json
import math
from pathlib import Path
import sys

BAYS=[[2,0,0,1.54,7.07,.964,1.648,False],[2,0,1,3.64,6.73929,1.018,2.30942,True],
      [2,1,0,1.581,10.29,1.021,1.67,False],[2,1,1,3.636,10.29,1.021,1.67,False]]
BAYS.extend([7,k,i,x,y,w,h,False] for i,x in enumerate((2.,3.87,6.12,8.47))
            for k,(y,w,h) in enumerate(((7.475,1.121,1.735),(10.86,1.132,1.927))))
LABELS=[["RIDERS OF IPA",1.54,7.366,.305,.59439,.06508],["POLAND",1.54,6.512,.305,.46391,.08653],
        ["BROTHERHOOD",3.64,7.366,.305,.66059,.06508],["RESPECT",3.64,6.512,.305,.46895,.08653]]
ENTRY=[352.069214,-80.768478,6.73929,2.30942]
HEIGHTS=[5.58018,5.56746,5.555392]
COUNTS=[56]*3+[17]*3+[99,47]*3
STOPS=[(5.510077,5.592521),(5.496937,5.562471),(5.472979,5.534013),
       (5.572312,5.524605),(5.57519,5.53227),(5.576453,5.533265),
       (5.60076,5.465225),(5.484149,5.545866),(5.570786,5.437281),
       (5.474784,5.53901),(5.539607,5.418521),(5.464311,5.532043)]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'DC39':9}]:raise ValueError('roof')
    (fits,bottom,top),=data('TW_W11_FIT ')
    if [v[0] for v in fits]!=[2]*2+[7]*8 or any(
            not (.02<a<.04 and .02<b<.04) for _,a,b in fits):
        raise ValueError('window reveals')
    if not (12.99<bottom<13.04 and 13.314<=top<13.33):
        raise ValueError('dormer base')
    (bays,labels),=data('TW_W11 ')
    if len(bays)!=12 or len(labels)!=4:raise ValueError('missing facade')
    for b,a in zip(bays,BAYS):
        if b[:3]!=a[:3] or b[-1]!=a[-1] or not math.dist(b[3:-1],a[3:-1])<.001:
            raise ValueError('bay')
    for item,spec in zip(labels,LABELS):
        if item[0]!=spec[0] or not math.dist(item[1:],spec[1:])<.002:raise ValueError('sign')
    for row in data('TW660 bay '):
        if row[:2]==['DC38',3] or row[0]=='DC39' and (row[1] not in (2,7) or row[4]!=(row[1:4]==[2,0,1])):
            raise ValueError('party wall or extra entrance')
    edge,=[r for r in data('TW660 door paving ') if r[0]=='DC39']
    if edge[1:3]!=[2,1] or len(edge[4])!=5 or not all(
            t and abs(t[0])<.006 and t[1]>.99 and t[3]==[] and 0<=t[2]<len(edge[3]) for t in edge[4]):
        raise ValueError('threshold')
    path,=[v for v in data('TW660 access path ') if v[0]=='DC39']
    if not math.dist(path[1:5],ENTRY)<.001 or len(path[-1])!=3:raise ValueError('approach')
    for (height,node,miss,wall),ref in zip(path[-1],HEIGHTS):
        if not (height is not None and abs(height-ref)<.004 and node and miss is not None
                and 0<=miss<.002 and wall.endswith('/Lot_DC39')):raise ValueError('paving')
    tracks,=data('TW_W11_FOOT ')
    if list(map(len,tracks))!=COUNTS or any(
            not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.006
            for t,(a,b) in zip(tracks,STOPS)):raise ValueError('routes')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.009:raise ValueError('step')
    return dict(front=4,rear=8,labels=len(labels),approaches=3,thresholds=5,
                capsules=sum(map(len,tracks)),max_step=round(step,6))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
