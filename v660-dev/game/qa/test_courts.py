"""Reconcile cadastral surveys without overwriting the original OSM measurements."""
from collections import Counter
import json
import math
import statistics
import unittest

from buildings import verify
from test_west_survey import read


MAPS={"CEA2":"osm-221182652","E195":"osm-221182580","DEC6":"osm-221182648",
      "0F02":"osm-221183206","E16D":"osm-213811558"}


def area(ring):
    return abs(sum(x*ring[i-1][1]-y*ring[i-1][0] for i,(x,y) in enumerate(ring)))*.5


def registration(base,other):
    # Estimate translation only from mutually nearest corners. A new
    # extension, missing corner or change of direction is not an offset.
    matches={}
    for i,pt in enumerate(other):
        j=min(range(len(base)),key=lambda n:math.dist(base[n],pt))
        q=base[j]
        if math.dist(q,pt)<.28 and min(range(len(other)),key=lambda n:math.dist(other[n],q))==i:
            matches[i]=(j,[a-b for a,b in zip(pt,q)])
    verify(len(matches)>=4,"not enough matching corners")
    shift=[statistics.median(c) for c in zip(*(v for _,v in matches.values()))]
    fitted={i:j for i,(j,delta) in matches.items() if math.dist(delta,shift)<.020}
    edges={}
    for i,j in fitted.items():
        if fitted.get((i-1)%len(other))==(j-1)%len(base):
            edges[i]=j
    return dict(shift_m=shift,matching_corners=len(fitted),corners=[len(base),len(other)]),edges


