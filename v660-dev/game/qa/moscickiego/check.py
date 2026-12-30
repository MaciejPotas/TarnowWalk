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
    east=data.reshape(1140,1584,3)[48:625]
    west=unpack('west').reshape(577,1057,3)
    assert np.array_equal(east[:,0],west[:,-1])
    grid=np.concatenate([west[:,:-1],east],axis=1)
    routes=json.loads((MOS/'roads.json').read_bytes())
    pts=routes['axis']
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
    assert set(shells)==({r['id'] for r in inventory if r['geometry']=='survey'}-{'DC72'})|{'D6AD'}
    for key,(base,faces) in shells.items():
        assert {k for k,_ in faces}=={'Wall','Roof'}
        assert all(len(r)>=3 and min(p[2] for p in r)>=base-.02 for _,r in faces),key
    print(len(ids),'candidates',len(shells),'LoD2 records')


if __name__=='__main__':
    run()
