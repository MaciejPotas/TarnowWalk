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
