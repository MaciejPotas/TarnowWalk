from read import *
from collections import defaultdict
from PIL import Image,ImageFont,ImageDraw
from pathlib import Path
import math,sys,io
root=Path(__file__).parent
plan=dict(edits={},meshes=[],ramps=[])
buf=io.BytesIO()
def write(a,dt='f'):
 pos=buf.tell();buf.write(np.ascontiguousarray(a,dtype=dt).tobytes());return [pos,buf.tell()-pos]
def change(n,i,v,idx,mask=None,new=None,color_data=None):
 assert str(i) not in plan['edits'].get(n,{}),('Multiple edits must be combined before emission',n,i)
 entry=dict(n=len(v),k=idx.size)
 if mask is not None:
  assert mask.sum() and not mask.all()
  entry['index']=write(idx[~mask],'i')
  print(n,i,'removed',mask.sum())
 if color_data is not None:entry["color"]=write(color_data)
 if new is not None:entry['vertex']=write(new)
 plan['edits'].setdefault(n,{})[str(i)]=entry
A=np.array([-.485,0,6.202]);L=math.hypot(40.83,23.57)
U=np.array([-40.83,0,23.57])/L
N=np.array([-U[2],0,U[0]])
R=np.array([U,[0.,1.,0.],N])
g=-1.0956524363929443;H=17.010689655172428
def edit(path):
 pass
 for n,i,m,c,t,v,col,uv,idx in surfaces(path):
  if n=="Krakowska/render650_696" and i==0:remove22(n,i,v,idx,col)
  if i==0 and n in ['Krakowska/'+key+'650_'+suffix for key in ['rooms','render','lime','metal','oak'] for suffix in ['398','498']] and n not in ['Krakowska/rooms650_398','Krakowska/render650_398']:
   mask=strip14(n,v,idx,col)
   if n.endswith('_498'):mask|=strip16(n,v,idx,col)
   if mask.any():change(n,i,v,idx,mask)
  if i==0 and (n in ['Krakowska/'+key+'650_'+suffix for key in ['wall','rooms','render','lime','metal','oak'] for suffix in ['497','597']] or n=='Krakowska/wall650_498'):
   mask=strip16(n,v,idx,col)
   if n.endswith("_597") and any(k in n for k in ("/render","/lime","/rooms","/oak")):
    extend(n,i,v,idx,col,mask)
    continue
   if n=='Krakowska/metal650_497':
    assert mask.all() and len(idx)==24
    # Retain original brass pull, shifted to the new closed left leaf.
    B,M,_=frame16()
    removed=((v-B)@M.T)[idx][:,:,0].mean(1)>20.9
    assert removed.sum()==12
    change(n,i,v,idx,removed,new=v+np.array([.039,.003,.151])@M)
    continue
   if mask.any():change(n,i,v,idx,mask)
  if n=='Krakowska/render650_397' and i==0:change(n,i,v,idx,strip92(v,col,idx))
  if n=='Krakowska/rooms650_398' and i==0:
   change(n,i,v,idx,k12edit(n,i,v,idx,col)|strip14(n,v,idx,col))
  if n in ['Krakowska/sidewalk650_2','Krakowska/render650_398','Krakowska/render650_298'] and i==0:
   p=((v-AM)@RM.T)[idx];a=(p.max(1)+p.min(1))*.5
   mask=(abs(a[:,0])<7)&(abs(a[:,2]+23)<11.34)
   if 'render' in n:
    cc=np.round(col[idx[:,0],:3]*255).astype('u1').copy().view('V3').ravel()
    mask &= np.isin(cc,[np.void(bytes.fromhex(c)) for c in ('383021','584930','867452','513b2a','69583c')])
    mask &= ((p[:,:,1]-.0282857*(p@RM+AM)[:,:,0]).max(1)<.1)
   assert mask.sum()=={'Krakowska/sidewalk650_2':144,'Krakowska/render650_398':1968,'Krakowska/render650_298':3464}[n],(n,mask.sum())
   if n=='Krakowska/render650_398':
    mask|=k12edit(n,i,v,idx,col)
    assert mask.sum()==3224
    mask|=strip14(n,v,idx,col)
   change(n,i,v,idx,mask)
  if n=='Walowa/Retained hotel wings' and i==1:
   p=v[idx]
   mask=(p[:,:,2].max(1)>-40.4)&(p[:,:,1].min(1)<3)&(p[:,:,0].min(1)>25)
   assert mask.sum()==12
   change(n,i,v,idx,mask)
  if n=='Walowa/Retained hotel wings' and i in (26,29):
   p=v[idx]
   mask=(p[:,:,1].min(1)>2.12)&(p[:,:,1].max(1)<2.78)&(p[:,:,2].max(1)>-40.8)&(p[:,:,0].min(1)>25.5)
   change(n,i,v,idx,mask)
  if n=='City/Krakowska 2 12D7':
   local=(v-A)@R.T
   p=local[idx]
   lo=p.min(1);hi=p.max(1)
   mask=(hi[:,0]>21.65)&(lo[:,0]<24.4)&(lo[:,1]<2.13)&(hi[:,2]>-4)
   if i in (0,3):
    mask&=(hi[:,0]-lo[:,0]>3)
    assert mask.sum()==2
    change(n,i,v,idx,mask)
   if i in (10,17,18,19,20):
    assert mask.sum() in [12,2,78]
    change(n,i,v,idx,mask)
   if i==7:
    rear=local[:,2]<-.17
    assert rear.sum()==4
    local[rear,2]=-3.38
    local[rear&(local[:,1]>1),1]=3.21
    local[rear&(local[:,1]<0),1]=-.727
    change(n,i,v,idx,new=local@R+A)
  if n=='Krakowska/render650_100':
   p=((v-A)@R.T)[idx]
   lo=p.min(1);hi=p.max(1)
   # Two rows of shops. Preserve original frames, slots, live windows and lintels.
   middle=p.mean(1)
   colors=np.round(col[idx[:,0],:3]*255).astype(int)
   mask=(lo[:,1]>g+4.135)&(hi[:,1]<g+4.985)&(lo[:,2]>.235)&(hi[:,0]<46.1)
   mask&=np.isin(colors[:,0],[13,15,31,95,220,228,230,255])
   stairs=(colors==[105,87,71]).all(1)&(hi[:,1]<.04)&(lo[:,1]>-1.26)
   assert stairs.sum()==120
   print('signs, steps',mask.sum(),stairs.sum())
   p4=((v-A4)@R4.T)[idx]
   backing=(colors==[195,175,144]).all(1)&(p4[:,:,1].min(1)<-2.15)&(p4[:,:,0].min(1)>-.01)&(p4[:,:,0].max(1)<20.78)
   print("backing",backing.sum());assert backing.sum()==6
   change(n,i,v,idx,mask|stairs|backing)
  if n=='Krakowska/render650_200':
   p=((v-A4)@R4.T)[idx];lo=p.min(1);hi=p.max(1)
   cc=np.round(col[idx[:,0],:3]*255).astype(int)
   match=lambda x:(cc==x).all(1)
   mask=(match([7,5,4])|match([8,10,12])|match([25,15,9])|match([147,84,24])|
     match([195,175,144])|match([205,171,99])|match([19,31,20])|match([27,20,16])|
     match([8,6,5])|match([31,16,10])|(match([123,95,70])&(hi[:,1]<0)))
   mask&=(lo[:,0]>-.01)&(hi[:,0]<20.78)&(hi[:,1]<2.751)
   change(n,i,v,idx,mask)
  if n=='Krakowska/rooms650_200':
   local=(v-A4)@R4.T
   assert len(v)==16
   for x in [.102,.298,.704,.896]:
    low=(abs(local[:,0]-x*L4)<1.26)&(local[:,1]<0)
    assert low.sum()==2
    local[low,1]=level4(x*L4)
   change(n,i,v,idx,new=local@R4+A4)
  if n=='City/Krakowska 6 CEA3' and i in (13,22,23,27,30,32):
   p=((v-A6)@R6.T)[idx];lo=p.min(1);hi=p.max(1)
   mask=(hi[:,0]>14.67)&(lo[:,0]<17.27)&(lo[:,1]<2.36)&(hi[:,2]>-1.11)&(hi[:,1]>-2.45)&(lo[:,2]<.76)
   if mask.any():change(n,i,v,idx,mask)
  if n=='Krakowska/render650_199':
   p=((v-A6)@R6.T)[idx];lo=p.min(1);hi=p.max(1)
   cc=np.round(col[idx[:,0],:3]*255).astype(int)
   match=lambda x:(cc==x).all(1)
   grille=(match([22,17,13])|match([31,24,18])|(match([3,3,2])&(hi[:,1]<1.09))|match([87,72,55]))
   mask=grille&(lo[:,0]>14.59)&(hi[:,0]<17.35)&(hi[:,1]<2.01)
   change(n,i,v,idx,mask)
  if n=='City/Krakowska 8 1291' and i in (0,8,9,13,14,16,19,21,22,24,25,26):
   p=((v-A8)@R8.T)[idx];lo=p.min(1);hi=p.max(1)
   mask=(hi[:,0]>-1.20)&(lo[:,0]<1.20)&(lo[:,1]<.294)&(hi[:,2]>-13.5)&(hi[:,1]>-3.65)&(lo[:,2]<.66)
   if i==0:mask&=(hi[:,2]<-12.5)
   if mask.any():change(n,i,v,idx,mask)
  if n=='City/Krakowska 8 1291' and i in (1,2,3,4,5,6):
   # Retire only generic decorations on the side facing the museum and the two courtyard returns.
   mask=np.zeros(len(idx),bool)
   for a,b in [([-110.715,0,68.792],[5.92,11.39]),([-87.795,0,70.192],[1.65,3.9]),([-87.535,0,74.712],[1.25,2.45])]:
    q=((v-a)@axes(*b).T)[idx]
    mask|=(q[:,:,0].min(1)>-.24)&(q[:,:,0].max(1)<math.hypot(*b)+.24)&(q[:,:,2].min(1)>-.27)&(q[:,:,2].max(1)<.92)
   assert mask.all(),(i,mask.sum(),len(mask))
   plan['edits'].setdefault(n,{})[str(i)]=dict(n=len(v),k=idx.size,drop=True)
  if n=='Krakowska/render650_299':
   p=((v-A8)@R8.T)[idx];lo=p.min(1);hi=p.max(1)
   cc=np.round(col[idx[:,0],:3]*255).astype(int)
   def color(*cs):return (cc==cs).all(1)
   mask=(color(3,3,2)|color(22,16,9)|color(5,4,3)|color(62,37,18))&(lo[:,0]>-1.2)&(hi[:,0]<1.2)
   mask|=((color(80,5,3)|color(97,6,4)|color(11,7,6)|color(38,13,7)|color(175,159,132)|color(211,188,148))&(lo[:,1]>.32)&(hi[:,1]<.927)&(hi[:,2]>.605)&(hi[:,0]<11.6)&(lo[:,0]>-9))
   mask|=(color(76,11,6)|color(77,8,5)|color(205,140,80)|color(175,162,144)|color(33,13,8)|color(56,15,6)|color(171,98,24))&(hi[:,1]<.31)&(hi[:,0]<11.6)&(lo[:,0]>-3.69)
   mask|=(color(12,22,9)|color(33,22,13)|color(84,14,4)|color(188,153,99)|color(220,193,139))&(hi[:,0]<2.1)&(lo[:,0]>-1.85)&(hi[:,1]<0)
   change(n,i,v,idx,mask)
  if n=='City/Krakowska 4 12D5':
   p=((v-A4)@R4.T)[idx];lo=p.min(1);hi=p.max(1)
   mask=(hi[:,0]>9.304)&(lo[:,0]<11.465)&(lo[:,1]<1.938)&(hi[:,2]>-4.3)&(hi[:,1]>-1.65)
   if mask.any():
    assert not mask.all()
    change(n,i,v,idx,mask)
