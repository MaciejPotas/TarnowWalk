from unittest import TestCase
from unittest.mock import patch
from pathlib import Path
from uuid import uuid4
import tempfile
import engine660 as engine

class Isolation(TestCase):
    def test_explicit_mode_and_user_args(self):
        old=["TarnowWalk.exe","--fullscreen","--log-file","log","--","--qa660","--all-places"]
        self.assertEqual(engine.command(old,"interactive"),old)
        self.assertIn("--headless",engine.command(old))
        for mode in ("headless","background"):
            cmd=engine.command(old,mode)
            self.assertNotIn("--fullscreen",cmd)
            self.assertEqual(cmd[-3:],old[-3:])
            self.assertEqual(cmd[cmd.index("--audio-driver")+1],"Dummy")
        self.assertIn("--windowed",engine.command(old,"background"))
        with self.assertRaises(ValueError):engine.command(old+["x"],"auto")

    def test_no_visible_fallback(self):
        with tempfile.TemporaryDirectory() as folder, patch.object(engine,"Background",side_effect=PermissionError),patch.object(engine.sp,"Popen") as popen:
            self.enterContext(patch.object(engine.queue,"ROOT",Path(folder)/"queue"))
            self.enterContext(patch.object(engine.queue,"LEGACY","Local\\TW-test-"+uuid4().hex))
            with self.assertRaises(PermissionError):
                engine.run(["TarnowWalk.exe","--","--qa660"],cwd=folder,mode="background")
            popen.assert_not_called()
            receipt=engine.json.loads((Path(folder)/"isolation.json").read_bytes())
            self.assertEqual(receipt["status"],"PENDING_VISUAL")
            self.assertFalse(receipt["launched"])
            self.assertFalse(engine.focus_test(receipt))

    def test_archived_and_new_modes_are_distinct(self):
        frame=dict(isolated=True,size=[1920,1080],fullscreen=0)
        self.assertTrue(engine.valid_display(frame))
        self.assertFalse(engine.valid_display(dict(frame,size=[320,240])))
        self.assertFalse(engine.valid_display(dict(frame,fullscreen=3)))
        self.assertTrue(engine.valid_display({"fullscreen":3}))
        self.assertFalse(engine.valid_display({"fullscreen":0}))

    def test_foreground_samples(self):
        ok=dict(exit=0,game_focused=False,embedded=True,foreground_samples=34,changes=0,same_foreground=True)
        self.assertTrue(engine.focus_test(ok))
        for data in (dict(exit=2),dict(game_focused=True),dict(embedded=False),dict(changes=1),dict(foreground_samples=0),dict(same_foreground=False)):
            self.assertFalse(engine.focus_test({**ok,**data}))


    def desktop(self,create=9,assign=True):
        self.calls=[]
        self.current=1
        def attach(handle):
            self.calls.append(("attach",handle))
            if assign:self.current=handle
            return assign
        fns=dict(GetCurrentThreadId=lambda:17,GetThreadDesktop=lambda tid:self.current,
                 CreateDesktopW=lambda *args:create,CloseDesktop=lambda desk:self.calls.append(("close",desk)),
                 SetThreadDesktop=attach)
        with patch.object(engine,"api",side_effect=lambda lib,name,*args:fns[name]),patch.object(engine.C,"get_last_error",return_value=5,create=True),engine.ExitStack() as stack:
            return engine.isolated_desktop(None,None,stack)

    def test_isolate_and_restore(self):
        self.assertTrue(self.desktop().startswith("TW660_"))
        self.assertEqual(self.calls,[("attach",9),("attach",1),("close",9)])

    def test_denied_desktop(self):
        self.assertRaises(PermissionError,self.desktop,0)
        self.assertEqual(self.calls,[])
        self.assertRaises(OSError,self.desktop,9,False)
        self.assertEqual(self.calls,[("attach",9),("close",9)])
