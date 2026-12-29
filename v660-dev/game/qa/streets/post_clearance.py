"""Route clearance of poles and terrain headroom below D-6 panels and wall brackets."""
import argparse,ast,json,math,re,struct,time
from pathlib import Path
from evidence import src,base,sha,write

def segment(a,b,c):
    x,z=b[0]-a[0],b[1]-a[1]
    if x==z==0:return math.dist(a,c),a
    t=max(0.,min(1.,((c[0]-a[0])*x+(c[1]-a[1])*z)/(x*x+z*z)))
    near=[a[0]+x*t,a[1]+z*t]
    return math.dist(c,near),near

def box_gap(start,heading,extents,pole,radius):
    dx,dz=pole[0]-start[0],pole[1]-start[1]
    tangent,side=heading
    x=abs(dx*side-dz*tangent)-extents[0]
    z=abs(dx*tangent+dz*side)-extents[1]
    return math.hypot(max(0.,x),max(0.,z))+min(max(x,z),0.)-radius

def footprint(p,radius,ways,stations,parked):
    nearest={}
    for k,(name,kind,line,surf) in ways.items():
        group='motor' if kind in ('residential','service','tertiary','living_street','unclassified') else 'walk'
        extent=.98 if group=='motor' else .406
        dist,point=min(segment(a,b,p) for a,b in zip(line,line[1:]))
        if group not in nearest or dist<nearest[group]['axis']:
            nearest[group]=dict(way=k,name=name,axis=round(dist,4),point=point,clearance=round(dist-radius-extent,4))
    for group,objects in [('ai',stations),('park',parked)]:
        gap,number,at=min((box_gap(start,heading,ext,p,radius+sampling),i,start) for i,start,heading,ext,sampling in objects)
        nearest[group]=dict(index=number,point=at,clearance=round(gap,4))
    problems=[group for group,entry in nearest.items() if entry['clearance']<=0.]
    warnings=[group for group,entry in nearest.items() if 0.<entry['clearance']<.35]
    return dict(pos=p,radius=radius,nearest=nearest,overlap=problems,near=warnings)

def terrain(root):
    data=(root/'v660'/'terrain.bin').read_bytes()
    X,Z,W,H=struct.unpack_from('<4i',data)
    if len(data)!=16+W*H*12:raise ValueError("Incomplete terrain")
    join=root/'v660'/'motion_join.json'
    if join.is_file():
        import json,hashlib
        delta=json.loads(join.read_bytes())
        changed=bytearray(data)
        for x,z,before,after in delta['points']:
            target=16+12*((z-Z)*W+x-X)
            if not (16<=target<len(changed)):raise ValueError('Join outside grid')
            current=struct.unpack_from('<f',changed,target)[0]
            if abs(current-after)<.00001:continue
            if abs(current-before)>.00001:raise ValueError('New terrain, remeasure boundaries')
            struct.pack_into('<f',changed,target,after)
        if hashlib.sha256(changed).hexdigest()!=delta['result']:raise ValueError('Applied terrain mismatch')
        data=changed
    def y(x,z):
        x-=X; z-=Z
        u,v=math.floor(x),math.floor(z)
        if not (0<=u<W-1 and 0<=v<H-1):raise ValueError("Sign beyond terrain")
        a,b=x-u,z-v
        start=16+12*(v*W+u)
        nw,ne=struct.unpack_from('<f8xf',data,start)
        sw,se=struct.unpack_from('<f8xf',data,start+12*W)
        return nw+(se-ne)*b+(ne-nw)*a if a>b else nw+(se-sw)*a+(sw-nw)*b
    return y

