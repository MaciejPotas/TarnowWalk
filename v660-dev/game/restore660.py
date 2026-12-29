"""Restore the terrain and verify the current game overlay before packaging."""
import hashlib
import json
import lzma
from pathlib import Path

root = Path(__file__).resolve().parent
release = json.loads((root / "manifest660.json").read_bytes())
files = release["source"].copy()
label = release["revision"]
terrain = "v660/terrain.bin"
if not (root / terrain).exists():
    data = lzma.decompress((root.parent / "terrain.bin.xz").read_bytes())
    if hashlib.sha256(data).hexdigest() != files[terrain]:
        raise SystemExit("Incorrect terrain for " + release["revision"])
    with (root / terrain).open("xb") as f:
        f.write(data)

audit = root / "qa/vehicles/AT/fleet_views.gd"
if hashlib.sha256(audit.read_bytes()).hexdigest() != release["audit_at"]["fleet_sha256"]:
    raise SystemExit("Incorrect AT audit overlay")
if hashlib.sha256((audit.parent / "models.gd").read_bytes()).hexdigest() != release["audit_at"]["models_sha256"]:
    raise SystemExit("Incorrect AT audit models")
actual = {}
for group in ("citylife", "k63", "v660"):
    for path in (root / group).rglob("*"):
        if path.is_file():
            with path.open("rb") as f:
                actual[path.relative_to(root).as_posix()] = hashlib.file_digest(f, "sha256").hexdigest()
changed = sorted(k for k in files.keys() | actual.keys() if files.get(k) != actual.get(k))
if changed:
    raise SystemExit("Unexpected, missing or modified files: " + ", ".join(changed))
print(label, len(actual), "assets verified")