layers=defaultdict(list)
def tri(pts,c,mat='stucco',uv=None):
 layers[mat].append((pts,c,uv if uv else [(0,0)]*3))
def quad(a,b,c,d,col,mat='stucco',uv=None):
 # Godot fronts are clockwise.
 tri([a,c,b],col,mat,[uv[k] for k in (0,2,1)] if uv else None)
 tri([a,d,c],col,mat,[uv[k] for k in (0,3,2)] if uv else None)
def box(x,y,z,w,h,d,c,mat='stucco'):
 l=x-w/2;r=x+w/2;t=y+h;b=z-d
 P=[(l,y,z),(r,y,z),(r,t,z),(l,t,z),(l,y,b),(r,y,b),(r,t,b),(l,t,b)]
 for ids in [(0,1,2,3),(5,4,7,6),(4,0,3,7),(1,5,6,2),(3,2,6,7),(4,5,1,0)]:quad(*(P[k] for k in ids),c,mat)
def beam(x,y,X,Y,z,w,d,c,mat='stucco'):
 l=math.hypot(X-x,Y-y);u=(Y-y)*.5*w/l;v=(x-X)*.5*w/l
 a=[(x+u,y+v),(X+u,Y+v),(X-u,Y-v),(x-u,y-v)]
 quad(*[(xx,yy,z) for xx,yy in a],c,mat)
 for i in range(4):
  xx,yy=a[i];tx,ty=a[(i+1)%4]
  quad((xx,yy,z-d),(tx,ty,z-d),(tx,ty,z),(xx,yy,z),c,mat)
