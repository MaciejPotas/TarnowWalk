"""Verify the Wałowa 25 envelope and radial collision separately from OSM."""
import math
import unittest
from buildings import verify
from mesh_audit import levels,section,triangles,vertical
from test_courts import area
from test_west_survey import read

KEY="osm-913610792"
TOWER="osm-910126414"


def radial(hits,taper=False):
    verify(len(hits)==320 and all(r and r[0]=="Lot_"+TOWER for r in hits),"tower sampling")
    if taper:
        verify(all(4.03<r[1]<4.19 and .993<r[2]<1.00001 for r in hits),"tower frusta")
    else:
        verify(all(abs(r[1]-4.05)<.001 and .99995<r[2]<1.00001 for r in hits),"tower radius")
    return dict(casts=len(hits),directions=80,levels_m=[1.13,2.44,4.63,8.52],
                min_radius_m=min(r[1] for r in hits),max_radius_m=max(r[1] for r in hits))


def drum_profiles(data,y0,casts):
    # Project actual facets into radial sections halfway between consecutive
    # vertices as well as on the vertices. Retain the difference to collision.
    result={}
    for name,bottom,top,height,centre,indices in [
            ("Stone",4.27,4.13,2.52,.62,[0]),("Brick",4.13,4.05,7.61,5.67,[1,2,3])]:
        owner="OldTownEast/Lot_"+TOWER+"/"+name+"Drum"
        mesh=[pts for _,_,*pts in triangles(data,[owner])]
        gaps=[]
        errors=[]
        for i in range(80):
            angle=math.tau*i/80
            u,v=math.cos(angle),math.sin(angle)
            projected=[[(y-y0,(x-207.932)*u+(z+213.65)*v,(x-207.932)*v-(z+213.65)*u)
                        for x,y,z in face] for face in mesh]
            for idx in indices:
                h=(1.13,2.44,4.63,8.52)[idx]
                radius=bottom+(top-bottom)*(.5+(h-centre)/height)
                expected=radius*(math.cos(math.pi/40) if i%2 else 1.)
                values=[vertical(*face,h,0.) for face in projected]
                actual=max((t for t in values if t is not None),default=0.)
                verify(abs(actual-expected)<.001,"tower facade radius")
                errors.append(abs(actual-expected))
                gaps.append(actual-casts[i*4+idx][1])
        result[name]=dict(count=len(gaps),minimum_offset_m=min(gaps),maximum_offset_m=max(gaps),
                          peak_error_m=max(errors))
    return result


def roof_points(ring):
    result=set()
    for x in range(193,204):
        for z in range(-234,-218):
            u,v=x+.37,z+.43
            crossings=0
            for i,(a,b) in enumerate(ring):
                c,d=ring[i-1]
                if (b>v)!=(d>v) and a+(v-b)*(c-a)/(d-b)>u:
                    crossings+=1
            if crossings%2:result.add((u,v))
    return result


