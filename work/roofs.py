from read import *
import sys,ast,csv
from pathlib import Path
src=Path(__file__).parent.parent/'history'
registry=list(csv.reader(open(src/'Building_Backlog.csv',encoding='utf-8-sig')))
def area(s):
 return .5*abs(np.dot(s[:,0],np.roll(s[:,1],1))-np.dot(s[:,1],np.roll(s[:,0],1)))
q=np.concatenate([v[idx].astype(float) for n,i,m,c,t,v,col,uv,idx in surfaces(sys.argv[1]) if 'Krakowska/roof' in n])
x,y=q.mean(1)[:,[0,2]].T
for gid in '128B 124C 0EFF 128C CEA2 0EFE 0F37 0F00 124B'.split():
 s=np.array(ast.literal_eval(next(r for r in registry[1:] if gid==r[1].split('-')[3])[11]))*[1,-1]
 hits=np.zeros(len(q),bool)
 for (a,b),(c,d) in zip(s,np.roll(s,1,axis=0)):
  if b!=d:hits^=((y>b)!=(y>d))&(x<(c-a)*(y-b)/(d-b)+a)
 t=q[hits][:,:,[0,2]]
 diff=abs(area(s)-sum(map(area,t)))
 error=np.min(np.linalg.norm(s[:,None,:]-t.reshape(-1,2),axis=-1),axis=1).max()
 assert error<.002 and diff<.05,(gid,error,diff)
 print('PASS',gid,'roof area delta',diff,'max corner distance',error)
