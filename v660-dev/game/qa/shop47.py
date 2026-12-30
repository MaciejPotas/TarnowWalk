"""Validate the surveyed street edge and independent approach heights at 47."""
import json
import math
from pathlib import Path

RING=next(r[1] for r in json.loads((Path(__file__).resolve().parents[1]/'v660/blocks.json').read_bytes()) if r[0]=='E093')
A,B=RING[-1],RING[0]
WIDTH=math.dist(A,B)
DX,DZ=[(b-a)/WIDTH for a,b in zip(A,B)]
NORMAL=(-DZ,DX)
OPENINGS=[[1.99,1.81,False],[4.62,1.19,True],[7.24,2.127,False],[9.727,1.213,True]]


def check_roof(rows, local):
    def single(tag):
        result, = [json.loads(line[len(tag):]) for line in rows if line.startswith(tag)]
        return result
    count, high, rise, offsets = single('TW_47_EAVES ')
    if count!=2 or high!=13.53 or rise!=5.12 or not math.dist(offsets,[.538]*4)<.002:
        raise ValueError('uneven gutter projection')
    south=single('TW_47_SOUTH ')
    if not math.dist(south,[math.dist(RING[-2],RING[-1]),13.7841,18.6541,13.6541,9])<.002:
        raise ValueError('south gable')
    if local and single('TW_47_TILE_COUNT ')!=8:
        raise ValueError('survey roof triangle count')


def check(rows,local):
    def single(tag):
        result,=[json.loads(line[len(tag):]) for line in rows if line.startswith(tag)]
        return result
    length,sill,head,division,openings=single('TW_47_SHOP ')
    if openings!=OPENINGS or abs(length-WIDTH)>.002 or abs(head-sill-2.098)>.002 or division-head<.64:
        raise ValueError('street elevation')
    if local:
        samples=single('TW_47_STEPS ')
        if [(n,j) for n,j,*_ in samples]!=[(3,0),(3,1),(3,2),(3,3),(1,0),(1,1)]:
            raise ValueError('missing tread or sidewalk')
        if any(not (abs(height-.147*j)<.032 and 0<=miss<.002) for _,j,height,miss in samples):
            raise ValueError('collision or grade')
        return
    bays=[]
    stations=[]
    for line in rows:
        if line.startswith('TW660 bay ["E093",0,0,'):
            _,_,_,j,door,x,z,_,width,_=json.loads(line.split(' ',2)[2])
            station=(x-A[0])*DX+(z-A[1])*DZ
            u,w,expected=OPENINGS[j]
            if abs(station-u)>.003 or abs(width-w)>.002 or door is not expected:
                raise ValueError('misaligned bay')
            bays.append(j)
        if not line.startswith('TW660 access path ["E093",'):continue
        _,x,z,y,h,nx,nz,hits=json.loads(line.split(' ',3)[3])
        if math.dist((nx,nz),NORMAL)>.002:continue
        station=(x-A[0])*DX+(z-A[1])*DZ
        stations.append(station)
        if abs((z-A[1])*DX-(x-A[0])*DZ-.373)>.003 or len(hits)!=3 or h<2.1:
            raise ValueError('door position')
        # .46 and .85 m reach the second and lowest treads, 1.22 m the paving.
        drops=(.147,.294,.441) if station<6 else (.147,)*3
        for (floor,_,miss,_),drop in zip(hits,drops):
            if floor is None or miss is None or not (abs(y-h*.5-floor-drop)<.045 and 0<=miss<.01):
                raise ValueError(('access',station,hits))
    if sorted(bays)!=[0,1,2,3] or len(stations)!=2 or math.dist(sorted(stations),(4.62,9.727))>.004:
        raise ValueError('incomplete street measurements')
