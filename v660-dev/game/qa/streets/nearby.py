"""Filter mapped polylines by distance to one or more points in world coordinates."""
import argparse,json,math
from evidence import src
def nearest(poly,points):
    best=math.inf
    for (x,z),(xx,zz) in zip(poly,poly[1:]):
        dx,dz=xx-x,zz-z
        if not (dx or dz):continue
        for px,pz in points:
            u=max(0.,min(1.,((px-x)*dx+(pz-z)*dz)/(dx*dx+dz*dz)))
            best=min(best,math.hypot(px-(x+u*dx),pz-(z+u*dz)))
    return best
if __name__=='__main__':
    args=argparse.ArgumentParser()
    args.add_argument('--xz',nargs=2,type=float,action='append',required=True)
    args.add_argument('--radius',type=float,default=10.)
    args.add_argument('--ids',action='store_true',help='Print only the IDs, one per line.')
    opts=args.parse_args()
    ways=json.loads((src/'v660'/'ways.json').read_bytes())
    for dist,k in sorted((nearest(row[2],opts.xz),key) for key,row in ways.items()):
        if dist>opts.radius:break
        print(k if opts.ids else f'{k}  {dist:.2f}m  {ways[k][1]}  {ways[k][0]}')
