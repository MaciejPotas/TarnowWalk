"""One metre grid, using the existing district's signed road margin convention."""
import json
import zlib
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parents[2]/'v660'
OUT = ROOT/'moscickiego'
# Estimated carriageway grade in scene metres, tied at the east end to the
# existing pavement. West of Szkotnik use nearby LoD2 ground levels.
GRADE = [(-1936,-16.1),(-1850,-15.99),(-1640,-15.85),(-1480,-15.59),
         (-1280,-15.12),(-1150,-15.2),(-1010,-14.28),(-900,-14.01),
         (-820,-13.93),(-730,-13.91),(-640,-13.14),(-560,-12.98),
         (-400,-12.96),(-354,-11.95),(-322,-11.02),(-298,-10.19),
         (-276,-8.84),(-256,-7.24),(-250,-7.08)]
X, Z, W, H = -1936, -402, 1687, 577


def build():
    raw = np.fromfile(ROOT/'terrain.bin', dtype='<f4', offset=16).reshape(1140,1584,3)
    west = -880-X
    data = np.zeros((H,W,3), dtype='<f4')
    data[:,:,0] = np.interp(np.arange(X,X+W),*zip(*GRADE))
    data[:,:,1] = -20
    data[:,:,2] = 1
    data[:,west:] = raw[Z+450:Z+450+H,:W-west]
    # The outer terrain takes the exact old edge heights beyond the street.
    for i in range(1,49):
        data[:,west-i,0] += (data[:,west,0]-data[:,west-i,0])*(1-i/49)
    roads = json.loads((OUT/'roads.json').read_bytes())
    margin = np.full((H,W),-100.)
    main = margin.copy()
    for _,a,b,kind,lanes,_ in roads['parts']:
        width = 4.65 if lanes == 3 else 3.32 if kind == 'tertiary' else 2.92
        for i in range(a,b):
            segment(main, roads['axis'][i],roads['axis'][i+1],width)
    for _,name,kind,line,direction in roads['links']:
        if kind in ('footway','path','cycleway','steps','pedestrian'):
            continue
        width = 1.87 if kind=='service' or direction=='yes' else 3.2 if kind=='tertiary' else 2.73
        if name=='Hodowlana' and line[0][1]<-300:
            width=3.12
        if name=='Ignacego Mościckiego':
            width=4.65 if line[-1][0]>-1890 else 3.32
        for u,v in zip(line,line[1:]):
            segment(margin,u,v,width)
    # Fade into the non-playable continuation near the outer boundary.
    segment(margin,[-1915.812,-272.921],[-1936,-278.65],3.32)
    segment(margin,[-1856.222,-322.104],[-1857.2,-349.6],3.12)
    foot = np.full((H,W),-100.)
    for _,line in roads['paths']:
        for u,v in zip(line,line[1:]):
            segment(foot,u,v,1.05)
    margin = np.maximum(margin,main)
    z,x = np.mgrid[Z:Z+H,X:X+W]
    # Do not change the D760 landing, or reopen voids over the base terrain.
    active = (x <= -256) & (margin > -8) & (data[:,:,2] >= 0)
    road = np.maximum(data[:,:,1], margin)
    data[:,:,1][active] = np.round(road[active],3)
    data[:,:,2][active] = 1
    # Dedicated walk coverage below 1.0, decoded in paving.gdshader.
    path = (x < -880) & (foot>-1) & (road<-.55)
    data[:,:,2][path] = .6-.4*np.clip(foot[path],-1,1)
    blend = np.clip((main+9)/7,0,1)*np.clip((-x-256),0,1)
    blend *= blend*(3-2*blend)
    grade = np.interp(x,*zip(*GRADE)) + .092*np.clip(.5-road,0,1)
    floor = data[:,:,0]
    use = (blend>0) & (data[:,:,2]>=0)
    floor[use] = np.round((floor+(grade-floor)*blend)[use],3)
    # The old infill plateau at -6.2 rose nearly 3 m between the road
    # and PSSE. Bring the approach to the revised E0D3 ground-floor datum.
    forecourt = np.clip(np.minimum(-x-260,x+312)/11,0,1)*np.clip((76-z)/16,0,1)
    forecourt *= np.clip((z-23+.255*(x+280))/9,0,1)
    forecourt *= forecourt*(3-2*forecourt)
    use = (forecourt>0) & (data[:,:,2]>=0) & (main < -1.6)
    target = np.clip(-9.075+.044*(x+282),-9.78,-8.51)
    floor[use] = np.round((floor+(target-floor)*forecourt)[use],3)
    # Store only the changed samples on the east side. Each record is
    # (flat float offset, height, road margin, surface), all exact in f32.
    r,c = np.where(np.any(data[:,west:] != raw[Z+450:Z+450+H,:W-west],axis=2))
    changes = np.column_stack((3*((r+Z+450)*1584+c),data[r,c+west])).astype('<f4')
    for name,array in [('west',data[:,:west+1]),('join',changes)]:
        blob=array.tobytes()
        (OUT/(name+'.deflate')).write_bytes(len(blob).to_bytes(4,'little')+zlib.compress(blob,9))
    print(len(changes),'changed samples, west',data[:,:west+1].shape)


def segment(grid,u,v,width):
    x,z = u
    dx,dz = v[0]-x,v[1]-z
    if dx*dx+dz*dz < .001:
        return
    l,r = max(0,int(min(x,v[0])-X)-16),min(W,int(max(x,v[0])-X)+17)
    a,b = max(0,int(min(z,v[1])-Z)-16),min(H,int(max(z,v[1])-Z)+17)
    if a>=b or l>=r:
        return
    j,i = np.mgrid[a:b,l:r]
    i,j = i+X-x,j+Z-z
    t = np.clip((i*dx+j*dz)/(dx*dx+dz*dz),0,1)
    view = grid[a:b,l:r]
    np.maximum(view,width-np.hypot(i-t*dx,j-t*dz),out=view)


if __name__ == '__main__':
    build()
