"""Cross-check the windows, doors, street level and clearance at Zydowska 12."""
import json
from pathlib import Path
import sys

WEST=[2.911,4.728,8.634,11.948,15.487,19.034]
FRONT=[1.409,3.813,6.248,8.698]
COUNTS=(30,88,53,47)

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and [row for row in data('TW_ARCH_SLOPES ') if 'E08F' in row]!=[{"E08F":27}]:
        raise ValueError('roof planes')
    (holes,door),=data("TW_Z12 ")
    (tracks,)=data("TW_Z12_FOOT ")
    if len(holes)!=47 or len(tracks)!=4:
        raise ValueError('elevation record')
    heights={}
    for side,i,k,x,y,w,h,grille,entry in holes:
        key=side,i,k
        if key in heights or not (.6<w<1.6 and .3<h<2.7 and 5.3<y<18.1):
            raise ValueError('size or repeated opening')
        if side==5:
            if not (i in range(4) and k in range(4) and abs(x-FRONT[i])<.001):
                raise ValueError('street')
        elif side==11:
            if not (i in range(3) and k in (1,2) and abs(x-.991-i*1.613)<.001):
                raise ValueError('courtyard')
        elif side==4 and k==4:
            if i not in (4,5) or abs(x-9.861-(i-4)*2.507)>.001:
                raise ValueError('gable')
        elif side in (2,4):
            if (i not in (range(2) if side==2 else range(2,6)) or k not in range(4)
                    or (i,k)==(5,0) or abs(x+(0 if side==2 else 5.240016)-WEST[i])>.001):
                raise ValueError('west')
        else:
            raise ValueError('blind elevation')
        if entry!=(key==(5,1,0)) or grille!=(k==0 and (side==5 and i!=1 or side in (2,4) and i not in (3,5))):
            raise ValueError('ground floor')
        heights[key]=y
    for j,y in enumerate((7.216,11.602,13.498)):
        if abs(heights[4,3,j]-y)>.002:
            raise ValueError('stairwell')
    if not all(len(track)==n and all(4.<h<5.4 for h in track) for n,track in zip(COUNTS,tracks)):
        raise ValueError('walkway heights')
    step=max(abs(a-b) for track in tracks for a,b in zip(track,track[1:]))
    if step>.04:
        raise ValueError('walkway slope')
    x,y,z=door
    if abs(x-339.9769)+abs(z+149.54552)+abs(y-heights[5,1,0])>.002:
        raise ValueError('entrance')
    path,=[v for v in data("TW660 access path ") if v[0]=="E08F"]
    if (abs(path[1]-x)+abs(path[2]-z)+abs(path[3]-y)+abs(path[4]-2.604)>.002 or len(path[-1])!=3
            or not all(h is not None and abs(h-y+1.302)<.08 and name and miss is not None and
                       0<=miss<.002 and wall.endswith('/Lot_E08F') for h,name,miss,wall in path[-1])):
        raise ValueError('approach')
    landing,=[v for v in data("TW660 door paving ") if v[0]=="E08F"]
    if landing[1:3]!=[5,1] or len(landing[4])!=5 or not all(v and abs(v[0])<.08 and v[1]>.99 and
            0<=v[2]<len(landing[3]) and v[3]==[] for v in landing[4]):
        raise ValueError('threshold')
    return dict(bays=len(holes),gates=1,grilles=7,capsules=sum(COUNTS),approaches=3,thresholds=5,max_step=round(step,6))

if __name__=="__main__":
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