def flush(name):
 batch={'name':name,'layers':[]}
 for k,items in layers.items():
  pts,c,uv=zip(*items)
  if k=="paint":uv=np.array(uv)*[.75,1.]
  p=np.array(pts)@R+A
  normal=np.cross(p[:,2]-p[:,0],p[:,1]-p[:,0]);lens=np.linalg.norm(normal,axis=1)
  assert lens.min()>1e-8
  normal=normal/lens[:,None]
  batch['layers'].append(dict(id=k,count=len(p)*3,start=buf.tell()))
  write(p);write(np.repeat(normal,3,axis=0))
  colors=np.array([list(bytes.fromhex(x+'ff')) for x in c])/255.
  write(np.repeat(colors,3,axis=0));write(uv)
 layers.clear()
 plan['meshes'].append(batch)
def save():
 (root/'layout.json').write_text(json.dumps(plan,indent=1))
 (root/'layout.bin').write_bytes(buf.getvalue())
atlas=Image.new('RGB',(2048,8192),'#352e29')
draw=ImageDraw.Draw(atlas)
def sign(row,x,y,w,h,base,strings,z=.718,artonly=False):
 # Local artwork. 1536 by 256 pixels per sign, blank guards against mip bleeding.
 off=row*256
 draw.rectangle((0,off,1535,off+255),'#'+base)
 for label,face,xx,yy,frac,ink in strings:
  font='/usr/share/fonts/truetype/liberation/Liberation'+face+'.ttf'
  size=int(248*frac)
  while True:
   f=ImageFont.truetype(font,size)
   if draw.textlength(label,font=f)<1390:break
   size-=1
  # Typeset in physical board proportions. Reserve a margin for the mip chain.
  ww=round(246*w/h)
  while draw.textlength(label,font=f)>ww*.9:
   size-=1;f=ImageFont.truetype(font,size)
  strip=Image.new('RGB',(ww,246),'#'+base)
  sd=ImageDraw.Draw(strip)
  sd.text((ww*xx,246*yy),label,font=f,anchor='mm',fill='#'+ink)
  _,top,_,bottom=sd.textbbox((ww*xx,246*yy),label,font=f,anchor='mm')
  top=max(0,math.floor(top));bottom=min(246,math.ceil(bottom))
  atlas.paste(strip.crop((0,top,ww,bottom)).resize((1480,bottom-top),Image.Resampling.LANCZOS),(28,off+5+top))
 if artonly:return
 box(x,y,z-.004,w,h,.195,base)
 box(x,y-.027,z-.01,w+.04,.025,.225,'4b3b32','metal')
 v=(off+5)/8192;u=(off+251)/8192
 l=x-w*.5;r=x+w*.5
 quad((l,y,z),(r,y,z),(r,y+h,z),(l,y+h,z),'ffffff','paint',[(.018,u),(.982,u),(.982,v),(.018,v)])
