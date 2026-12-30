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


def surveyed_ground(tiff,width=W):
    # WCS centres line up with whole metre coordinates in the game.
    assert hashlib.sha256(tiff.read_bytes()).hexdigest() == "25c6345306a3a191898f26c314e608ec1e616f4fcaa33064b6092e1d5b579ba0"
    with Image.open(tiff) as im:
        assert im.size==(1936,577) and im.mode=="F"
        h=np.asarray(im,dtype=float)[:,:width]-214.67590379491807
    assert np.isfinite(h).all() and -19<h.min()<h.max()<6
    # Short binomial filter suppresses individual outliers and lidar kerbs.
    for axis in (0,1):
        for _ in range(3):
            p=np.pad(h,((1,1),(0,0)) if axis==0 else ((0,0),(1,1)),mode='edge')
            h=.5*h+.25*(p.take(range(h.shape[axis]),axis)+p.take(range(2,h.shape[axis]+2),axis))
    return h


def convent(tiff):
    # The historic terrain rises over the auxiliary building and the
    # planting bed. Reuse the WCS filter and leave the roadway unchanged.
    nmt=surveyed_ground(tiff)
    box=nmt[68-Z:119-Z,-407-X:-350-X]
    assert box.shape==(51,57) and -14<box.min()<box.max()<-9
    blob=box.astype('<f4').tobytes()
    (OUT/'convent.deflate').write_bytes(len(blob).to_bytes(4,'little')+zlib.compress(blob,9))


def sowinskiego(tiff):
    # The eaves at Sowińskiego 2 and the imported pavement share a
    # local offset of 1.46 m vs ALS (1.285 m vs LoD2 at this site).
    nmt=surveyed_ground(tiff,1936)
    raw=np.fromfile(ROOT/'terrain.bin',dtype='<f4',offset=16).reshape(1140,1584,3)
    z,x=np.mgrid[-34:41,-233:-184]
    def fade(v):
        v=np.clip(v,0,1)
        return v*v*(3-2*v)
    # The rear of no. 6 abuts D9A3. Keep the existing party-wall
    # centre, door dimensions and west landings out of the blend.
    extent=230+4*fade((z+8)/16)
    edge=fade((x+extent)/(extent-219))*fade((-191-x)/16)
    edge*=fade((z+33)/41)*fade((40-z)/1.85)
    orig=raw[z+450,x+880]
    # Do not disturb the imported street, district boundary, the D724
    # landing or already graded samples along the Mościckiego axis.
    edge[orig[:,:,2]<0]=0
    target=nmt[z-Z,x-X]+1.46
    # Restore the two measured longitudinal gradients at the house line.
    # Feather onto the smoothed NMT outside the 1.6 m survey strip.
    lateral=x+214.47-(z-24.78)*.217
    mask=fade((6-np.abs(lateral-.72))/4)
    s=(24.78-z)*.979-(x+214.47)*.204
    profile=-6.407-s*np.where(s>0,.0327,.0368)-.01*(lateral-.65)
    lock=mask*fade((z-2)/6)
    target=target*(1-lock)+profile*lock
    y=orig[:,:,0]+edge*(target-orig[:,:,0])
    # Level the small yard landings only at the door, then taper back
    # into the cross slope. The surrounding grid keeps its road mask.
    for cx,cz in [(-227.53,13.87),(-227.547,31.745)]:
        r=np.hypot(x-cx,z-cz)
        blend=fade((4.55-r)/2.8)
        middle=y.ravel()[r.argmin()]
        y+=(middle-y)*blend
    # Match the slope at the two unmasked rows next to the imported kerb.
    collar=(x[0]>=-212)&(x[0]<=-207)
    y[-2,collar]=(y[-1,collar]+y[-3,collar])*.5
    active=edge>0
    k=3*((z+450)*1584+x+880)
    data=np.column_stack((k[active],orig[:,:,0][active],y[active])).astype('<f4')
    blob=data.tobytes()
    (OUT/'sow.deflate').write_bytes(len(blob).to_bytes(4,'little')+zlib.compress(blob,9))
    print(len(data),'Sowińskiego vertices, max correction',np.max(np.abs(data[:,1]-data[:,2])))
    return y


