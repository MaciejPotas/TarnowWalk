"""Sample a horizontal section of the real Tertila mesh against its mapped axis.
Usage: python passage_profile.py walls-all.jsonl output.csv [absolute_y] 
Source triangles must come from the matching game build, after passage assembly.
Station zero is the west end of OSM way 913947232. Lateral distance is negative
north of that line. A blank sample means no transverse wall was found at y.
"""
import csv
import hashlib
import json
from pathlib import Path
import sys

A = complex(150.636, -52.845)
Z = complex(185.713, -60.091)
u = (Z-A) / abs(Z-A)

def slices(triangles, y):
    for t in triangles:
        h = t[1::3]
        if y <= min(h) or y > max(h):
            continue
        p = [(complex(t[i],t[i+2])-A)/u for i in [0,3,6]]
        if max(z.real for z in p)<-19 or min(z.real for z in p)>38:
            continue
        ends=[]
        for i in range(3):
            if (h[i-1]<y<=h[i] or h[i]<y<=h[i-1]):
                ends.append(p[i-1]+(p[i]-p[i-1])*(y-h[i-1])/(h[i]-h[i-1]))
        if len(ends)==2 and abs(ends[1]-ends[0])>1e-5:
            yield ends

def extract(source, y):
    sha=hashlib.sha256()
    sections=[]
    with source.open('rb') as lines:
        for raw in lines:
            sha.update(raw)
            if not any(key in raw for key in [b'approaches/', b'Tertila_', b'D888', b'D889', b'E1CB']):
                continue
            row=json.loads(raw)
            for a,b in slices(row['triangles'], y):
                sections.append((a,b,row['mesh']))
    return sha.hexdigest(), sections

def projections(sections, station):
    hits=[]
    for a,b,label in sections:
        if min(a.real,b.real)<=station<max(a.real,b.real):
            d=(a+(b-a)*(station-a.real)/(b.real-a.real)).imag
            if abs(d)<7.:
                hits.append((d,label))
    return hits

def profile(source, dest, y):
    digest,sections=extract(source,y)
    print('sha256',digest,'segments',len(sections))
    limit=[10.,10.]
    with dest.open('w',newline='',encoding='utf-8-sig') as file:
        output=csv.writer(file)
        output.writerow(['station_m','y','direction','offset_m','x','z','object'])
        for j in range(-276,714):
            station=j*.05+.025
            hits=projections(sections,station)
            for side,name in ((-1,'north'),(1,'south')):
                distances=[(d*side,node) for d,node in hits if d*side>=0]
                if not distances:
                    output.writerow([round(station,3),y,name,None,None,None,None])
                    continue
                distance,label=min(distances)
                pt=A+u*complex(station,distance*side)
                i=int(side>0)
                limit[i]=min(limit[i],distance)
                output.writerow([round(station,3),y,name,round(distance*side,4),round(pt.real,4),round(pt.imag,4),label])
    print('Minimum one-sided visual clearance at y',y,limit)

if __name__=='__main__':
    profile(Path(sys.argv[1]),Path(sys.argv[2]),float(sys.argv[3]) if len(sys.argv)>3 else 7.6)
