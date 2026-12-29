"""Static visibility for the ground and the two elevations, in world metres."""
from pathlib import Path
import subprocess
import tempfile
import numpy as np
from read import surfaces

D658='City/Pałac Sanguszków D658'
DC6D='City/Targowa 1 DC6D'
TRAM='City/Cafe Tramwaj'
IRON='City/Benches planters and lanterns'


def fields(folder):
    walls={D658:[], DC6D:[]}
    street=[]
    for node,i,mat,_,_,v,_,_,ids in surfaces(str(folder)):
        if node not in (D658,DC6D,TRAM,IRON):
            continue
        if 'glass' in mat or 'reflection' in mat or 'interior' in mat:
            continue
        if node in walls:
            walls[node].append(v[ids])
        elif (node==TRAM and i not in (4,11)) or (node==IRON and i<=3):
            # Exclude the lantern heads themselves from the area light occluders.
            t=v[ids]
            if node==TRAM and i==0:
                # The detailed coach uses shorter rails. Reproject the
                # imported cross section at the new ends in coach space.
                axis=np.array([.89801,0.,-.43996])
                local=(t-[27.983,0.,-18.802])@axis
                t=t+(np.clip(local,-3.90,3.90)-local)[:,:,None]*axis
            keep=(t[:,:,0].min(1)<50)&(t[:,:,0].max(1)>0)&(t[:,:,2].max(1)>-32)&(t[:,:,2].min(1)<8)
            if node==IRON:
                keep &= t[:,:,1].min(1)<3.35
                # Match the coach profile's west flower box offset. Test
                # whole triangles, preserving other fixtures in this mesh.
                axis=np.array([.89801,0.,-.43996])
                local=t-[27.983,0.,-18.802]
                box=(np.abs(local@axis+3.5)<.956)&(np.abs(local@[.43996,0.,.89801]+1.723)<.511)
                move=np.all(box&(t[:,:,1]>.89)&(t[:,:,1]<2.1),axis=1)
                t[move]+=1.80*axis
            street.append(t[keep])
    def add_box(mid,extent):
        # The public stair and row of short posts also screen the sky.
        signs=np.array([[1 if k&(1<<i) else -1 for i in range(3)] for k in range(8)])
        v=mid+signs*np.asarray(extent)*.5
        v=v@np.array([[.89801,0.,-.43996],[0.,1.,0.],[.43996,0.,.89801]])+[27.983,0.,-18.802]
        tris=[]
        for a,b,c,d in [(0,1,3,2),(4,5,7,6),(0,1,5,4),(2,3,7,6),(0,2,6,4),(1,3,7,5)]:
            tris.extend([(a,b,c),(a,c,d)])
        street.append(v[tris])
    for i in range(3):
        add_box([-3.302,1.471-.18*i,-1.215-.284*i],[.884,.054,.277])
    add_box([-2.848,1.66,-1.52],[.053,1.20,.804])
    for i in range(-3,4):
        x=i*1.93
        add_box([x,1.373+.02477*x,2.24],[.081,.866,.081])
    ground=np.concatenate(street)
    ground=ground[:,:,[0,2,1]]
    ground[:,:,2]-=ground[:,:,0]*.014596-ground[:,:,1]*.026497+.103
    ground[:,:,1]+=32.
    yield 'ground',1280,1024,25.6,ground
    for node,key,origin,axis,width in [
        (D658,'palace',(-.5,6.17),(.908136,-.418674),1600),
        (DC6D,'targowa',(34.,-9.76),(.903669,-.428232),800)]:
        pts=np.concatenate(walls[node]).astype('d')
        x,z=pts[:,:,0]-origin[0],pts[:,:,2]-origin[1]
        a,b=axis
        pts[:,:,0]=x*a+z*b+1.
        pts[:,:,1]+=.5
        pts[:,:,2]=x*b-z*a
        # The back and party walls are not part of this receiving surface.
        pts=pts[(pts[:,:,2].max(1)>-.33)&(pts[:,:,2].min(1)<1.9)]
        yield key,width,768,40.,pts


