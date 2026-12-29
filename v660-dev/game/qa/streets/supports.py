"""Register facade rectangles against visual meshes and actual MultiMesh submissions."""
import math,json,csv,collections,argparse,time,itertools
from pathlib import Path
from measure_caps import edges,structural_data
from evidence import base,sha,write

def boxes(file):
    for line in file.open(encoding='utf-8-sig'):
        x,y,z,ux,uy,uz,vx,vy,vz,wx,wy,wz,mat,colour=json.loads(line)
        if max(abs(uy),abs(vx),abs(vz),abs(wy))>.001:continue
        axis=complex(ux,uz)
        width=abs(axis)
        depth=abs(complex(wx,wz))
        typ=None
        if mat=="8f867d" and abs(depth-.097)<.001:typ="extensions"
        if mat=="" and abs(depth-.240)<.001:typ="ashlar"
        if mat=="ffffff" and min(abs(depth-.110),abs(depth-.082))<.001:typ="plaster"
        if mat=="716861" and abs(depth-.159)<.001:typ="skirting"
        if not typ:continue
        a,b=complex(x,z)-axis*.5,complex(x,z)+axis*.5
        p=(a.real,a.imag,y-vy*.5)
        q=(b.real,b.imag,y-vy*.5)
        r=(b.real,b.imag,y+vy*.5)
        s=(a.real,a.imag,y+vy*.5)
        yield 'Multimesh/'+typ,(p,q,r)
        yield 'Multimesh/'+typ,(p,r,s)

def openings(ledger,replacements,fit=None,service_eaves=False):
    used=set()
    for doc in map(json.loads,ledger.read_bytes().splitlines()):
        id,ax,az,bx,bz,nx,nz,grade,high,style=doc['row']
        floor=doc['floor']
        a=complex(ax,az);b=complex(bx,bz)
        size=abs(b-a)
        if id in replacements or id in ('1291','12D7','12D5','CEA3','E1CB','E1CA','D658'):continue
        if id=="E09D" and (nx>.7 or nz<-.91) or id=="E09E" and nx>.95 or id=="DC91" and (nz<-.91 or nx>.98 and ax>272) or id=="DABC" and nz<-.94:continue
        if id=="0F7E" and ax in [-5.6,.21,4.62,22.75]or id=="0F78" and abs(ax+28.6)<.00001:continue
        if service_eaves and id=='D7C9':high=12.49
        height=high-floor
        if height<2.32 or abs(floor-grade)>3:continue
        def roundi(z):return math.floor(z+.5)
        estate=style=='estate'
        low=style in ['yard','service']
        stages=max(1,min(6,roundi(height/(3.22 if style=='house' else 3.64))))
        if estate:stages=roundi(height/3.03)
        if id=='DECB' and height>14.:stages=5
        if id=='E0D9':stages=2
        bays=max(1,roundi(size/(3.65 if style=='service' else 2.98 if style=='house' else 2.945 if estate else 3.39)))
        if id=='DECB' and size>33:bays=11
        pitch=height/stages
        spacing=size/bays
        candidates=[]
        for j in range(stages):
            for i in range(bays):
                t=(i+.5)*spacing
                first=i==0
                if estate or style=='apartment':first=i==bays//2 or estate and bays>13 and abs(i-bays//2)==7
                door=j==0 and first and size>4.68 and (id not in used or estate)
                if door:
                    used.add(id)
                    width=2.62 if low and spacing>3.1 else 1.53
                    h=min(pitch*.843,2.624)
                    bottom=floor
                else:
                    width=1.727 if estate else min(spacing*.672,1.941 if style=='service' else 1.322)
                    h=min(1.882,pitch*(.39 if low else .555))
                    if style=='shop' and not j:
                        width=spacing*.816;h=pitch*.715
                    bottom=floor+pitch*(j+(.64 if low else .499))-.5*h
                if fit and j==0:
                    metadata=fit.get(doc["file"][0]+str(doc["idx"]),{}).get(str(i))
                    if metadata:
                        assert bool(metadata[0])==door
                        bottom=metadata[1];h=metadata[2]
                candidates.append([j,i,door,t,width,bottom,h])
        yield id,doc['file'],doc['idx'],a,b,candidates

def scan(faces,z,base,top):
    spans=[]
    for name,p in faces:
        levels=[y+(z-x)/(q-x)*(h-y) for (x,y),(q,h) in zip(p,p[1:]+p[:1]) if min(x,q)<=z<max(x,q)]
        if levels:spans.append((min(levels),max(levels),name))
    names=set()
    gap=0.
    cursor=base
    for low,high,name in sorted(spans):
        if high<=cursor:continue
        gap+=max(0.,min(top,low)-cursor)
        names.add(name)
        cursor=max(high,cursor)
        if cursor>=top:break
    return (gap+max(0.,top-cursor))/(top-base),names

def evaluate(source,data,run):
    root=base/'campaigns'/source/'src'
    names=base/'clearance'/run
    captured=base/'clearance'/data
    target=base/'eaves'/source/str(time.time_ns())
    target.mkdir(parents=True)
    spec=json.loads((names/'manifest.json').read_bytes())
    for name,v in spec['files'].items():
        file=root/name
        if (names/'changes'/name).is_file():file=names/'changes'/name
        if name=='v660/district.gd':file=names/'instrumented-district.gd'
        assert sha(file)==v,name
    original=captured/'walls-all.jsonl'
    added=names/'walls-new.jsonl'
    geometry=names/'facade-boxes.jsonl'
    lookup=edges(itertools.chain(structural_data(original),structural_data(added),boxes(geometry)))
    retired={r[0][0]for r in json.loads((root/'v660'/'rebase.json').read_bytes())}
    counts=collections.Counter()
    codes=collections.Counter()
    with (target/'glass.csv').open('w',encoding='utf-8-sig',newline='')as f:
        csvout=csv.writer(f)
        csvout.writerow('id file idx row col door x z width head sill gap_m2 gap_frac contributors'.split())
        meta=names/'changes'/'v660'/'motion_thresholds.json'
        if not meta.exists():meta=root/'v660'/'motion_thresholds.json'
        fits=json.loads(meta.read_bytes())['openings']if meta.exists()else {}
        service_eaves='12.49 if r[0]=="D7C9"' in (root/'v660'/'courtyards.gd').read_text(encoding='utf-8')
        for code,file,idx,a,b,rows in openings(names/'eave-datums.jsonl',retired,fits,service_eaves):
            faces=lookup(a,b)
            counts['ledgers']+=1
            for j,i,door,t,width,y,h in rows:
                n=math.ceil(width/.036)
                area=0.;which=set()
                for s in range(n):
                    u=t+width*((s+.5)/n-.5)
                    ratio,items=scan(faces,u,y,y+h)
                    area+=ratio/n
                    which.update(items)
                p=a+t*(b-a)/abs(b-a)
                csvout.writerow([code,file,idx,j,i,int(door),round(p.real,3),round(p.imag,3),round(width,3),round(y+h,4),round(y,4),round(area*h*width,6),round(area,6),';'.join(sorted(which))])
                counts['doors'if door else 'panes']+=1
                if area>.1:
                    counts['over_10pct']+=1
                    codes[code]+=1
    write(target/'supports.json',dict(frozen=source,baseline=data,overlay=run,inputs={str(f):sha(f)for f in (original,added,geometry,names/'eave-datums.jsonl',Path(__file__))},counts=counts,risks=codes))
    print(target,counts,codes)

if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('--frozen',required=True)
    p.add_argument('baseline');p.add_argument('boxes')
    args=p.parse_args()
    evaluate(args.frozen,args.baseline,args.boxes)
