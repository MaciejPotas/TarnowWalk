"""Fit decorative fields to surveyed wall intervals, keeping surveyed meshes intact.

Read only the measured W overlay. Isolate proposals from production and record
source -> generated IDs, including narrow, recessed and low-walled segments.
"""
from pathlib import Path
import math, json, csv, argparse, collections, time,shutil
from evidence import base,sha,write
from measure_caps import edges,structural_data,slices
from post_clearance import terrain

def grade(height,p):
    return height(*(math.copysign(math.floor(abs(x)+.5),x) for x in (p.real,p.imag)))

def minimum(triangles,u,v):
    # For piecewise linear triangulated envelopes, the lower one-sided
    # limits at boundaries of projected triangles are sufficient.
    xs=sorted(set([u,v]+[s for name,points in triangles for s,y in points if u<s<v]))
    testpts=[]
    for a,b in zip(xs,xs[1:]):
        if b-a<.0005:continue
        eps=min(.0007,(b-a)*.15)
        testpts.extend([a+eps,b-eps,(a+b)*.5])
    return min((slices(triangles,s)[0] for s in testpts if slices(triangles,s)[0]!=None),default=None)

def sample(t,u,v):
    n=max(1,math.ceil((v-u)/.039))
    return [(u+(v-u)*(i+.5)/n,slices(t,u+(v-u)*(i+.5)/n)[0])for i in range(n)]

def gen(root,stream,ledger,foundation,out):
    inputs={k:sha(root/'v660'/(k+'.json'))for k in ('facets','elevations','motion_join','extended')}
    assert sha(stream)==json.loads((ledger/'result.json').read_bytes())['source_sha256']
    support=json.loads(foundation.read_bytes())
    assert sha(stream)==support['stream']
    query=edges(structural_data(stream))
    reference={(r['source'],int(r['row'])):r for r in csv.DictReader((ledger/'edges.csv').open(encoding='utf-8-sig'))}
    tweaks=[]
    ground=terrain(root)
    compact=[]
    for source in ['facets','elevations']:
        rows=json.loads((root/'v660'/(source+'.json')).read_bytes())
        updated=[]
        for i,row in enumerate(rows):
            rec=reference.get((source,i))
            k,ax,az,bx,bz,nx,nz,grade_at,high,style=row
            if (not rec or rec['state'] in ('covered','unknown') or float(rec['min_cap_m'])>=high-.09
                or k in ('DF7D','DECB','DE02','D7C9','osm-213811649','DD43')):
                updated.append(row);continue
            a,b=complex(ax,az),complex(bx,bz)
            L=abs(b-a)
            axis=(b-a)/L
            triangles=query(a,b)
            changes=[0.]
            # At a genuine discontinuity let the lower wing keep its
            # own regular spacing. Never lengthen an opening into a gap.
            for x,y,z in json.loads(rec['steps']):
                if x-changes[-1]>.95 and x<L-.95 and abs(y-z)>.67 and high-float(rec["min_cap_m"])>1.2:
                    changes.append(x)
            changes.append(L)
            # Do not let a single short, steep gable determine all floors.
            if k=='DF17' and i==720:changes=[0.,.5*L,L]
            if k=='E162' and i==45:changes=[0.,L]
            if k=='D67B' and i==185:changes=[0.,.351,L]
            if k=='DA60' and i==226:changes=[0.,5.11,8.0355,L]
            if k=='DA60' and i==227:changes=[0.,2.4191,4.87,L]
            if k=='E0D9' and i==224:changes=[0.,2.551,L]
            if style=='estate' and min(b-a for a,b in zip(changes,changes[1:]))<1.6:changes=[0.,L]
            group=[]
            for l,r in zip(changes,changes[1:]):
                p,q=a+axis*l,a+axis*r
                bottom=grade(ground,(p+q)*.5)
                measured=minimum(triangles,l+.003,r-.003)
                if measured is None:raise ValueError((k,i,l,r))
                cap=round(min(high,measured-.021),4)
                row2=[k,round(p.real,5),round(p.imag,5),round(q.real,5),round(q.imag,5),nx,nz,round(bottom,4),cap,style]
                if r-l<.93 or cap-bottom<2.323:
                    # Use a compact grilled ventilation recess on real short
                    # service or basement spans instead of a full storey.
                    if r-l>.99 and cap-bottom>1.015:
                        compact.append(row2+[k in ("D74F","DCFF")])
                        state='vent'
                    else:state='solid'
                    group.append([state,l,r,cap,bottom,None])
                    continue
                group.append(['fit',l,r,cap,bottom,len(updated)])
                updated.append(row2)
            tweaks.append([k,source,i,high,float(rec['grade_m']),group])
        (out/(source+'.json')).write_text(json.dumps(updated,separators=(',',':')),encoding='utf-8')
    data=dict(source=sha(stream),inputs=inputs,plinths=support['rows'],vents=compact)
    write(out/'motion_backing.json',data)
    write(out/'transform.json',dict(inputs=inputs,tweaks=tweaks,script=sha(Path(__file__))))
    print(out,'rows',len(tweaks),'buildings',len({r[0]for r in tweaks}),'segments',collections.Counter(z[0]for r in tweaks for z in r[-1]))
    for r in tweaks:
        if any(z[0]!='fit' for z in r[-1]):print(r)

