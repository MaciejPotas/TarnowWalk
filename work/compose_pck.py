"""Install a visual-only overlay on an unencrypted Godot 4.7.2 game pack.

The existing file payload, real city meshes, collision resources, player, starts
and game features are retained byte-for-byte. The changed resource allowlist is
specific to the photo profile. No encrypted formats or protected inputs are handled.
"""
import argparse
from dataclasses import dataclass
from hashlib import md5
from pathlib import Path
import struct

HEADER = struct.Struct("<4sIIIIIQQ")
DIRECTORY_ENTRY = struct.Struct("<QQ16sI")
U32 = struct.Struct("<I")
U64 = struct.Struct("<Q")
PARENT = "citylife/photo/"
CHANGED = {"citylife/atmosphere.gdc", "citylife/interior.gdshader"}
VERSION = b'[application]\nconfig/version="6.5.3-WIP62w-Photo01"\n'

@dataclass
class Entry:
    offset: int
    size: int
    checksum: bytes
    flags: int

def read_index(path):
    with path.open("rb") as f:
        header = f.read(HEADER.size)
        magic, version, major, minor, patch, flags, base_offset, dir_offset = HEADER.unpack(header)
        if (magic, version, major, minor, patch, flags) != (b"GDPC",4,4,7,2,2):
            raise ValueError(f"{path}: expected an unencrypted standalone Godot 4.7.2 pack")
        if not HEADER.size <= base_offset <= dir_offset < path.stat().st_size:
            raise ValueError(f"{path}: invalid offsets")
        f.seek(dir_offset)
        count = U32.unpack(f.read(4))[0]
        if count > 100_000:
            raise ValueError("Unexpected directory length")
        items = {}
        for _ in range(count):
            length = U32.unpack(f.read(4))[0]
            if not 0 < length < 4096:
                raise ValueError("Unexpected resource path length")
            name = f.read(length).rstrip(b"\0").decode()
            entry = Entry(*DIRECTORY_ENTRY.unpack(f.read(DIRECTORY_ENTRY.size)))
            if name in items or entry.flags != 0 or entry.offset + entry.size > dir_offset-base_offset:
                raise ValueError(f"Unexpected entry {name}")
            items[name] = entry
    return base_offset, dir_offset, items

def read_resource(f, base, entry):
    f.seek(base+entry.offset)
    data = f.read(entry.size)
    if len(data) != entry.size:
        raise ValueError("Unexpected EOF")
    return data

def copy_bytes(src, dst, size):
    while size > 0:
        data = src.read(min(size,8*1024*1024))
        if not data:
            raise ValueError("Unexpected EOF")
        dst.write(data)
        size -= len(data)

def write_resource(f, base, data):
    f.write(b"\0"*((-f.tell())%16))
    entry = Entry(f.tell()-base,len(data),md5(data,usedforsecurity=False).digest(),0)
    f.write(data)
    return entry

def visual_entries(profile):
    image_names = {Path(name).name.removesuffix(".import") for name in profile if name.startswith(PARENT)}
    selected = {
        name for name in profile if name.startswith(PARENT) or name in CHANGED
        or (name.startswith(".godot/imported/") and any(
            Path(name).name.startswith(image+"-") for image in image_names if image.endswith(".png")
        ))
    }
    if not CHANGED.issubset(selected) or not any(name.endswith(".ctex") for name in selected):
        raise ValueError("Incomplete visual export")
    return selected

def write_index(dst, items):
    directory_at = dst.tell()
    dst.write(U32.pack(len(items)))
    for name, entry in sorted(items.items()):
        name = name.encode()
        name += b"\0"*((-len(name))%4)
        dst.write(U32.pack(len(name)))
        dst.write(name)
        dst.write(DIRECTORY_ENTRY.pack(entry.offset,entry.size,entry.checksum,entry.flags))
    dst.seek(32)
    dst.write(U64.pack(directory_at))

def slim(profile_pck, output):
    profile_offset, _, entries = read_index(profile_pck)
    selected = visual_entries(entries)
    base_offset = 112
    with profile_pck.open("rb") as src, output.open("xb") as dst:
        dst.write(HEADER.pack(b"GDPC",4,4,7,2,2,base_offset,0))
        dst.write(b"\0"*(base_offset-HEADER.size))
        packed = {
            name: write_resource(dst,base_offset,read_resource(src,profile_offset,entries[name]))
            for name in sorted(selected)
        }
        write_index(dst,packed)
    assert read_index(output)[2] == packed
    print(f"Compact appearance overlay with {len(packed)} resources")

def patch(base_pck, profile_pck, output):
    base_offset, dir_offset, original = read_index(base_pck)
    profile_offset, _, profile = read_index(profile_pck)
    selected = visual_entries(profile)
    if len(selected.intersection(original) - CHANGED) > 0:
        raise ValueError("Visual package overlaps a non-visual resource")
    result = original.copy()
    with base_pck.open("rb") as src, profile_pck.open("rb") as graphics, output.open("xb") as dst:
        copy_bytes(src,dst,dir_offset)
        for name in sorted(selected):
            result[name] = write_resource(dst,base_offset,read_resource(graphics,profile_offset,profile[name]))
        result["override.cfg"] = write_resource(dst,base_offset,VERSION)
        write_index(dst,result)
    _,_,verified = read_index(output)
    if verified != result:
        raise ValueError("Final index verification failed")
    preserved = original.keys() - selected - {"override.cfg"}
    # These index records still point into the byte-for-byte copied original data.
    assert all(original[name] == verified[name] for name in preserved)
    print(f"Preserved {len(preserved)} original resources, wrote {len(selected)+1} changes")

if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    sub = cli.add_subparsers(dest="action",required=True)
    pack = sub.add_parser("patch", help="Merge exported visuals into WIP62w")
    pack.add_argument("base",type=Path)
    pack.add_argument("visual",type=Path)
    pack.add_argument("output",type=Path)
    extract = sub.add_parser("slim",help="Save only the exported visual resources")
    extract.add_argument("visual",type=Path)
    extract.add_argument("output",type=Path)
    opt = cli.parse_args()
    if opt.action == "patch":
        patch(opt.base,opt.visual,opt.output)
    else:
        slim(opt.visual,opt.output)
