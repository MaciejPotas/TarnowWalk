"""Join the public carriageway to the old square under Piłsudskiego.
The solve is limited to 3.2 m from the measured edge; no pavement or
building is moved. Old public mesh and PCK are kept as negative controls.
"""
from pathlib import Path
import math,csv,json,struct,time
from array import array
from collections import Counter
from hashlib import sha256
from evidence import base
def source(campaign,site):
    src=base/'campaigns'/campaign/'src'/'v660'
    data=(src/'terrain.bin').read_bytes()
    baseline=base/'clearance'/site
    sha=sha256(data).hexdigest()
    assert sha==json.loads((baseline/'manifest.json').read_bytes())['files']['v660/terrain.bin']
    x0,z0,w,h=struct.unpack_from('<4i',data)
    grid=array('f',data[16:])
    def y(x,z):
        return grid[3*((int(z)-z0)*w+int(x)-x0)]
    def ground(x,z):
        ix,iz=math.floor(x),math.floor(z)
        a,b=x-ix,z-iz
        return y(ix,iz)*(1-max(a,b))+y(ix+1,iz+1)*min(a,b)+(y(ix+1,iz) if a>b else y(ix,iz+1))*abs(a-b)
    path=json.loads((src/'ways.json').read_bytes())['361640694'][2]
    faces=[]
    for file in [baseline/'site42.0--213.0.jsonl',baseline/'site38.0--231.0.jsonl']:
        for line in file.read_text(encoding='utf-8').splitlines():
            if "Walowa paving courses" not in line:continue
            data=json.loads(line)
            if data.get('mat')!='pavement walk':continue
            for xyz in data['triangles']:
                points=[tuple(round(n,4)for n in xyz[i:i+3])for i in [0,3,6]]
                if points not in faces:faces.append(points)
    counts=Counter(tuple(sorted((a,b)))for t in faces for a,b in zip(t,t[1:]+t[:1]))
    def component(p,leg):
        x,y,z=p
        a,b=leg
        v=complex(*b)-complex(*a)
        t=(complex(x,z)-complex(*a))/v
        return abs(t-clamp(t.real))*abs(v)
    def clamp(v):return min(1.,max(0.,v))
    def near(p):return min(component(p,leg) for leg in zip(path,path[1:]))
    edges=[]
    for (a,b),c in counts.items():
        if c!=1 or min(near(a),near(b))>7.5:continue
        if not (a[2]<-199 and b[2]<-199 and min(a[0],b[0])>30.):continue
        edges.append((a,b))
    return y,ground,edges,near,sha

def vector(x,z):
    ix,iz=math.floor(x),math.floor(z)
    a,b=x-ix,z-iz
    return {(ix,iz):1-max(a,b),(ix+1,iz+1):min(a,b),(ix+int(a>b),iz+int(a<=b)):abs(a-b)}

def fade(distance):
    f=max(0.,min(1.,(3.2-distance)/2.15))
    return f*f*(3.-2.*f)

