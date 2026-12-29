"""Retire redundant copies of the unchanged engine from completed QA working directories.
Keep every PCK, image, report and export, as well as a verified copy of the exact EXE.
"""
from pathlib import Path
import hashlib,time,re
qa=Path(__file__).resolve().parents[2]/'qa'
def digest(p):
 with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
original=qa.parent/'base'/'TarnowWalk.exe'
assert original.is_file()
h=digest(original)
gain=0
for folder in sorted(qa.iterdir()):
 if not re.fullmatch(r'(?:city|sky|rider|structures|check|axes)[A-Za-z0-9_]+',folder.name):continue
 if not folder.is_dir() or folder.resolve()!=folder or folder.is_symlink():continue
 if folder.stat().st_mtime>time.time()-1800:continue
 p=folder/'TarnowWalk.exe'
 if not p.is_file() or p.resolve()!=p or p.is_symlink():continue
 if p.stat().st_nlink!=1 or not (folder/'TarnowWalk.pck').is_file():continue
 if p.stat().st_size==original.stat().st_size and digest(p)==h:
  (folder/'engine.sha256').write_text(h+'  ../../base/TarnowWalk.exe')
  p.unlink()
  gain+=original.stat().st_size
print('Shared storage (bytes)',gain)
