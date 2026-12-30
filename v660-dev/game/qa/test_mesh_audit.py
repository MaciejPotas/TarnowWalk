import json
import struct
import tempfile
import unittest
from pathlib import Path

from buildings import digest
from mesh_audit import surfaces,vertical,section,check_ground,check_finish,check_return
from unittest.mock import patch


class MeshAudit(unittest.TestCase):
    def test_return_needs_both_render_and_collision(self):
        hits=[["TertilaReturn",.302,.302] for _ in range(65)]
        def replay(visible=True):
            return check_return("TW660 Tertila return "+json.dumps([visible,hits]))
        self.assertEqual(replay()["casts"],65)
        self.assertRaises(ValueError,replay,False)
        for fault in [None,["other",.302,.302],["TertilaReturn",.302,.31],["TertilaReturn",.4,.4]]:
            hits[41]=fault
            self.assertRaises(ValueError,replay)
        self.assertRaises(ValueError,check_return,"")

    def test_pavement_visibility(self):
        log='TW660 Tertila paving {"cobbles":168,"court stone":1186}'
        slab="OldTownEast/TertilaSlabs"
        base="approaches/Approach paving"
        hits=[[(6.52,slab,""),(6.5,base,"court stone")] for i in range(639+28)]
        with patch("mesh_audit.levels",return_value=hits):
            self.assertEqual(check_finish({},log)["threshold_pairs"],14)
            for idx,wrong in [(0,[]),(238,[(6.53,base,"cobbles")]),(5,[(6.5,slab,""),(6.4999,base,"")]),
                              (641,[]),(650,[(6.62,base,"")])]:
                original=hits[idx]
                hits[idx]=wrong
                self.assertRaises(ValueError,check_finish,{},log)
                hits[idx]=original

    def test_interpolate_in_both_directions(self):
        a,b,c=(0,0,0),(1,1,0),(0,2,1)
        for tri in [(a,b,c),(b,a,c)]:
            self.assertAlmostEqual(vertical(*tri,.5,.5),1.5)
            self.assertIsNone(vertical(*tri,.5,.51))
        self.assertIsNone(vertical(a,b,b,.1,0))

    def test_wall_is_not_inferred_from_its_box(self):
        points=[(0,0,0),(1,0,0),(1,4,0),(0,4,0)]
        surfaces0={"A":[("wall",points,[0,1,2,0,2,3])]}
        ring=[(0,0),(1,0)]
        self.assertEqual(section(surfaces0,"A","wall",ring,1,[1.,2.,3.])["count"],57)
        self.assertRaises(ValueError,section,surfaces0,"A","window",ring,1,[1.])
        surfaces0["A"][0][2][:]=[0,1,2]
        self.assertRaises(ValueError,section,surfaces0,"A","wall",ring,1,[2.])

    def test_geometry_tampering_and_bad_indices(self):
        with tempfile.TemporaryDirectory() as root:
            folder=Path(root)
            binary=folder/"surfaces.bin"
            index=folder/"surfaces.json"
            index.write_text(json.dumps([["A",0,"stone",3,3]]))
            def stamp():
                return "TW660 geometry cache "+json.dumps([1,digest(binary),digest(index)])
            binary.write_bytes(struct.pack("<9f3I",*range(9),0,1,2))
            log=stamp()
            self.assertIn("A",surfaces(folder,log))
            binary.write_bytes(struct.pack("<9f3I",*range(9),0,1,3))
            self.assertRaises(ValueError,surfaces,folder,log)
            self.assertRaises(ValueError,surfaces,folder,stamp())

    def test_arcade_holes_and_barriers(self):
        lines=[]
        for j in range(1,16,2):
            row=[]
            for i in range(49 if j<4 else 1,144,2):
                owner="TertilaArcade" if j<4 else "Approach ground"
                if j==5 and i in (47,61,63,77):owner="Approach walls"
                row.append([i,6.6,6.59,1.,owner])
            lines.append([j,row])
        paths=[]
        for v in [-3.62,-3.33,-3.04]:
            path=[[12+i*.25,"TertilaArcade",0.,[]] for i in range(93)]
            path[4][-1]=[[y,"Approach walls"] for y in (.24,1.15,1.9)]
            paths.append([v,path])
        def replay():
            return check_ground("\n".join(["TW660 Tertila lowered [9,6.69105]"]+
                ["TW660 Tertila floor "+json.dumps(line) for line in lines]+
                ["TW660 Tertila arcade "+json.dumps(path) for path in paths]))
        self.assertEqual(replay()["points"],524)
        row=lines[0][1][22]
        for broken in [row[:2],[row[0],6.6,6.2,1.,row[-1]],[row[0],6.6,6.99,1.,row[-1]]]:
            lines[0][1][22]=broken
            self.assertRaises(ValueError,replay)
        lines[0][1][22]=row
        paths[0][1][72][3]=[[1.15,"obstacle"]]
        self.assertRaises(ValueError,replay)
        paths[0][1][72][3]=[]
        paths[1][1][4][3]=[]
        self.assertRaises(ValueError,replay)
