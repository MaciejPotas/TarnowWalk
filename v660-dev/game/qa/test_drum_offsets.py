"""Reconstruct the six oblique tower casts from terrain and exported visible triangles."""
import json
import math
import struct
import sys
import unittest
from buildings import digest,game,qa,verify
from mesh_audit import surfaces,triangles,vertical
from test_gallery import TOWER
from test_tower_join import audit as return_audit
from test_west_survey import read


def elevation(raw,x,z):
    x0,z0,w,h=struct.unpack_from("<4i",raw)
    a,b=math.floor(x),math.floor(z)
    verify(0<=a-x0<w-1 and 0<=b-z0<h-1,"terrain boundary")
    def vertex(i,j):
        return struct.unpack_from("<f",raw,16+12*(a+i-x0+w*(b+j-z0)))[0]
    u,v=x-a,z-b
    return (vertex(0,0)*(1-max(u,v))+vertex(1,1)*min(u,v)
            +vertex(int(u>=v),int(u<v))*abs(u-v))


def crossing(mesh,x,y,z,nx,nz):
    # Project into the horizontal cast frame and interpolate signed depth.
    hits=[]
    for owner,_,a,b,c in mesh:
        def local(p):
            dx,dz=p[0]-x,p[2]-z
            return dx*nz-dz*nx,dx*nx+dz*nz,p[1]-y
        p,q,r=map(local,(a,b,c))
        depth=vertical(p,q,r,0.,0.)
        if depth is None or abs(depth)>1.48:continue
        u,v,w=[q[k]-p[k] for k in range(3)]
        i,j,k=[r[t]-p[t] for t in range(3)]
        normal=(v*k-w*j,w*i-u*k,u*j-v*i)
        hits.append((depth,abs(normal[1])/math.hypot(*normal),owner))
    verify(bool(hits),"visible tower surface missing")
    return max(hits)


def compare(pair,face,expected_owner):
    depth,cosine,owner=face
    hit,back=pair
    verify(hit and back is None and hit[2]=="OldTownEast/Lot_"+TOWER,"invalid tower ownership or reverse contact")
    verify(owner=="OldTownEast/Lot_"+TOWER+"/"+expected_owner+"Drum","wrong tower tier")
    verify(.12<depth<.25 and abs(depth-hit[0])<.0006 and abs(cosine-hit[1])<.0006,"unexpected tower profile")
    return dict(visible_m=depth,contact_m=hit[0],delta_m=abs(depth-hit[0]),tier=expected_owner)


def audit(tag):
    baseline=return_audit(tag)
    version=qa/tag
    source=version/"snapshot/game/v660"
    terrain=source/"terrain.bin"
    manifest=json.loads((version/"manifest.json").read_bytes())
    verify(digest(terrain)==manifest["source"]["v660/terrain.bin"],"terrain hash")
    raw=terrain.read_bytes()
    folder=qa/("probe"+tag)
    log=(folder/"engine.log").read_text(encoding="utf-8-sig")
    trace,=read(log,"edge "+TOWER)
    mesh=list(triangles(surfaces(folder,log),["OldTownEast/Lot_"+TOWER+"/"+k+"Drum" for k in ("Stone","Brick")]))
    ring,=[r[1] for r in json.loads((source/"parcels.json").read_bytes()) if r[0]==TOWER]
    results=[]
    for index in (4,5):
        a,b=ring[index-1:index+1]
        nx,nz=(a[1]-b[1])/math.dist(a,b),(b[0]-a[0])/math.dist(a,b)
        for j,pair in enumerate(trace[str(index)]):
            fraction=.25*(j+1)
            x,z=[p+(q-p)*fraction for p,q in zip(a,b)]
            y=elevation(raw,x,z)+1.41
            # The inside endpoint of the return ray lies in the convex hull.
            radius=math.hypot(x-1.48*nx-207.932,z-1.48*nz+213.65)
            verify(radius<baseline["edge_1"]["minimum_drum_apothem_m"],"reverse origin outside tower")
            facet=crossing(mesh,x,y,z,nx,nz)
            result=compare(pair,facet,"Brick" if index==4 else "Stone")
            results.append(dict(edge=index,fraction=fraction,world_y=y,inside_radius_m=radius,**result))
    verify(len(results)==6,"missing oblique samples")
    return dict(tag=tag,pck=baseline["pck"],samples=results,peak_delta_m=max(r["delta_m"] for r in results),
                note="Raw offsets from the map remain open. No automatic acceptance.")


class DrumOffsets(unittest.TestCase):
    def test_interpolation_both_triangles(self):
        raw=struct.pack("<4i12f",0,0,2,2,0,0,0,4,0,0,8,0,0,20,0,0)
        self.assertEqual(elevation(raw,.75,.25),7)
        self.assertEqual(elevation(raw,.25,.75),9)
        self.assertRaises(ValueError,elevation,raw,1,1)

    def test_face_depth_and_identity(self):
        node="OldTownEast/Lot_"+TOWER
        mesh=[(node+"/StoneDrum","stone",(-1,-1,.21),(1,-1,.21),(0,1,.21))]
        hit=[.21,1.,node]
        face=crossing(mesh,0.,0.,0.,0.,1.)
        self.assertAlmostEqual(compare([hit,None],face,"Stone")["delta_m"],0)
        for bad in ([hit,hit],[[.211,1.,node],None],[[.21,.98,node],None],[[.21,1.,"wrong"],None]):
            self.assertRaises(ValueError,compare,bad,face,"Stone")
        self.assertRaises(ValueError,compare,[hit,None],face,"Brick")


if __name__=="__main__":
    report=audit(sys.argv[1])
    target=game/"docs/v660"/("drum-"+report["tag"]+".json")
    if target.exists():verify(json.loads(target.read_bytes())==report,"preserve previous record")
    else:target.write_text(json.dumps(report,indent=2)+"\n",encoding="utf8")
    print(report["tag"],len(report["samples"]),report["peak_delta_m"])
