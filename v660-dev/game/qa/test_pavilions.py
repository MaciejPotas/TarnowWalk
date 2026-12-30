"""Cross-check each of the two OSM kiosks and the registered rear extension."""
import unittest
from buildings import verify
from mesh_audit import levels,section,triangles
from test_west_survey import read

WEST="osm-229322837"
EAST="osm-942539756"
YARD="osm-1034601500"
SITES={WEST:(5,-12.885,-9.92),EAST:(5,-12.885,-9.92),YARD:(4,-9.04,-4.71)}
CUT={"render650_1591":[120,0],"wall650_1591":[120,120],"roof650_8":[120,0]}


def physical(key,hits,roof):
    count,base,top=SITES[key]
    body="Lot_"+key
    verify(len(hits)==count*57 and len(roof)==count*27,"incomplete small site")
    verify(all(r and r[0]==body and 0<=r[1]<.005 and .99995<r[2]<1.00001
               for r in hits),"panel offset or ownership")
    verify(all(r and r[2]==body and abs(r[3]-top)<.001 for r in roof)
           and len({(r[0],r[1]) for r in roof})==len(roof),"missing roof contact")
    return dict(casts=len(hits),peak_m=max(r[1] for r in hits),roof_points=len(roof))


def measured_rings(rings):
    a,b=rings["CD2C"][2:4]
    origin,c=rings["0EF9"][:2]
    verify(b==origin and rings[WEST][2:4]==[rings[EAST][0],rings[EAST][4]],"disconnected corners")
    return {WEST:rings[WEST],EAST:rings[EAST],YARD:[a,[-326.835,218.966],c,b]}


def measure(data,key,ring,hits,roof):
    result=physical(key,hits,roof)
    count,base,top=SITES[key]
    owner="OldTownEast/Lot_"+key+"/Envelope"
    samples=levels(data,[owner],[(r[0],r[1]) for r in roof])
    verify(all(row and abs(row[0][0]-r[3])<.001 for r,row in zip(roof,samples)),"roof mesh gap")
    # Integrate only upward horizontal surfaces. A strip around the eaves
    # cannot prove coverage of the centre or of the common line.
    surface=0.
    for _,_,a,b,c in triangles(data,[owner]):
        if any(abs(v[1]-top)>.001 for v in (a,b,c)):continue
        surface+=abs((b[0]-a[0])*(c[2]-a[2])-(c[0]-a[0])*(b[2]-a[2]))*.5
    footprint=abs(sum(x*ring[i-1][1]-z*ring[i-1][0] for i,(x,z) in enumerate(ring)))*.5
    verify(abs(surface-footprint)<.002,"cap size")
    result["roof_m2"]=surface
    kind=data[owner][0][0]
    result["walls"]=[section(data,owner,kind,ring+[ring[0]],i,[base+.33,base+1.43,base+2.38])
                     for i in range(1,count+1)]
    return result


def check_sites(data,log,rings,lots):
    verify(read(log,"kiosk retirement")==[CUT],"legacy shell changed")
    samples=read(log,"small site check")
    verify(len(samples)==3 and {k for k,*rest in samples}==set(SITES),"site count")
    result={}
    outlines=measured_rings(rings)
    for k,hits,roof in samples:
        row=lots[k]
        body="OldTownEast/Lot_"+k
        verify(row["node"]==body+"/Envelope" and row["exists"] and not row["issues"]
               and not row["materials"] and row["samples"]==row["ground"]==SITES[k][0]
               and row["verified_bodies"]=={body:row["direct_contacts"]},"parcel contacts")
        missing=row["unverified_edges"]
        verify((not missing or (k==YARD and missing==[2])) and
               row["direct_contacts"]+len(missing)==row["samples"],"extra gap")
        result[k]=measure(data,k,outlines[k],hits,roof)
        result[k]["original_outline_missing"]=missing
    return result


class SiteTests(unittest.TestCase):
    def test_require_own_body_at_each_station(self):
        for k,(n,base,top) in SITES.items():
            body="Lot_"+k
            hits=[[body,.004,1.]]*(n*57)
            roof=[[i,0.,body,top] for i in range(n*27)]
            self.assertEqual(physical(k,hits,roof)["casts"],n*57)
            for hit in [None,["nearby",.004,1.],[body,.006,1.],[body,.004,.81]]:
                self.assertRaises(ValueError,physical,k,hits[:-1]+[hit],roof)
            for bad in [None,roof[0],[1234.,0.,body,top+.05],[1234.,0.,"nearby",top]]:
                self.assertRaises(ValueError,physical,k,hits,roof[:-1]+[bad])

    def test_mapped_corners_must_be_shared(self):
        rings={"CD2C":[0,1,[3,7],[4,9]],"0EF9":[[4,9],[5,11]],
               WEST:[1,2,[10,20],[30,40]],EAST:[[10,20],2,3,4,[30,40]]}
        self.assertEqual(measured_rings(rings)[YARD][2],[5,11])
        rings["CD2C"][3]=[4,10]
        self.assertRaises(ValueError,measured_rings,rings)
