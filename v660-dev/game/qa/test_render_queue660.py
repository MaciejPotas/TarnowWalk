"""Multiprocess coverage using tiny workers, never the game or a visible window."""
import ctypes
import os
from pathlib import Path
import shutil
import subprocess as sp
import sys
import tempfile
import time
import unittest
from unittest.mock import patch
from uuid import uuid4

import engine660 as engine
import render_queue660 as queue


WORKER = """
from pathlib import Path
import sys, time
import engine660 as engine

root, legacy, mode = sys.argv[1:]
engine.queue.ROOT = Path(root)
engine.queue.LEGACY = legacy

class FakeRenderer:
    def __init__(self, *args, **kwargs):
        Path('started').touch()
    def finish(self):
        Path('finished').touch()

engine.Background = FakeRenderer
with engine.process(['unused'], cwd='.', mode=mode, queue_timeout=20):
    end = time.monotonic() + 15
    while not Path('stop').exists():
        if time.monotonic() > end:
            raise TimeoutError('No stop signal')
        time.sleep(0.02)
"""


class QueueTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name).resolve()
        self.enterContext(patch.object(queue, "ROOT", self.root / "shared"))
        self.enterContext(patch.object(queue, "LEGACY", "Local\\TW-test-" + uuid4().hex))

    def test_child_grant_requires_live_head_and_is_removed(self):
        env = {}
        with queue.reserve("preview", environment=env):
            first = env["TW660_RENDER_TICKET"]
            proof = queue.ROOT / (first + ".pid")
            with queue.authorize(env, 420):
                self.assertEqual(proof.read_bytes(), b"420")
                with self.assertRaises(FileExistsError), queue.authorize(env, 421):
                    self.fail("overwrote a grant")
                self.assertEqual(proof.read_bytes(), b"420")
            self.assertFalse(proof.exists())
            later = "0000000000000002-123-preview-" + uuid4().hex + ".ticket"
            with queue._hold(queue.ROOT / later):
                with self.assertRaises(RuntimeError), queue.authorize({"TW660_RENDER_TICKET": later}, 422):
                    self.fail("admitted a waiting renderer")
        with self.assertRaises(RuntimeError), queue.authorize(env, 420):
            self.fail("admitted an expired ticket")
        self.assertEqual(queue.status(), [])

    def test_orphan_grant_and_invalid_pid(self):
        env = {}
        with queue.reserve("preview", environment=env):
            for pid in (None, True, 0, -1):
                with self.assertRaises(ValueError), queue.authorize(env, pid):
                    self.fail("invalid owner")
            proof = queue.ROOT / (env["TW660_RENDER_TICKET"] + ".pid")
            proof.write_bytes(b"456")
        self.assertFalse(proof.exists())

    def until(self, condition):
        end = time.monotonic() + 10
        while not condition():
            if time.monotonic() > end:
                self.fail(f"Timed out with tickets {queue.status()}")
            time.sleep(0.03)

    def worker(self, name, mode):
        folder = self.root / name
        folder.mkdir()
        for module in (engine, queue):
            shutil.copyfile(module.__file__, folder / Path(module.__file__).name)
        child = sp.Popen([sys.executable, "-B", "-c", WORKER, str(queue.ROOT), queue.LEGACY, mode],
                         cwd=folder, env=dict(os.environ, APPDATA=str(folder), TEMP=str(folder)),
                         creationflags=sp.CREATE_NO_WINDOW if os.name == "nt" else 0)
        def cleanup():
            if child.poll() is None:
                child.kill()
            child.wait(10)
        self.addCleanup(cleanup)
        self.until(lambda: any(f"-{child.pid}-" in name for name in queue.status()))
        return child, folder

    def test_fifo_between_copies_and_modes(self):
        a, one = self.worker("one", "preview")
        self.until((one / "started").exists)
        b, two = self.worker("two", "background")
        c, three = self.worker("three", "preview")
        self.assertEqual([int(t.split("-")[1]) for t in queue.status()], [a.pid, b.pid, c.pid])
        self.assertFalse((two / "started").exists() or (three / "started").exists())
        (one / "stop").touch()
        self.until((two / "started").exists)
        self.assertTrue((one / "finished").exists())
        self.assertFalse((three / "started").exists())
        (two / "stop").touch()
        self.until((three / "started").exists)
        self.assertTrue((two / "finished").exists())
        (three / "stop").touch()
        self.assertEqual([child.wait(10) for child in (a, b, c)], [0, 0, 0])
        self.assertEqual(queue.status(), [])

    def test_killed_waiter_and_owner(self):
        a, one = self.worker("one", "preview")
        self.until((one / "started").exists)
        b, _ = self.worker("two", "preview")
        c, three = self.worker("three", "preview")
        b.kill()
        b.wait(10)
        self.assertEqual(len(queue.status()), 2)
        self.assertFalse((three / "started").exists())
        a.kill()
        a.wait(10)
        self.until((three / "started").exists)
        (three / "stop").touch()
        self.assertEqual(c.wait(10), 0)
        self.assertFalse(queue.status())

    def test_headless_bypass_and_timeout_without_launch(self):
        with queue.reserve("preview"):
            with patch.object(engine, "Background") as render:
                with self.assertRaises(TimeoutError):
                    engine.run(["unused"], cwd=self.root, mode="preview", queue_timeout=0.05)
                render.assert_not_called()
            self.assertEqual(len(queue.status()), 1)
            with patch.object(engine.sp, "Popen") as popen:
                child = popen.return_value.__enter__.return_value
                child.wait.return_value = child.poll.return_value = 0
                result = engine.run(["unused", "--headless"], cwd=self.root, queue_timeout=0)
                self.assertEqual(result.queue_wait, 0)
                self.assertEqual(result.returncode, 0)
        self.assertEqual(queue.status(), [])

    def test_queue_unavailable_fails_closed(self):
        queue.ROOT.touch()
        with patch.object(engine, "Background") as render, patch.object(engine.sp, "Popen") as popen:
            with self.assertRaises(OSError):
                engine.run(["unused"], cwd=self.root, mode="preview")
            render.assert_not_called()
            popen.assert_not_called()

    def test_interruption_and_return_to_queue(self):
        with self.assertRaises(KeyboardInterrupt):
            with queue.reserve("interactive"):
                raise KeyboardInterrupt
        self.assertEqual(queue.status(), [])
        with queue.reserve("preview", timeout=1):
            self.assertEqual(len(queue.status()), 1)

    def test_failure_does_not_block_next_job(self):
        with patch.object(engine, "Background", side_effect=ValueError("broken")):
            with self.assertRaisesRegex(ValueError, "broken"):
                engine.run(["unused"], cwd=self.root, mode="preview")
        with patch.object(engine, "Background") as render:
            render.return_value.wait.side_effect = sp.TimeoutExpired("unused", 1)
            with self.assertRaises(sp.TimeoutExpired):
                engine.run(["unused"], cwd=self.root, mode="preview", timeout=1)
            render.return_value.finish.assert_called_once()
        with queue.reserve("background", timeout=1):
            self.assertEqual(len(queue.status()), 1)
        self.assertFalse(queue.status())

    @unittest.skipUnless(os.name == "nt", "Windows compatibility mutex")
    def test_legacy_renderer_delays_launch(self):
        with queue._compatibility(None):
            with self.assertRaises(TimeoutError):
                with queue.reserve("preview", timeout=0.05):
                    self.fail("overlapped older renderer")
        self.assertFalse(queue.status())

    @unittest.skipUnless(os.name == "nt", "Windows CreateProcessW")
    def test_child_keeps_ticket_after_launcher_closes(self):
        k = ctypes.WinDLL("kernel32", use_last_error=True)
        info = engine.Handles()
        # Launch a real windowless process through the same Win32 path as Godot.
        script = ("from pathlib import Path\nimport time\n"
                  "Path('ready').touch()\n"
                  "for _ in range(500):\n"
                  " if Path('stop').exists():break\n"
                  " time.sleep(0.02)")
        env = ctypes.create_unicode_buffer("".join(
            f"{key}={value}\0" for key, value in sorted(os.environ.items())) + "\0")
        with queue.reserve("preview") as (ticket, _):
            engine.launch_queued(k, [sys.executable, "-B", "-c", script], self.root,
                                 sp.CREATE_NO_WINDOW | 0x400, env, None, info, ticket)
        try:
            self.until((self.root / "ready").exists)
            with self.assertRaises(TimeoutError):
                with queue.reserve("preview", timeout=0.1):
                    self.fail("orphaned renderer lost reservation")
        finally:
            (self.root / "stop").touch()
            process = ctypes.c_void_p(info.process)
            k.WaitForSingleObject(process, 12000)
            k.CloseHandle(ctypes.c_void_p(info.thread))
            k.CloseHandle(process)
        self.assertFalse(queue.status())