def bake(folder):
    with tempfile.TemporaryDirectory() as tmp:
        exe=Path(tmp)/'occlusion'
        subprocess.run(['g++','-std=c++17','-O3','-ffp-contract=off',
                        Path(__file__).with_name('occlusion.cpp'),'-o',exe],check=True)
        for key,w,h,ppm,tri in fields(folder):
            blob=subprocess.run([exe,str(w),str(h),str(ppm),str(int(key=='ground'))],
                input=np.ascontiguousarray(tri,dtype='f').tobytes(),stdout=subprocess.PIPE,check=True).stdout
            if len(blob)!=w*h*2 or max(blob)==0:
                raise ValueError(f'Invalid visibility map for {key}')
            if key=='ground':
                atlas=np.empty((h,w,4),'u1')
                atlas[:,:,:2]=np.frombuffer(blob,'u1').reshape(h,w,2)
                atlas[:,:,2:]=weathered_tracks(w,h,ppm)
                yield 'k63/ground.rgba',atlas.tobytes()
            else:
                yield f'k63/{key}.rg',blob


def weathered_tracks(w,h,ppm):
    """Old, overlapping boot scuffs. Preserve the separate live footprint layer."""
    compaction=np.zeros((h,w),dtype='f')
    displaced=np.zeros_like(compaction)
    rng=np.random.default_rng(632173)
    axis=np.array([.89879,-.43837])
    across=np.array([.43837,.89879])
    centre=np.array([27.983,32.-18.802])
    # Each lane is in tram space, between the timber boxes and the camera,
    # behind the coach, or on the path from the square to the palace.
    for a,b,n,bend in [
            ((-21,-4.25),(11,-4.9),9,-.9),
            ((-19,-7.76),(7,-5.24),6,1.05),
            ((-14,-12),(-6,10),4,-.79),
            ((-19,7.7),(12,7.45),6,.87),
            ((-16,3.4),(12,3.12),3,-.48)]:
        def point(v):return centre+axis*v[0]+across*v[1]
        start,end=point(a),point(b)
        span=np.linalg.norm(end-start)
        for trail in range(n):
            pos=rng.uniform(0.,.55)
            drift=rng.normal(0.,.48)
            curve=bend+rng.normal(0.,.34)
            direction=(end-start)/span
            normal=np.array([-direction[1],direction[0]])
            side=1
            base=rng.uniform(.25,.79)
            scale=rng.uniform(.8,1.24)
            while pos<span:
                mid=start+direction*pos+normal*(drift+side*.11+curve*np.sin(pos/span*np.pi))
                theta=rng.normal(side*.115,.105)
                forward=direction*np.cos(theta)+normal*np.sin(theta)
                side=-side
                drift+=rng.normal(0.,.025)
                pos+=rng.uniform(.54,.77)*scale
                x,y=np.floor(mid*ppm).astype(int)
                if x<9 or x>=w-9 or y<9 or y>=h-9:continue
                patch=np.s_[y-8:y+9,x-8:x+9]
                xx=(np.arange(x-8,x+9)+.5)/ppm-mid[0]
                yy=(np.arange(y-8,y+9)[:,None]+.5)/ppm-mid[1]
                u=(forward[0]*xx+forward[1]*yy)/scale
                v=(forward[0]*yy-forward[1]*xx)/scale
                # Wind and repeated traffic fill old prints from one side.
                # Preserve patches of heel and toe pressure, a wider scuff
                # on the approach, and separate clods on the push-off side.
                wear=rng.uniform(.016,.095)
                tilt=rng.uniform(-.31,.27)
                grit=rng.normal(0.,1.,(17,17))
                lateral=v*side+tilt*u+grit*.008
                heel=((u+.085)/.075)**2+(lateral/.048)**2
                toe=((u-.067)/(.071+wear))**2+((lateral+.011)/.068)**2
                scrub=((u+wear)/.16)**2+((lateral-.021)/.102)**2
                patches=np.maximum(rng.uniform(.21,1.)*np.exp(-heel),
                                   rng.uniform(.35,1.)*np.exp(-toe))
                packed=np.clip(patches*(1.+.22*grit)+.27*np.exp(-scrub),0.,1.)
                pressure=base*rng.uniform(.64,1.07)
                compaction[patch]+=pressure*packed
                toe_spray=((u-.15-wear*.51)/.058)**2+((lateral+.008)/.078)**2
                flank=((u-.024)/.107)**2+((lateral-.086)/.043)**2
                snow=(np.exp(-toe_spray)+.68*np.exp(-flank))*(1.-packed)
                displaced[patch]+=pressure*snow*np.clip(.80+.36*grit,.0,1.36)
    # Snow softens under repeat pressure instead of clipping to the
    # same flat, black sole everywhere two walks intersect.
    compaction=1.-np.exp(-1.54*compaction)
    displaced=(1.-np.exp(-1.27*displaced))*(1.-.78*compaction)
    return (np.clip(np.stack([compaction,displaced],2),0.,1.)*255.).astype('u1')