def shops():
 for i,x in enumerate([.097,.287]):
  sign(i,L*x,g+4.147,[5.08,4.59][i],.827,'8c2943',[('Millennium','Sans-Regular',.48,.38,.72,'fff4ed'),('bank','Sans-Regular',.665,.825,.247,'f9d1c5')])
  box(L*x,g+4.38,.722,[5.05,4.56][i],.012,.013,'f3cabf')
 box(.1945*L,g+4.14,.706,.061*L,.83,.25,'8c2943')
 box(.1945*L,g+4.39,.716,.06*L,.012,.02,'f4cbc4')
 sign(2,L*.675,g+4.155,3.55,.91,'211f22',[('B I A L C O N','Serif-Regular',.5,.415,.65,'faf3eb'),('P O L S K A   M O D A','Sans-Regular',.5,.81,.157,'c5afa2')])
 sign(3,L*.7785,g+4.155,4.92,.93,'232131',[('KREDYTY','Sans-Bold',.5,.465,.81,'fbf5eb')])
 sign(4,L*.917,g+4.145,5.51,.85,'eee9e1',[('natura','Sans-Bold',.5,.45,.953,'609536')])
 # Deep ochre timber subsills and transom caps. Keep all six animated window surfaces.
 for a,b,y in [(.048,.146,.021),(.167,.222,.488),(.244,.331,-.099),(.638,.712,-.796),(.731,.826,-.811),(.862,.972,-.98)]:
  w=L*(b-a);x=L*(b+a)/2
  for side in (-1,1):
   box(x+side*(w/2+.074),y,.606,.042,3.10-y,.051,'bd8a5e')
   box(x+side*(w/2+.158),y,.592,.023,3.10-y,.045,'785745')
  box(x,2.52,.577,w,.034,.054,'ba9368')
  if a==.167:continue
  for side in [-1,1]:
   box(x+side*.17*w,y,.57,.022,2.44-y,.04,'b38c60')
   box(x+side*.34*w,y+.6,.583,w*.305,.018,.036,'c7a582','metal')
   if a==.862:box(x+side*.34*w,y+.677,.515,w*.303,.126,.055,'8fbc52')
  box(x,y+.045,.575,w*.32,.045,.045,'aa8e69','metal')
 # The walk slopes by 2.59 cm/m. Step widths and risers are fitted to the sampled game pavement.
 for x,top,w,count in [(.097*L,.021,1.90,2),(.2875*L,-.099,2.28,3),(.675*L,-.796,1.68,1),(.7785*L,-.811,2.02,2),(.917*L,-.98,3.69,2)]:
  def ground(x,z):return -.097-.0259*x+.0159*z
  front=.585+count*.263
  h=(top-ground(x,front))/count
  for j in range(count):
   z=.585+(j+1)*.263
   y=top-j*h
   bottom=ground(x+w*.5,.48)-.07
   box(x,bottom,z,w+.095*j,y-bottom-.029,z-.47,'86776d')
   box(x,y-.037,z+.022,w+.095*j+.035,.036,z-.45,'b4a69b')
   box(x,y-.046,z+.004,w+.095*j,.009,.012,'57463e')
   for k in range(1,math.ceil(w/.8)):
    box(x+w*(k/math.ceil(w/.8)-.5),y-.003,z+.022,.009,.003,.258,'6e6159')
  plan['ramps'].append([(np.array([X,Y,Z])@R+A).tolist() for X in [x-w*.5,x+w*.5] for Z in [.44,.73,front+.075] for Y in [top-.57,top if Z<.8 else ground(X,Z)-.02]])
 flush('K2_Stores')
def gate():
 # Restore the backing behind the upper centre, leaving only the photographed passage open.
 box(23.38,2.22,-.299,3.56,13.708,.07,'c9a087')
 for x,w in [(21.685,.16),(24.65,1.08)]:box(x,-1.23,-.27,w,3.47,.07,'b58b70')
 box(22.94,-.855,.29,2.36,.18,3.69,'998d79')
 for i in range(16):
  box(22.94,-.676,.29-i*.23,2.36,.004,.011,'605a52')
 box(22.94,2.215,.31,2.37,.15,3.71,'a08b72')
 for side in [-1,1]:
  x=22.94+side*1.193
  box(x,-.75,.302,.044,3.02,3.71,'a78f78' if side==1 else '98816c')
  box(x-side*.03,-.74,.301,.067,.327,3.68,'695c50')
  box(x-side*.028,1.86,.299,.065,.08,3.68,'c6ae91')
  box(x,-.72,.379,.07,2.96,.14,'695341')
  for j in range(3):
   box(x-side*.039,-.68,-.46-j*1.22,.082,2.56,.122,'796654')
 for j in range(17):
  z=-.21-.107*j
  box(21.86,-.64,z,.036,2.43,.026,'332e2b','metal')
 for y in [-.42,.39,1.57,1.75]:
  box(21.88,y,-.185,.044,.036,1.82,'3c3631','metal')
 for j in range(3):box(22.94,2.14,-.38-1.28*j,2.36,.095,.12,'746354')
 # Reveal around the shopfronts on both sides of the portal.
 # Independently measured edges from the registered entry texture, u=[74..292,691..880]/960.
 for x,w in [(19.12,2.83),(27.08,2.49)]:
  for side in [-1,1]:
   box(x+side*w*.5,-.61,.383,.075,3.015,.081,'70503b')
   box(x+side*w*.5,2.405,.437,.069,.004,.211,'674836')
  box(x,2.39,.426,w+.1,.058,.121,'77513c')
  box(x,1.39,.418,w,.067,.117,'745544')
  box(x,-.584,.475,w+.14,.072,.17,'ab9577')
 # Frame the notices at their surveyed positions, separating the dated photo from the recess.
 sign(5,23.135,1.585,3.839,1.298,'dfbe52',[('DO WYNAJĘCIA','Sans-Bold',.5,.30,.445,'2e2a21'),('LOKAL UŻYTKOWY','Sans-Bold',.5,.68,.283,'332d21')],.423)
 box(23.135,2.88,.444,3.846,.071,.151,'392d29')
 box(23.135,3.871,.417,3.846,.059,.131,'392d29')
 for X in (21.245,25.025):box(X,1.53,.441,.067,2.39,.14,'473326')
 # Replace the baked lamp and foliage with a recessed display on the west bank bay.
 box(18.64,2.346,.376,3.737,2.133,.06,'dbb092')
 box(18.64,3.488,.427,3.738,.118,.123,'ecdfcd')
 box(19.03,2.348,.535,2.912,.831,.174,'942a4d')
 box(19.03,2.589,.541,2.91,.013,.044,'ffdbbf')
 for j in range(3):
  box(18.14+.937*j,1.451,.366,.913,.849,.049,'55473c')
 box(19.1,1.367,.44,2.857,.081,.099,'89613c')
 sign(6,19.1,-.401,2.743,1.773,'eee2d7',[('Millennium','Sans-Regular',.5,.32,.51,'9d254c'),('bank','Sans-Regular',.5,.685,.29,'9d254c')],.432)
 box(19.1,-.609,.469,2.87,.209,.118,'bdaa8f')
 box(19.1,-.787,.457,2.91,.189,.134,'927a66')
 box(19.1,1.37,.451,2.785,.021,.022,'976342')
 for x in [17.684,20.511]:box(x,-.615,.442,.071,3.008,.141,'805b42')
 box(27.081,2.501,.431,2.101,.051,.126,'4b3529')
 box(27.081,3.443,.431,2.101,.051,.126,'4b3529')
 for x in [26.058,28.103]:box(x,2.55,.427,.051,.904,.123,'4b3529')
 box(17.128,-.687,.382,.709,3.174,.116,'dab192')
 box(17.128,-.74,.417,.712,.461,.146,'b9997a')
 for X in (18.606,19.555):box(X,1.43,.418,.051,.907,.089,'8e6d50')
 for X in (21.75,24.127):box(X,-.69,.485,.083,2.27,.219,'4b3b32')
 # Shadowed plaster lining, ending below the sign.
 box(22.94,1.549,.341,2.36,.121,3.74,'534637')
 flush('K2_Passage')
