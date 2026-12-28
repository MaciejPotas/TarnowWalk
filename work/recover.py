"""Recreate the exact WIP62w Photo01 game data from the delivered WIP63 pack."""
from pathlib import Path
from compose_pck import HEADER,copy_bytes
import sys,hashlib
def recover(src,dest):
 root=Path(__file__).parent
 header=(root/'old.header').read_bytes()
 end=HEADER.unpack_from(header)[-1]
 with src.open('rb') as f,dest.open('xb') as g:
  f.seek(len(header))
  g.write(header)
  copy_bytes(f,g,end-len(header))
  g.write((root/'old.index').read_bytes())
 if hashlib.sha256(dest.read_bytes()).hexdigest()!='7b8563c0eb741ed2bfe3d202faaae79166a33752e17026f1852f7813c9c55d29':
  dest.unlink()
  raise ValueError('Unexpected base data')
if __name__=='__main__':recover(*map(Path,sys.argv[1:]))