def solve(campaign,site):
    y,ground,edges,near,sha=source(campaign,site)
    assert len(edges)==18
    # Subsample visible edge stations. Fit the original 1-m lattice with
    # the exact barycentric weights used by district.gd and a nominal
    # 7 mm recess. Do not propagate discontinuities to adjacent cells.
    ring={}
    data=[]
    for a,b in edges:
        steps=math.ceil(math.dist(a,b)/.04)
        for i in range(steps+1):
            t=i/steps
            x,h,z=p=[v+(w-v)*t for v,w in zip(a,b)]
            discrepancy=h-ground(x,z)
            assert abs(discrepancy)<.14,(x,z,discrepancy)
            target=max(0.,discrepancy-.007)
            local=max(0.,min(1.,(z+220.2)/2.45,(-z-198.55)/2.45,(59.2-x)/2.75))
            target*=local*local*(3.-2.*local)
            data.append((x,h,z,target,discrepancy,vector(x,z)))
            for bx in range(math.floor(x)-3,math.ceil(x)+4):
                for bz in range(math.floor(z)-3,math.ceil(z)+4):
                    dist=math.hypot(x-bx,z-bz)
                    if dist>=3.2:continue
                    k=(bx,bz)
                    if k not in ring or dist<ring[k][0]:ring[k]=(dist,target*fade(dist))
    initial={k:v for k,(dist,v) in ring.items()}
    offsets=initial.copy()
    # Sparse projected Gauss-Seidel with a small first-difference penalty.
    normal={k:Counter() for k in ring}
    rhs=Counter()
    for x,h,z,target,dy,weights in data:
        for i,w in weights.items():
            rhs[i]+=w*target
            for j,u in weights.items():normal[i][j]+=w*u
    for (x,z),(dist,value) in ring.items():
        i=(x,z)
        keep=.07 if dist<1.6 else .38
        normal[i][i]+=keep
        rhs[i]+=keep*value
        for j in [(x+1,z),(x,z+1),(x-1,z),(x,z-1)]:
            normal[i][i]+=.181
            if j in ring:normal[i][j]-=.181
    for _ in range(84):
        for i,row in normal.items():
            offsets[i]=min(.122,max(0.,(rhs[i]-sum(w*offsets[j] for j,w in row.items()if i!=j))/row[i]))
    # Preserve memorial footing and the old externally surveyed square.
    for i in offsets:
        q=math.dist(i,(51.918,-204.802))
        if q<1.9:offsets[i]*=max(0.,(q-1.42)/.48)
    return y,ground,edges,data,offsets,sha

def estimate(campaign,site):
    y,ground,edges,data,offsets,sha=solve(campaign,site)
    root=base/'campaigns'/campaign/'src'/'v660'
    output=base/'lyceum'/str(time.time_ns())
    output.mkdir(parents=True)
    file=root/'motion_join.json'
    terrain=(root/'terrain.bin').read_bytes()
    x0,z0,w,h=struct.unpack_from('<4i',terrain)
    grid=array('f',terrain[16:])
    def index(x,z):return 3*(x-x0+w*(z-z0))
    table=json.loads(file.read_bytes())
    prev={(x,z)for x,z,_,_ in table['points']}
    assert sha==table['source']
    for x,z,before,after in table['points']:
        assert abs(grid[index(x,z)]-before)<.00001
        grid[index(x,z)]=after
    assert sha256(terrain[:16]+grid.tobytes()).hexdigest()==table['result']
    updates=[]
    for (x,z),delta in sorted(offsets.items()):
        if delta<.0002:continue
        assert (x,z) not in prev
        old=y(x,z)
        i=index(x,z)
        grid[i]=old+delta
        updates.append([x,z,old,grid[i]])
    table['points']+=updates
    table['lyceum']={'profile':site,'campaign':campaign,'points':len(updates),'baseline':sha256(file.read_bytes()).hexdigest()}
    table['result']=sha256(terrain[:16]+grid.tobytes()).hexdigest()
    changes=[]
    with (output/'edge.csv').open('w',encoding='utf8',newline='')as f:
        writer=csv.writer(f)
        writer.writerow(['x','z','road_dist','edge_y','old_gap_m','new_gap_m'])
        for x,h,z,t,dy,weights in data:
            gap=h-sum(grid[index(*k)]*u for k,u in weights.items())
            dist=min(math.hypot(x-v,z-w)for v,w in [(51.10325,-209.9871),(45.78224,-202.7335)])
            writer.writerow([x,z,dist,h,dy,gap])
            if dist<3.7:changes.append((dy,gap))
    for j in [0,1]:
        gaps=[a[j]for a in changes]
        print('before'if not j else 'after',len(gaps),min(gaps),max(gaps),sum(abs(n)>.028 for n in gaps))
    print(output,len(updates))
    (output/'motion_join.json').write_text(json.dumps(table,separators=(',',':')),encoding='ascii')

if __name__=="__main__":
    import argparse
    parser=argparse.ArgumentParser()
    parser.add_argument('campaign')
    parser.add_argument('profile')
    args=parser.parse_args()
    assert args.campaign.isdecimal() and args.profile.isdecimal()
    estimate(args.campaign,args.profile)
