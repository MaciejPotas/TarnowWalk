"""Store a lossless, local delta of a generated Windows PCK against the pinned base.

Example: python -B qa/pack_delta.py save AM
         python -B qa/pack_delta.py verify AM
         python -B qa/pack_delta.py restore AM

Uses the sibling base/TarnowWalk.pck. Restore only creates a new file.
Never replaces the active release, and never modifies or removes an input.
"""
from pathlib import Path
import hashlib, json, struct, sys, zlib, re, shutil

PROJECT=Path(__file__).resolve().parents[2]
BASE=PROJECT/'base'/'TarnowWalk.pck'
RUN=PROJECT/'run'/'TarnowWalk.pck'
EXPECTED='abad8c62e8bf043b5e4380d690ed390103695e7611cf52856eab38ce87a85de2'
MAGIC=b'TW660DELTA1\0'


def digest(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream,'sha256').hexdigest()


def index(path):
    with path.open('rb') as fp:
        start,table=struct.unpack_from('<QQ',fp.read(112),24)
        fp.seek(table)
        def number():
            return int.from_bytes(fp.read(4),'little')
        entries={}
        for _ in range(number()):
            name=fp.read(number()).rstrip(b'\0')
            pos,length=struct.unpack('<QQ',fp.read(16))
            fp.read(20)
            entries[name]=(start+pos,length)
        return entries


def archive(tag):
    if re.fullmatch('[A-Z]+[0-9]*',tag) is None:
        raise ValueError('invalid revision')
    if digest(BASE)!=EXPECTED:
        raise ValueError('incorrect game base')
    return PROJECT/'qa'/('export-'+tag+'.twd')


def save(tag):
    out=archive(tag)
    expected=(PROJECT/'qa'/('probe'+tag)/'pck.sha256').read_text('utf-8-sig').strip().lower()
    if digest(RUN)!=expected:
        raise ValueError('release does not match the live probe')
    chunks=[]
    extra=bytearray()
    last=0
    known=index(BASE)
    with BASE.open('rb') as original, RUN.open('rb') as active:
        # Keep all padding and both ends of the file verbatim. Compare actual
        # bytes rather than relying on a resource name or a directory checksum.
        for key,(pos,size) in sorted(index(RUN).items(),key=lambda pair:pair[1]):
            if key not in known or known[key][1]!=size or size<256:continue
            offset=known[key][0]
            original.seek(offset)
            active.seek(pos)
            if original.read(size)!=active.read(size):continue
            active.seek(last)
            prefix=active.read(pos-last)
            extra.extend(prefix)
            chunks.append([len(prefix),offset,size])
            last=pos+size
        active.seek(last)
        extra.extend(active.read())
    header=json.dumps(dict(base=EXPECTED,pck=expected,size=RUN.stat().st_size,
                           tag=tag,extra=len(extra),chunks=chunks),separators=(',',':')).encode()
    with out.open('xb') as f:
        f.write(MAGIC)
        f.write(struct.pack('<I',len(header)))
        f.write(header)
        f.write(zlib.compress(extra,6))
    print(out,out.stat().st_size)
    stream(tag)


def stream(tag,sink=None):
    with archive(tag).open('rb') as fp:
        if fp.read(len(MAGIC))!=MAGIC:raise ValueError('invalid signature')
        size=struct.unpack('<I',fp.read(4))[0]
        if size>2_000_000:raise ValueError('invalid header length')
        meta=json.loads(fp.read(size))
        expected=(PROJECT/'qa'/('probe'+tag)/'pck.sha256').read_text('utf-8-sig').strip().lower()
        if (meta['base'],meta['tag'],meta['pck'])!=(EXPECTED,tag,expected):
            raise ValueError('mismatched archives')
        extra=zlib.decompress(fp.read())
    if len(extra)!=meta['extra']:raise ValueError('wrong data length')
    computed=hashlib.sha256()
    def emit(chunk):
        computed.update(chunk)
        if sink:sink.write(chunk)
    at=0
    total=0
    with BASE.open('rb') as src:
        for length,offset,count in meta['chunks']:
            if min(length,offset,count)<0 or offset+count>BASE.stat().st_size:
                raise ValueError('invalid range')
            emit(extra[at:at+length])
            at+=length
            src.seek(offset)
            emit(src.read(count))
            total+=count
        emit(extra[at:])
    if total+len(extra)!=meta['size'] or computed.hexdigest()!=expected:
        raise ValueError('reconstructed bytes differ')
    print(tag,computed.hexdigest(),meta['size'])
    return meta['size']


def restore(tag):
    required=stream(tag)
    target=PROJECT/'qa'/('restored-'+tag+'.pck')
    if shutil.disk_usage(target.parent).free<required+16_000_000:
        raise OSError('insufficient space to restore')
    with target.open('xb') as fp:
        stream(tag,fp)
    print(target,digest(target))


if __name__=='__main__':
    method,tag=sys.argv[1:]
    {'save':save,'verify':stream,'restore':restore}[method](tag)

