"""Read native Godot PNGs and views.jsonl. Requires Pillow and NumPy.

Run: python work/tests/photo_metrics.py frames/static --views 01 21 43
For a lighting probe use --views 01. No image is modified. No numeric
reading substitutes for visual inspection or a continuous motion test.
"""

import argparse
import hashlib
import json
from pathlib import Path

import numpy as np
from PIL import Image


# Unscaled coordinates from the visual reviewer, WIP64j. The last two
# coordinates are exclusive. Reference and game are different images.
CAMERAS = {
    "01": ("01-reference", [18.15458, 2.61375, -23.43695], [.2296100, -2.5398221, 0], 73),
    "21": ("21-hotel", [35.8, 3.01, -26.14], [.1053903, -.3011156, 0], 71),
    "43": ("43-side-door", [-17.35, 1.77, 1.55], [-.0436868, .5793423, 0], 54),
}
PANELS = {
    "left": (131, 312, 177, 351),
    "middle": (187, 315, 226, 349),
    "right": (250, 314, 294, 349),
    "paving": (493, 450, 746, 460),
    "upper": (161, 157, 378, 224),
    "lower": (153, 227, 378, 274),
    "palace": (452, 187, 606, 312),
    "shop": (494, 351, 521, 387),
}
LAMP = {"foot": (649, 395, 666, 399), "left": (612, 395, 629, 399),
        "right": (686, 395, 703, 399)}
COLUMNS = (25, 90, 160, 201, 721, 742)


def validate(meta, key):
    name, position, rotation, fov = CAMERAS[key]
    if (meta["id"] != name or meta["actual_size"] != [960, 540] or
            meta["snowfall"] or meta["fov"] != fov):
        raise ValueError(f"{name}: wrong view, size, weather or field of view")
    for field, expected in (("position", position), ("rotation_rad", rotation)):
        if len(meta[field]) != 3 or not np.allclose(meta[field], expected, atol=1e-5, rtol=0):
            raise ValueError(f"{name}: wrong {field}")
    for field, expected in dict(season=2, weather=2, time=2, quality=2, interiors=1,
                                traffic=0, people=0, window_pct=65, christmas=0).items():
        if meta["settings"][field] != expected:
            raise ValueError(f"{name}: wrong setting {field}")


def measure(rgb, key):
    if rgb.shape != (540, 960, 3) or rgb.dtype != np.uint8:
        raise ValueError("Expected RGB8 pixels at 960 x 540")
    # Use signed subtraction. A warm tile must not wrap into blue snow.
    c = rgb.astype(np.int16)
    y = c @ np.array([.2126, .7152, .0722])
    if key in ("01", "21"):
        fields = PANELS if key == "01" else LAMP
        return {name: np.percentile(y[t:b, l:r], [5, 50, 95]).round(3).tolist()
                for name, (l, t, r, b) in fields.items()}
    if key != "43":
        raise ValueError(key)
    strip = c[436:, :, :]
    mask = (strip[:, :, 2] > 117) & ((strip[:, :, 2] - strip[:, :, 0]) > 24)
    snow = {}
    for x in COLUMNS:
        hits = np.flatnonzero(mask[:, x])
        snow[str(x)] = 436 + int(hits[0]) if hits.size else None
    diff = np.abs(np.diff(y[115:193, 700:782], axis=0))
    return {"first_snow_y": snow, "max_row_delta": round(float(diff.max()), 3),
            "row_pairs_over_50": {str(115 + i): int(n)
                                  for i, n in enumerate((diff >= 50).sum(axis=1)) if n}}


def collect(folder, views):
    rows = [json.loads(line) for line in (folder / "views.jsonl").read_text(
        encoding="utf-8").splitlines() if line.strip()]
    result = {}
    context = None
    for key in views:
        name = CAMERAS[key][0]
        matches = [row for row in rows if row["id"] == name]
        if len(matches) != 1:
            raise ValueError(f"Expected exactly one {name} record")
        record = matches[0]
        validate(record, key)
        info = {k: record[k] for k in ("version", "adapter", "renderer", "driver", "taa",
                                      "msaa", "scaling_3d", "settings", "actual_size")}
        info["cafe_probe"] = record.get("cafe_probe")
        if context is not None and context != info:
            raise ValueError("Do not mix renders from different profiles")
        context = info
        path = folder / (name + ".png")
        with Image.open(path) as image:
            if image.format != "PNG" or image.mode not in ("RGB", "RGBA"):
                raise ValueError(f"Expected an original RGB or RGBA PNG: {path}")
            values = measure(np.asarray(image)[:, :, :3], key)
        result[name] = {"sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
                        "readings": values}
    return {"context": context, "percentiles": [5, 50, 95], "frames": result}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path)
    parser.add_argument("--views", choices=tuple(CAMERAS), nargs="+", default=list(CAMERAS))
    args = parser.parse_args()
    print(json.dumps(collect(args.folder, args.views), indent=2, allow_nan=False))
