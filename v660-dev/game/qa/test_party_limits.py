"""Verify party-wall pairs and street access in the rendered parcel coordinate system."""
import json
import math
import unittest

from buildings import verify
from mesh_audit import read,surfaces


PAIRS=[(("CEBA",1),("E931",0)),(("CEBA",2),("10F0",0)),(("E931",4),("10F0",1))]
BLOCK=PAIRS+[(("E4CB",0),("10F0",2)),(("10F1",3),("10F0",6)),(("10F2",11),("10F1",4)),
             (("E4CA",94),("E4CB",5)),(("E4CA",0),("E4CB",4))]


def paired(rows,rings,openings,pairs=PAIRS):
    joins={}
    for key,i,a,b,low,high in rows:
        verify((key,i) not in joins and high-low>=2.35,"invalid wall")
        verify(math.dist(rings[key][i-1],a)<.001 and math.dist(rings[key][i],b)<.001,"changed ring")
        joins[key,i]=(a,b,low,high)
    verify(set(joins)=={edge for pair in pairs for edge in pair},"shared walls")
    lengths=[]
    for first,second in pairs:
        a,b,lo,hi=joins[first]
        c,d,low,high=joins[second]
        verify(math.dist(a,d)<.001 and math.dist(b,c)<.001 and
               min(hi,high)-max(lo,low)>2.1,"not an adjoining wall")
        lengths.append(round(math.dist(a,b),3))
        for key,_ in [first,second]:
            for x,z,*_ in openings[key]:
                verify(math.dist(a,[x,z])+math.dist(b,[x,z])>math.dist(a,b)+.001,
                       "opening in neighbouring lot")
    return lengths


def check(folder,log,samples,parcels,whole=False):
    rings={r[0]:r[1] for r in json.loads(parcels.read_bytes())}
    accesses=read(log,"lot accesses")
    entries=dict(accesses)
    pairs=BLOCK if whole else PAIRS
    expected={"DBC1"} | {key for pair in pairs for key,_ in pair}
    verify(len(accesses)==len(expected) and entries.keys()==expected,"access coverage")
    lengths=paired(read(log,"joined base"),rings,entries,pairs)
    if whole:
        from camera_clearance import distance,prepare
        bounds=list(prepare(list(rings.items())))
        # A concave outline can also obstruct its own doorway. Sweep
        # the capsule footprint over the centre and both sides of the sill.
        for key in entries:
            for x,z,y,h,nx,nz in entries[key]:
                verify(abs(math.hypot(nx,nz)-1)<.001 and h>=1.6,"invalid door axis")
                for other,x0,x1,z0,z1,edges in bounds:
                    if not (x0-2<x<x1+2 and z0-2<z<z1+2):continue
                    verify(all(distance(x+t*nx+u*nz,z+t*nz-u*nx,edges)>.31
                               for t in (.38,.46,.6,.74,.8,1.,1.2) for u in (-.26,0.,.26)),
                           (key,"obstructed access",other,x,z))
    points=[p for _,vertices,_ in surfaces(folder,log)["OldTownEast/Lot_DBC1/Envelope"] for p in vertices]
    top=max(points,key=lambda p:p[1])
    span=top[1]-min(y for x,y,z in points)
    verify(math.dist([top[0],top[2],span],[-829.88,440.84,5.35])<.003,"office roof")
    record=samples["DBC1"]
    verify(record["samples"]==record["direct_contacts"]==record["ground"]==8,"office perimeter")
    (x,z,y,h,nx,nz),=entries["DBC1"]
    verify(math.dist([x,z],[-834.245,440.685])<.002 and nx<-.99 and abs(nz)<.019 and
           1.9<h<3.3,"office access")
    return dict(party_lengths=lengths,accesses=entries,apex=top,rise=round(span,3))


class SharedTests(unittest.TestCase):
    def test_reverse_edges_and_blocked_door(self):
        rings={"CEBA":[[0,0],[0,8],[-4,8]],"E931":[[0,0],[6,0],[6,14],[0,14],[0,8]],
               "10F0":[[0,8],[0,14],[-4,14],[-4,8]]}
        rows=[[k,i,rings[k][i-1],rings[k][i],1,4] for pair in PAIRS for k,i in pair]
        entries={k:[] for k in rings}
        self.assertEqual(paired(rows,rings,entries),[8,4,6])
        with self.assertRaises(ValueError):paired(rows[:-1],rings,entries)
        entries["CEBA"]=[[0,4,2,2,1,0]]
        with self.assertRaisesRegex(ValueError,"opening"):paired(rows,rings,entries)
