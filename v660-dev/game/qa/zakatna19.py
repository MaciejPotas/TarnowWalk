"""Hotel street, south gable and path around the projecting link."""
import json
from pathlib import Path
import sys

WEST=(1.149,3.126,7.648,9.544)
STOPS=((91,3.571,3.629),(18,3.629,3.526),(61,3.526,2.903),(8,3.674,3.717),
       (8,3.681,3.725),(8,3.686,3.730),(10,2.903,2.901),(25,2.901,2.720),(45,2.720,2.872))
GROUND=(3.49744,3.42466,3.30053,3.17240,3.04988)
DOOR=[386.55844,5.19712,-87.24874,3.084]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'E6DF':6}]:
        raise ValueError('roof')
    (bays,door,planters),=data('TW_HOTEL ')
    tracks,=data('TW_HOTEL_WALK ')
    (distance,rays),=data('TW_HOTEL_ACCESS ')
    if len(bays)!=23 or len(planters)!=5 or len(tracks)!=9:
        raise ValueError('count')
    if len(rays)!=3 or not all(0<=miss<.001 for miss in rays) or abs(distance-.968)>.001:
        raise ValueError('wall hit')
    if len(door)!=4 or sum(abs(a-b) for a,b in zip(door,DOOR))>.001:
        raise ValueError('entrance')
    axes={(3,k,i):x for i,x in enumerate(WEST) for k in range(3)}
    axes[3,0,4]=5.389
    for i in range(2):
        for k in range(3):
            axes[4,k,i]=3.93084+(1 if i else -1)*(.876 if k==2 else 1.824)
            if k!=2:axes[0,k,i]=4.471+1.728*i
    for s,k,i,x,y,w,h,entry in bays:
        if (abs(axes.pop((s,k,i),-1)-x)>.001 or entry!=((s,k,i)==(3,0,4))
                or not (.90<w<1.43 and 1.4<h<3.09 and 4.9<y<13.26)):
            raise ValueError('opening')
        value=door[1] if entry else {0:[5.031,9.257],3:[5.055,9.418,13.211],4:[4.96,9.218,12.832]}[s][k]
        if abs(y-value)>.002 or (entry and abs(h-door[3])>.001):
            raise ValueError('height')
    for j,(x,low) in enumerate(planters):
        if abs(x-.438-1.515*j)>.001 or abs(low-GROUND[j])>.002:
            raise ValueError('planter')
    for (count,a,b),track in zip(STOPS,tracks):
        if len(track)!=count or abs(track[0]-a)+abs(track[-1]-b)>.008:
            raise ValueError('route endpoints')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.016:
        raise ValueError('walkway step')
    path,=[v for v in data("TW660 access path ") if v[0]=="E6DF"]
    if (sum(abs(v-w) for v,w in zip(DOOR,[path[1],path[3],path[2],path[4]]))>.001
            or len(path[-1])!=3 or not all(h is not None and abs(h-door[1]+door[3]*.5)<.065
                and node and miss is not None and 0<=miss<.001 and wall.endswith('/Lot_E6DF')
                for h,node,miss,wall in path[-1])):
        raise ValueError('approach')
    landing,=[v for v in data("TW660 door paving ") if v[0]=="E6DF"]
    if landing[1:3]!=[3,4] or len(landing[4])!=5 or not all(v and abs(v[0])<.025 and v[1]>.99 and
            0<=v[2]<len(landing[3]) and v[3]==[] for v in landing[4]):
        raise ValueError('threshold')
    return dict(bays=len(bays),doors=1,planters=len(planters),approaches=3,thresholds=5,link_rays=1,
                door_rays=3,capsules=sum(map(len,tracks)),max_step=round(step,6))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
