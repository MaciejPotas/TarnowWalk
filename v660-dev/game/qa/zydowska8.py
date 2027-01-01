"""Local and integrated checks at Zydowska 8 / Plac Rybny 5."""
import json
from pathlib import Path
import sys

AXES={(9,0):[1.298,4.173,7.982], (9,1):[1.586,4.876,8.314],
      (8,0):[6.476], (8,1):[6.476,9.631], (8,2):[6.475,9.628],
      **{(side,k):xs for side,xs in [(6,[1.097]),(4,[2.095,5.467]),(1,[1.331,3.696,6.061])]
         for k in range(2)}}
DOORS={(9,0):(307.02917,-144.26682,6.31829,8.892),(9,1):(309.87360,-144.68503,6.22879,8.892),
       (9,2):(313.64209,-145.23911,6.37085,9.036),(1,2):(302.38583,-168.36517,7.329,9.803)}
TRACKS=[(135,7.329,5.053),(75,7.329,6.665),(76,5.930,5.629),(76,4.794,7.329),
        (70,5.970,5.996),(25,5.996,5.945)]+[(29,6.489,y) for y in (5.121,5.042,4.980)]+[
        (3,y,6.371) for y in (6.100,6.074,6.054)]+[(22,4.657,4.794)]

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and data('TW_ARCH_SLOPES ')!=[{'E08D':16}]:
        raise ValueError('roof')
    (bays,doors,steps),=data('TW_Z8 ')
    (panels,*dims),=data('TW_TERRACE8 ')
    if __package__:
        from . import routes8
    else:
        import routes8
    tracks=routes8.paths(data('TW_Z8_FOOT '),routes8.ZYD,local)
    axes={(side,k,i):x for (side,k),xs in AXES.items() for i,x in enumerate(xs)}
    if len(bays)!=len(axes) or len(doors)!=4 or len(steps)!=2:
        raise ValueError('opening count')
    for s,k,i,x,y,w,h,door in bays:
        if (abs(axes.pop((s,k,i),-1)-x)>.001 or not (.48<w<1.83 and .92<h<2.69 and 7.5<y<15.4)
                or door!=(k==0 and (s,i) in DOORS)):
            raise ValueError('opening')
        if door and abs(y-h*.5-DOORS[s,i][2])>.002:
            raise ValueError('door level')
    if len(panels)!=7 or dims!=[7.329,6.489,19.772,1.472,.354,.162]:
        raise ValueError('terrace')
    for j,(i,x,lo,hi) in enumerate(panels):
        if j!=i or abs(x-(i+.5)*13.641/7)>.001 or [lo,hi]!=[6.162,7.261]:
            raise ValueError('exhibition')
    for i,(j,z,h) in enumerate(steps):
        if i!=j or abs(z-.369-i*.364)+abs(h-6.37085+i*.147)>.001:
            raise ValueError('street steps')
    paths=[v for v in data('TW660 access path ') if v[0]=='E08D']
    thresholds=[v for v in data('TW660 door paving ') if v[0]=='E08D']
    if (len(paths)!=4 or len(thresholds)!=4 or {(v[0],v[1]) for v in doors}!=DOORS.keys()
            or {(v[1],v[2]) for v in thresholds}!=DOORS.keys()):
        raise ValueError('entrances')
    for s,i,x,z,y,h in doors:
        a,b,lo,hi=DOORS[s,i]
        if abs(a-x)+abs(b-z)+abs(lo-y+.5*h)+abs(hi-y-.5*h)>.002:
            raise ValueError('entrance position')
        path,=[v for v in paths if abs(x-v[1])+abs(z-v[2])+abs(y-v[3])+abs(h-v[4])<.002]
        if len(path[-1])!=3:
            raise ValueError('path count')
        for j,(floor,node,miss,wall) in enumerate(path[-1]):
            expected=lo-.147*j if (s,i)==(9,2) else lo
            if (not node or floor is None or abs(floor-expected)>.024 or miss is None
                    or not 0<=miss<.002 or not wall.endswith('/Lot_E08D')):
                raise ValueError('approach')
            if s==1 and not node.endswith('/RybnyTerrace'):
                raise ValueError('parking')
            if (s,i)==(9,2) and j<2 and not node.endswith('/Z8Step'+str(j)):
                raise ValueError('shutters')
    for _,s,i,nodes,points in thresholds:
        if len(points)!=5 or not all(v and abs(v[0])<.024 and v[1]>.99 and
                0<=v[2]<len(nodes) and v[3]==[] for v in points):
            raise ValueError('threshold')
    if len(tracks)!=len(TRACKS):
        raise ValueError('routes')
    maxima=[]
    for i,(track,(count,start,end)) in enumerate(zip(tracks,TRACKS)):
        if len(track)!=count or abs(track[0]-start)+abs(track[-1]-end)>.008 or not all(4.5<h<7.34 for h in track):
            raise ValueError('route endpoints')
        delta=max(abs(a-b) for a,b in zip(track,track[1:]))
        if delta>(.178 if 9<=i<12 else .095):
            raise ValueError('uneven route')
        if 6<=i<9 and (abs(track[18]-5.334)>.005 or any(a+.001<b for a,b in zip(track,track[1:]))):
            raise ValueError('stair run')
        maxima.append(delta)
    return dict(bays=len(bays),doors=4,approaches=12,thresholds=20,panels=7,
                capsules=sum(map(len,tracks)),stairs=87,max_stair_delta=round(max(maxima[6:9]),6))

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
