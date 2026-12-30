"""Windows integration check for the real Godot guard. No GPU or city required."""
import os
from pathlib import Path
import shutil
import sys
import tempfile

import engine660
from engine660 import queue

GAME = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(GAME))
import build660


def verify():
    # Simulate the rendered branch in an otherwise headless, disposable copy.
    # A bad result can only reach the stub, never the menu or a world scene.
    with tempfile.TemporaryDirectory(prefix="guard660-") as tmp:
        stage = Path(tmp) / "game"
        out = Path(tmp) / "run"
        for sub in ("v660", "citylife", "k63"):
            shutil.copytree(GAME / sub, stage / sub)
        (stage / "qa").mkdir()
        for asset in build660.DIAGNOSTICS:
            shutil.copyfile(GAME / asset, stage / asset)
        guard = stage / "v660/render_guard.gd"
        text = guard.read_text("utf8")
        line = 'var rendered=DisplayServer.get_name()!="headless"'
        if text.count(line) != 1:
            raise RuntimeError("Review guard fixture")
        guard.write_text(text.replace(line, 'var rendered=true'), encoding="utf8")
        (stage / "v660/boot.gd").write_text('''extends CanvasLayer
func _ready():
 var guard=get_script()
 var ok=not guard.required(true,[],[],false) and not guard.required(false,["--qa660"],[],true)
 ok=ok and guard.required(true,["--qa660"],[],false) and guard.required(true,[],["--quit-after"],false)
 ok=ok and guard.required(true,[],[],true)
 print("GUARD stub ",ok)
 get_tree().quit(0 if ok else 1)
''', encoding="utf8")
        previous = build660.root
        try:
            build660.root = stage
            build660.build(GAME.parent / "base", out)
        finally:
            build660.root = previous

        def check(name, env, target=None):
            log = out / (name + ".log")
            args = [out / "TarnowWalk.exe", "--log-file", log, "--quit-after", "100"]
            with engine660.process(args, cwd=out, env=env, mode="headless") as child:
                if target:
                    with queue.authorize(env, child.pid if target == "self" else os.getpid()):
                        code = child.wait(20)
                else:
                    code = child.wait(20)
            data = log.read_text("utf-8-sig")
            good = target == "self"
            marker = "TW_QUEUE accepted pid=" if good else "TW_QUEUE denied"
            if (code != (0 if good else 73) or marker not in data or "ERROR:" in data
                    or ("GUARD stub" in data) != good):
                raise RuntimeError((name, code, data[-800:]))
            print(name, code)

        env = dict(os.environ)
        env.pop("TW660_RENDER_TICKET", None)
        check("absent", env)
        check("invalid", dict(env, TW660_RENDER_TICKET="../fake.ticket"))
        with queue.reserve("preview", environment=env):
            check("another_pid", env, "other")
            check("own_pid", env, "self")
        check("expired", env)


if __name__ == "__main__":
    verify()