def profile(stations,levels=3):
    verify(len(stations)==19,"station count")
    counts=[0]*levels
    owners=Counter()
    errors=[]
    floors=[]
    for number,(index,grade,rays) in enumerate(stations,1):
        verify(index==number and -20<grade<20 and len(rays)==levels*2,"bad profile")
        floors.append(grade)
        for i,ray in enumerate(rays):
            if ray is None:continue
            owner,offset,alignment=ray
            verify(owner and 0<=offset<=.154 and 0<=alignment<=1.00001,"bad wall hit")
            owners[owner]+=1
            if offset<.003 and alignment>.9999:
                counts[i//2]+=1
                errors.append(offset)
    return dict(min_grade=min(floors),max_grade=max(floors),exact_rays=counts,
                owners=dict(owners),peak_m=max(errors,default=None))


def wall(tile):
    return f"Krakowska/wall650_{tile}/wall650_{tile}_col"


def low_face(stations,triangles,ring):
    # GUGiK DE05, lower eave 204.16-204.18 m above datum, Y up.
    # Verify both top vertices on the actual mesh before comparing heights.
    a,b=ring[1:3]
    top=[204.16-214.6759,204.18-214.6759]
    for (x,z),y in zip((a,b),top):
        verify(any(math.dist(v,[x,y,z])<.001 for t in triangles for v in t),"DE05 eave")
    result=profile(stations,7)
    verify(set(result["owners"])=={wall(1194)},"DE05 provenance")
    hs=[]
    for n,ground,hits in stations:
        clearance=top[0]+(top[1]-top[0])*n/20-ground
        hs.append(clearance)
        verify(.91<clearance<1.40,"DE05 moved")
        for i,y in enumerate((.12,.28,.45,.65,.90,1.10,1.41)):
            for hit in hits[i*2:i*2+2]:
                verify(abs(clearance-y)<.003 or (hit is not None)==(y<clearance),"DE05 vertical profile")
                if hit:verify(hit[1]<.003 and hit[2]>.9999,"DE05 face")
    return dict(result,lower_m=min(hs),upper_m=max(hs))


def check_party_wall(stations):
    # From the extension we hit its recessed face first. From the house
    # the original imported face must still be the nearest surface.
    section=profile(stations)
    for _,_,rays in stations:
        for extension,house in zip(rays[::2],rays[1::2]):
            verify(extension and extension[0]=="OldTownEast/Lot_osm-1034601500"
                   and .0039<extension[1]<.0041 and extension[2]>.9999,"extension face")
            verify(house and house[0]==wall(795) and house[1]<.003 and house[2]>.9999,
                   "original party wall")
    section["recessed_rays"]=[19]*3
    return section


def check_courts(log,lots,folder):
    data,=read(log,"court survey")
    tiles,=read(log,"court walls")
    rings={k:ring for k,ring,*_ in json.loads((folder/"parcels.json").read_bytes())}
    aliases=json.loads((folder/"aliases.json").read_bytes())
    verify(set(data["areas"])==MAPS.keys(),"missing map")
    sections={k:profile(v) for k,v in data["faces"].items() if k!="DE05-2"}
    low=low_face(data["faces"]["DE05-2"],tiles["1194"][1],rings["DE05"])
    aligned={}
    maps={}
    for k,osm in MAPS.items():
        base,other=rings[k],rings[osm]
        a,b,overlap=data["areas"][k]
        verify(aliases[osm]==k and abs(area(base)-a)<.002 and abs(area(other)-b)<.002
               and .94*max(a,b)<overlap<=min(a,b),"map "+k)
        info,edges=registration(base,other)
        maps[k]=dict(info,areas_m2=[a,b,overlap],source= osm,raw_gaps=lots[osm]["unverified_edges"])
        if k not in ("E195","DEC6"):continue
        verify(info["matching_corners"]>=.90*max(info["corners"]) and
               lots[k]["direct_contacts"]==lots[k]["samples"]==lots[k]["ground"],k)
        owner=wall(996 if k=="E195" else 896)
        for i in ([6,10,13] if k=="E195" else [7,17,18]):
            verify(edges.get(i)==i,"unmatched "+k)
            key=k+"-"+str(i)
            panel=sections[key]
            verify(panel["exact_rays"]==[38]*3 and panel["owners"]=={owner:114},key)
            aligned[osm+"-"+str(i)]=key
    for key,tile in [("CEA2-9",597),("CEA2-10",597),("CD2C-3",795),("0EF9-1",795)]:
        if tile==795 and "TW660 kiosk retirement " in log:
            sections[key]=check_party_wall(data["faces"][key])
            continue
        row=sections[key]
        verify(row["exact_rays"]==[38]*3 and row["owners"]=={wall(tile):114},key)
    verify(len(data["yard"])==2 and all(len(yard)==49 for yard in data["yard"]),"yard grid")
    grids={}
    for key,points in zip(["osm-221182652","osm-1034601500"],data["yard"]):
        verify(all(r and len(r)==5 and all(math.isfinite(x) for x in r[:4]) for r in points) and
               len({(r[0],r[1]) for r in points})==49,key+" grid")
        grids[key]=dict(hits=dict(Counter(r[4] for r in points)),
                        minimum_m=min(r[3]-r[2] for r in points),maximum_m=max(r[3]-r[2] for r in points))
    return dict(maps=maps,aligned=aligned,profiles=sections,low_wall=low,grids=grids)


class CourtTests(unittest.TestCase):
    def test_party_wall_both_sides(self):
        pair=[["OldTownEast/Lot_osm-1034601500",.004,1],[wall(795),.00002,1]]
        stations=[[i,-9.11,pair*3] for i in range(1,20)]
        self.assertEqual(check_party_wall(stations)["exact_rays"],[19]*3)
        for i,bad in [(0,None),(0,pair[1]),(1,pair[0]),(0,[pair[0][0],.005,1]),
                      (1,[wall(795),.004,1]),(0,[pair[0][0],.004,.96])]:
            stations[3][2][2+i]=bad
            self.assertRaises(ValueError,check_party_wall,stations)
            stations[3][2][2+i]=pair[i]

    def test_registration_preserves_changed_geometry(self):
        base=[[0,0],[1,0],[2,0],[3,0],[3,4],[0,4]]
        other=[[x+.165,y-.076] for x,y in base]
        info,edges=registration(base,other)
        self.assertEqual(len(edges),6)
        self.assertAlmostEqual(info["shift_m"][0],.165)
        other[2][1]+=.15
        self.assertEqual(set(registration(base,other)[1]),{0,1,4,5})

    def test_low_wall(self):
        triangles=[[[0,-10.5159,0],[1,-10.4959,0],[1,-12,0]]]
        ring=[None,[0,0],[1,0]]
        hit=[wall(1194),.0001,1]
        stations=[[i,-11.53,[hit]*10+[None]*4] for i in range(1,20)]
        result=low_face(stations,triangles,ring)
        self.assertEqual(result["exact_rays"],[38]*5+[0,0])
        for i,wrong in [(0,None),(13,hit),(2,["other",0,1]),(7,[wall(1194),.05,1])]:
            before=stations[0][2][i]
            stations[0][2][i]=wrong
            self.assertRaises(ValueError,low_face,stations,triangles,ring)
            stations[0][2][i]=before
        self.assertRaises(ValueError,low_face,stations,[],ring)
