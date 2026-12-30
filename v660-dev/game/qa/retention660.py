"""Keep three verified Windows builds in the project's qa directory."""
import argparse
import hashlib
import json
import re
import stat
import zipfile
from pathlib import Path

TAG = re.compile(r"W660C([0-9]{1,9})")
KEEP = 3
ROOT = Path(__file__).resolve().parents[2]
EXTRA = ("snapshot", "rebuild-kit", "rebuild")
RECEIPT = "generated660.json"


def stamp(path, directory=False):
    st = path.lstat()
    kind = stat.S_ISDIR if directory else stat.S_ISREG
    if (not kind(st.st_mode) or getattr(st, "st_file_attributes", 0) & 1024
            or not directory and st.st_nlink != 1):
        raise ValueError(f"Unexpected file or link: {path}")
    return st.st_dev, st.st_ino, st.st_size, st.st_mtime_ns


def digest(path):
    stamp(path)
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


def safe_path(root, key):
    parts = key.split("/")
    if any(p in ("", ".", "..") or "\\" in p or ":" in p or
           p.rstrip(" .") != p for p in parts):
        raise ValueError(f"Unsafe name: {key}")
    stamp(root, True)
    p = root
    for part in parts[:-1]:
        p /= part
        stamp(p, True)
    p /= parts[-1]
    if p.resolve() != p or not p.is_relative_to(root):
        raise ValueError(f"Path outside build: {key}")
    return p


def files(folder):
    stamp(folder, True)
    for p in folder.iterdir():
        if p.is_dir():
            yield from files(p)
        else:
            stamp(p)
            yield p


def remember(target, *created):
    """Only call for outputs just created by this build, never for a whole QA tree."""
    if not TAG.fullmatch(target.name):
        return
    stamp(target, True)
    receipt = target / RECEIPT
    saved = {}
    if receipt.exists():
        stamp(receipt)
        saved = json.loads(receipt.read_bytes())
    for item in created:
        for path in files(item) if item.is_dir() else [item]:
            key = path.relative_to(target).as_posix()
            if key not in saved:
                saved[key] = digest(path)
    tmp = target / (RECEIPT + ".tmp")
    with tmp.open("x", encoding="utf-8") as f:
        json.dump(saved, f, sort_keys=True)
    tmp.replace(receipt)


def archive_name(tag):
    return f"TarnowWalk-6.6.0-dev-{tag}-Windows-x64.zip"


def archive_path(target):
    # package660 writes a generic filename. Published exports add the tag.
    paths = [target / archive_name(target.name), target / "TarnowWalk-6.6.0-dev-Windows-x64.zip"]
    present = [p for p in paths if p.is_file()]
    if len(present) > 1:
        raise ValueError(f"Ambiguous archives: {target}")
    return present[0] if present else None


def valid(target):
    manifest = safe_path(target, "manifest.json")
    stamp(manifest)
    record = json.loads(manifest.read_bytes())
    if not isinstance(record, dict) or record.get("revision") != target.name:
        raise ValueError(f"Wrong manifest: {target}")
    payload = record["files"]
    if not isinstance(payload, dict) or not {"TarnowWalk.exe", "TarnowWalk.pck"} <= payload.keys():
        raise ValueError("Incomplete payload")
    if "checks" in record and (not isinstance(record["checks"], dict) or not record["checks"] or
                               not all(x is True for x in record["checks"].values())):
        raise ValueError("Failed QA")
    archive = safe_path(target, archive_path(target).name)
    if digest(archive) != record["archive"]:
        raise ValueError(f"Archive hash mismatch: {archive}")
    with zipfile.ZipFile(archive) as z:
        names = [e.filename for e in z.infolist() if not e.is_dir()]
        if sorted(names) != sorted(payload):
            raise ValueError("Invalid archive members")
        for key in names:
            if key not in ("TarnowWalk.exe", "TarnowWalk.pck", "CREDITS.txt", "Diagnostyka.cmd",
                           "DIAGNOSTYKA.txt", "diag_metrics.cjs", "diag_geometry.cjs",
                           "engine660.py", "render_queue660.py", "preview660.py") and not key.startswith("licenses/"):
                raise ValueError(f"Unexpected payload: {key}")
            if key in ("TarnowWalk.exe", "TarnowWalk.pck") and not z.getinfo(key).file_size:
                raise ValueError("Empty game file")
            with z.open(key) as f:
                if hashlib.file_digest(f, "sha256").hexdigest() != payload[key]:
                    raise ValueError(f"Wrong payload: {key}")
    return record


def candidates(qa):
    if not qa.exists():
        return []
    stamp(qa, True)
    if qa.resolve() != qa:
        raise ValueError("QA path contains a link")
    found = {}
    for d in qa.iterdir():
        m = TAG.fullmatch(d.name)
        if not m:
            continue
        stamp(d, True)
        if not (d / "manifest.json").is_file() or archive_path(d) is None:
            continue
        number = int(m[1])
        if number in found:
            raise ValueError("Ambiguous build number")
        found[number] = d
    return [found[i] for i in sorted(found, reverse=True)]