def build(tiff):
    sowinskiego(tiff)
    convent(tiff)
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
    # The westbound approach diverts around the one-way fork. The
    # junction flares into a left and a right turn near the stop bar.
    segment(margin,(-1605.7,-178.4),(-1614.84,-250.3),3.7)
    segment(margin,(-1608.9,-213.2),(-1610.2,-249.4),2.88)
    segment(margin,(-1610.4,-249.4),(-1616.0,-254.7),5.41)
    segment(margin,(-1609.0,-255.6),(-1674.7,-248.76),5.95)
    segment(margin,(-1607.06,-172.2),(-1604.3,-169.4),4.6)
    segment(margin,(-1615.83,-254.42),(-1601.13,-255.14),5.72)
    segment(margin,(-1601.13,-255.14),(-1589.21,-256.45),4.09)
    segment(margin,(-1619.6,-258.5),(-1592.6,-261.6),2.71)
    segment(margin,(-1605.7,-250.17),(-1591.8,-251.86),2.14)
    segment(margin,(-1610.2,-246.2),(-1604.6,-254.5),4.77)
    # Swept turn south of the exclusion triangle. Do not pave the tree bed.
    for a,b,w in [((-1608.2,-183.3),(-1611.2,-177.4),3.29),
                  ((-1611.2,-177.4),(-1619.6,-177.6),3.36),
                  ((-1611.2,-177.4),(-1606.9,-171.3),4.09),
                  ((-1607.6,-172.6),(-1602.7,-174.4),4.92)]:
        segment(margin,a,b,w)
    # Parallel parking 1144163878 follows the west side of Starowolskiego.
    segment(margin,(-358.11,18.16),(-364.71,-10.1),1.16)
    # Exit and receiving lanes from the aerial survey. The swept area
    # changes sides relative to the OSM centreline near the railway.
    for lane in [
            [(-1597.9,-166.3),(-1602.5,-175.),(-1604.7,-198.8),(-1610.7,-248.1)],
            [(-1671.6,-250.6),(-1715.9,-245.8),(-1763.1,-242.7),(-1796.7,-247.3),(-1830.9,-255.)],
            [(-1863.,-256.2),(-1819.1,-245.7),(-1797.5,-241.3),(-1751.,-228.6)]]:
        for u,v in zip(lane,lane[1:]):
            segment(margin,u,v,2.1)
    # Access to the apron on the south side, beyond the fork.
    segment(margin,(-1892.1,-251.4),(-1889.4,-266.3),2.02)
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
    west_zone=(x<-1586)&(z<-151)
    blend[west_zone]=np.clip((road[west_zone]+7)/6,0,1)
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
    # Skip a second old service strip on the walk in front of no. 16.
    # Retain the drive and the terminating street at the corner.
    setback=z-38.28+.3439*(x+356.98)
    zone=(x>=-374)&(x<=-356)&(setback>-4.5)&(setback<1.6)&(data[:,:,2]>=0)
    data[:,:,1][zone]=np.round(margin[zone],3)
    # The imported Malczewskiego surface climbed four metres above the
    # actual pavement within one building length. Fit the side entrance
    # and adjacent street to the WCS, retaining the Mościckiego junction.
    clinic=np.clip((x+385)/21,0,1)*np.clip((-x-326)/7,0,1)
    clinic*=np.clip((z-30)/7,0,1)*np.clip((112-z)/37,0,1)*np.clip((-main-1.)/3.,0,1)
    clinic*=clinic*(3-2*clinic)
    use=(clinic>0)&(data[:,:,2]>=0)
    floor[use]=np.round((floor+(nmt-floor)*clinic)[use],3)
    # Fit the 2a sidewalk to the WCS without extending the street
    # beyond the short stretch seen from the corner.
    side=x+358.297-.2233*(z-9.269)
    fit=np.clip((11-np.abs(side))/5,0,1)*np.clip((23-z)/9,0,1)*np.clip((z+20)/10,0,1)
    fit*=fit*(3-2*fit)
    use=(fit>0)&(data[:,:,2]>=0)
    # Use the common ALS reference of both wings. At the balcony
    # the height in the WCS is 0.26 m above this local datum.
    target=nmt-.26-.072+.072*np.clip(.4-road,0,1)
    floor[use]=np.round((floor+(target-floor)*fit)[use],3)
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
