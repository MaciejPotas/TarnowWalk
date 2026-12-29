"""Cross-section ledger for the decorative elevations.

Compare each planned window head and continuous cornice to a measured wall
at its exact local station. An edge without matching triangles is unknown.
Data from the live --eaves probe takes priority over legacy facet captures.
"""
from pathlib import Path
import math, json, csv, argparse, collections, time
from evidence import base,sha,write

def edges(tris):
    # Small XZ index for narrow queries against large grouped meshes.
    cells=collections.defaultdict(list)
    indexed=[]
    for name,points in tris:
        xyz=[(complex(x,z),y) for x,z,y in points]
        px=[p.real for p,h in xyz]
        pz=[p.imag for p,h in xyz]
        for x in range(math.floor(min(px)/16),math.floor(max(px)/16)+1):
            for z in range(math.floor(min(pz)/16),math.floor(max(pz)/16)+1):
                cells[x,z].append(len(indexed))
        indexed.append((name,xyz))
    def query(a,b):
        seen=set()
        axis=(b-a)/abs(b-a)
        result=[]
        for x in range(math.floor((min(a.real,b.real)-.16)/16),math.floor((max(a.real,b.real)+.16)/16)+1):
            for z in range(math.floor((min(a.imag,b.imag)-.16)/16),math.floor((max(a.imag,b.imag)+.16)/16)+1):
                for i in cells[x,z]:
                    if i in seen:continue
                    seen.add(i)
                    name,points=indexed[i]
                    local=[((p-a)/axis,h) for p,h in points]
                    if any(abs(q.imag)>.064 for q,h in local):continue
                    left=min(q.real for q,h in local)
                    right=max(q.real for q,h in local)
                    if left>=abs(b-a)-.004 or right<=.004 or right-left<.01:continue
                    result.append((name,[(q.real,h)for q,h in local]))
        return result
    return query

def structural_data(file):
    for line in file.open(encoding='utf-8-sig'):
        doc=json.loads(line)
        if isinstance(doc,list):
            name,mat,faces=doc
        else:
            name,mat=doc['mesh'].split('/Tarnow/')[-1],doc['mat']
            faces=([tuple((tr[i],tr[i+2],tr[i+1])) for i in (0,3,6)]for tr in doc['triangles'])
        if mat.startswith(('far render','render #','damaged ochre')) or mat in ('wall','Masonry backing','render W14 wall') or name.endswith('/Envelope') or name.startswith(('Krakowska/wall650_',)):
            for points in faces:yield name,points

def slices(faces,x):
    ys=[]
    for name,coords in faces:
        levels=[]
        for (u,y),(v,h) in zip(coords,coords[1:]+coords[:1]):
            if min(u,v)<=x<max(u,v):
                levels.append(y+(x-u)/(v-u)*(h-y))
        if levels:ys.append((max(levels),min(levels),name))
    return max(ys,default=(None,None,None))

def sample(tris,start,end):
    n=max(1,math.ceil((end-start)/.035))
    return [slices(tris,start+(i+.5)*(end-start)/n)[0]for i in range(n)]

def ledgers(opts,root):
    if opts.capture:
        yield from map(json.loads,(opts.capture/'eave-datums.jsonl').read_bytes().splitlines())
        return
    from post_clearance import terrain
    floor=terrain(root)
    def rounded(x):return math.copysign(math.floor(abs(x)+.5),x)
    for name in ['facets','elevations']:
        for idx,r in enumerate(json.loads((root/'v660'/(name+'.json')).read_bytes())):
            y=floor(rounded(.5*(r[1]+r[3])),rounded(.5*(r[2]+r[4])))
            yield dict(file=name,idx=idx,row=r,floor=y)

