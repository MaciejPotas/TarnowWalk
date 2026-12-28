from pathlib import Path
import struct,hashlib,sys,shutil
root=Path(__file__).resolve().parent
def u(n):return struct.pack("<I",n)
def pad(b):return b+b'\0'*(-len(b)%4)
def block(b):return u(len(b))+b
def string(s):return u(4)+pad(block(s.encode()))
def read(f):return f.read(int.from_bytes(f.read(4),"little"))
def config(b):
 from io import BytesIO
 f=BytesIO(b)
 assert f.read(4)==b'ECFG'
 d={read(f):read(f) for i in range(int.from_bytes(f.read(4),'little'))}
 d[b'display/window/size/mode']=u(2)+u(3)
 d[b'application/config/version']=string("6.6.0-dev")
 d[b'application/config/name']=string("Tarnów Walk 3D 660")
 return b'ECFG'+u(len(d))+b''.join(block(k)+block(v) for k,v in d.items())
def build(base,out):
 assert base.resolve()!=out.resolve()
 out.mkdir(exist_ok=True,parents=True)
 src=base/'TarnowWalk.pck'
 assert hashlib.file_digest(src.open('rb'),'sha256').hexdigest()=='abad8c62e8bf043b5e4380d690ed390103695e7611cf52856eab38ce87a85de2'
 with src.open('rb') as f,(out/'TarnowWalk.pck.tmp').open('wb') as g:
  h=f.read(112)
  start,index=struct.unpack_from('<QQ',h,24)
  f.seek(index)
  items={}
  for i in range(int.from_bytes(f.read(4),'little')):
   name=read(f).rstrip(b'\0').decode()
   items[name]=struct.unpack('<QQ16sI',f.read(36))
  g.write(h)
  changes={p.relative_to(root).as_posix():p.read_bytes() for sub in ('k63','citylife','v660') for p in (root/sub).rglob('*') if p.is_file()}
  changes['override.cfg']=b'[application]\nconfig/version="6.6.0-dev"\n[display]\nwindow/size/mode=3\n'
  for name in sorted(items.keys()|changes.keys()):
   if name in changes:data=changes[name]
   else:
    off,n,md,flags=items[name]
    assert flags==0
    f.seek(start+off)
    data=f.read(n)
    if name=='project.binary':data=config(data)
   g.write(b'\0'*(-g.tell()%16))
   items[name]=(g.tell()-start,len(data),hashlib.md5(data).digest(),0)
   g.write(data)
  index=g.tell()
  g.write(u(len(items)))
  for name,row in sorted(items.items()):g.write(block(pad(name.encode()))+struct.pack('<QQ16sI',*row))
  g.seek(32)
  g.write(struct.pack('<Q',index))
 (out/'TarnowWalk.pck.tmp').replace(out/'TarnowWalk.pck')
 for name in ('TarnowWalk.exe','CREDITS.txt'):
  if not (out/name).exists():shutil.copy2(base/name,out/name)
 for name in ('licenses','music'):
  if name=='music' and not (base/name).is_dir():(out/name).mkdir(exist_ok=True)
  elif not (out/name).exists():shutil.copytree(base/name,out/name)
 print('Built',len(items),'resources',len(changes),'overrides')
if __name__=='__main__':build(*map(Path,sys.argv[1:]))
