import numpy as np,json
def surfaces(path='dump'):
 with open(path+'/mesh.bin','rb') as f:
  for name,i,m,c,t,sizes in json.load(open(path+'/mesh.json')):
   v,col,uv,ids=[np.frombuffer(f.read(z),dt).reshape(-1,k) for k,dt,z in zip([3,4,2,3],['f','f','f','i'],sizes)]
   if len(ids)==0:ids=np.arange(len(v)).reshape(-1,3)
   yield name,i,m,c,t,v,col,uv,ids
if __name__=='__main__':
 for n,i,m,c,t,v,col,uv,idx in surfaces():
  if '12D7' in n or '650_100' in n or ('/City' not in n and v[:,0].min()<37<v[:,0].max() and v[:,2].min()<-29<v[:,2].max()):print(n,i,m,c,t,len(v),len(col),len(idx))
