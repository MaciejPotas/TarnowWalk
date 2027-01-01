"""Reconcile the archived survey, constructed meshes and live ray tests."""
import json
import math
import unittest
from pathlib import Path

from test_shared import inside, require

DATA=Path(__file__).parents[1]/"v660/market_wings.json"
EXPECTED={
    "E154":(204.914,22.471517,6,18,[1,2,10]),
    "DDB4":(161.935,22.727287,5,26,list(range(1,9))),
    "D7CC":(72.340,25.533637,2,8,[3,18,19,0]),
}
STATIONS={
    19:[(2.30439,3.51),(3.39691,3.791),(6.88564,3.567)],
    21:[(2.52622,3.51),(3.61422,3.791),(4.70222,3.51),(10.01738,3.567),(13.15823,3.51)],
}


def area(ring):
    a,b=zip(*[p[:2] for p in ring])
    return abs(sum(x*(b[i-1]-b[(i+1)%len(b)]) for i,x in enumerate(a)))/2


def survey(key,wing):
    size,peak,n,_,_=EXPECTED[key]
    ground=wing["ground"]
    roofs=wing["roofs"]
    require(len(roofs)==n and len(wing["walls"])==(9 if key=="D7CC" else 11)
            and wing["source"].split("-")[3]==key,key)
    require(abs(area(ground)-size)<.001 and abs(sum(map(area,roofs))-size)<.03,"area")
    require(abs(max(v[2] for r in roofs for v in r)-peak)<.001,"roof")
    # A duplicate roof and a missing one can have the same total area.
    rings=[[v[:2] for v in r] for r in roofs]
    xs,zs=zip(*ground)
    count=0
    for i in range(math.ceil((max(xs)-min(xs))*3)):
        for j in range(math.ceil((max(zs)-min(zs))*3)):
            x,z=min(xs)+(i+.37)/3,min(zs)+(j+.57)/3
            matches=sum(inside(r,x,z) for r in rings)
            if matches!=inside(ground,x,z):
                # The LoD2 boundary differs at the millimetre scale.
                gap=min(math.dist((x,z),(a+t*(c-a),b+t*(d-b)))
                        for ring in [ground]+rings for (a,b),(c,d) in zip(ring,ring[1:]+ring[:1])
                        if (a,b)!=(c,d)
                        for t in [max(0,min(1,((x-a)*(c-a)+(z-b)*(d-b))/((c-a)**2+(d-b)**2)))])
                require(gap<.012,"roof overlap or gap")
            count+=1
    return count


def arcade(number,rays,aisle):
    targets=[(x,h,d) for x,d in STATIONS[number] for h in (.47,1.43,2.03)]
    require(len(rays)==len(targets) and len(aisle)==4,"arcade count")
    for (x,y,owner,z),(u,h,depth) in zip(rays,targets):
        require(owner=="MarketContact_"+str(number) and abs(x-u)<.001 and abs(y-h)<.001
                and abs(z+depth)<.002,"arcade face")
    for (z,y,owner),(v,h) in zip(aisle,[(v,h) for v in (-1.32,-1.93) for h in (.38,1.77)]):
        require(abs(z-v)<.001 and abs(y-h)<.001 and owner=="","blocked arcade")
    return len(aisle)+len(rays)


def check_market(log,records,source=DATA,revision=15):
    wings=json.loads(source.read_bytes())["wings"]
    def rows(prefix):
        return [json.loads(row[len(prefix):]) for row in log.splitlines() if row.startswith(prefix)]
    result,=rows("TW660 market wings ")
    keys=set(EXPECTED) if revision>=15 else {"E154","DDB4"}
    require(set(wings)==set(result)==keys,"missing survey")
    for key in sorted(keys):
        size,_,n,openings,edges=EXPECTED[key]
        if key=="D7CC" and revision>=192:openings=10
        info=result[key]
        require(abs(info["coverage"]-size)<.03 and info["roof_planes"]==n and info["edges"]==edges
                and info["wall_panels"]==len(wings[key]["walls"]) and info["openings"]==openings,"geometry")
        entry=records[key]
        # The cadastral edge behind the Rynek 19 arcade remains a separate issue.
        gaps=[7] if key=="D7CC" else []
        require(entry["samples"]==entry["direct_contacts"]+len(gaps)==entry["ground"]>0
                and entry["verified_bodies"].get("OldTownEast/MarketWing_"+key)=={"E154":3,"DDB4":6,"D7CC":4}[key]
                and entry["unverified_edges"]==gaps,"market perimeter")
        info["grid"]=survey(key,wings[key])
    arcades=rows("TW660 market arcade ")
    require(sorted(row[0] for row in arcades)==[19,21],"missing arcade")
    return dict(wings=result,arcade_rays={str(row[0]):arcade(*row) for row in arcades})


class MarketSurvey(unittest.TestCase):
    def test_survey(self):
        for key,wing in json.loads(DATA.read_bytes())["wings"].items():
            self.assertGreater(survey(key,wing),900)
            wing["roofs"][0][0][2]=26.
            self.assertRaises(ValueError,survey,key,wing)

    def test_arcades(self):
        for n,targets in STATIONS.items():
            wall=[[x,y,"MarketContact_"+str(n),-d] for x,d in targets for y in (.47,1.43,2.03)]
            aisle=[[z,h,""] for z in (-1.32,-1.93) for h in (.38,1.77)]
            self.assertEqual(arcade(n,wall,aisle),len(wall)+4)
            for rows,index,value in [(wall,2,"Rynek"),(wall,3,-3.41),(aisle,2,"Wall"),(aisle,0,0.)]:
                row=rows[0]
                old=row[index]
                row[index]=value
                self.assertRaises(ValueError,arcade,n,wall,aisle)
                row[index]=old