def check_gallery(data,log,rings,lots):
    hulls=read(log,"tower hulls")
    front=rings[KEY]
    adjacent=rings["DDDE"]
    ring=[adjacent[i] for i in [0,20,19,18,17,16,15]]+front[5:]
    verify(len(ring)==9 and all(math.dist(a,b)<.15 for a,b in zip(ring[:5],front[:5]))
           and abs(area(ring)-97.3595)<.001,"changed shared corners")
    for key in [KEY,TOWER,"DDDE"]:
        r=lots[key]
        body="OldTownEast/Lot_"+key
        verify(r["node"]==body+("/Envelope" if key==KEY else "") and r["exists"]
               and not r["issues"] and not r["materials"] and r["samples"]==r["ground"]
               and r["verified_bodies"]=={body:r["direct_contacts"]}
               and r["direct_contacts"]+len(r["unverified_edges"])==r["samples"],key)
        # An improved physical match is not a map match. Pin the exact
        # regressions and retain the original independent survey.
        gaps={KEY:[5],TOWER:[1,4,5,7] if hulls else [1,7],"DDDE":[]}[key]
        verify(r["unverified_edges"]==gaps,"changed raw boundary gaps")
    (base,hits,roof),=read(log,"gallery check")
    verify(abs(base-5.57513)<.001 and len(hits)==684 and
           all(r and r[0]=="Lot_"+KEY and 0<=r[1]<.001 and .99995<r[2]<1.00001
               for r in hits),"gallery contact")
    top=base+4.549
    verify(len(roof)==96 and all(r and r[2]=="Lot_"+KEY and abs(r[3]-top)<.001 for r in roof)
           and {(round(r[0],2),round(r[1],2)) for r in roof}==roof_points(ring),"roof grid")
    owner=lots[KEY]["node"]
    heights=[base+h for h in (.33,1.43,2.38,4.12)]
    walls=[section(data,owner,data[owner][0][0],ring+[ring[0]],i,heights) for i in range(1,10)]
    cover=levels(data,[owner],[(r[0],r[1]) for r in roof])
    verify(all(row and abs(row[0][0]-top)<.001 for row in cover),"missing visible roof")
    surface=sum(area([(x,z) for x,y,z in (a,b,c)]) for _,_,a,b,c in triangles(data,[owner])
                if all(abs(p[1]-top)<.001 for p in (a,b,c)))
    verify(abs(surface-area(ring))<.002,"roof size")
    (y0,casts),=read(log,"tower check")
    verify(abs(y0-5.97541)<.001,"tower grade")
    tower=radial(casts,bool(hulls))
    tower["mesh_recorded"]=all("OldTownEast/Lot_"+TOWER+"/"+n+"Drum" in data
                               for n in ("Stone","Brick"))
    if tower["mesh_recorded"]:tower["profiles"]=drum_profiles(data,y0,casts)
    if hulls:
        verify(hulls==[2] and tower["mesh_recorded"],"two tower hulls and visible tiers")
        trace,=read(log,"edge "+TOWER)
        tower["raw_offsets_m"]={}
        for i in [4,5]:
            a,b=rings[TOWER][i-1:i+1]
            midpoint=[(x+y)*.5 for x,y in zip(a,b)]
            dist=math.dist(midpoint,(207.932,-213.65))
            hit=trace[str(i)][1][0]
            verify(hit and hit[2]=="OldTownEast/Lot_"+TOWER and hit[1]>.99 and
                   .19<hit[0]<.24 and 4.11<dist+hit[0]<4.14,"tower raw discrepancy")
            tower["raw_offsets_m"][str(i)]=hit[0]
        for tier in tower["profiles"].values():
            verify(max(abs(tier[k]) for k in ("minimum_offset_m","maximum_offset_m"))<.002,
                   "tower skin and physical surface differ")
    return dict(walls=walls,casts=len(hits),peak_m=max(r[1] for r in hits),
                roof_m2=surface,roof_points=len(roof),tower=tower,
                raw_gaps={k:lots[k]["unverified_edges"] for k in (KEY,TOWER)})


class GalleryTests(unittest.TestCase):
    def test_radius_ownership_and_completeness(self):
        hits=[["Lot_"+TOWER,4.05,1.]]*320
        self.assertEqual(radial(hits)["directions"],80)
        self.assertRaises(ValueError,radial,hits[:-1])
        for wrong in [None,["other",4.05,1.],["Lot_"+TOWER,4.07,1.],["Lot_"+TOWER,4.05,.99]]:
            self.assertRaises(ValueError,radial,hits[:-1]+[wrong])

    def test_roof_excludes_adjacent_notch(self):
        ring=[(193,-231),(195,-231),(195,-230),(194,-230),(194,-229),(193,-229)]
        expected={(193.37,-230.57),(194.37,-230.57),(193.37,-229.57)}
        self.assertEqual(roof_points(ring),expected)
        self.assertEqual(roof_points(ring[::-1]),expected)
