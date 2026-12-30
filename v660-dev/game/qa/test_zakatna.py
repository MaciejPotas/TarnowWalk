"""Verify that the central rays actually face the street side of Zakątna."""
import json
import math
import unittest
from buildings import verify
from test_west_survey import read

STREET={"DC31":[2],"DC32":[5],"DC33":[2,3,4],"DC34":[6]}


def plinth(log,path):
    rows=read(log,"Zakatna plinth")
    ring,=[r[1] for r in json.loads(path.read_bytes()) if r[0]=="DC33"]
    verify([r[0] for r in rows]==STREET["DC33"],"missing plinth segment")
    end=None
    result=[]
    for i,left,right,ga,gb,high in rows:
        a,b=ring[i-1:i+1]
        length=math.dist(a,b)
        nx,nz=(b[1]-a[1])/length,(a[0]-b[0])/length
        verify(abs(high-9.56)<.002,"different eave level")
        for point,origin,grade in ((left,a,ga),(right,b,gb)):
            verify(math.dist(point,[origin[0]+nx*.122,grade+.468,origin[1]+nz*.122])<.001,
                   "plinth misses surveyed edge")
        if end:
            verify(math.dist(end,left)<.002 and abs(end[1]-left[1])<.0002,"plinth gap")
        end=right
        result.append([i,ga,gb])
    return result


def ray(row,ring,edges):
    pitch,yaw,roll=row["angles"]
    x,y,z=row["camera"]
    dx,dz=-math.sin(yaw),-math.cos(yaw)
    verify(abs(roll)<.001 and dz<-.35,"wrong street side")
    for i in edges:
        a,b=ring[i-1]
        u,v=ring[i][0]-a,ring[i][1]-b
        det=dx*v-dz*u
        if abs(det)<.001:continue
        d=((a-x)*v-(b-z)*u)/det
        t=((a-x)*dz-(b-z)*dx)/det
        if 0<=t<=1 and d>1:
            return round(y+d*math.tan(pitch),3)
    raise ValueError("missed street wall")


def check(log,frames,path):
    parcels={k:ring for k,ring,*_ in json.loads(path.read_bytes())}
    expected={f for f in frames if f.startswith("views/") and f[6:].split("-")[0] in STREET}
    rows=read(log,"Zakatna view")
    verify({row[0] for row in rows}==expected and len(rows)==len(expected),"street coverage")
    result={}
    for name,paving,owner,delta in rows:
        key=name[6:].split("-")[0]
        frame=frames[name]
        verify(owner=="/root/Tarnow/OldTownEast/Lot_"+key and 0<=delta<3 and
               abs(frame["camera"][1]-paving-1.62)<.003,"wrong street facade "+name)
        result[name]=ray(frame,parcels[key],STREET[key])
    return result


class StreetTests(unittest.TestCase):
    def test_plinth_needs_short_return(self):
        from unittest.mock import Mock
        path=Mock()
        path.read_bytes.return_value=b'[["DC33",[]]]'
        with self.assertRaises(ValueError):plinth("",path)

    def test_south_view(self):
        frame={"camera":[2,4,5],"angles":[0,0,0]}
        ring=[[0,0],[4,0]]
        self.assertEqual(ray(frame,ring,[1]),4)
        frame["camera"][0]=5
        with self.assertRaises(ValueError):ray(frame,ring,[1])