def stage(root,uid):
    if not uid.isdecimal():raise ValueError(uid)
    src=base/'eaves'/'proposals'/uid
    overlay=root/'v660'
    stock=json.loads((src/'transform.json').read_bytes())
    for name,val in stock['inputs'].items():
        if sha(overlay/(name+'.json'))!=val:raise ValueError('Surveyed source no longer current: '+name)
    for name in ['facets.json','elevations.json','motion_backing.json']:
        shutil.copy2(src/name,overlay/name)
    # Retain exactly one facade owner. Infill.build has already tessellated
    # every full repairs.json shell. E157 has a single bespoke north wall.
    claimed={p[0][0]for p in json.loads((overlay/'repairs.json').read_bytes())}
    def shared(row):
        return row[0] in claimed or row[0]=='E157' and row[6]<-.97
    for name in ['facets.json','elevations.json']:
        data=json.loads((overlay/name).read_bytes())
        (overlay/name).write_text(json.dumps([r for r in data if not shared(r)],separators=(',',':')),encoding='utf-8')
    data=json.loads((overlay/'motion_backing.json').read_bytes())
    data['vents']=[r for r in data['vents'] if not shared(r)]
    write(overlay/'motion_backing.json',data)
    shutil.copy2(Path(__file__).with_name('motion_backing.gd'),overlay/'motion_backing.gd')
    gd=overlay/'motion_foundations.gd'
    text=gd.read_text(encoding='utf-8')
    hook='ashlar.set_shader_parameter("powder",d.a.detail.fields.powder)'
    assert text.count(hook)==1
    gd.write_text(text.replace(hook,hook+'\n\tpreload("res://v660/motion_backing.gd").build(d,ashlar)'),encoding='utf-8')
    from fit_openings import fit
    additional=fit(root,'1798509367851341100')
    shutil.copy2(Path(__file__).with_name('motion_lyceum.gd'),overlay/'motion_lyceum.gd')
    gd.write_text(gd.read_text(encoding="utf-8").replace(hook,hook+'\n\tpreload("res://v660/motion_lyceum.gd").new().restore(d,ashlar)'),encoding="utf-8")
    additional.append("v660/motion_lyceum.gd")
    return additional+['v660/'+k for k in ('facets.json','elevations.json','motion_backing.json','motion_backing.gd','motion_foundations.gd')]

if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('--frozen',required=True)
    p.add_argument('capture')
    p.add_argument('ledger')
    p.add_argument('support')
    args=p.parse_args()
    root=base/'campaigns'/args.frozen/'src'
    run=base/'clearance'/args.capture
    manifest=json.loads((run/'manifest.json').read_bytes())
    for name,val in manifest['files'].items():assert val==sha(root/name),name
    out=base/'eaves'/'proposals'/str(time.time_ns())
    out.mkdir(parents=True)
    gen(root,run/'walls-all.jsonl',base/'eaves'/args.frozen/args.ledger,base/'eaves'/args.frozen/args.support/'proposal.json',out)
