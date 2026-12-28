"""Probe the coach interior without rebuilding or modifying the input PCK.

python work/tests/cafe_probe.py --pack test.pck --out frames/cafe
Usage requires Godot 4 with a display. The sibling survey file must be
from the same revision as the pack. The camera path is shared verbatim.
"""

import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess

HERE = Path(__file__).resolve().parent
SHADER = HERE.parent / "cafe_light.gdshader"
VIEWS = ("01", "03", "04", "05", "13", "14", "22", "38", "39")
HOOK = " a.study.apply_stage(a,true)\n"
RECORD = '  log.store_line(JSON.stringify(rec))'
INSTALL = """ var coach = a.detail.coach
 var tables = current_scene.get_node_or_null("K63/TW_Cafe_Tables")
 if not is_instance_valid(tables) or not tables.is_visible_in_tree() or not coach.enabled:
  push_error("No visible coach furniture in this profile")
  quit(3)
  return
 var treatment = OS.get_environment("TW_CAFE_TREATMENT")
 var lighting = ShaderMaterial.new()
 if treatment == "local":
  var shader = Shader.new()
  shader.code = FileAccess.get_file_as_string(OS.get_environment("TW_CAFE_FILE"))
  lighting.shader = shader
  tables.set_surface_override_material(0,lighting)
"""
SYNC = """  if treatment == "local":
   lighting.set_shader_parameter("evening",coach.shades.get_shader_parameter("evening"))
"""
LABEL = """  rec["cafe_probe"] = treatment
  rec["cafe_energy"] = coach.shades.get_shader_parameter("evening")
"""


def instrument(source):
    for anchor, replacement in (
        (HOOK, HOOK + INSTALL),
        ("  a.flakes.hide()\n", SYNC + "  a.flakes.hide()\n"),
        (RECORD, LABEL + RECORD),
    ):
        if source.count(anchor) != 1:
            raise ValueError(f"Unexpected photo survey hook {anchor!r}")
        source = source.replace(anchor, replacement)
    return source


def capture(args, script, treatment):
    dest = args.out / treatment
    dest.mkdir()
    env = dict(os.environ, PHOTO_VIEWS=",".join(VIEWS), PHOTO_OUT=str(dest.resolve()),
               TW_CAFE_TREATMENT=treatment, TW_CAFE_FILE=str(SHADER))
    cmd = [args.godot, "--audio-driver", "Dummy", "--rendering-method", args.renderer,
           "--resolution", args.size, "--windowed", "--fixed-fps", "60",
           "--main-pack", str(args.pack.resolve()), "--script", str(script),
           "--", "--sobieski-high"]
    logfile = dest / "godot.log"
    with logfile.open("wb") as stream:
        subprocess.run(cmd, check=True, stdout=stream, stderr=subprocess.STDOUT,
                       env=env, timeout=args.timeout)
    if "ERROR:" in logfile.read_text(encoding="utf-8", errors="replace"):
        raise RuntimeError(f"Read {logfile} before comparing images")
    rows = [json.loads(line) for line in (dest / "views.jsonl").read_text().splitlines()]
    if tuple(row["id"][:2] for row in rows) != VIEWS:
        raise ValueError("Missing or reordered views")
    for row in rows:
        path = dest / (row["id"] + ".png")
        if not path.is_file() or path.stat().st_size < 24:
            raise ValueError(f"Missing frame {path}")
        if row["cafe_probe"] != treatment or not 0 < row["cafe_energy"] <= 1:
            raise ValueError(f"Inactive lamp profile in {path}")
        if row["actual_size"] != list(map(int, args.size.split("x"))):
            raise ValueError(f"Unexpected viewport in {path}")
    return rows


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default="godot")
    parser.add_argument("--pack", required=True, type=Path)
    parser.add_argument("--out", required=True, type=Path)
    parser.add_argument("--renderer", choices=["gl_compatibility", "forward_plus"],
                        default="gl_compatibility")
    parser.add_argument("--size", default="960x540", choices=["960x540", "1920x1080"])
    parser.add_argument("--timeout", type=int, default=3600)
    args = parser.parse_args()
    source = instrument((HERE / "photo_survey.gd").read_text(encoding="utf-8"))
    args.out.mkdir(parents=True, exist_ok=False)
    hashes = {p.name: hashlib.sha256(p.read_bytes()).hexdigest() for p in (SHADER, args.pack)}
    hashes["probe.gd"] = hashlib.sha256(source.encode()).hexdigest()
    (args.out / "inputs.json").write_text(json.dumps(hashes, indent=2) + "\n")
    script = args.out.resolve() / "probe.gd"
    script.write_bytes(source.encode())
    control = capture(args, script, "control")
    local = capture(args, script, "local")
    changes = {}
    for a, b in zip(control, local):
        for key in ("id", "position", "rotation_rad", "fov", "settings", "version",
                    "actual_size", "adapter", "renderer", "taa", "msaa", "cafe_energy"):
            if a[key] != b[key]:
                raise ValueError(f"Unmatched {key} in {a['id']}")
        name = a["id"] + ".png"
        changes[name] = ((args.out / "control" / name).read_bytes() !=
                         (args.out / "local" / name).read_bytes())
    if not any(changes[a["id"] + ".png"] for a in control if a["id"][:2] in ("05", "14")):
        raise ValueError("No visible change in either close-up")
    print(json.dumps(changes, indent=2))


if __name__ == "__main__":
    main()
