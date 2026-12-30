"""Audit a freshly unpacked 6.6.0-dev export with Python 3.11+."""
from pathlib import Path
import argparse
import hashlib
import io
import json
import struct
import zipfile


def require(condition, reason):
    if not condition:
        raise ValueError(reason)


def sha(path):
    with path.open("rb") as file:
        return hashlib.file_digest(file, "sha256").hexdigest()


def read(file, size):
    data = file.read(size)
    require(len(data) == size, "truncated pack or binary")
    return data


def number(file):
    return int.from_bytes(read(file, 4), "little")


def check_exe(path):
    with path.open("rb") as file:
        require(read(file, 2) == b"MZ", "missing MZ signature")
        file.seek(60)
        file.seek(number(file))
        require(read(file, 6) == b"PE\0\0\x64\x86", "expected AMD64 PE")
        read(file, 18)
        require(read(file, 2) == b"\x0b\x02", "expected PE32+")


def check_config(data):
    file = io.BytesIO(data)
    require(read(file, 4) == b"ECFG", "project.binary signature")
    fields = {}
    for _ in range(number(file)):
        key = read(file, number(file))
        fields[key] = read(file, number(file))
    require(fields[b"display/window/size/mode"] == struct.pack("<II", 2, 3), "window mode")
    require(fields[b"application/config/version"] == struct.pack("<II", 4, 9) + b"6.6.0-dev\0\0\0", "version")


def audit_pack(path, sources):
    size = path.stat().st_size
    with path.open("rb") as index, path.open("rb") as data:
        header = struct.unpack("<4s5IQQ", read(index, 40))
        require(header[:7] == (b"GDPC", 4, 4, 7, 2, 2, 112), "unexpected header")
        start, directory = header[-2:]
        require(start < directory < size, "directory out of bounds")
        index.seek(directory)
        count = number(index)
        previous = start
        seen = set()
        for _ in range(count):
            length = number(index)
            require(0 < length <= 4096 and length % 4 == 0, "bad directory name length")
            name = read(index, length).rstrip(b"\0").decode("utf-8")
            require(name and name not in seen and "\0" not in name, "bad or duplicate name " + name)
            seen.add(name)
            offset, length, digest, flags = struct.unpack("<QQ16sI", read(index, 36))
            pos = start + offset
            require(flags == 0 and pos % 16 == 0 and previous <= pos <= pos + length <= directory, "invalid extent " + name)
            data.seek(pos)
            content = read(data, length)
            require(hashlib.md5(content).digest() == digest, "MD5 mismatch " + name)
            if name in sources:
                require(hashlib.sha256(content).hexdigest() == sources[name], "source mismatch " + name)
            elif name == "project.binary":
                check_config(content)
            elif name == "override.cfg":
                require(content == b'[application]\nconfig/version="6.6.0-dev"\n[display]\nwindow/size/mode=3\n', "override.cfg")
            previous = pos + length
        require(index.tell() == size and previous == directory, "unexpected trailing data")
        missing = (sources.keys() | {"project.binary", "override.cfg"}) - seen
        require(not missing, f"missing entries {missing}")
    return count


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for arg in ("game", "unpacked", "manifest"):
        parser.add_argument(arg, type=Path)
    parser.add_argument("--archive", type=Path, help="Defaults to package660.py output next to manifest if present")
    args = parser.parse_args()
    manifest = json.loads(args.manifest.read_bytes())
    source = {p.relative_to(args.game).as_posix(): sha(p) for sub in ("citylife", "k63", "v660")
              for p in (args.game / sub).rglob("*") if p.is_file()}
    require(source and source == manifest["source"], "snapshot does not match manifest")
    expected = manifest["files"]
    require(not any(k.startswith("music/") for k in expected), "music files in payload")
    for name, digest in expected.items():
        require(sha(args.unpacked / name) == digest, "payload differs " + name)
    archive = args.archive or (args.manifest.parent / "TarnowWalk-6.6.0-dev-Windows-x64.zip")
    if args.archive or archive.exists():
        require(sha(archive) == manifest["archive"], "archive SHA-256")
        with zipfile.ZipFile(archive) as z:
            require(sorted(z.namelist()) == sorted([*expected, "music/"]), "archive file list")
            for name, digest in expected.items():
                with z.open(name) as item:
                    require(hashlib.file_digest(item, "sha256").hexdigest() == digest, "archive payload " + name)
            print("ZIP SHA-256, CRC and file set OK", manifest["archive"])
    check_exe(args.unpacked / "TarnowWalk.exe")
    count = audit_pack(args.unpacked / "TarnowWalk.pck", source)
    print(manifest["revision"], "PE32+ x64 OK, payload SHA-256", len(expected), "PCK MD5", count,
          "source SHA-256", len(source), "config OK", expected["TarnowWalk.pck"])


if __name__ == "__main__":
    main()