def plan(target, record):
    expected = {}
    receipt = target / RECEIPT
    if receipt.exists():
        stamp(receipt)
        tracked = json.loads(receipt.read_bytes())
        allowed = {f"TarnowWalk-6.6.0-dev-{target.name}-Sources.zip",
                   "TarnowWalk-6.6.0-dev-Sources.zip", "TarnowWalk-6.6.0-dev-Review.zip"}
        for k, h in tracked.items():
            # Legacy exports could also receipt the Windows ZIP. Validate
            # against the manifest and leave its single deletion until last.
            if k == archive_name(target.name):
                if k != archive_path(target).name or h != record["archive"]:
                    raise ValueError("Windows receipt differs from manifest")
                continue
            if not ("/" in k and k.split("/")[0] in EXTRA) and k not in allowed:
                raise ValueError(f"Unexpected output: {k}")
            expected[k] = h
    for sub in ("stage", "unpacked"):
        if (target / sub).exists():
            for k, h in record["files"].items():
                expected[sub + "/" + k] = h
    # Delete the archive last. An interrupted cleanup can be retried.
    expected[archive_path(target).name] = record["archive"]
    result = []
    for key, h in expected.items():
        try:
            path = safe_path(target, key)
            before = stamp(path)
        except FileNotFoundError:
            continue
        if digest(path) != h:
            raise ValueError(f"Modified file: {path}")
        result.append((key, before))
    return result


def clean(root=ROOT, apply=False, current=None, ask=False):
    qa = root / "qa"
    builds = candidates(qa)
    if len(builds) <= KEEP:
        return 0
    protected = builds[:KEEP]
    if current and current not in [p.name for p in protected]:
        print("Skipping retention for an older or unnumbered build.")
        return 0
    guards = {}
    for d in protected:
        p = archive_path(d)
        if (d / ".building").exists():
            raise ValueError(f"Build in progress: {d.name}")
        guards[p] = stamp(p)
        guards[d / "manifest.json"] = stamp(d / "manifest.json")
        valid(d)
    print("Keeping:", ", ".join(d.name for d in protected))
    total = 0
    plans = []
    for d in builds[KEEP:]:
        if (d / ".keep").exists() or (d / ".building").exists():
            print("Pinned:", d.name)
            continue
        try:
            before_manifest = stamp(d / "manifest.json")
            record = valid(d)
            selected = plan(d, record)
        except (OSError, ValueError, KeyError, TypeError, AttributeError, RuntimeError, zipfile.BadZipFile) as exc:
            print("Skipped", d.name, exc)
            continue
        size = sum(s[2] for _, s in selected)
        print("Removing" if apply else "Preview", d.name, len(selected), "files,", size, "bytes")
        plans.append((d, before_manifest, selected))
        total += size
    if ask and plans:
        print(f"Do usuniecia: {total / 2**30:.2f} GiB")
        apply = input("Wpisz USUN, aby zastosowac plan. Enter anuluje: ").strip() == "USUN"
        if not apply:
            print("Anulowano.")
            return 0
    if apply:
        for d, before_manifest, selected in plans:
            if candidates(qa)[:KEEP] != protected or any(stamp(p) != s for p, s in guards.items()):
                raise ValueError("Protected builds changed")
            if stamp(d / "manifest.json") != before_manifest:
                raise ValueError("Manifest changed")
            folders = set()
            for key, before in selected:
                path = safe_path(d, key)
                if (d / ".keep").exists() or (d / ".building").exists() or stamp(path) != before:
                    raise ValueError(f"Changed during cleanup: {path}")
                path.unlink()
                folders.update(parent for parent in path.parents if parent != d and parent.is_relative_to(d))
            for folder in sorted(folders, key=lambda p: len(p.parts), reverse=True):
                try:
                    if folder.resolve() == folder:
                        stamp(folder, True)
                        folder.rmdir()  # only if empty
                except OSError:
                    pass
    return total


def after_build(root, current=None):
    try:
        cleaned = clean(root, apply=True, current=current)
        if cleaned:
            print(f"Retention: freed {cleaned / 2**30:.2f} GiB")
    except (OSError, ValueError, KeyError, TypeError, AttributeError, RuntimeError, zipfile.BadZipFile) as exc:
        print("Retention stopped:", exc)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--ask", action="store_true", help="confirm the preview before removing files")
    mode.add_argument("--apply", action="store_true", help="delete verified old outputs")
    args = parser.parse_args()
    if ROOT / "game/qa/retention660.py" != Path(__file__).resolve() or not (ROOT / "game/build660.py").is_file():
        parser.error("Run the project copy in game/qa.")
    size = clean(apply=args.apply, ask=args.ask)
    print("Removed" if args.apply or args.ask else "Reclaimable", f"{size / 2**30:.2f} GiB")
