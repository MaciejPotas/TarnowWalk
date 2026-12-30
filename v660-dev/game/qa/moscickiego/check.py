"""Validate stationing, grade, road continuity, IDs and shared tile seam."""
import csv
import json
import math
import struct
import zlib
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
MOS = ROOT/'v660/moscickiego'


def unpack(name):
    raw = (MOS/(name+'.deflate')).read_bytes()
    blob = zlib.decompress(raw[4:])
    assert len(blob) == struct.unpack('<I',raw[:4])[0]
    return np.frombuffer(blob,'<f4')


def run():
    data = np.fromfile(ROOT/'v660/terrain.bin','<f4',offset=16)
    edits = unpack('join').reshape(-1,4)
    for k,*v in edits:
        i=int(k)
        assert i%3==0 and 0<=i<len(data) and data[i+2]>=0
        data[i:i+3]=v
    # Existing threshold corrections compare against untouched survey
    # samples before building the collision mesh. Catch any edit upstream.
    protected=json.loads((ROOT/'v660/threshold_grades.json').read_bytes())
    for slot,vertices in protected.items():
        for x,z,before,_ in vertices:
            i=3*((z+450)*1584+x+880)
            assert abs(float(data[i])-before)<.0001 and data[i+1]<-6 and data[i+2]>=0,slot
    sow=unpack("sow").reshape(-1,3)
    ix=sow[:,0].astype(int)
    assert np.array_equal(ix,sow[:,0]) and len(np.unique(ix))==len(ix)
    assert np.all(ix%3==0) and np.all(data[ix+2]>=0)
    assert np.array_equal(data[ix],sow[:,1])
    assert np.max(np.abs(sow[:,1]-sow[:,2]))<2.4
    assert not set(ix).intersection(3*((z+450)*1584+x+880) for group in protected.values() for x,z,*_ in group)
    data[ix]=sow[:,2]
    # Sample the same diagonal used by district.terrain. Survey stations
    # run northwards from the corner via number 2 to number 4.
    def pavement(x,z):
        x+=880
        z+=450
        i,j=int(x),int(z)
        a,b=x-i,z-j
        k=3*(j*1584+i)
        return (data[k]*(1-max(a,b))+data[k+4755]*min(a,b)
                +data[k+3]*max(0,a-b)+data[k+4752]*max(0,b-a))
    for a,b,lo,hi in [((-211,40.04),(-214.47,24.78),-5.817,-6.407),
                       ((-214.47,24.78),(-217.61,9.73),-6.407,-6.91)]:
        dx,dz=np.subtract(b,a)
        length=np.hypot(dx,dz)
        for d in (.31,.65,.939,1.54):
            heights=np.array([pavement(a[0]+u*dx-d*dz/length,a[1]+u*dz+d*dx/length)
                              for u in np.linspace(0,1,81)])
            assert np.max(abs(heights-np.linspace(lo,hi,81)))<.064,(a,d,heights)
            assert np.max(abs(np.diff(heights)))*80/length<.098
            assert np.max(np.diff(heights))<.003
    print("Sowińskiego",len(ix),"vertices, 648 pavement samples")
    convent=unpack('convent').reshape(51,57)
    assert -14<convent.min()<convent.max()<-9
    for x,z,h in [(-372,83,203.355),(-372,86,203.322),(-371,92,203.175)]:
        assert abs(float(convent[z-68,x+407])+214.846-h)<.004
    for axis in (0,1):
        assert np.max(np.abs(np.diff(convent[12:27,32:43],axis=axis)))<.072
    yard=unpack('yard').reshape(-1,3)
    assert len(set(yard[:,0]))==len(yard)
    core=set(yard[yard[:,2]==1,0])
    for key in ('E0CF/3/3','E0D2/5/4'):
        assert all(3*((z+450)*1584+x+880) in core for x,z,*_ in protected[key])
    for k,height,weight in yard:
        i=int(k)
        z,x=divmod(i//3,1584)
        assert i%3==0 and -335<x-880<-294 and 27<z-450<86
        assert data[i+1]<-1 and data[i+2]>=0 and 0<weight<=1 and -15<height<-6
        data[i]+=weight*(height-data[i])
    east=data.reshape(1140,1584,3)[48:625]
    clinic=east[402+38:402+69,880-349:880-340,0]
    assert -11.94<clinic.min()<=clinic.max()<-10.95
    assert np.abs(np.diff(clinic,axis=0)).max()<.11
    court=east[402+37:402+40,880-324:880-321,0]
    assert np.abs(court[:,2]-court[:,0]-.03).max()<.01
    assert np.abs(court+10.729).max()<.04
    apron=east[402+37:402+44,880-317:880-302,0]
    assert max(np.abs(np.diff(apron,axis=axis)).max() for axis in (0,1))<.14
    # 19.26 m frontage and 13.24 m driveway adjacent to KANA.
    for a,b in [((-327.44,30.08),(-345.26,34.44)),((-304.25,22.85),(-323.28,25.81)),((-302.12,35.92),(-304.25,22.85))]:
        dx,dz=np.subtract(b,a)
        n=np.array([-dz,dx])/np.hypot(dx,dz)
        for x,z in np.linspace(a,b,41)+1.12*n:
            ix,iz=int(np.floor(x))+880,int(np.floor(z))+402
            u,v=x-np.floor(x),z-np.floor(z)
            tile=east[iz:iz+2,ix:ix+2,1]
            margin=(1-max(u,v))*tile[0,0]+min(u,v)*tile[1,1]+max(0,u-v)*tile[0,1]+max(0,v-u)*tile[1,0]
            assert margin<-.12,(x,z,margin)
    # The public approach to DF80 must stay on the sidewalk.
    for x in range(-371,-357):
        z=38.28-.3439*(x+356.98)
        for offset in (1.,1.5,2.):
            assert east[round(z-offset)+402,x+880,1]<-.1,(x,z,offset)
    west=unpack('west').reshape(577,1057,3)
    assert np.array_equal(east[:,0],west[:,-1])
    grid=np.concatenate([west[:,:-1],east],axis=1)
    routes=json.loads((MOS/'roads.json').read_bytes())
    pts=routes['axis']
    assert [r[3].split()[1] for r in routes['features'] if r[2]=='bus_stop']==['01','02','04','05','06','03']
    for x0,x1,z0,slope,direction in [(-900,-883,87.02,.0047,-1),(-1023,-1009,59.055,.123,1)]:
        for x in range(x0,x1+1):
            kerb=z0+slope*(x+(891.23 if direction<0 else 1013.))
            # At integral X the collision grid is linear along Z.
            for off in np.arange(.36,5.75,.12):
                z=kerb+direction*off
                iz=math.floor(z)
                m=grid[iz+402:iz+404,x+1936,1]
                width=m[0]+(z-iz)*(m[1]-m[0])
                assert width>.12,('false bay kerb',x,z,width)
    assert len(set(way[0] for way in routes['parts']))==len(routes['parts'])
    assert pts[:8]==[[-167.685,56.933],[-172.422,59.049],[-176.13,60.236],[-179.782,60.589],
                     [-183.416,59.963],[-188.812,57.772],[-203.594,51.483],[-255.998,31.865]]
    assert pts[-1]==[-1863.435,-259.983]
    import ast
    start=(ROOT/'v660/start.gd').read_text('utf8')
    places=ast.literal_eval(start.split('const PLACES=')[1].split('const PARK=')[0].strip())
    cars=ast.literal_eval(start.split('const PARK=')[1].split('\nvar ')[0].strip())
    walk=places[27][1:4:2]
    parked=cars[12][0:3:2]
    assert math.dist(walk,parked)<16 and math.dist(walk,pts[-1])<16
    approach=next(link[3] for link in routes['links'] if link[0]=='833077265')
    assert approach[-1]==pts[-1]
    # Walkway 1020116967 and the side drive must stay clear of all three lanes.
    for point in (walk,parked):
        offset=np.subtract(point,approach[0])
        street=np.subtract(approach[1],approach[0])
        t=np.dot(offset,street)/np.dot(street,street)
        assert 0<t<1 and 5.8<np.linalg.norm(offset-t*street)<12
    fork={row[0]:row[3] for row in routes['links'] if row[0] in ('173067542','173066536')}
    north,westbound=fork['173067542'][::-1],fork['173066536'][::-1]
    assert north[0]==pts[74] and north[-1]==westbound[0] and westbound[-1]==pts[82]
    assert [(a,b,d) for _,a,b,_,_,d in routes['parts'] if d]==[(0,6,1),(80,82,-1)]
    for line in (north,westbound):
        for a,b in zip(line,line[1:]):
            plan=np.linspace(a,b,math.ceil(math.dist(a,b)*4)+1)
            x,z=np.rint(plan+[1936,402]).astype(int).T
            assert np.min(grid[z,x,1])>=2.0
    # Recheck both wheel tracks against independent lane measurements.
    # This includes the edge of the painted gore, not just the OSM axes.
    lanes=[
        [(-1592.1,-163.4),(-1598.1,-166.5),(-1600.5,-169.1),(-1602.,-173.2),
         (-1602.5,-179.8),(-1604.7,-198.8),(-1607.6,-222.),(-1609.8,-239.),
         (-1610.7,-248.1),(-1611.7,-252.1),(-1614.,-256.),(-1617.,-258.),
         (-1620.2,-258.4),(-1629.2,-257.2),(-1636.8,-256.2),(-1648.,-254.6),
         (-1659.3,-252.5),(-1671.6,-250.6),(-1693.9,-247.8),(-1715.9,-245.8),
         (-1738.5,-243.8),(-1751.3,-242.8),(-1763.1,-242.7),(-1772.1,-243.4),
         (-1782.4,-244.3),(-1790.8,-245.7),(-1796.7,-247.3),(-1804.2,-247.9),
         (-1815.6,-251.1),(-1830.9,-255.),(-1842.5,-257.6),(-1859.1,-261.5)],
        [(-1848.8,-252.8),(-1831.7,-248.7),(-1819.1,-245.7),(-1807.,-243.2),
         (-1797.5,-241.3),(-1786.9,-238.1),(-1778.,-235.9),(-1771.8,-234.2),
         (-1763.5,-231.5),(-1751.,-228.6),(-1730.9,-221.8)],
        [(-1892.1,-251.4),(-1889.4,-266.3)]]
    count=0
    worst=0.
    clearance=10.
    for lane in lanes:
        for a,b in zip(lane,lane[1:]):
            plan=np.linspace(a,b,math.ceil(math.dist(a,b)*5)+1)
            dx,dz=np.subtract(b,a)
            normal=np.array([-dz,dx])/np.hypot(dx,dz)
            for track in (-.87,.87):
                xy=plan+track*normal+[1936,402]
                i,j=np.floor(xy).astype(int).T
                u,v=(xy-np.floor(xy)).T[:, :, None]
                h,road,_=((1-np.maximum(u,v))*grid[j,i]+np.minimum(u,v)*grid[j+1,i+1]
                          +np.maximum(0,u-v)*grid[j,i+1]+np.maximum(0,v-u)*grid[j+1,i]).T
                gradient=np.abs(np.diff(h))/np.linalg.norm(plan[1]-plan[0])
                count+=len(h)
                worst=max(worst,max(gradient))
                clearance=min(clearance,min(road))
                assert min(road)>.2 and max(gradient)<.13,(a,b,track,min(road),max(gradient))
    print('fork wheels',count,'max slope',round(worst,4),'min margin',round(clearance,3))
    samples=[]
    for a,b in zip(pts,pts[1:]):
        n=math.ceil(math.dist(a,b)*2)
        samples.extend(np.linspace(a,b,n,endpoint=False))
    xyz=np.array(samples)+[1936,402]
    i,j=np.floor(xyz).astype(int).T
    u,v=(xyz-np.floor(xyz)).T
    heights=(1-np.maximum(u,v))*grid[j,i,0]+np.minimum(u,v)*grid[j+1,i+1,0]+np.maximum(0,u-v)*grid[j,i+1,0]+np.maximum(0,v-u)*grid[j+1,i,0]
    gradient=np.abs(np.diff(heights))/np.linalg.norm(np.diff(xyz,axis=0),axis=1)
    margin=grid[np.rint(xyz[:,1]).astype(int),np.rint(xyz[:,0]).astype(int),1]
    print('samples',len(samples),'slope',max(gradient),samples[np.argmax(gradient)],'min margin',min(margin),samples[np.argmin(margin)])
    assert min(margin)>1.9 and max(gradient)<.18
    doc=ROOT/'docs/v660/moscickiego'
    def read(name):
        with (doc/name).open(encoding='utf-8-sig') as f:
            return list(csv.DictReader(f))
    inventory=read('INVENTORY.csv')
    ids=[r['id'] for r in inventory]
    assert len(set(ids))==len(ids) and ids==[r['id'] for r in read('levels.csv')]
    shells=json.loads((MOS/'shells.json').read_bytes())
    assert set(shells)==({r['id'] for r in inventory if r['geometry']=='survey'}-{'DC72','DF0E'})|{'D6AD'}
    for key,(base,faces) in shells.items():
        assert {k for k,_ in faces}=={'Wall','Roof'}
        assert all(len(r)>=3 and min(p[2] for p in r)>=base-.02 for _,r in faces),key
    print(len(ids),'candidates',len(shells),'LoD2 records')


if __name__=='__main__':
    run()
