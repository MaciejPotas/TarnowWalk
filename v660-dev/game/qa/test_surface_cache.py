import json
import struct
import tempfile
import unittest
from pathlib import Path

from buildings import digest
from mesh_audit import one_survey,surfaces


class SharedSurvey(unittest.TestCase):
    def test_digest_changes_and_isolation(self):
        with tempfile.TemporaryDirectory() as tmp:
            folder=Path(tmp)
            index=folder/"surfaces.json"
            index.write_text('[["house",0,"wall",3,3]]',encoding="utf8")
            data=folder/"surfaces.bin"
            raw=struct.pack("<9f3I",0,0,0,1,1,1,2,2,2,0,1,2)
            data.write_bytes(raw)
            log="TW660 geometry cache "+json.dumps([1,digest(data),digest(index)])

            @one_survey
            def audit():
                mesh=surfaces(folder,log)
                self.assertIs(mesh,surfaces(folder,log))
                with self.assertRaises(TypeError):
                    mesh["house"][0][1][0]=(8,8,8)
                with self.assertRaises(ValueError):
                    surfaces(folder,"")
                data.write_bytes(b"X"+raw[1:])
                with self.assertRaises(ValueError):
                    surfaces(folder,log)
                data.write_bytes(raw)
                return mesh
            self.assertIsNot(audit(),audit())