def peak(origin,yaw,local_box,ground):
    # Every extremum of the triangle interpolation clipped against a footprint
    # occurs at a corner, an integer mesh node or an edge intersection.
    x,z=origin
    x0,z0,x1,z1=local_box
    c,s=math.cos(yaw),math.sin(yaw)
    corner=[(x+c*u+s*v,z-s*u+c*v) for u,v in [(x0,z0),(x1,z0),(x1,z1),(x0,z1)]]
    samples=set(corner)
    for a,b in zip(corner,corner[1:]+corner[:1]):
        for n,m in ((1,0),(0,1),(1,-1)):
            lo=n*a[0]+m*a[1]
            hi=n*b[0]+m*b[1]
            if abs(hi-lo)<1.e-10:continue
            for k in range(math.ceil(min(lo,hi)),math.floor(max(lo,hi))+1):
                t=(k-lo)/(hi-lo)
                samples.add((a[0]+t*(b[0]-a[0]),a[1]+t*(b[1]-a[1])))
    xx,zz=zip(*corner)
    for i in range(math.ceil(min(xx)),math.floor(max(xx))+1):
        for j in range(math.ceil(min(zz)),math.floor(max(zz))+1):
            u,v=(i-x)*c-(j-z)*s,(i-x)*s+(j-z)*c
            if x0<=u<=x1 and z0<=v<=z1:samples.add((i,j))
    return max((ground(*p),p) for p in samples)

def headroom(row,ground,center,size):
    # Local +X follows the direction of the wall arm in crossings.gd.
    _,_,x,z,yaw,*bracket=row
    base_y=ground(x,z)
    parts={'panel':(center-size*.5,(-size*.5,.071,size*.5,.0988))}
    if bracket:
        reach=bracket[0]+.062
        parts['arm']=(center-.243-.022,(-.047,-.022,reach+.047,.036))
        parts['wall_plate']=(center-.38,(reach-.202,-.0535,reach-.09,.0675))
    # Compare the conservative upper limit of the mobility.gd board jump
    # with the underside of each part. Gravity is constant in open air.
    profiles={'standing':1.93,'van':2.17,'ollie':.045+1.84+2.64**2/(2*10.65)}
    details={}
    for part,(height,box) in parts.items():
        highest,p=peak((x,z),yaw,box,ground)
        space=base_y+height-highest
        details[part]=dict(underside_y=base_y+height,highest_y=highest,point=p,
                 height=space,gaps={mode:space-h for mode,h in profiles.items()})
    return dict(pos=[x,z],id=f"{row[0]}/{row[1]}",bracket=bool(bracket),base_y=base_y,
        parts=details,minimum=min(v['height'] for v in details.values()),
        overlaps=[k+'/'+m for k,v in details.items() for m,gap in v['gaps'].items() if gap<0.])

def rig(actors,root):
    stations=[]
    fleet=ast.literal_eval((root/'v660/start.gd').read_text(encoding='utf8').split('const PARK=')[1].split('\nvar ')[0].strip())
    models=ast.literal_eval((root/'v660/models.gd').read_text(encoding='utf8').split('const PROFILES = ')[1].split('const SIDES')[0].strip())
    parked=[(i,[x,z],(-math.sin(yaw),-math.cos(yaw)),(models[k][0]/2,models[k][2]/2),0.) for i,(x,y,z,yaw,k) in enumerate(fleet)]
    lanes=[r for r in map(json.loads,actors.read_bytes().splitlines()) if 'controller' in r]
    if len(lanes)!=4:raise ValueError('Missing traffic lanes.')
    for i,r in enumerate(lanes):
        points=[[u[0],u[2]] for u in r['stations']]
        for j,c in enumerate(points):
            a=points[max(0,j-1)]
            b=points[min(len(points)-1,j+1)]
            d=math.dist(a,b)
            if not d:continue
            heading=((b[0]-a[0])/d,(b[1]-a[1])/d)
            stations.append((i,c,heading,(r['half_width'],r['half_length']),r['spacing']/2))
    return stations,parked

