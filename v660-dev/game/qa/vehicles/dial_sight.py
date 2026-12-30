"""Run the gauge visibility regression with the Windows export template."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import engine660
import os
from pathlib import Path
import subprocess
import sys
import tempfile

qa = Path(__file__).resolve().parent
game = qa.parents[1]
sys.path.insert(0, str(game))
import build660


def run(base, dest):
    dest.mkdir(parents=True, exist_ok=False)
    with tempfile.TemporaryDirectory(dir=dest) as folder:
        root = Path(folder)
        overlay = root / "v660"
        overlay.mkdir()
        for name in ("k63", "citylife"):
            (root / name).mkdir()
        (overlay / "models.gd").write_bytes((game / "v660/models.gd").read_bytes())
        (overlay / "dial_sight.gd").write_bytes((qa / "dial_sight.gd").read_bytes())
        (overlay / "entry.gd").write_text(
            'extends Node\nfunc _ready():\n'
            ' get_tree().quit(preload("res://v660/dial_sight.gd").verify())\n', encoding="utf-8")
        (overlay / "dial.tscn").write_text(
            '[gd_scene load_steps=2 format=3]\n'
            '[ext_resource type="Script" path="res://v660/entry.gd" id="1"]\n'
            '[node name="Dial" type="Node"]\nscript = ExtResource("1")\n', encoding="utf-8")
        previous = build660.root
        try:
            build660.root = root
            build660.build(base, dest)
        finally:
            build660.root = previous
    log = dest / "dial.log"
    (dest / "override.cfg").write_text(
        '[application]\nrun/main_scene="res://v660/dial.tscn"\n', encoding="utf-8")
    proc = engine660.run([dest / "TarnowWalk.exe", "--headless", "--log-file", log,
                           "--quit-after", "5"], cwd=dest, timeout=120,
                          env=dict(os.environ, APPDATA=str(dest / "userdata")))
    text = log.read_text(encoding="utf-8")
    print(text[-1200:])
    if proc.returncode or "ERROR:" in text or "DIAL poses=72 blocked=0" not in text.splitlines():
        raise SystemExit("Review dial.log")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit("Usage: dial_sight.py BASE NEW_RESULT_DIRECTORY")
    run(Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve())
