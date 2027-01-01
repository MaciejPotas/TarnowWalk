"""Seven axes, shop signs and sloping entrance steps at Wekslarska 15."""
import math
import sys
import json
from pathlib import Path

AXES=[2.,4.81,8.08,10.74,13.12,15.03,17.67]
SHOPS=[2.05,4.67,8.12,10.74,13.05,15.,17.8]
WIDTHS=[1.23,1.39,1.23,1.04,1.2,.97,1.3]
LABELS=[["ZDROWA ŻYWNOŚĆ",4.694,7.571,.363,2.209627,.223984],
        ["SKLEP ZIELARSKO-MEDYCZNY",4.694,7.333,.363,2.49298,.130906],
        ["SPOŻYWCZY",13.761,7.846,.108,2.18599,.3525],["PAZURKI",17.951,7.945,.445,1.049945,.191771]]
DOORS={1:([378.505005,-88.987938,5.543874,2.706],(4.189019,4.183619,4.17877)),
       3:([372.727448,-87.126564,5.833306,2.264],(4.698668,4.690913,4.668303)),
       4:([370.528748,-86.418198,6.056797,2.37],(4.869227,4.849765,4.824131)),
       6:([366.007568,-84.961601,6.403513,2.478],(5.161614,5.153245,5.138894))}
ENDS={1:(4.129819,4.251949),3:(4.660685,4.741002),4:(4.829099,4.912685),6:(5.13115,5.198536)}
COUNTS=[193]*3+[17]*12
STOPS=[(3.772202,5.207706),(3.770707,5.188736),(3.769249,5.169686),
       (4.163235,4.148088),(4.186886,4.171503),(4.210764,4.194486),
       (4.674608,4.615863),(4.695627,4.629004),(4.71652,4.652719),
       (4.84263,4.77451),(4.866187,4.789098),(4.885484,4.804593),
       (5.147664,5.076899),(5.158331,5.096772),(5.16729,5.112333)]

BAYS=[]
for i,x in enumerate(AXES):
    y,h=DOORS[i][0][2:] if i in DOORS else {0:(5.994,1.647),2:(6.092,1.647),5:(6.451,1.503)}[i]
    BAYS.extend([[0,i,SHOPS[i],y,WIDTHS[i],h,i in DOORS],
                 [1,i,x,10.2915,1.162,2.087,False],[2,i,x,13.833,1.162,1.858,False]])
    if i in (0,3,6):BAYS.append([3,i,x,16.374,.998,.634,False])

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'DC37':24},{'DC38':4}]:raise ValueError('roof')
    (bays,labels,steps),=data('TW_W15 ')
    if len(bays)!=24 or len(labels)!=4:raise ValueError('missing facade')
    for b,a in zip(bays,BAYS):
        if b[:2]!=a[:2] or b[-1]!=a[-1] or not math.dist(b[2:-1],a[2:-1])<.001:
            raise ValueError('bay')
    for item,spec in zip(labels,LABELS):
        if item[0]!=spec[0] or not math.dist(item[1:],spec[1:])<.002:raise ValueError('sign')
    if [v[0] for v in steps]!=list(DOORS):raise ValueError('step count')
    for i,parts in steps:
        if len(parts)!=8 or not math.dist([parts[0][0],parts[-1][1]],ENDS[i])<.001:
            raise ValueError('step endpoints')
        if any(not (0<b-a<.021 and .025<h<.027) for a,b,h in parts) or any(
                not abs(a[1]-b[0])<.0001 for a,b in zip(parts,parts[1:])):
            raise ValueError('grade')
    edges=[r for r in data('TW660 door paving ') if r[:2]==['DC37',1]]
    paths=[v for v in data('TW660 access path ') if v[0]=='DC37' and v[6]<-.94]
    if len(edges)!=4 or len(paths)!=4:raise ValueError('street entrances')
    for i,(entry,heights) in DOORS.items():
        edge,=[r for r in edges if r[2]==i]
        if len(edge[4])!=5 or not all(
                t and abs(t[0])<.035 and t[1]>.99 and t[3]==[] and 0<=t[2]<len(edge[3]) for t in edge[4]):
            raise ValueError('threshold')
        # Reconstruct the step surface at the same five lateral positions as the engine.
        parts=dict(steps)[i]
        for j,t in enumerate(edge[4]):
            u=4+2*(j-2)*(1-.62/WIDTHS[i])
            a,b,_=parts[int(u)]
            clearance=a+(b-a)*(u-int(u))+.026-(entry[2]-entry[3]*.5+t[0])
            if not .024<clearance<.028:raise ValueError('step above paving')
        path,=[v for v in paths if math.dist(v[1:5],entry)<.001]
        if len(path[-1])!=3:raise ValueError('approach')
        for (height,node,miss,wall),ref in zip(path[-1],heights):
            if not (height is not None and abs(height-ref)<.004 and node and miss is not None
                    and 0<=miss<.002 and wall.endswith('/Lot_DC37')):raise ValueError('paving')
    tracks,=data('TW_W15_FOOT ')
    if list(map(len,tracks))!=COUNTS or any(
            not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.006
            for t,(a,b) in zip(tracks,STOPS)):raise ValueError('routes')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.01:raise ValueError('step')
    return dict(front=24,labels=len(labels),approaches=12,thresholds=20,sections=32,
                capsules=sum(map(len,tracks)),max_step=round(step,6))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