if __name__=='__main__':
    args=argparse.ArgumentParser()
    args.add_argument('--actors',type=Path,default=base/'clearance'/'1798477637797782600'/'actors.jsonl')
    args.add_argument('--input',type=Path,help='JSON list of [x,z] or objects with x,z and optional id,radius.')
    args.add_argument('--point',type=float,nargs=2,action='append')
    args.add_argument('--radius',type=float,default=.075)
    args.add_argument('--frozen')
    opts=args.parse_args()
    if opts.frozen and not opts.frozen.isdecimal():raise SystemExit('Expected numeric campaign ID')
    root=base/'campaigns'/opts.frozen/'src' if opts.frozen else src
    roads=root/'v660'/'ways.json'
    ways=json.loads(roads.read_bytes())
    stations,parked=rig(opts.actors,root)
    lines=opts.point or []
    if opts.input:lines+=json.loads(opts.input.read_text(encoding='utf-8-sig'))
    if not lines:raise SystemExit('No locations provided')
    results=[]
    overhead=[]
    is_signs=bool(opts.input and opts.input.name=="signs.json")
    if is_signs:
        fixture=root/'v660'/'crossings.gd'
        code=fixture.read_text(encoding="utf-8")
        center,size=(float(re.search(r"const "+name+r"=([0-9.]+)",code).group(1)) for name in ("CENTER","SIZE"))
        ground=terrain(root)
    for i,rec in enumerate(lines):
        if isinstance(rec,list):
            if is_signs and len(rec)>2:
                if len(rec) not in (5,6):raise ValueError('Unexpected D-6 record')
                h=headroom(rec,ground,center,size)
                overhead.append(h)
                print(h['id'],'bracket' if h['bracket'] else 'post','headroom',round(h['minimum'],4),h['overlaps'])
                if h['bracket']:continue
            if len(rec)>=5:rec=dict(id=f"{rec[0]}/{rec[1]}",x=rec[2],z=rec[3])
            else:rec=dict(x=rec[0],z=rec[1])
        result=footprint([rec['x'],rec['z']],rec.get('radius',opts.radius),ways,stations,parked)
        result['id']=rec.get('id',i)
        results.append(result)
        print(result['id'],*result['pos'],*[f"{k} {v['clearance']:.3f}" for k,v in result['nearest'].items()],
              'overlap',result['overlap'],'near',result['near'])
    folder=base/'posts'
    folder.mkdir(exist_ok=True)
    file=folder/(str(time.time_ns())+'.json')
    profile=json.loads(opts.actors.with_name('manifest.json').read_bytes())
    checks=(len(results)+sum(h['bracket'] for h in overhead))
    if checks!=len(lines):raise ValueError("Unexamined input")
    if is_signs and not overhead:raise ValueError("No sign data")
    if overhead:
        minimum=min(h['minimum'] for h in overhead)
        print(f"Checked {len(overhead)} panels, {sum(h['bracket'] for h in overhead)} arms. Minimum headroom {minimum:.4f} m.")
    inputs=['v660/'+p for p in ('ways.json','start.gd','models.gd','terrain.bin','crossings.gd','signs.json')]
    mismatches=[p for p in inputs if (root/p).is_file() and sha(root/p)!=profile.get('files',{}).get(p)]
    write(file,dict(roads=sha(roads),actors=sha(opts.actors),traffic_capture=profile['revision'],
            fleet=sha(root/'v660/start.gd'),models=sha(root/'v660/models.gd'),
            sampled_poses=len(stations),unchanged_inputs_since_traffic_capture=not mismatches,changed_inputs=mismatches,probes=checks,supplemental=True,results=results,overhead=overhead,
            input_sha256=sha(opts.input) if opts.input else None,
            terrain_sha256=sha(root/"v660"/"terrain.bin") if is_signs else None,
            fixture_sha256=sha(fixture) if is_signs else None))
    print(file)
    raise SystemExit(int(any(r['overlap'] for r in results) or any(h['overlaps'] for h in overhead)))