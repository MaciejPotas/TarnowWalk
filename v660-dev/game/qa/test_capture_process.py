import subprocess
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
from capture_districts import run_capture,targeted_ids,verify_inventory
import json
from buildings import digest


class CaptureProcessTests(unittest.TestCase):
    def setUp(self):
        temp=tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root=Path(temp.name)
        self.log=self.root/"engine.log"
        mock=patch("capture_districts.engine660.process")
        self.child=mock.start().return_value.__enter__.return_value
        self.addCleanup(mock.stop)

    def capture(self):
        run_capture(["test"],self.root,self.root,self.log,60)

    def test_bundled_inspection_requires_fresh_geometry_and_gameplay(self):
        data=self.root/"surfaces.bin"
        index=self.root/"surfaces.json"
        data.write_bytes(b"geometry")
        index.write_text("[{}]")
        (self.root/"utility.csv").write_text("x,z,y,path")
        plan=self.root/"parcels.jsonl"
        records=[json.dumps({"id":i,"issues":[]}) for i in range(985)]
        plan.write_text("\n".join(records))
        lines=["TW660 geometry cache "+json.dumps([1,digest(data),digest(index)]),
               "TW660 cell []","TW660 bay []","TW660 access path []","TW660 access totals [1,1,1]",
               "TW660 hall carvings [5,7,237]","TW660 measured 985 parcels","TW660 hotel traversal [{}]"]
        verify_inventory(self.root,lines,bundled=True)
        for bad in (lines[:-1],lines[1:],lines+[lines[-1]],lines[:2]+lines[3:],lines[:5]+lines[6:]):
            with self.assertRaises(ValueError):
                verify_inventory(self.root,bad,bundled=True)
        plan.write_text("\n".join(records[:-1]+[records[0]]))
        with self.assertRaisesRegex(ValueError,"inventory"):
            verify_inventory(self.root,lines,bundled=True)
        data.write_bytes(b"unrelated mesh")
        with self.assertRaisesRegex(ValueError,"surface snapshot"):
            verify_inventory(self.root,lines,bundled=True)

    def test_only_required_shop_views_in_same_session(self):
        ids=["DBC1","E3B3"]
        self.assertEqual(targeted_ids(ids,self.root,"a"),ids)
        (self.root/"pck.sha256").write_text("a")
        self.log.write_text("TW660 measured 985 parcels")
        self.assertEqual(targeted_ids(ids,self.root,"a"),ids)
        self.log.write_text("TW660 Burek shops []")
        planned=targeted_ids(ids,self.root,"a")
        self.assertEqual(planned,["DBC1","E3B3","E424","E2B5"])
        self.assertEqual(targeted_ids(planned,self.root,"a"),planned)
        self.assertEqual(ids,["DBC1","E3B3"])
        with self.assertRaises(ValueError):targeted_ids(ids,self.root,"b")

    def test_partial_lines_and_fatal_log(self):
        def wait(timeout=None):
            if timeout is None:
                return 1
            with self.log.open("ab") as file:
                file.write(b"SCRIPT ERR" if file.tell()==0 else b"OR: Parse error")
            raise subprocess.TimeoutExpired("test",timeout)
        self.child.wait.side_effect=wait
        self.child.poll.return_value=None
        with self.assertRaises(RuntimeError):
            self.capture()
        self.child.kill.assert_called_once()

    def test_complete_does_not_terminate(self):
        self.child.wait.side_effect=[subprocess.TimeoutExpired("test",1),0]
        self.child.poll.return_value=0
        self.capture()
        self.child.kill.assert_not_called()

    def test_preserve_nonzero_exit(self):
        self.child.wait.return_value=2
        self.child.poll.return_value=2
        with self.assertRaises(subprocess.CalledProcessError):
            self.capture()
        self.child.kill.assert_not_called()

    def test_wait_for_slot_does_not_consume_capture_budget(self):
        with patch("capture_districts.time.monotonic", return_value=0) as clock:
            def grant():
                clock.return_value=600
                return self.child
            import capture_districts
            capture_districts.engine660.process.return_value.__enter__.side_effect=grant
            self.child.wait.return_value=0
            self.child.poll.return_value=0
            self.capture()
            self.child.wait.assert_called_once_with(timeout=1.)
