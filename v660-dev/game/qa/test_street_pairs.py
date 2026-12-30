import unittest
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch
from streets.paired import directions,exact_order,prefix
import importlib.util
import sys


class PairedTests(unittest.TestCase):
    def setUp(self):
        self.line=[[1,4],[2,3],[2,5]]
        self.ways={"road_2":["","steps",self.line,""]}
        self.tasks=[[prefix+"_road_2","","board",line,"steps",{}]
                    for prefix,line in [("fwd",self.line),("rev",self.line[::-1])]]

    def check(self,allowed=None,bad_name=False):
        rows=[dict(id=t[0],mode=t[2],trace=t[0]+"-board.jsonl") for t in self.tasks]
        manifest=dict(direction="both",expected=len(rows),cases=[[t[0],t[2]] for t in self.tasks])
        if bad_name:rows[-1]["trace"]=rows[0]["trace"]
        directions(rows,manifest,self.tasks,self.ways,allowed if allowed is not None else {("road_2","board")})
        return [r["direction"] for r in rows]

    def test_require_exact_paths_and_both_directions(self):
        self.assertEqual(self.check(),["forward","reverse"])
        self.assertRaises(ValueError,self.check,set())
        self.assertRaises(ValueError,self.check,bad_name=True)
        self.tasks[1][3]=self.line
        self.assertRaises(ValueError,self.check)
        self.tasks[1]=self.tasks[0]
        self.assertRaises(ValueError,self.check)
        self.tasks.pop()
        self.assertRaises(ValueError,self.check)

    def test_prefix_rejects_reordering_and_truncation(self):
        source=[["a","A",mode,[[0,1],[2,3]]] for mode in ("walk","board")]+[["b","B","walk",[]]]
        prefix(source[:2],source,"a")
        for bad in [source[:1],source,source[:2][::-1],[source[0],source[1][:3]+[[]]]]:
            self.assertRaises(ValueError,prefix,bad,source,"a")
        cases=[[s[0],s[2]] for s in source]
        rows=[dict(id=k,mode=m,trace=k+"-"+m+".jsonl") for k,m in cases]
        manifest=dict(expected=3,cases=cases)
        exact_order(rows,manifest,source)
        self.assertRaises(ValueError,exact_order,rows[::-1],manifest,source)
        rows[0]["trace"]=rows[1]["trace"]
        self.assertRaises(ValueError,exact_order,rows,manifest,source)

    def test_portable_school_stop(self):
        path=Path(__file__).parent/"streets/dropoff.py"
        spec=importlib.util.spec_from_file_location("school_test",path)
        module=importlib.util.module_from_spec(spec)
        with patch.dict(sys.modules,{"evidence":type("Local",(),{"src":path})}):
            spec.loader.exec_module(module)
        with TemporaryDirectory() as tmp:
            module.src=Path(tmp)/"game"
            args=("1032365469",[[16.297,173.184]])
            marker=module.stop_for(*args,"car",False)
            self.assertEqual(marker["node"],"9512080355")
            self.assertFalse(marker["departure"])
            self.assertTrue(module.stop_for(*args,"car",True)["departure"])
            self.assertFalse(module.stop_for(*args,"walk",False))
            self.assertFalse(module.stop_for(args[0],[[16.,173.]],"car",False))
            full=Path(tmp)/"ref/TarnowWalk/geodata/east.osm"
            full.parent.mkdir(parents=True)
            full.write_text("<osm/>",encoding="utf8")
            module.school.cache_clear()
            self.assertFalse(module.stop_for(*args,"car",False))