def details():
 ivory='eee0ce'
 rows=[(.037,.069),(.089,.12),(.167,.194),(.217,.244),(.272,.30),(.321,.347),
       (.633,.658),(.694,.718),(.747,.774),(.793,.821),(.868,.899),(.921,.952)]
 for left,right,pair in [(.002,.144,True),(.144,.354,False),(.623,.844,False),(.844,.997,True)]:
  D=.48 if pair else .33
  lo,hi=L*left,L*right
  openings=[(l*L,r*L) for l,r in rows if left<l<right]
  for j,(s,k) in enumerate([(.105,.309),(.578,.765)]):
   y=g+H*(.33+.67*s);h=H*.67*(k-s)
   # Horizontal rustication with short bevel and shadow, kept clear of full-height reveals.
   for Y in np.arange(y-.03,y+h+.09,.277):
    a=lo+.015
    for b,end in [(l-.151,r+.151) for l,r in openings]+[(hi-.015,hi)]:
     if b-a>.023:
      box((a+b)/2,Y,D+.015,b-a,.024,.021,'bc9e88')
      box((a+b)/2,Y+.024,D+.023,b-a,.017,.031,'f8dfc7')
     a=end
   for l,r in openings:
    x=(l+r)/2;w=r-l
    for side in (-1,1):
     box(x+side*(w*.5+.131),y-.003,D+.168,.044,h+.114,.05,'f5eadd')
     box(x+side*(w*.5+.076),y-.007,D+.145,.018,h+.117,.028,'c9b098')
    box(x,y+h+.1,D+.172,w+.315,.039,.096,'fff0d6')
    if not pair and j==1:
     for step in range(16):
      def curve(t):return x+(w/2+.189)*t,y+h+.283+.33*(1-t*t)
      beam(*curve(step/8-1),*curve((step+1)/8-1),D+.287,.04,.055,'fff5e0')
    if pair:
     # Framed recessed cartouches below the paired windows.
     for Y in [y-.775,y-.245]:box(x,Y,D+.159,w+.136,.039,.117,ivory)
     for side in [-1,1]:box(x+side*(w/2+.055),y-.77,D+.15,.036,.543,.098,ivory)
     box(x,y-.716,D+.123,w-.012,.439,.088,'a8927d')
     for k in range(5):
      X=x+(k-2)*.24
      for side in [-1,1]:
       beam(X,y-.561,X+.107*side,y-.445,D+.169,.038,.058,'f0dfc8')
       beam(X,y-.388,X+.107*side,y-.481,D+.158,.03,.044,'e1c9b2')
     for X in [x]:
      box(X,y-.534,D+.185,.087,.089,.059,'f4e3cd')
  if pair:
   mid=(lo+hi)/2
   for x in [mid-2.27,mid,mid+2.27]:
    for y in [g+H*.415,g+H*.711]:
     box(x,y-.127,D+.234,.44,.134,.229,'ecdcca')
     for dx in [-.159,-.066,.066,.159]:
      beam(x+dx*.38,y+2.213,x+dx,y+2.431,D+.322,.049,.097,'f2e3cf')
     box(x,y+2.6,D+.354,.57,.057,.108,'fff2db')
     box(x,y+2.526,D+.341,.491,.049,.1,'baa08b')
     for d in [-.074,0,.074]:box(x+d,y+.078,D+.19,.027,2.118,.046,'f8e9d8')
  for X in ([lo+.072] if left<.1 else [hi-.073] if right>.99 else []):
   box(X,-1.34,.73,.081,17.4,.109,'594237','metal')
   for Y in range(0,16,2):box(X,Y,.749,.123,.039,.165,'3e332f','metal')
 flush('K2_Stonework')
def finish():
 atlas.save(root/'signs.dat',format='PNG')
 save()

