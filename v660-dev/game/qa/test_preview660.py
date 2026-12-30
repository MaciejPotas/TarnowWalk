from pathlib import Path
import tempfile
from unittest import TestCase
import engine660
import preview660 as preview

class Preview(TestCase):
    def test_explicit_and_unembedded(self):
        cmd=engine660.command(["test.exe","--fullscreen","--","--qa660"],"preview")
        self.assertIn("384x216",cmd)
        self.assertIn("--windowed",cmd)
        for option in ("--fullscreen","--wid","--headless"):self.assertNotIn(option,cmd)
        for option in ("--position","--wid","--screen","--maximized","--always-on-top","--resolution","--main-pack"):
            self.assertRaises(ValueError,engine660.command,["test.exe",option],"preview")

    def test_multiple_monitors(self):
        screens=[(i==0,(x,0,x+1920,1080),(x,0,x+1872,1080)) for i,x in enumerate((0,-1920,1920))]
        area,xy=preview.choose(screens)
        self.assertEqual(area,(1920,0,3792,1080))
        self.assertEqual(xy,(5272,794))
        self.assertTrue(preview.valid(area,(3344,763,3744,1018)))
        self.assertFalse(preview.valid(area,(40,50,440,280)))
        self.assertFalse(preview.valid(area,area))
        self.assertRaises(OSError,preview.choose,screens[:1])
        self.assertEqual(preview.choose(screens[:2])[1],(1432,794))

    def test_local_settings(self):
        with tempfile.TemporaryDirectory() as folder:
            p=Path(folder)/"override.cfg"
            with self.assertRaises(RuntimeError):
                with preview.settings(folder):
                    self.assertIn(b"window/size/no_focus=true",p.read_bytes())
                    self.assertIn(b'window/stretch/mode="viewport"',p.read_bytes())
                    raise RuntimeError()
            self.assertFalse(p.exists())
            with preview.settings(folder):p.write_bytes(b"custom")
            with self.assertRaises(FileExistsError):
                with preview.settings(folder):self.fail()
            self.assertEqual(p.read_bytes(),b"custom")

    def test_focus_owned_by_other_apps(self):
        report=dict(preview=True,foreground_samples=100,secondary_verified=True,no_activate=True,
                    game_focused=False,changes=3,same_foreground=False,exit=0)
        self.assertTrue(engine660.focus_test(report))
        for key,bad in [("failure","monitor"),("exit",1),("no_activate",False),("secondary_verified",False),("foreground_samples",0),("game_focused",True)]:
            self.assertFalse(engine660.focus_test({**report,key:bad}))

    def test_require_proof_after_hidden_launch(self):
        report=dict(preview=True,foreground_samples=36,secondary_verified=True,no_activate=True,
                    game_focused=False,changes=3,same_foreground=False,exit=0,visible_samples=3)
        self.assertFalse(engine660.focus_test(dict(report,hidden_samples=0)))
        self.assertTrue(engine660.focus_test(dict(report,hidden_samples=12)))
        self.assertFalse(engine660.focus_test(dict(report,hidden_samples=12,game_focused=True)))
        self.assertFalse(engine660.focus_test(dict(report,hidden_samples=12,failure={"visible_timeout":22})))
