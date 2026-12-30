"""Verify independent review files against the actual captures of a district."""
import csv, json, sys
import building_policy as policy
from buildings import game, qa, digest, rows, unique, verify

def camera_overlap(frames):
    # This flags potential obstructions. An arcade or bridge may be a valid
    # camera location within the 2D plan and still need visual confirmation.
    rings=[]
    for key,ring,*rest in json.loads((game/'v660/parcels.json').read_bytes()):
        xs,zs=zip(*ring)
        rings.append((key,ring,min(xs),max(xs),min(zs),max(zs)))
    conflicts={}
    for name,row in frames.items():
        x,_,z=row['camera']
        for key,ring,x0,x1,z0,z1 in rings:
            if x<x0 or x>x1 or z<z0 or z>z1:continue
            if sum((b>z)!=(d>z) and x<(c-a)*(z-b)/(d-b)+a
                   for (a,b),(c,d) in zip(ring,ring[1:]+ring[:1]))%2:
                conflicts.setdefault(name,[]).append(key)
    return conflicts

def remaining(revisit, facades):
    primary = revisit[:90] + revisit[134:157] + revisit[445:465] + revisit[772:819] + facades[:85]
    seen = set(primary)
    verify(len(revisit) == len(set(revisit)) == 985, 'inventory order')
    verify(len(primary) == len(seen) == 265 and seen <= set(revisit), 'primary sectors')
    return [key for key in revisit if key not in seen]


def select(order, start, count):
    verify(order in ('revisit', 'facade_review', 'remaining'), 'capture order')
    verify(start >= 0 and count > 0, 'capture range')
    def load(name):
        return json.loads((game/'v660'/(name+'.json')).read_bytes())
    all_ids = load('revisit')
    ids = remaining(all_ids, load('facade_review')) if order == 'remaining' else load(order)
    selected = ids[start:start+count]
    verify(len(set(selected)) == count and set(selected) <= set(all_ids), 'missing, repeated or foreign IDs')
    return selected, 0 if order == 'remaining' else start


def check(label, start, count, parent, order="revisit"):
    folder = qa/label
    cert = json.loads((game/'docs/v660'/('evidence-'+parent+'.json')).read_bytes())
    sha = (folder/'pck.sha256').read_text('utf-8-sig').strip().lower()
    verify(sha == cert['pck'], 'different PCK')
    log = (folder/'engine.log').read_text('utf-8-sig')
    verify(not any(x in log for x in ('ERROR:', 'WARNING:', 'NO FLOOR',' FAIL')),label)
    ids, offset = select(order, start, count)
    frames = unique(rows(folder/f'view-{offset:04}.jsonl'))
    scores = {}
    files = {}
    names = {f'views/{i}-{a}' for i in ids for a in ('front','left','right','detail','control')}
    verify(set(frames)==names,'unexpected or missing frames')
    for key, frame in frames.items():
        path = folder/(key+'.jpg')
        verify(frame['renderer']=='forward_plus' and frame['fullscreen'] in (3,4)
               and frame['profile']==frame['quality']==2 and frame['size']==[1920,1080],key)
        b = path.read_bytes()
        verify(len(b)>10000 and b.startswith(b'\xff\xd8') and b.endswith(b'\xff\xd9'),path)
        files[path.name] = digest(path)
    from camera_clearance import audit
    overlaps=camera_overlap(frames)
    sources = {}
    for field in ('architecture','visual'):
        sheet = qa/(field+'-'+label+'.csv')
        scores[field]={}
        if not sheet.exists():continue
        with sheet.open(encoding='utf-8-sig',newline='') as f:
            items = unique(list(csv.DictReader(f)))
        verify(items.keys()<=set(ids),field)
        for key,row in items.items():
            verify(row.get('build',row.get('run'))==label,(field,key))
            evidence = row.get('renders',row['evidence']).replace('\\','/')
            verify(label+'/views/'+key+'-' in evidence,(field,key))
            if field=='architecture':
                policy.check_basis(key,row)
            value = int(row[field])
            verify(0<=value<=100,(field,key))
            scores[field][key]=value
        sources[field]=digest(sheet)
    combined=policy.qualified(ids,scores)
    result=dict(pck=sha, batch=label, order=order, start=start, count=count, scores=scores,
                both_scores_met=combined,thresholds={k:policy.limit(k) for k in ids},
                sheets=sources, captures=files, camera_overlaps=overlaps,
                camera_clearance=audit(frames), release='REJECTED' if cert.get('failed_test') else 'NOT VERIFIED')
    (game/'docs/v660'/('evidence-'+label+'.json')).write_text(json.dumps(result,indent=2)+'\n')
    print(label,len(files),{k:len(v) for k,v in scores.items()},len(combined))

if __name__=='__main__':
    check(sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),sys.argv[4],*sys.argv[5:])

