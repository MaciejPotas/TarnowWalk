"""Periodic wind fields for the WIP64n four-channel snow shader on Python without NumPy."""
import random, math
from pathlib import Path
rng=random.Random(128052)
n=512
def field(nx,ny):
 vals=[[rng.gauss(0,1) for i in range(nx)] for j in range(ny)]
 def mix(a,b,x):return a+(b-a)*x*x*(3-2*x)
 out=[]
 for j in range(n):
  v=j*ny/n;y=int(v)
  p=vals[y];q=vals[(y+1)%ny]
  row=[mix(a,b,v-y) for a,b in zip(p,q)]
  for i in range(n):
   u=i*nx/n;x=int(u)
   out.append(mix(row[x],row[(x+1)%nx],u-x)*1.32)
 return out
h=[]
for a,b,c,d in zip(field(27,72),field(80,147),field(228,310),field(12,17)):
 broken=min(1,max(.06,.46+.22*d-.19*a))
 h.append(.0028*a+.0014*b+.00081*c+broken*(.0069*max(0,.86*b+.45*c-.65)-.0093*min(1,max(0,-.53*a-.56*b-.3*c-.79))))
out=bytearray()
for i,z in enumerate(h):
 y,x=divmod(i,n)
 def at(a,b):return h[((b+y)%n)*n+(x+a)%n]
 dx,dz=(at(1,0)-at(-1,0))*n/9.6,(at(0,1)-at(0,-1))*n/9.6
 occ=sum(min(1,max(0,max((at(a*r,b*r)-z)*n/(4.8*r*math.hypot(a,b)) for r in (1,3,7,14)))) for a,b in ((1,0),(-1,0),(0,1),(0,-1),(1,1),(-1,1),(1,-1),(-1,-1)))/8
 out.extend(min(255,max(0,round(v*255))) for v in (.5+.6*dx,.5+.6*dz,1.76*occ,.5+25*z))
Path(__file__).with_name("k63").joinpath("powder.rgba").write_bytes(out)
