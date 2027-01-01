"""Frontage of Zydowska 7 and the turn onto Stara."""
import json
import math

AXES=[(312.706909,-138.227615),(310.471344,-137.657959)]
WINDOWS=[(1,0,0,*AXES[0],7.421,1.203,2.658),(1,0,1,*AXES[1],7.669,1.19,2.139)]
for i,axis in enumerate(AXES):
    for k,frame in enumerate([(11.148,1.182,1.991),(14.315,1.167,1.906),(16.775,.675,.559)],1):
        WINDOWS.append((1,k,i,*axis,*frame))
TRACKS=[
    (65,6.014358,6.208457),(65,6.016921,6.196866),(65,6.020147,6.183027),
    (164,5.868792,5.976875),(164,5.859716,5.967703),(164,5.848293,5.955977),
    (81,6.122425,5.903136),(81,6.12032,5.898777),(81,6.117671,5.893289),
    (22,6.056612,6.085933),(22,6.066414,6.092706),(22,6.076174,6.10099)]
GROUND=[6.093624,6.087483,6.080603]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    def lot(key):
        return [v for v in data('TW660 '+key+' ') if v[0]=='DD17']
    if local and data('TW_ARCH_SLOPES ')!=[{'DD17':7}]:raise ValueError('roof')
    bays=lot('bay')
    if len(bays)!=len(WINDOWS):raise ValueError('count')
    for s,k,i,*ref in WINDOWS:
        bay,=[v for v in bays if v[1:4]==[s,k,i]]
        if bay[4] is not (k==i==0) or not math.dist(ref,bay[5:])<.001:raise ValueError('frame')
    edge,=lot('door paving')
    if edge[1:3]!=[1,0] or len(edge[4])!=5 or not all(p and abs(p[0])<.016 and p[1]>.99 and
            0<=p[2]<len(edge[3]) and not p[3] for p in edge[4]):raise ValueError('threshold')
    path,=lot('access path')
    if not math.dist(path[1:7],[*AXES[0],7.421,2.658,-.246926,-.969034])<.001:raise ValueError('door')
    for (h,node,miss,wall),expected in zip(path[-1],GROUND,strict=True):
        if not (h and abs(h-expected)<.003 and node and miss is not None
                and 0<=miss<.002 and wall.endswith('/Lot_DD17')):raise ValueError('approach')
    routes,=data('TW_DD17_FOOT ')
    for t,(count,a,b) in zip(routes,TRACKS,strict=True):
        if len(t)!=count or not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.004:
            raise ValueError('route')
    step=max(abs(a-b) for t in routes for a,b in zip(t,t[1:]))
    if step>.007:raise ValueError('paving')
    return dict(windows=7,doors=1,approaches=3,thresholds=5,capsules=sum(map(len,routes)),max_step=round(step,6))
