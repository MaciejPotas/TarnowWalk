"""One metre grid, using the existing district's signed road margin convention."""
import hashlib
import sys
import json
from PIL import Image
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


def surveyed_ground(tiff):
    # WCS centres line up with whole metre coordinates in the game.
    assert hashlib.sha256(tiff.read_bytes()).hexdigest() == "25c6345306a3a191898f26c314e608ec1e616f4fcaa33064b6092e1d5b579ba0"
    with Image.open(tiff) as im:
        assert im.size==(1936,577) and im.mode=="F"
        h=np.asarray(im,dtype=float)[:,:W]-214.67590379491807
    assert np.isfinite(h).all() and -19<h.min()<h.max()<6
    # Short binomial filter suppresses individual outliers and lidar kerbs.
    for axis in (0,1):
        for _ in range(3):
            p=np.pad(h,((1,1),(0,0)) if axis==0 else ((0,0),(1,1)),mode='edge')
            h=.5*h+.25*(p.take(range(h.shape[axis]),axis)+p.take(range(2,h.shape[axis]+2),axis))
    return h


def build(tiff):
    nmt=surveyed_ground(tiff)
    raw = np.fromfile(ROOT/'terrain.bin', dtype='<f4', offset=16).reshape(1140,1584,3)
    west = -880-X
    data = np.zeros((H,W,3), dtype='<f4')
    data[:,:,0] = nmt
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
    # Pułaskiego east approach, including a third lane for left turns.
    q=np.arange(X,X+W)
    taper=np.minimum(np.clip((-q-759)/19,0,1),np.clip((q+827)/12,0,1))
    main+=1.33*taper
    for _,name,kind,line,direction in roads['links']:
        if kind in ('footway','path','cycleway','steps','pedestrian'):
            continue
        width = 1.87 if kind=='service' or direction=='yes' else 3.2 if kind=='tertiary' else 2.73
        if name=='Kazimierza Pułaskiego':width=3.23
        if name=='Hodowlana':
            width=3.2 if line[0][1]<-300 else 2.4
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
    # The north pavement runs behind a planting strip at Dembowskiego.
    for a,b in [((-924,73.2),(-885.3,73.4)),((-885.3,73.4),(-826.7,74.1))]:
        segment(foot,a,b,1.04)
    # Boarding areas, with through routes behind the shelters.
    for a,b in [((-910,90.34),(-877,90.32)),((-1033,53.79),(-997,58.22))]:
        segment(foot,a,b,1.52)
    # Concrete bays. Fill the space from the lane to the outside kerb.
    for a,b,c,d in [
            ((-913,83.2),(-901,85.22),(-882,85.31),(-868,83.34)),
            ((-1042,60.9),(-1024,59.45),(-1008,61.421),(-987,67.1))]:
        for u,v in [(a,b),(b,c),(c,d)]:
            segment(margin,u,v,1.75)
    # Overlap both distance fields to prevent a false kerb at the
    # centre of the northern bay even between the 1 m sample points.
    segment(margin,(-1035,60.89),(-998,65.44),1.81)
    segment(margin,(-905,83.5),(-877,83.79),1.49)
    margin = np.maximum(margin,main)
    z,x = np.mgrid[Z:Z+H,X:X+W]
    # Do not change the D760 landing, or reopen voids over the base terrain.
    active = (x <= -256) & (margin > -8) & (data[:,:,2] >= 0)
    road = np.maximum(data[:,:,1], margin)
    data[:,:,1][active] = np.round(road[active],3)
    data[:,:,2][active] = 1
    # Dedicated walk coverage below 1.0, decoded in paving.gdshader.
    path = ((x < -880) | ((x< -770)&(z>64)&(z<101))) & (foot>-1) & (road<-.55) & (data[:,:,2]>=0)
    data[:,:,2][path] = .6-.4*np.clip(foot[path],-1,1)
    blend = np.clip((main+9)/7,0,1)*np.clip((-x-256),0,1)
    blend *= blend*(3-2*blend)
    # Preserve the reviewed eastern thresholds and tie into the measured
    # surface between Starowolskiego and Krasinskiego. West of the seam
    # blend out the seam correction within the same envelope as the east.
    survey_weight = np.clip((-x-380)/64,0,1)
    survey_weight *= survey_weight*(3-2*survey_weight)
    grade = nmt*survey_weight+np.interp(x,*zip(*GRADE))*(1-survey_weight)
    grade += .092*np.clip(.5-road,0,1)
    floor = data[:,:,0]
    use = (blend>0) & (data[:,:,2]>=0)
    floor[use] = np.round((floor+(grade-floor)*blend)[use],3)
    # The old infill plateau at -6.2 rose nearly 3 m between the road
    # and PSSE. Bring the approach to the revised E0D3 ground-floor datum.
    forecourt = np.clip(np.minimum(-x-260,x+311)/11,0,1)*np.clip((76-z)/16,0,1)
    forecourt *= np.clip((z-23+.255*(x+280))/9,0,1)
    forecourt *= forecourt*(3-2*forecourt)
    use = (forecourt>0) & (data[:,:,2]>=0) & (main < -1.6)
    target = np.clip(-9.075+.044*(x+282),-9.78,-8.51)
    floor[use] = np.round((floor+(target-floor)*forecourt)[use],3)
    # KANA. A legacy footpath previously appeared as asphalt against
    # the plinth. The south parking stripe bends with the carriageway.
    curb=19.32+.0064*(x+305)**2
    bay=np.minimum(z-(curb-4.92),curb+1.93-z)
    weight=np.clip(np.minimum(x+334,-x-291)/7,0,1)*np.clip((10-np.abs(z-19))/3,0,1)
    zone=(weight>0)&(data[:,:,2]>=0)
    data[:,:,1][zone]=np.round((road+(bay-road)*weight)[zone],3)
    # Paved side access rises gently to the courtyard. Keep the preserved
    # rear landing samples and the public roadway independent of this fit.
    drive=np.clip(np.minimum(x+310,-x-293)/5,0,1)*np.clip((z-22)/5,0,1)*np.clip((43-z)/6,0,1)
    use=(drive>0)&(data[:,:,2]>=0)
    target=-10.371+.016*(z-23)+.023*(x+304)
    floor[use]=np.round((floor+(target-floor)*drive)[use],3)
    # Remove the old asphalt strip on OSM footway 770922444.
    # Preserve the actual Mościckiego and Malczewskiego carriageways.
    distance=z-30.08+.2447*(x+327.44)
    zone=(x>=-348)&(x<=-326)&(distance>-3.85)&(distance<1.6)&(data[:,:,2]>=0)
    data[:,:,1][zone]=np.round(margin[zone],3)
    # The imported Malczewskiego surface climbed four metres above the
    # actual pavement within one building length. Fit the side entrance
    # and adjacent street to the WCS, retaining the Mościckiego junction.
    clinic=np.clip((x+385)/21,0,1)*np.clip((-x-326)/7,0,1)
    clinic*=np.clip((z-30)/7,0,1)*np.clip((112-z)/37,0,1)*np.clip((-main-1.)/3.,0,1)
    clinic*=clinic*(3-2*clinic)
    use=(clinic>0)&(data[:,:,2]>=0)
    floor[use]=np.round((floor+(nmt-floor)*clinic)[use],3)
    # The historic sill validator needs its original input. Apply these
    # courtyard measurements after the validator and before triangulation.
    weight=np.clip(np.minimum(x+335,-x-294)/10,0,1)*np.clip(np.minimum(z-27,86-z)/9,0,1)
    weight*=weight*(3-2*weight)
    r,c=np.where((weight>0)&(data[:,:,2]>=0)&(data[:,:,1]<-1))
    # Relative ALS grade in the narrow 112_BUD courtyard. The WCS and
    # cloud use different vertical datums. Anchor the measured crossfall
    # to the same local datum as the eaves and feather under the walls.
    local_x=x+323.13-.19*(z-37.93)
    blend=np.clip((5.5-np.abs(local_x))/3,0,1)*np.clip(np.minimum(z-29,44-z)/5,0,1)
    target=-10.729+.015*(x+323.13)
    nmt=nmt+(target-nmt)*blend
    yard=np.column_stack((3*((r+Z+450)*1584+c+X+880),nmt[r,c],weight[r,c])).astype('<f4')
    # Store only the changed samples on the east side. Each record is
    # (flat float offset, height, road margin, surface), all exact in f32.
    r,c = np.where(np.any(data[:,west:] != raw[Z+450:Z+450+H,:W-west],axis=2))
    changes = np.column_stack((3*((r+Z+450)*1584+c),data[r,c+west])).astype('<f4')
    for name,array in [('west',data[:,:west+1]),('join',changes),('yard',yard)]:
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
    build(Path(sys.argv[1]))
