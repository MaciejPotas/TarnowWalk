"""Verify the packaged Windows launchers and their entry points.

Run with an extracted Windows directory and optionally the matching source
directory. This checks files only. It never executes a BAT or Windows binary.
"""
import argparse
from pathlib import Path
import re
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from compose_pck import read_index, read_resource


def require(ok, message):
    if not ok:
        raise ValueError(message)


def verify(directory, source):
    exe = directory / "TarnowWalk.exe"
    pack = directory / "TarnowWalk.pck"
    with exe.open("rb") as f:
        require(f.read(2) == b"MZ", "Missing Windows executable header")
        f.seek(60)
        f.seek(int.from_bytes(f.read(4), "little"))
        require(f.read(6) == b"PE\0\0\x64\x86", "Expected an x64 executable")
    base, _, entries = read_index(pack)
    with pack.open("rb") as f:
        def entry(name):
            return read_resource(f, base, entries[name])
        for name in ("study.gd", "recorder.gd", "photo_walk.gd",
                     "photo_survey.gd", "photo_benchmark.gd", "atmosphere.gd"):
            path = "citylife/" if name == "atmosphere.gd" else "k63/"
            code = entry(path + name)
            if source:
                parent = source / "work"
                if name.startswith("photo_"):
                    parent /= "tests"
                require(code == (parent / name).read_bytes(), "Version mismatch in " + name)
        version = re.search(rb'config/version="([^"]+)"', entry("override.cfg"))[1]
        require(b'BUILD_ID="' + version + b'"' in entry("k63/study.gd"), "Wrong build ID")
        print(version.decode())
        paths = {
            "Spacer": ("--sobieski-walk",),
            "Porownaj": ("--sobieski", "--sobieski-high"),
            "Widoki": ("photo_survey.gd",),
            "Trasa": ("photo_walk.gd",),
            "Hotel": ("photo_walk.gd", "--hotel-walk"),
            "Batorego": ("photo_walk.gd", "--batorego-walk", "--no-flakes"),
            "Pomiar": ("photo_benchmark.gd",),
            "Stabilnosc": ("photo_benchmark.gd", "--stability"),
        }
        for label, args in paths.items():
            name = label + "-Sobieski.bat"
            raw = (directory / name).read_text(encoding="utf-8-sig")
            if source:
                require(raw == (source / name).read_text(encoding="utf-8-sig"), name)
            lines = [s for s in raw.splitlines() if "TarnowWalk.exe" in s]
            require(len(lines) == 1 and lines[0].startswith('"%~dp0TarnowWalk.exe" '), name)
            for arg in args:
                if arg.endswith(".gd"):
                    require("--script res://k63/" + arg in lines[0], name)
                    require("k63/" + arg in entries, name)
                else:
                    require(arg in raw.split(), name + " " + arg)
            print("OK", name)
        compat = (directory / "TarnowWalk-Compatibility.bat").read_text()
        require('"%~dp0TarnowWalk.exe" --rendering-method gl_compatibility' in compat,
                "Missing compatibility launcher")
        print("OK TarnowWalk-Compatibility.bat")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    parser.add_argument("--source", type=Path)
    args = parser.parse_args()
    verify(args.directory, args.source)
