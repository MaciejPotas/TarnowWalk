"""Verify the WSD roof by its exported triangles, independently of the material assignment."""
import hashlib
import struct
import unittest

from buildings import verify
from mesh_audit import surfaces, triangles
from test_garden import SHELL
from test_west_survey import read


# World-space floats for every face of far roof1 from the C82 buffer.
ORIGINAL = "1ff82a35873edf87f4bd45ceecb935f4e2830ab51289009dd73d5445a66f0473"
ROOF = "OldTownEast/WSD_StandingSeam"


def audit(mesh):
    digest = hashlib.sha256()
    count = 0
    for _, mat, a, b, c in triangles(mesh, [ROOF if ROOF in mesh else SHELL]):
        if mat != "WSD standing seam":
            continue
        count += 1
        for xyz in (a,b,c):
            digest.update(struct.pack("<fff", *xyz))
    verify(count==453, "WSD roof coverage")
    verify(digest.hexdigest()==ORIGINAL, "WSD roof changed shape")
    return dict(triangles=count,geometry_sha256=ORIGINAL)


def check(folder, log, live=None):
    mesh=surfaces(folder,log)
    record=audit(mesh)
    if live is not None:
        verify(ROOF in mesh and len(mesh[ROOF])==1,"WSD missing dedicated mesh")
        previous=[ids for mat,points,ids in mesh[SHELL] if mat=="far roof1"]
        verify(previous==[(0,0,0)],"WSD duplicate roof")
        frames=read(live,"WSD live")
        verify(len(frames)==5 and {r[0] for r in frames}==
               {"views/DDB9-"+a for a in ("front","left","right","detail","control")} and
               all(r[1:]==[True,"WSD standing seam",False] for r in frames),"WSD live material")
        record["daylight_frames"]=len(frames)
    return record


class RoofTests(unittest.TestCase):
    def test_wrong_surface_or_count(self):
        for name, count in (("far roof1",453),("WSD standing seam",452)):
            with self.assertRaisesRegex(ValueError,"coverage"):
                audit({SHELL:[(name,[(0.,0.,0.)],[0]*3*count)]})

    def test_wrong_geometry(self):
        with self.assertRaisesRegex(ValueError,"shape"):
            audit({SHELL:[("WSD standing seam",[(0.,0.,0.)],[0]*3*453)]})