if __name__=='__main__':
    for name,data in bake('dump'):
        a=np.frombuffer(data,dtype='u1').reshape(-1,4 if name.endswith('.rgba') else 2)
        print(name,len(data),a.mean(0),a.max(0))


def micro_surface():
    """Seamless 2.8 m patch. Heights, capillary darkening and clumps of grains."""
    size=512
    rng=np.random.Generator(np.random.PCG64(65317))
    def layer(n,m):
        u=np.arange(size)*n/size
        v=np.arange(size)[:,None]*m/size
        i,j=u.astype(int),v.astype(int)
        x,y=u-i,v-j
        x,y=x*x*(3-2*x),y*y*(3-2*y)
        noise=rng.random((m,n))
        low=noise[j,i]*(1-x)+noise[j,(i+1)%n]*x
        high=noise[(j+1)%m,i]*(1-x)+noise[(j+1)%m,(i+1)%n]*x
        return low*(1-y)+high*y
    pebble=sum(layer(1<<n,1<<n)*a for n,a in zip(range(4,10),(.25,.21,.17,.13,.105,.135)))
    fissure=1-np.abs(2*layer(10,14)-1)
    clumps=layer(31,68)*.48+layer(5,18)*.32+layer(121,48)*.2
    fine=np.stack([pebble,clumps,.75*fissure+.25*pebble,rng.random((size,size))],axis=2)
    return (np.clip(fine,0.,1.)*255.).astype('u1').tobytes()


def powder_surface():
    """Tileable 4.8 m patch of compacted powder at 9.375 mm/texel.

    Encode the two horizontal slopes, cavity and height separately. Mips
    average slopes, so close detail settles into the snow as it recedes.
    """
    n = 512
    rng = np.random.default_rng(128052)
    freq = np.fft.fftfreq(n)
    u, v = freq[None, :], freq[:, None]

    def wind_field(sx, sy):
        f = np.fft.fft2(rng.standard_normal((n, n)))
        field = np.fft.ifft2(f*np.exp(-19.7392*((sx*u)**2+(sy*v)**2))).real
        return field/field.std()

    ridges = wind_field(8.7, 3.2)
    rolled = wind_field(3.0, 1.65)
    fine = wind_field(1.03, .76)
    # A thin crust breaks up in the lee of larger, wind-packed ripples.
    broken = np.clip(.46+.22*wind_field(20., 14.)-.19*ridges, .06, 1.)
    fragments = np.maximum(0., .86*rolled+.45*fine-.65)
    pockets = np.clip(-.53*ridges-.56*rolled-.3*fine-.79, 0., 1.)
    height = .0028*ridges+.0014*rolled+.00081*fine
    height += broken*(.0069*fragments-.0093*pockets)
    dx, dz = [(np.roll(height, -1, k)-np.roll(height, 1, k))*(n/9.6)
              for k in (1, 0)]
    # Fraction of the sky blocked by nearby banks. Sample eight azimuths.
    blocked = np.zeros_like(height)
    for i, j in [(1,0),(1,1),(0,1),(-1,1),(-1,0),(-1,-1),(0,-1),(1,-1)]:
        rays = [(np.roll(height, (r*i, r*j), (0,1))-height)*
                (n/(r*4.8*np.hypot(i, j))) for r in (1, 3, 7, 14)]
        blocked += np.clip(np.maximum.reduce(rays), 0., 1.)/8.
    channels = (.5+dx*.6, .5+dz*.6, 1.76*blocked, .5+height*25.)
    return (np.clip(np.stack(channels, axis=2), 0., 1.)*255.+.5).astype('u1').tobytes()
