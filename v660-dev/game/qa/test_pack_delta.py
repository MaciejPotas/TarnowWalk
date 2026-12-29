import contextlib
import io
import struct
import tempfile
import unittest
import zlib
from pathlib import Path
from unittest.mock import patch
import pack_delta as pack


def example(prefix):
    payload = bytearray(112)
    index = bytearray(struct.pack('<I', 3))
    for key,body in [(b'a', b'unchanged'*150), (b'b', prefix*450), (b'c', b'end')]:
        index.extend(struct.pack('<I', len(key))+key)
        index.extend(struct.pack('<QQ16sI', len(payload)-112,len(body),b'0'*16,0))
        payload.extend(body+b'\x08\x02')
    struct.pack_into('<QQ', payload,24,112,len(payload))
    return payload+index


class DeltaTests(unittest.TestCase):
    def setUp(self):
        tmp=tempfile.TemporaryDirectory(dir=pack.PROJECT)
        self.addCleanup(tmp.cleanup)
        home=Path(tmp.name)
        base=home/'base.pck'
        run=home/'run.pck'
        base.write_bytes(example(b'b'))
        run.write_bytes(example(b'change'))
        probe=home/'qa/probeA'
        probe.mkdir(parents=True)
        (probe/'pck.sha256').write_text(pack.digest(run))
        overrides=patch.multiple(pack,PROJECT=home,BASE=base,RUN=run,EXPECTED=pack.digest(base))
        overrides.start()
        self.addCleanup(overrides.stop)
        self.enterContext(contextlib.redirect_stdout(io.StringIO()))
        pack.save('A')

    def test_roundtrip(self):
        result=io.BytesIO()
        pack.stream('A',result)
        self.assertEqual(result.getvalue(),pack.RUN.read_bytes())
        with self.assertRaises(FileExistsError):pack.save('A')

    def test_changed_base(self):
        pack.BASE.write_bytes(example(b'x'))
        with self.assertRaises(ValueError):pack.stream('A')

    def test_truncation(self):
        archive=pack.archive('A')
        archive.write_bytes(archive.read_bytes()[:-7])
        with self.assertRaises((ValueError,zlib.error)):pack.stream('A')

    def test_changed_target(self):
        (pack.PROJECT/'qa/probeA/pck.sha256').write_text(pack.digest(pack.BASE))
        with self.assertRaises(ValueError):pack.stream('A')
        with self.assertRaises(ValueError):pack.archive('../run')

