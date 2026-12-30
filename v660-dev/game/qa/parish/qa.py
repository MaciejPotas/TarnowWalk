"""Scoped church smoke test. Use render.py only for a documented integration run."""
import argparse
import json
from pathlib import Path
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent))
import render


def probe(base, out, mode):
    preview = mode in ("preview", "render")
    out.mkdir(parents=True, exist_ok=True)
    if any(out.iterdir()):
        raise FileExistsError("Use a new or empty results directory")
    log = out / "log.txt"
    with tempfile.TemporaryDirectory(prefix="parish-") as tmp:
        run = Path(tmp) / "game"
        render.prepare(base, run, local=True)
        args = [str(run / "TarnowWalk.exe"), "--log-file", str(log), "--quit-after", "600",
                "--", "--parish-local", out.as_posix()]
        receipt = run / "isolation.json"
        try:
            render.engine660.run(args, cwd=run, mode="preview" if preview else "headless",
                                 right_window=preview, timeout=100, check=True)
        finally:
            if receipt.exists():
                (out / receipt.name).write_bytes(receipt.read_bytes())
        if preview:
            report = json.loads(receipt.read_bytes())
            if not report.get("right_window") or not render.engine660.focus_test(report):
                raise RuntimeError("Unverified preview window")
            if not (out / "nave.jpg").stat().st_size:
                raise RuntimeError("Empty church image")
    text = log.read_text(encoding="utf-8-sig")
    required = (["TW_QUEUE accepted pid=", "PARISH local nave PASS"] if preview else
                ["PARISH chapel link PASS 3852", "PARISH local route PASS"])
    if any(s in text for s in ("ERROR:", "TW_BOOT", "TW_START", "TW660 sectors loaded")) or any(
            s not in text for s in required):
        raise RuntimeError(f"Incomplete local check, inspect {log}")
    print(next(line for line in text.splitlines() if line.startswith("PARISH local ")))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("out", type=Path)
    parser.add_argument("mode", choices=["test", "measure", "preview", "render"], default="test", nargs="?")
    parser.add_argument("--base", type=Path, default=render.ROOT.parent / "base")
    options = parser.parse_args()
    probe(options.base.resolve(), options.out.resolve(), options.mode)
