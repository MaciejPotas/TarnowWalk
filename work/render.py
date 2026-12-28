from read import *
from PIL import Image
import ctypes as C,sys,os
from pathlib import Path
scan=C.CDLL(str(Path(__file__).with_name('scan.so').resolve())).scan
scan.restype=None
def local(x,y,z):
 return [-.485-.86604*x-.5*z,y,6.202+.5*x-.86604*z]
cams={'full':[*local(23.55,2,27),*local(23.55,6.5,0),63],'east':[*local(-3,1.9,14),*local(15,6,0),60],'west':[*local(49,.25,12),*local(34,5,0),60],'retail':[*local(38,.32,9),*local(38,1.05,0),56],'bank':[*local(8,1.25,10),*local(8,1.8,0),53],'gate':[*local(23,.95,8),*local(23,2,0),55],'trim':[*local(38,10,14),*local(38,10,0),52],'tram':[34,3.47,-28.7,9,5,-26.4,63]}
def k4(x,y,z):
 return [-41.315-.87138*x-.49061*z,y,29.772+.49061*x-.87138*z]
cams.update({'K4front':[*k4(10,0,15),*k4(10,4.35,0),57],'K4door':[*k4(10.3,-.05,6.6),*k4(10.4,.4,0),62],'K4south':[*k4(22,-.16,10),*k4(11,3.8,0),65],'K4north':[*k4(-2,.4,9),*k4(10,3.7,0),63],'K4balcony':[*k4(7,4.7,7),*k4(10.55,5.75,0),68],'K4left':[*k4(4.2,0,6.8),*k4(4.2,.46,0),56],'K4right':[*k4(16.65,0,6.8),*k4(16.65,.46,0),56],'angle':[*local(19,.85,4),*local(23,.65,0),70],'fromwest':[*local(44,.45,10),*local(35,5,0),70]})
def k6(x,y,z):
 return [-59.415-.87466*x-.4847*z,y,39.962+.4847*x-.87466*z]
cams.update({'K6full':[*k6(15,-.6,20),*k6(16,5.6,0),57],'K6door':[*k6(15.96,-.55,7),*k6(16,1.4,0),63],'K6east':[*k6(7,-.48,10),*k6(7,1.2,0),63],'K6west':[*k6(25,-.93,10),*k6(25,1.2,0),63]})
for v in json.load(open(str(Path(__file__).with_name('cameras.json')))):cams[v[0]]=v[1]+v[2]+[v[3]]
def render(path,where,keys,only=False):
 w,h=2100,1200
 out={}
 for name in keys:
  img=np.zeros((h,w,3),'f');img[:]=[.68,.78,.85];depth=np.zeros((h,w),'f')
  out[name]=img,depth,np.array(cams[name],'f')
 for n,i,m,c,t,v,col,uv,idx in surfaces(path):
  if only and not any(k in n for k in ['12D7','650_100','K63','Street stonework','12D5','650_200','CEA3','650_199','650_299','1291','D658']):continue
  if int(c[-2:],16)<110:continue
  a=np.zeros((len(v),8),'f')
  a[:,:3]=v;a[:,3:6]=np.frombuffer(bytes.fromhex(c),'u1')[:3]/255
  if len(col):a[:,3:6]*=np.clip(col[:,:3],0,1)**(1 if n.startswith('K63') else .45455)
  if m=='rooms' or 'windows' in n:a[:,3:6]=[.16,.19,.205]
  if len(uv):a[:,6:]=uv
  tex=np.asarray(Image.open(path+'/'+t).convert('RGB')) if t and os.path.isfile(path+'/'+t) else np.empty((0,0),'u1')
  tris=np.ascontiguousarray(a[idx])
  ptr=lambda ar:C.c_void_p(ar.ctypes.data)
  for im,z,cam in out.values():scan(w,h,ptr(im),ptr(z),len(idx),ptr(tris),tex.shape[1],tex.shape[0],ptr(tex),ptr(cam))
 Path(where).mkdir(exist_ok=True,parents=True)
 for name,(im,z,cam) in out.items():
  zz=1/np.maximum(z,.001)
  ao=np.zeros_like(z)
  for s in [3,9,21]:
   for ax in [0,1]:
    for j in [s,-s]:
     diff=zz-np.roll(zz,j,ax)
     ao+=np.clip(diff*14,0,1)*np.exp(-abs(diff)*1.6)
  im*=np.maximum(.55,1-.045*ao[:,:,None])
  Image.fromarray((im.clip(0,1)*255).astype('uint8')).resize((1400,800),Image.Resampling.LANCZOS).save(where+'/'+name+'.jpg',quality=95)
if __name__=='__main__':render(sys.argv[1],sys.argv[2],sys.argv[3:],os.getenv('ONLY'))
