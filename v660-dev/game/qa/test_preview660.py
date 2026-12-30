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


class RightWindow(TestCase):
    def test_right_screen_required(self):
        main=(True,(0,0,1920,1080),(0,0,1920,1040))
        left=(False,(-1920,0,0,1080),(-1920,0,0,1040))
        above=(False,(1920,-1080,3840,0),(1920,-1080,3840,0))
        right=(False,(1920,0,3840,1080),(1920,0,3792,1080))
        for screens in ([main,left],[main,above],[right],[main,main,right]):
            self.assertRaises(OSError,preview.choose,screens,right_only=True)
        self.assertEqual(preview.choose([main,left,right],right_only=True),(right[2],(5272,794)))
        self.assertEqual(preview.choose([main,left])[0],left[2])

    def test_reject_other_modes(self):
        for mode in ("interactive","background","headless",None):
            with self.assertRaises(ValueError):
                with engine660.process(["never.exe"],cwd=".",mode=mode,right_window=True):
                    self.fail()

    def test_receipt_requires_verified_right_samples(self):
        good=dict(right_window=True,preview=True,secondary_verified=True,exit=0,game_focused=True,
                  right_samples=3,right_focus_samples=2,foreground_samples=4,visible_samples=3,failure=None)
        self.assertTrue(engine660.focus_test(good))
        self.assertTrue(engine660.focus_test(dict(good,right_focus_samples=0,game_focused=False)))
        for key in good:
            broken=good.copy()
            del broken[key]
            self.assertFalse(engine660.focus_test(broken),key)
        for key,value in [('right_window','false'),('right_samples',2),('right_focus_samples',4),
                          ('right_focus_samples',True),('right_focus_samples',0),('foreground_samples',1),
                          ('failure',{}),('exit',1),('secondary_verified',False)]:
            self.assertFalse(engine660.focus_test({**good,key:value}))

    def test_monitor_must_remain_on_right(self):
        area=(1920,0,3792,1080)
        config=dict(width=1920,work=area,primary=False)
        def read(_,ptr):
            m=ptr._obj
            m.flags=int(config['primary'])
            m.bounds=preview.W.RECT(1920,0,3840,1080)
            m.work=preview.W.RECT(*config['work'])
            return True
        methods={'GetSystemMetrics':lambda i:1080 if i else config['width'],
                 'MonitorFromWindow':lambda hwnd,_:1,'GetMonitorInfoW':read}
        valid=preview.right_guard(None,lambda _,k,*args:methods[k],area)
        self.assertTrue(valid(1))
        for change in (dict(primary=True),dict(width=2560),dict(work=(1920,0,3792,1040))):
            prev=config.copy()
            config.update(change)
            self.assertFalse(valid(1))
            config.update(prev)

    def simulate(self,*,focus=4,window=(3344,763,3744,1018),allowed=True,enum=True):
        from types import SimpleNamespace
        from unittest.mock import Mock
        bg=engine660.Background.__new__(engine660.Background)
        bg.info=SimpleNamespace(pid=91,process=21,tid=12)
        bg.returncode=bg.failure=None
        bg.right_window=bg.preview=True
        bg.right_samples=bg.right_focus_samples=bg.samples=bg.changes=bg.visible_samples=0
        bg.stolen=False
        bg.positioned=set()
        bg.parent=bg.last=None
        bg.t0=0
        bg.area=(1920,0,3792,1080)
        bg.handles=[]
        bg.windows=set()
        bg.visit=bg.collect_owned
        bg.owner=lambda hwnd,ptr:setattr(ptr._obj,"value",91 if hwnd in (4,8) else 26)
        bg.enum_all=lambda cb,arg:enum and cb(2,arg) and cb(4,arg)
        bg.visible=lambda _:True
        bg.peek=lambda *args:False
        bg.getparent=lambda _:None
        bg.getstyle=lambda *_:0
        bg.foreground=lambda:focus
        def rect(_,r):
            r._obj.left,r._obj.top,r._obj.right,r._obj.bottom=window
            return True
        bg.rect=rect
        bg.valid_preview=preview.valid
        bg.right_guard=lambda _:allowed
        bg.wait_for=lambda *_:258
        bg.kill=Mock()
        return bg

    def test_focus_on_right_does_not_trigger_hide(self):
        bg=self.simulate()
        for _ in range(3):self.assertIsNone(bg.poll())
        self.assertEqual(bg.handles,[4])
        self.assertEqual((bg.right_focus_samples,bg.right_samples),(3,3))
        self.assertTrue(bg.stolen)
        bg.kill.assert_not_called()
        self.assertEqual({row[0] for row in bg.windows},{4})

    def test_abort_if_unverified_focus_bounds_or_monitor(self):
        for case in (dict(focus=8),dict(window=(90,100,490,355)),dict(window=(1920,0,3000,960)),
                     dict(allowed=False),dict(enum=False)):
            bg=self.simulate(**case)
            with self.assertRaises(RuntimeError):bg.poll()
            bg.kill.assert_called_once()
            self.assertTrue(bg.failure)
