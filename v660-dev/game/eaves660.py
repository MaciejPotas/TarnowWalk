"""Join the top of each surveyed street wall to its own edge, in metres."""
import gzip,json,math
from pathlib import Path
src=Path(__file__).parent
def align(details):
    keys={r[0] for r in details if r[6]=='horizon'}
    blocks={}
    with gzip.open(src.parent/'ref/TarnowWalk/geodata/horizon.json.gz') as f:
        for name,center,faces in json.load(f)['buildings']:
            key=name.split('-')[3] if name.startswith('ID-') else name
            if key not in keys:continue
            edges={}
            for kind,rings in faces:
                if kind!='Wall':continue
                ring=rings[0]
                pair=tuple(sorted((round(x,3),round(-z,3)) for x,z,h in ring[:2]))
                if pair[0]==pair[1]:continue
                # A higher roof on the other side of a courtyard has a different baseline.
                if max(abs(p[2]-center[2]) for p in ring[:2])>.25:continue
                ends=[]
                for x,z in pair:
                    end=max((h-center[2] for u,v,h in ring if math.hypot(u-x,v+z)<.031),default=0.)
                    ends.append(end)
                if min(ends)>1.85:edges[pair]=round(min(ends),3)
            blocks[key]=edges
    for row in details:
        if row[0] not in blocks:continue
        p=row[1]
        edges=blocks[row[0]]
        values=[]
        for i,b in enumerate(p):
            pair=tuple(sorted(tuple(round(v,3) for v in q) for q in (p[i-1],b)))
            values.append(edges.get(pair,row[3]))
        if len(row)>8:del row[8:]
        if any(abs(h-row[3])>=1.2 for h in values):row.append(values)
    return details
if __name__=='__main__':
    path=src/'v660/blocks.json'
    rows=align(json.loads(path.read_bytes()))
    path.write_text(json.dumps(rows,ensure_ascii=False,separators=(',',':')),encoding='utf-8')
    for row in rows:
        if len(row)>8:print(row[0],row[3],min(row[8]),max(row[8]))
