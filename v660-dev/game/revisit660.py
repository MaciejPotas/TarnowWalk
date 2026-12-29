"""Queue every changed envelope, rejected camera and its evidence. Keep the original camera order."""
import csv,json,sys
from pathlib import Path
src=Path(__file__).parent
audit=src.parent/'ref/audit'
data=src/'v660'
news={row[0][0] for row in json.loads((data/'infill.json').read_bytes())}
low={}
for r in csv.DictReader((audit/'center_probe_v2.csv').open(encoding='utf-8-sig')):
 if int(r['flat']):low[r['id']]=low.get(r['id'],0)+1
for r in csv.DictReader((audit/'camera_queue_v2.csv').open(encoding='utf-8-sig')):
 if int(r['low_contrast']):low[r['id']]=low.get(r['id'],0)+int(r['low_contrast'])
views=json.loads((data/'views.json').read_bytes())
important=[v[0] for v in views[:45]]
keys=sorted(set(important)|news|set(low),key=lambda k:(k not in important,-low.get(k,0),k not in news,k))
if len(sys.argv)>1:keys=list(sys.argv[1:])
assert set(keys)<={r[0] for r in views}
(data/'revisit.json').write_text(json.dumps(keys))
print(len(keys),keys[:10])
