from pathlib import Path
from hashlib import sha256
import json
import lzma

root = Path(__file__).resolve().parent
files = json.loads((root / 'manifest.json').read_bytes())['source']
terrain = 'v660/terrain.bin'
destination = root / 'game' / terrain
if not destination.exists():
    data = lzma.decompress((root / 'terrain.bin.xz').read_bytes())
    if sha256(data).hexdigest() != files[terrain]:
        raise SystemExit('Terrain archive checksum mismatch')
    with destination.open('xb') as handle:
        handle.write(data)
changed = [name for name, digest in files.items()
           if sha256((root / 'game' / name).read_bytes()).hexdigest() != digest]
if changed:
    raise SystemExit('Source files differ from this build: ' + ', '.join(changed))
print(f'Verified {len(files)} game assets')