A4=np.array([-41.315,0.,29.772]);L4=math.hypot(18.10,10.19)
U4=np.array([-18.10,0,10.19])/L4
R4=np.array([U4,[0.,1.,0.],[-U4[2],0,U4[0]]])
def grade4(x,z):return -1.317-.02564*x+.016*z
def level4(x):return grade4(x,.64)+(.172 if x<10 else .15)
def build4():
 global A,R
 A,R=A4,R4
 x=L4/2
 # The old shopfront was a single opaque box behind every opening.
 for a,b in [(0,x-1.087),(x+1.087,L4)]:
  box((a+b)/2,-2.16,.258,b-a,4.91,.198,'e8dfd1')
 box(x,1.915,.26,2.18,.835,.202,'e8dfd1')
 top=1.927;bottom=-1.60
 for side in (-1,1):
  X=x+1.094*side
  box(X,-1.69,.705,.083,3.644,5.05,'7d6757')
  box(X-side*.045,-1.687,.704,.056,.524,5.049,'66483b')
  box(X-side*.036,1.494,.723,.085,.081,5.06,'b59e87')
  for j in range(5):
   box(X-side*.064,-1.596,.076-j,.097,3.14,.158,'978374')
  for y in [-1.59,1.61,1.797]:
   box(X,y,.785,.316,.049,.112,'a08b77')
 box(x,top-.026,.717,2.164,.13,5.099,'ab9682')
 box(x,-1.697,.806,2.178,.12,5.186,'71685e')
 for j in range(23):
  for i in range(6):
   box(x+(i-2.5)*.352,-1.587,.802-j*.222,.345,.034,.215,['887e72','a19380','948572','7f7568'][(i*3+j*j+j//3)%4])
 # End wall and inset gate are a conservative stand-in for an unsurveyed inner yard.
 box(x,-1.63,-4.24,2.24,3.62,.161,'b7aa93')
 for xx in (x-.52,x+.52):
  box(xx,-1.48,-4.174,.83,2.641,.107,'433932')
  for j in range(3):box(xx,.181+j*.325,-4.132,.721,.284,.062,'596366')
 for i in range(4):box(x,1.76,.12-i*1.225,2.14,.149,.22,'746556')
 for j in range(7):
  box(x-.986,-1.49,-.19-.11*j,.03,2.803,.027,'382f2a','metal')
 for Y in [-1.28,-.48,1.256]:box(x-.966,Y,-.154,.039,.037,.745,'382f2a','metal')
 # Centre: individually drawn timber lintel, brown letter forms.
 sign(7,x,1.938,2.832,.493,'d8cbb7',[('BIBLIOTEKA','Sans-Bold',.5,.48,.732,'49342b')],.839)
 flush('K4_Library')
 spans=[];last=.035
 for j,frac in enumerate([.102,.298,.5,.704,.896]):
  X=L4*frac
  w=2.19 if j==2 else 2.46
  spans.append((last,X-w/2-.155));last=X+w/2+.155
  if j==2:continue
  base=level4(X)
  side=1 if j in (0,3) else -1
  dark='61432e' if j<2 else '49372e'
  if j<2:
   sign(8+j,X,1.94,2.791,.446,dark,[('JUBILER' if j==0 else 'PARASOLE','Serif-Bold',.5,.475,.68,'f5dfa4')],.578)
  else:
   box(X,1.926,.563,2.778,.396,.314,dark)
   for a in range(9):box(X+(a-4)*.281,1.997,.575,.247,.249,.031,'734e3b')
   for Y in [1.961,2.287]:box(X,Y,.596,2.762,.018,.046,'d4b989','metal')
  for s in [-1,1]:
   box(X+s*1.297,base,.537,.143,-.94-base,.224,dark)
   box(X+s*1.221,base,.552,.019,1.898-base,.08,'b28960')
  for dx in [-.375,.556]:
   box(X+side*dx,base,.515,.075,1.932-base,.106,dark)
   box(X+side*dx,base,.535,.026,1.401-base,.046,'8f7258')
  box(X,base,.506,2.46,.08,.134,dark)
  box(X,base+.073,.498,2.456,.08,.103,'9a785a')
  box(X+side*.399,base+.878,.558,.034,.334,.114,'c7a773','metal')
  for D in [-.803,.912]:
   box(X+D*side,base+.147,.47,.619 if D>0 else .719,.264,.092,dark)
   box(X+D*side,base+.424,.551,.689 if D>0 else .795,.048,.178,'bfa587')
  box(X,base-.32,.52,2.73,.315,.249,'866753')
  box(X,base-.16,.906,1.526,.157,.655,'a18e78')
  box(X,base-.033,.948,1.571,.036,.687,'c3b39f')
  plan['ramps'].append([(np.array([xx,yy,zz])@R+A).tolist() for xx in [X-.762,X+.762] for zz in [.4,.687,1.083] for yy in [base-.401,base if zz<.75 else grade4(xx,zz)-.017]])
 spans.append((last,L4-.022))
 for j,(l,r) in enumerate(spans):
  cols=math.ceil((r-l)/.284)
  for i in range(cols):
   X=l+(i+.5)*(r-l)/cols
   for k in range(6):
    box(X,-2.009+k*.152,.307,(r-l)/cols-.009,.144,.069,['815645','815746','885e4b','794f3f'][(i+j*2+k*k)%4])
  box((l+r)/2,-1.108,.349,r-l,.063,.11,'845d4c')
 flush('K4_Stores')
 for X in [x-1.74,x+1.74,.39,L4-.39]:
  for k in range(4):box(X,3.12+k*1.03,.333,.586,.966,.034,'cab4ab')
  box(X,7.503,.316,.51,3.698,.049,'c6afa7')
  for d in [-.21,.21]:box(X+d,7.53,.342,.035,3.634,.035,'e2d5c9')
 for y in (2.967,7.465):
  for j in range(12):
   t=-math.pi*.5+(j+.5)*math.pi/12
   def curve(a):
    angle=t+.089*math.cos(a)
    return (x+1.596*math.sin(angle),y+.52+.282*math.sin(a),.214+1.016*math.cos(angle))
   for k in range(16):
    p,q=curve(k*math.pi/8),curve((k+1)*math.pi/8)
    quad(p,q,(q[0],q[1]+.027,q[2]),(p[0],p[1]+.027,p[2]),'302d2a','metal')
    quad(q,p,(p[0],p[1]+.027,p[2]),(q[0],q[1]+.027,q[2]),'302d2a','metal')
 flush('K4_Balconies')
A6=np.array([-59.415,0.,39.962]);L6=math.hypot(27.88,15.45)
U6=np.array([-27.88,0,15.45])/L6
R6=np.array([U6,[0.,1.,0.],[-U6[2],0,U6[0]]])
bays6=[(.095,.055),(.204,.055),(.308,.060),(.403,.061),(.501,.082),(.615,.070),(.713,.064),(.814,.065),(.928,.073)]
def build6():
 global A,R
 A,R=A6,R6
 x=.501*L6
 h=2.37-.041*L6
 iron='383732'
 # Fanlight, left grille and latch. Keep a usable right opening.
 for i in range(1,16):
  t=math.pi*i/16
  beam(x,h,x+1.201*math.cos(t),h+1.201*math.sin(t),.288,.026,.07,iron,'metal')
 for r in [.383,.957,1.20]:
  for i in range(24):
   t=math.pi*i/24
   beam(x+r*math.cos(t),h+r*math.sin(t),x+r*math.cos(t+math.pi/24),h+r*math.sin(t+math.pi/24),.303,.032,.065,iron,'metal')
 box(x,h-.087,.32,2.426,.095,.148,iron,'metal')
 for i in range(11):
  xx=x-i*.114
  box(xx,-2.208,.276,.028,3.211,.047,iron,'metal')
  for y in [-1.903,.611]:
   beam(xx-.051,y,xx,y+.112,.305,.018,.036,iron,'metal')
   beam(xx+.051,y,xx,y+.112,.305,.018,.036,iron,'metal')
 for y in [-2.114,-1.92,-.97,.59,.831]:
  box(x-.587,y,.306,1.213,.043,.066,iron,'metal')
 box(x,-2.143,.317,.057,3.153,.076,'514942','metal')
 box(x-.126,-1.18,.366,.154,.086,.084,'b59557','metal')
 for side in [-1,1]:
  X=x+1.196*side
  box(X,-2.541,.132,.179,3.592,4.363,'736654')
  box(X-side*.075,-2.423,.141,.129,.842,4.381,'574737')
  for j in range(4):
   box(X-side*.087,-2.317,-.252-j*1.05,.172,3.244,.176,'85735e')
 box(x,.92,.19,2.394,.166,4.383,'796855')
 box(x,-2.425,-4.05,2.493,3.578,.143,'554a40')
 for s in (-1,1):
  box(x+s*.511,-2.34,-3.96,.965,2.716,.11,'49392d')
  for y in [-2.13,-1.35,-.557]:box(x+s*.511,y,-3.933,.784,.654,.078,'584637')
  box(x+s*.116,-1.338,-3.895,.03,.266,.085,'b99a69','metal')
 for j in range(4):
  box(x,.81,.065-1.063*j,2.274,.126,.19,'685541')
 for j in range(24):
  for i in range(11):
   y=-2.24-.003*j-.005*(i-5)
   box(x+(i-5)*.212,y-.09,.611-j*.197,.201,.09,.19,['766e65','a29687','938674','898077','81786b'][(i*3+j*j+j//3)%5])
 flush('K6_Arch')
 for i,(frac,width) in enumerate(bays6):
  if i==4:continue
  X=frac*L6;w=width*L6;r=w/2-.055;y=2.37-w*.5
  c='eeeade' if i<4 else 'ae2051'
  for j in range(32):
   def vertex(t):return (X+math.cos(t)*r,y+math.sin(t)*r,.252)
   tri([(X,y,.252),vertex(math.pi*(j+1)/32),vertex(math.pi*j/32)],c)
  if i<4:
   sign(10,X,y-.175,w-.112,.442,c,[('ROSSMANN','Sans-Bold',.5,.459,.66,'b42735')],.281)
   box(X,y-.189,.299,w-.124,.031,.067,'a39989')
  else:
   sign(11,X,y-.426,w-.103,.666,c,[('hebe','Sans-Regular',.5,.43,.855,'fff3ec')],.28)
   box(X,y-.681,.248,w-.086,.257,.097,c)
  if i in (0,8):
   bottom=-1.786 if i==0 else -2.189
   top=y-(.20 if i==0 else .704)
   for side in [-1,1]:
    box(X+side*w*.423,bottom,.259,.07,top-bottom,.138,'5b4b42')
    box(X+side*.083,bottom+.921,.341,.036,.392,.15,'bb9e7c','metal')
   box(X,bottom,.251,.061,top-bottom,.098,'6a5a4a')
   box(X,bottom+.23,.249,w*.838,.057,.105,'8e7765')
   box(X,bottom+2.04,.248,w*.844,.059,.095,'8e7765')
   front=.681 if i==0 else 1.075
   if i==0:box(X,bottom-.173,.723,w-.027,.171,.463,'a79a89')
   plan['ramps'].append([(np.array([xx,yy,zz])@R+A).tolist() for xx in [X-w*.46,X+w*.46] for zz in [.204,.44,front+.129] for yy in [bottom-.57,bottom if zz<.5 else (-1.96 if i==0 else -2.593)]])
 # Segment the temporary sign on the existing elliptical balcony.
 sign(12,0,0,3.35,.648,'203661',[('COSINUS','Sans-Bold',.5,.47,.763,'fffdf6')],artonly=True)
 for i in range(36):
  def pt(j,Y):return (x+1.843*math.sin(-1.24+j*2.48/36),Y,.22+1.289*math.cos(-1.24+j*2.48/36))
  corners=[pt(i,3.151),pt(i+1,3.151),pt(i+1,3.827),pt(i,3.827)]
  if i<5 or i>=31:
   quad(*corners,'f4f1e7')
  else:
   l=.018+(i-5)*.964/26;r=l+.964/26;t=(12*256+5)/8192;b=t+246/8192
   quad(*corners,'ffffff','paint',[(l,b),(r,b),(r,t),(l,t)])
 for side in (-1,1):
  def corner(off,Y):
   t=side*(1.053+off)
   return (x+1.862*math.sin(t),Y,.22+1.315*math.cos(t))
  for j in [-1,1]:
   shape=[corner(-.091,3.491+j*.149),corner(-.029,3.491+j*.149),corner(.089,3.491),corner(.027,3.491)]
   quad(*shape,'a42a36');quad(*shape[::-1],'a42a36')
 flush('K6_Arcades')
A8=np.array([-99.05163,0.,62.12864]);L8=math.hypot(23.42,13.38)
U8=np.array([-23.42,0,13.38])/L8
R8=np.array([U8,[0.,1.,0.],[-U8[2],0,U8[0]]])
def build8():
 global A,R
 A,R=A8,R8
 # Restore the outside of the two removed LoD2 rear wall triangles around a through opening.
 def rear(X,Y):return (X,Y,-12.655-.01133*X)
 for l,r,b in [(-5.788,-1.178,-3.799),(1.178,6.612,-3.799),(-1.178,1.178,.238)]:
  quad(rear(r,b),rear(l,b),rear(l,11.36-.004*l),rear(r,11.36-.004*r),'d1bba1')
 for s in [-1,1]:
  box(1.217*s,-3.36,.452,.092,3.669,13.217,'b7a283')
  box(1.192*s,-3.34,.455,.076,1.014,13.239,'796f62')
  box(1.189*s,-2.321,.456,.082,.061,13.244,'988972')
  box(1.187*s,.114,.438,.116,.135,13.222,'c7b59d')
  box(1.209*s,-3.016,-12.599,.143,3.339,.201,'bda787')
  box(1.149*s,-2.983,.49,.088,3.149,.204,'775438')
  for j in [0,1,2]:
   # Small pools of occlusion around the transverse lintels.
   box(1.169*s,-2.853,-2.682-3.55*j,.081,3.034,.137,'ad997d')
 box(0,.222,.451,2.38,.096,13.176,'cbb79a')
 box(0,.187,-12.615,2.592,.161,.181,'c2ab8b')
 for j in [0,1,2]:box(0,.106,-2.69-3.55*j,2.32,.132,.191,'b0997e')
 def floor(X,Z):return (X,-2.910-.0246*X-.01406*Z,Z)
 for j in range(63):
  z=.49-j*.211
  for i in range(9):
   l=-1.157+i*.257;r=l+.252
   quad(floor(l,z),floor(r,z),floor(r,z-.206),floor(l,z-.206),['847b6b','9b8e79','8f8372','8c8376','91867a'][(j*19+i*i+j*i)%5])
 flush('K8_CourtyardPassage')
 # Off-white semicircular board over the entry with a straight bottom.
 for i in range(36):
  def pt(t):return (1.102*math.cos(t),.133+.856*math.sin(t),.629)
  tri([(0,.133,.629),pt((i+1)*math.pi/36),pt(i*math.pi/36)],'eae5da')
 sign(13,0,.179,1.672,.508,'eae5da',[('PUB','Sans-Bold',.5,.205,.28,'534949'),('Blue Velvet','Serif-Italic',.5,.635,.547,'3a3748')],.648)
 sign(14,-5.896,.337,5.706,.625,'e7d4a9',[('APTEKA słoneczna','Sans-Bold',.5,.468,.713,'25523b')],.571)
 for d in [0,1]:
  box(-9.171,.618-.217*d,.601,.546-.427*d,.119+.427*d,.119,'f08c31')
 sign(15,9.968,-.198,2.202,.376,'f2eddb',[('TRENDY OUTLET','Sans-Bold',.5,.44,.628,'40352d')],.445)
 for X,W in [(-2.72,1.86),(3.15,1.54),(10.19,2.53)]:
  bot=-2.6-.0246*(X+13.54)
  y=bot+.643
  box(X,y,.341,W-.214,.088-y,.052,'394447' if X<0 else '3b3431')
  for side in (-1,1):
   box(X+side*(W*.5-.135),y,.425,.046,.183-y,.076,'553b2d')
  box(X,y,.428,W-.184,.063,.099,'533e2a')
  if X<0:
   for j in range(4):
    Y=y+.07+j*.453
    box(X,Y,.391,W-.29,.04,.05,'bcb097')
    for i in range(8):
     box(X+(i-3.5)*.177,Y+.041,.389,.137,.192+.045*((i+j)%3),.045,['ebe5ca','b8d09d','f2ce88'][(i+j*j)%3])
   box(X,-.457,.417,W-.24,.147,.05,'80a765')
   box(X,-.293,.416,W-.24,.057,.05,'e4a048')
  else:
   box(X,y+.117,.367,W-.388,1.737,.024,'66574f')
   for j in range(3):
    dx=(j-1)*W*.237
    col=['d7bd9e','83564b','beab94'][j]
    beam(X+dx-.164,y+1.23,X+dx,y+1.39,.404,.119,.047,col)
    beam(X+dx+.164,y+1.23,X+dx,y+1.39,.404,.119,.047,col)
    box(X+dx,y+.621,.408,.242,.733,.033,col)
   box(X,y+1.56,.419,W-.332,.029,.035,'b19a7f','metal')
   if W<2:box(X,-.178,.422,W-.24,.276,.047,'ece4ce')
  box(X,y,.435,.047,2.16,.084,'5a4735')
 for s in [-1,1]:
  for j in range(2):box(6.286+s*.905,-2.994,.794-j*.551,.045,.995,.045,'4b4039','metal')
  box(6.286+s*.905,-2.048,.865,.045,.049,.731,'50453d','metal')
 for X,W in [(-9.1,3.54),(-4.98,1.386)]:
  box(X,-2.16,.449,W-.137,.136,.038,'709154')
  box(X,-2.237,.45,W-.137,.055,.038,'e6a14a')
 for X,Y,col in [(-1.596,-.38,'45745c'),(1.754,-.959,'715142')]:
  box(X,Y,.556,.261,.345,.143,col)
  box(X,Y+.135,.567,.212,.038,.045,'e9d8bd')
 flush('K8_Stores')
exec(compile((root/'court.py').read_text(encoding='utf8'),'court.py','exec'))
exec(compile((root/'museum.py').read_text(encoding='utf8'),'museum.py','exec'))
exec(compile((root/'twelve.py').read_text(encoding='utf8'),'twelve.py','exec'))
exec(compile((root/'fourteen.py').read_text(encoding='utf8'),'fourteen.py','exec'))
exec(compile((root/'e92.py').read_text(encoding='utf8'),'e92.py','exec'))
exec(compile((root/'sixteen.py').read_text(encoding='utf8'),'sixteen.py','exec'))
exec(compile((root/"next.py").read_text(),"next.py","exec"))
if __name__=='__main__':
 edit(sys.argv[1]);shops();gate();details();build4();build6();build8();square8();rear8();museum();twelve();fourteen();e92();sixteen();nextfront();finish()
