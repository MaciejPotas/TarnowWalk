"""Independently verify the survey, party walls and the lane below the eaves."""
import json
import math
import unittest
from pathlib import Path

PAIRS = {
    ('D7CC',1):('DC6E',0), ('D7CC',2):('DC6E',9), ('D7CC',4):('DC6E',5),
    ('D7CC',20):('D72C',2), ('D7CC',21):('D72C',1), ('D888',1):('D889',5),
    ('E154',0):('DDB4',4), ('E154',11):('DDB4',5),
    ('D773',12):('D63B',1), ('D773',13):('D63C',0), ('D773',14):('D63C',1),
    ('DECB',9):('E023',3), ('DECB',10):('E023',4), ('DECB',12):('E023',6),
    ('D946',2):('E15E',0), ('D7CA',6):('D7C9',6), ('D7CA',7):('D7C9',5)
}


def require(ok, label):
    if not ok:
        raise ValueError(label)


def inside(ring,x,y):
    return sum((b>y)!=(d>y) and x<(c-a)*(y-b)/(d-b)+a
               for (a,b),(c,d) in zip(ring,ring[1:]+ring[:1]))%2


def joint(key,i,record,rings,bodies):
    parcel,j=PAIRS[key,i]
    prefix={"D7C9":"Shell_","D889":"Shell_","DDB4":"MarketWing_"}
    path="OldTownEast/"+prefix.get(parcel,"Lot_")+parcel
    require(record["valid"] is True and record["edge"]==j and record["owner"]==path
            and bodies.get(f"{path}:shared:{j}")==1, "wrong party wall")
    ring=rings[key]
    other=rings[parcel]
    a,b=ring[i-1],ring[i]
    u,v=other[j-1],other[j]
    error=min(max(math.dist(a,p),math.dist(b,q)) for p,q in ((u,v),(v,u)))
    length=math.dist(a,b)
    require(error<=.008 and abs(error-record["error"])<.00005 and length>=1, "survey mismatch")
    dx,dy=b[0]-a[0],b[1]-a[1]
    require(len(record["data"])==19,"missing station")
    for n,(index,side,grade,levels) in enumerate(record["data"],1):
        require(n==index and side in (-1,1) and math.isfinite(grade),"station")
        for sign in (-1,1):
            x=a[0]+dx*n/20+dy/length*.16*sign
            y=a[1]+dy*n/20-dx/length*.16*sign
            require(inside(ring,x,y)==(side==sign) and inside(other,x,y)==(side!=sign),
                    "overlapping interiors")
        require(len(levels)==5 and all(len(line)==2 and all(0<=v<=.009 for v in line)
                                        for line in levels),"missing or offset wall")


def footway(data):
    require(data["valid"] is True, "lane")
    walls,ground,clear=(data[k] for k in ("walls","ground","clear"))
    require(len(walls)==78 and len(ground)==119 and len(clear)==21,"lane counts")
    for n in range(13):
        for k,side in enumerate((-1,1)):
            name="OldTownEast/Lot_"+("E424" if side<0 else "E3B4")
            for j,h in enumerate((.347,1.41,1.982)):
                station,s,height,target,d=walls[n*6+k*3+j]
                require((station,s,target)==(n,side,name) and abs(height-h)<.00001
                        and abs(d-1.32)<=.002, "lane width")
    for i in range(7):
        for j in range(17):
            lane,station,y,slope=ground[17*i+j]
            require((lane,station)==(i-3,j) and -7.05<y<-6.60 and .90<=slope<=1.00001
                    and (not j or abs(y-ground[17*i+j-1][2])<=.118),"lane floor")
        for j,h in enumerate((.342,.943,1.75)):
            lane,height,hit=clear[3*i+j]
            require(lane==i-3 and abs(height-h)<.00001 and hit=="","blocked lane")


def check_shared(log,samples,revision=14):
    rings={k:r for k,r,*_ in json.loads((Path(__file__).parents[1]/"v660/parcels.json").read_bytes())}
    seen=set()
    lines=log.splitlines()
    for line in lines:
        if line.startswith("TW660 joint "):
            _,_,key,i,raw=line.split(" ",4)
            i=int(i)
            require((key,i) in PAIRS and (key,i) not in seen,"unexpected joint")
            joint(key,i,json.loads(raw),rings,samples[key]["verified_bodies"])
            seen.add((key,i))
    expected=set(PAIRS)
    if revision<14:
        expected-={('E154',0),('E154',11)}
    if revision<13:
        expected-={k for k in PAIRS if k[0] in ('D7CC','D888')}
    require(seen==expected,"missing joints")
    def single(marker):
        row, = [json.loads(s[len(marker):]) for s in lines if s.startswith(marker)]
        return row
    footway(single("TW660 Burek footway "))
    for key in ("E424","E3B4"):
        require(samples[key]["verified_bodies"].get(f"OldTownEast/Lot_{key}:footway")==1,"lane owner")
    roof=samples["D7C9"]["roof_measurement"]
    require(roof["seam"]==1225 and roof["mesh"].endswith("/Katedralny_1_Return")
            and abs(roof["gable"]-23.1169)<.005 and abs(roof["height"]-14.207)<.005,"roof seam")
    bays,doors=single("TW660 Kopernika 5 ")
    require(bays==[5,3,2,3,2,3,5] and len(doors)==5,"school facade")
    for (x,y),(sx,sy) in zip(doors,[(-111.335,-5.854),(-85.51,-5.308),(-82.67,-5.246),
                                    (-79.83,-5.181),(-54.65,-4.654)]):
        require(abs(x-sx)<.005 and abs(y-sy)<.03,"school threshold")
    return dict(party_rays=len(seen)*190, lane_rays=218, seam=roof["seam"], doors=len(doors))


class SurveyTests(unittest.TestCase):
    def setUp(self):
        self.lane=dict(valid=True,
            walls=[[n,s,h,"OldTownEast/Lot_"+name,1.32] for n in range(13)
                   for s,name in [(-1,"E424"),(1,"E3B4")] for h in (.347,1.41,1.982)],
            ground=[[n,j,-6.8,1] for n in range(-3,4) for j in range(17)],
            clear=[[n,h,""] for n in range(-3,4) for h in (.342,.943,1.75)])

    def test_lane(self):
        footway(self.lane)
        for group,index,wrong in [("walls",4,1.30),("walls",3,"Other"),("ground",3,.1),
                                  ("ground",2,-6.94),("clear",2,"Rail"),("ground",1,3)]:
            row=self.lane[group][0]
            old=row[index]
            row[index]=wrong
            with self.assertRaises(ValueError):
                footway(self.lane)
            row[index]=old

    def test_party_wall(self):
        rings={"D946":[[0,2],[0,0],[4,0],[4,2]],"E15E":[[0,0],[0,-3],[4,-3],[4,0]]}
        body="OldTownEast/Lot_E15E"
        record=dict(owner=body,edge=0,valid=True,error=0,
                    data=[[n,-1,0,[[0,0] for _ in range(5)]] for n in range(1,20)])
        def check():
            joint("D946",2,record,rings,{body+":shared:0":1})
        check()
        record["owner"]="Other"
        self.assertRaises(ValueError,check)
        record["owner"]=body
        record["data"][0][0]=2
        self.assertRaises(ValueError,check)
        record["data"][0][0]=1
        record["data"][15][3][4][1]=.02
        self.assertRaises(ValueError,check)
        record["data"][15][3][4][1]=0
        rings["E15E"]=[[0,0],[0,3],[4,3],[4,0]]
        self.assertRaises(ValueError,check)

