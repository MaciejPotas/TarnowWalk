"""Broad-phase terrain seam detection independent of active objects and steering.
An uncovered steep cell warrants live verification. Legacy covered roads
and bridges still require scene probes even when this survey is clean.
"""
import argparse,json,math,struct,time
from pathlib import Path
from evidence import src,base,sha,write

def scan(root,limit):
    terrain=root/'v660'/'terrain.bin'
    network=terrain.with_name('ways.json')
    data=terrain.read_bytes()
    ways=json.loads(network.read_bytes())
    X,Z,W,H=struct.unpack_from('<4i',data)
    if len(data)!=16+W*H*12:raise ValueError('incomplete terrain')
    def at(x,z):
        x-=X; z-=Z
        u,v=math.floor(x),math.floor(z)
        if not (0<=u<W-1 and 0<=v<H-1):return None
        a,b=x-u,z-v
        start=16+12*(v*W+u)
        nw,w0,mask0,ne,w1,mask1=struct.unpack_from('<6f',data,start)
        sw,w2,mask2,se,w3,mask3=struct.unpack_from('<6f',data,start+12*W)
        if max(mask0,mask1,mask2,mask3)<0:return None
        # The terrain splits each cell on its NW to SE diagonal.
        return nw+(se-ne)*b+(ne-nw)*a if a>b else nw+(se-sw)*a+(sw-nw)*b
    roads={}
    for key,(name,kind,line,surface) in ways.items():
        worst=0.
        peak=None
        count=masked=0
        for p,q in zip(line,line[1:]):
            length=math.dist(p,q)
            if length<.03:continue
            n=math.ceil(length/.25)
            dx=(q[0]-p[0])/length
            dz=(q[1]-p[1])/length
            motor=kind in ('residential','service','tertiary','living_street','unclassified')
            for offset in ((-1.,0.,1.) if motor else (0.,)):
                prior=None
                for i in range(n+1):
                    x=p[0]+length*i*dx/n-offset*dz
                    z=p[1]+length*i*dz/n+offset*dx
                    h=at(x,z)
                    if h is None:masked+=1
                    else:count+=1
                    if h is not None and prior is not None:
                        grade=abs(h-prior)*n/length
                        if grade>worst:
                            worst=grade
                            peak=[round(x,3),round(z,3),round(prior,3),round(h,3),offset]
                    prior=h
        roads[key]={'kind':kind,'sampled':count,'masked':masked,'max_abs_grade':round(worst,4),'peak':peak}
    flags=[k for k in roads if roads[k]['max_abs_grade']>=limit]
    return dict(terrain_sha256=sha(terrain),ways_sha256=sha(network),grade_limit=limit,
                surveyed=sum(r['sampled'] for r in roads.values()),alerts=flags,roads=roads)

if __name__=='__main__':
    arg=argparse.ArgumentParser()
    arg.add_argument('--frozen')
    arg.add_argument('--threshold',type=float,default=.55)
    args=arg.parse_args()
    if args.frozen and not args.frozen.isdecimal():raise SystemExit('Expected numeric campaign ID')
    root=base/'campaigns'/args.frozen/'src' if args.frozen else src
    result=scan(root,args.threshold)
    folder=base/'grade'
    folder.mkdir(exist_ok=True)
    file=folder/(str(time.time_ns())+'.json')
    write(file,result)
    print(file,len(result['roads']),result['surveyed'],len(result['alerts']))
    for k in sorted(result['alerts'],key=lambda t:-result['roads'][t]['max_abs_grade'])[:20]:
        print(k,result['roads'][k])
    raise SystemExit(int(bool(result['alerts'])))