def run(opts):
    root=base/'campaigns'/opts.frozen/'src'
    if not (root/'v660').is_dir():raise ValueError('Unknown campaign')
    if opts.capture:
        manifest=json.loads((opts.capture/'manifest.json').read_bytes())
        assert (opts.capture/'walls-all.jsonl').is_file()
        assert 'PROFILE DONE' in (opts.capture/'engine.log').read_text(encoding='utf-8',errors='replace')
        if not opts.overlay:
            for k,v in manifest['files'].items():assert sha(root/k)==v,k
    stream=opts.legacy or opts.capture/'walls-all.jsonl'
    query=edges(structural_data(stream))
    uid=str(time.time_ns())
    out=base/'eaves'/opts.frozen/uid
    out.mkdir(parents=True)
    stats=collections.Counter()
    records=[]
    tall=[]
    replaced={r[0][0]for r in json.loads((root/'v660'/'rebase.json').read_bytes())}
    for doc in ledgers(opts,root):
        row=doc['row']
        name,idx=doc['file'],doc['idx']
        k,ax,az,bx,bz,nx,nz,grade,high,style=row
        floor=doc['floor']
        a=complex(ax,az);b=complex(bx,bz);L=abs(b-a)
        reason=''
        if k in replaced or k in ['1291','12D7','12D5','CEA3','E1CB','E1CA','D658']:reason='replacement'
        if k=='E09D' and (nx>.7 or nz<-.91) or k=='E09E' and nx>.95 or k=='DC91' and (nz<-.91 or nx>.98 and ax>272) or k=='DABC' and nz<-.94:reason='school'
        if k=='0F7E' and ax in [-5.6,.21,4.62,22.75]or k=='0F78' and abs(ax+28.6)<.00001:reason='bespoke'
        if high-floor<2.32 or abs(floor-grade)>3:reason='grade'
        if reason:
            stats[reason]+=1
            continue
        tris=query(a,b)
        trace=sample(tris,0.,L)
        available=[t for t in trace if t is not None]
        coverage=len(available)/len(trace)
        state='covered'
        if coverage<.995:state='unknown'
        elif min(available)<high-.025:state='cornice'
        changes=[]
        for x in sorted(set(round(q,4)for n,pts in tris for q,y in pts if .015<q<L-.015)):
            y1=slices(tris,x-.004)[0]
            y2=slices(tris,x+.004)[0]
            if y1!=None and y2!=None and abs(y2-y1)>.38:changes.append((x,round(y1,3),round(y2,3)))
        height=high-floor
        levels=max(1,min(6,math.floor(height/(3.22 if style=='house' else 3.64)+.5)))
        if style=='estate':levels=math.floor(height/3.03+.5)
        if k=='DECB' and height>14.:levels=5
        if k=='E0D9':levels=2
        if not levels:stats['no_levels']+=1;continue
        bays=max(1,math.floor(L/(3.65 if style=='service' else 2.98 if style=='house' else 2.945 if style=='estate' else 3.39)+.5))
        if k=='DECB' and L>33:bays=11
        step=height/levels
        low=style in ['yard','service']
        h=min(1.882,step*(.39 if low else .555))
        head=floor+step*(levels-1+(.64 if low else .499))+h*.5
        w=1.727 if style=='estate' else min(L/bays*.672,1.941 if style=='service' else 1.322)
        for j in range(bays):
            mid=(j+.5)*L/bays
            caps=sample(tris,mid-w*.5,mid+w*.5)
            if None in caps:continue
            if min(caps)<head-.01:
                tall.append([k,name,idx,j,round(mid,3),round(w,3),round(head,3),round(min(caps),3),round(head-min(caps),3)])
                if state!='unknown':state='aperture'
        stats[state]+=1
        records.append([k,name,idx,round(L,3),round(floor,4),high,round(min(available),4) if available else '',round(coverage,5),state,json.dumps(changes),';'.join(sorted(set(n for n,v in tris)))])
    for file,header,rows in [
        ('edges.csv','parcel,source,row,span_m,grade_m,high_m,min_cap_m,coverage,state,steps,nodes',records),
        ('panes.csv','parcel,source,row,bay,u,width,head,min_cap,over_top',tall)]:
        with (out/file).open('w',encoding='utf-8',newline='')as f:
            w=csv.writer(f);w.writerow(header.split(','));w.writerows(rows)
    write(out/'result.json',dict(script=sha(Path(__file__)),capture=str(stream),source_sha256=sha(stream),legacy=bool(opts.legacy),
        survey=stats,top_window_candidates=len(tall),campaign=opts.frozen,overlay=opts.overlay))
    print(out,dict(stats),len(tall))
if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('--frozen',required=True)
    g=p.add_mutually_exclusive_group(required=True)
    g.add_argument('--legacy',type=Path)
    g.add_argument('--capture',type=Path)
    p.add_argument('--overlay',action='store_true')
    run(p.parse_args())
