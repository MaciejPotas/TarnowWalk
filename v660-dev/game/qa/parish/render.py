"""Run parish acceptance in a disposable Windows export, from game/."""
import json
import os
from pathlib import Path
import shutil
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / 'qa')]
import build660
import engine660


def capture(base, out):
    out.mkdir(parents=True, exist_ok=False)
    with tempfile.TemporaryDirectory(dir=out) as temp:
        stage = Path(temp)
        for folder in ('v660', 'k63', 'citylife'):
            shutil.copytree(ROOT / folder, stage / folder)
        (stage / 'qa').mkdir()
        for asset in ('Diagnostyka.cmd', 'DIAGNOSTYKA.txt', 'qa/diag_geometry.cjs', 'qa/diag_metrics.cjs'):
            shutil.copyfile(ROOT / asset, stage / asset)
        shutil.copyfile(Path(__file__).with_name('review.gd'), stage / 'v660/verify.gd')
        # Preserve the launcher's small window override in this export only.
        sky = stage / 'citylife/atmosphere.gd'
        resize = 'DisplayServer.window_set_size(Vector2i(1920,1080))'
        content = sky.read_text(encoding="utf8")
        if content.count(resize) != 1 or 'if OS.has_environment("TW660_ISOLATED"):' not in content:
            raise RuntimeError("Review isolated window setup before capture")
        mode = 'DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)'
        if content.count(mode) != 1:
            raise RuntimeError("Unexpected window setup")
        sky.write_text(content.replace(resize, 'pass').replace(mode, 'pass'), encoding="utf8")
        # Give Windows time to process the asynchronous hide before loading the city.
        boot = stage / 'v660/boot.gd'
        source = boot.read_text(encoding="utf8")
        boot.write_text(source.replace('func _ready():', 'func _ready():\n for i in 30:await get_tree().process_frame'), encoding="utf8")
        previous = build660.root
        try:
            build660.root = stage
            build660.build(base, out)
        finally:
            build660.root = previous
    args = [str(out / 'TarnowWalk.exe'), '--log-file', 'review.log', '--quit-after', '3600',
            '--', '--qa660', out.as_posix()]
    env = dict(os.environ, APPDATA=str(out.parent / 'parish-shaders'))
    engine660.run(args, cwd=out, env=env, mode='preview', timeout=420, check=True)
    evidence = json.loads((out / 'isolation.json').read_bytes())
    log = (out / 'review.log').read_text(encoding='utf8')
    frames = [line for line in log.splitlines() if line.startswith('PARISH frame ')]
    if not engine660.focus_test(evidence) or 'ERROR:' in log or 'PARISH route PASS' not in log:
        raise RuntimeError('Preview incomplete or activation detected')
    if 'PARISH chapel link PASS 3852' not in log:
        raise RuntimeError('Chapel link not verified')
    if len(frames) != 52 or not all(line.endswith('(1920, 1080)') for line in frames):
        raise RuntimeError('Incomplete captures or wrong viewport size')
    names = {line.split()[2] for line in frames}
    if len(names) != len(frames) or not all((out / (name + suffix)).is_file()
            for name in names for suffix in ('.jpg', '_small.jpg')):
        raise RuntimeError('Missing captures')


if __name__ == '__main__':
    capture(Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve())
