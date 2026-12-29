"""Test the actual rendered triangle soup along the walkable portion of the passage."""
from read import *
import sys
a=np.array([-99.05163,0.,62.12864]);u=np.array([-23.42,0.,13.38]);u/=np.linalg.norm(u)
R=np.array([u,[0.,1.,0.],[-u[2],0,u[0]]])
rays=np.array([(x,y) for x in np.linspace(-1.,1.,21) for y in np.linspace(-2.44,-.13,13)])
hits=[]
for n,i,m,c,t,v,col,uv,idx in surfaces(sys.argv[1]):
 if v[:,0].min()>-90 or v[:,0].max()<-103 or v[:,2].max()<59 or v[:,2].min()>76:continue
 p=((v-a)@R.T)[idx]
 sel=np.all(p.min(1)<[1.01,-.12,.8],1)&np.all(p.max(1)>[-1.01,-2.46,-13.28],1)
 for o,b,d in p[sel]:
  f,g=b-o,d-o
  B=np.array([f[:2],g[:2]])
  if abs(np.linalg.det(B))<1e-10:continue
  uv=(rays-o[:2])@np.linalg.inv(B)
  z=o[2]+uv@np.array([f[2],g[2]])
  hit=(uv.min(1)>-1e-6)&(uv.sum(1)<1.000001)&(z<.8)&(z>-13.28)
  if hit.any():hits.append((n,i,int(hit.sum()),rays[hit][0],z[hit][0]))
print('Bore samples',len(rays),'occluding faces',len(hits),hits[:6])
if hits:sys.exit(1)
print('PASS unobstructed K8 visual bore')
