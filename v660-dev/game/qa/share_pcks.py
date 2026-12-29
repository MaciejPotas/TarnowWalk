"""Only retire duplicated staging packs from closed check folders. Never edit capture packs."""
from pathlib import Path
import hashlib,re,time,collections
qa=Path(__file__).resolve().parents[2]/'qa'
groups=collections.defaultdict(list)
for d in qa.iterdir():
 if not re.fullmatch(r'(?:city|sky|rider|structures|check|axes)[A-Za-z0-9_]+',d.name):continue
 if not d.is_dir() or d.resolve()!=d or d.is_symlink():continue
 p=d/'TarnowWalk.pck'
 if not p.is_file() or p.resolve()!=p or p.is_symlink():continue
 if time.time()-max(d.stat().st_mtime,p.stat().st_mtime)<1800:continue
 groups[p.stat().st_size].append(p)
def digest(p):
 with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
gain=0
for size,items in groups.items():
 for p in items:
  if not p.parent.name.startswith('check'):continue
  if (p.parent/'captures').exists() or (p.parent/'parcels.jsonl').exists():continue
  copies=[q for q in items if not q.parent.name.startswith('check')]
  if not copies:continue
  st=p.stat()
  h=digest(p)
  for source in copies:
   if source.samefile(p) or st.st_nlink!=1:continue
   if h!=digest(source):continue
   if p.stat().st_ino!=st.st_ino or p.stat().st_size!=st.st_size or p.stat().st_mtime_ns!=st.st_mtime_ns:continue
   ref=p.parent/'shared.sha256'
   ref.write_text(h+'  ../'+source.parent.name+'/'+source.name)
   if not source.is_file() or source.stat().st_size!=size:raise RuntimeError('No verified copy')
   p.unlink()
   gain+=size
   print(p.parent.name,source.parent.name,h,gain,flush=True)
   break
print('Shared bytes',gain)
