# 128E, survey July 2024. Units in metres along facade, vertical, outward.
def frame14(j):
 return [(np.array([-166.51,0,103.01]),axes(-22.43,12.76),math.hypot(22.43,12.76)),(np.array([-160.47,0,114.11]),axes(-6.04,-11.10),math.hypot(6.04,11.1))][j]
orn14=[[],[]]
def strip14(n,v,idx,col):
 mask=np.zeros(len(idx),bool)
 for j in [0,1]:
  B,M,L=frame14(j)
  p=((v-B)@M.T)[idx];lo=p.min(1);hi=p.max(1);mid=(lo+hi)*.5
  wall=(lo[:,0]>-.003)&(hi[:,0]<L+.003)&(lo[:,2]>-.082)&(hi[:,2]<1.02)&(hi[:,1]<4.29)&(lo[:,1]>-7.7)
  if not j and 'render' in n:
   for r,x in enumerate((8.772,5.418)):
    sel=wall&(lo[:,0]>x-1.21)&(hi[:,0]<x+1.21)&(lo[:,1]>-1.024)&(hi[:,1]<.002)
    for t,c in zip(p[sel],col[idx[sel,0],:3]):
     if np.linalg.norm(np.cross(t[1]-t[0],t[2]-t[0]))<1e-7:continue
     orn14[r].append(((t-[x,0,0])*[.904,1,1],bytes(np.rint(np.clip(c,0,1)**.45455*255).astype('u1')).hex()))
  mask|=wall
 return mask
cream14='e6dfce'
axis14=[1.87,4.65,7.54,10.40,13.15,15.92,18.66,21.36,24.02]
def arch14(x,y,w,r,z,c):
 for d,a,th in ((0,0,.109),(.055,.078,.054),(.084,.129,.036)):
  for k in range(20):
   l=k*.1-1;t=l+.1
   beam(x+l*(w*.5+d),y+a+r*(1-l*l),x+t*(w*.5+d),y+a+r*(1-t*t),z+d,th,.198+d,c)
def window14(x,i,side=False,blind=False):
 col=cream14
 if not blind:
  box(x,-.018,.117,1.43,2.597,.098,'263338','glass')
  for s in (-1,1):
   box(x+s*.677,-.018,.217,.078,2.59,.131,'513c30')
   box(x+s*.323,1.915,.125,.563,.58,.013,'35434a','glass')
  box(x,1.82,.218,1.364,.086,.128,'574134')
  box(x,2.49,.215,1.403,.094,.126,'533d2e')
  box(x,-.02,.216,.063,2.556,.103,'523b2e')
  if not side and i in (0,1,3,4,6,8):
   box(x,-.006,.132,1.31,1.794,.011,['624942','9c9480','5e5347','655547','5d5a50','5e564c','87775f','514946','463e35'][i])
   for s in (-1,1):
    for k in range(3):box(x+s*.326,.51+.11*k,.141,.32 if k==1 else .432,.029,.01,'cebfa2')
 else:box(x,-.013,.301,1.428,2.59,.215,'d6c39c')
 for s in (-1,1):
  box(x+s*.781,-.061,.427,.141,2.684,.336,col)
  box(x+s*.875,-.031,.453,.051,2.641,.141,'d0c0a3')
  box(x+s*.752,-.051,.473,.038,2.68,.112,'eee6d4')
 for y,w,h,z in [(2.532,1.8,.136,.438),(2.63,1.928,.078,.492),(-.143,1.904,.112,.512),(-.056,1.976,.051,.591)]:
  box(x,y,z,w,h,z-.112,col if y!=-.056 else '796955')
 if i%2==0:arch14(x,2.72,1.879,.306,.507,col)
 else:
  box(x,2.714,.511,1.889,.083,.231,col)
  box(x,2.797,.566,1.982,.064,.276,col)
 if not side:
  for t,c in orn14[i%2]:tri(t+[x,0,0],c)
  box(x,3.376,.397,.811,.372,.099,'56483e')
  for k in range(8):box(x+(k-3.5)*.095,3.376,.439,.018,.37,.056,'9f917e','metal')
  for y in (3.344,3.732):box(x,y,.452,.91,.057,.147,col)
def course14(L,side,slots):
 for y,h,d,c in [(-1.382,.115,.459,'d9c6a9'),(-1.269,.162,.52,cream14),(-1.107,.046,.576,'f0e9dc'),(-.188,.088,.366,cream14),(2.524,.134,.37,cream14),(3.862,.188,.441,cream14),(4.05,.095,.553,'d0bc9d'),(4.145,.077,.632,cream14)]:
  box(L*.5,y,d,L,h,d-.183,c)
 l=0
 for x,w,b,t in slots+[(L,0,0,0)]:
  a=x-w*.5
  for k in range(10):box((l+a)*.5,-4.985+k*.352,.346,a-l,.012,.017,'a7816c')
  l=x+w*.5
 if not side:
  for x,X in zip(axis14,axis14[1:]):
   for t in np.arange(x+.987,X-.934,.127):beam(t,2.538,t+.066,2.65,.397,.032,.036,'a49580')
def plinth14(L,side,doors):
 def g(x):
  if side:return -4.846-.018*x+(.12 if x>8.66 else 0)
  return float(np.interp(x,np.linspace(0,L,15),[-4.973,-5.027,-5.08,-5.131,-5.182,-5.232,-5.28,-5.328,-5.37,-5.404,-5.432,-5.462,-5.492,-5.51,-5.543]))
 cuts=sorted([0,L]+[x+s*w*.5 for x,w in doors for s in (-1,1)]+[k*L/56 for k in range(1,56)])
 for a,b in zip(cuts,cuts[1:]):
  if any(abs(.5*(a+b)-x)<w*.5 for x,w in doors):continue
  quad((a,g(a)-.45,.376),(b,g(b)-.45,.376),(b,g(b)+.342,.376),(a,g(a)+.342,.376),'65463a')
  beam(a,g(a)+.349,b,g(b)+.349,.397,.048,.118,'81604b')
 return g
def stucco14(L,slots,y,h,c):
 left=0
 for x,w,b,t in slots+[(L,0,y,y)]:
  l=x-w*.5
  assert l>left
  box((left+l)*.5,y,.341,l-left,h-y,.336,c)
  if w>0:
   if b>y:box(x,y,.341,w,b-y,.336,c)
   if t<h:box(x,t,.341,w,h-t,.336,c)
  left=x+w*.5
def market14(i,x,w,y,t):
 c='543b30' if i!=5 else '8b4324'
 box(x,y,.103,w,t-y,.091,'273439','glass')
 for s in (-1,1):
  box(x+s*(w*.5-.039),y,.264,.078,t-y,.198,c)
  box(x+s*(w*.5+.046),y-.04,.392,.092,t-y+.105,.121,'e0c3ab')
 box(x,t,.409,w+.244,.092,.183,'e6c8ae')
 box(x,t-.098,.228,w,.098,.16,c)
 box(x,t-.58,.244,w,.081,.164,c)
 box(x,y-.07,.42,w+.14,.129,.367,'aa8b74')
 box(x,y,.21,w,.12,.143,c)
 if i in (0,3,5,7,9):
  box(x,y+.075,.211,w-.125,.52,.143,c)
  box(x+.32*w,y+.803,.302,.044,.487,.208,'ba9c67','metal')
  for h in (.822,1.235):box(x+.32*w,y+h,.29,.098,.06,.098,'c0a974','metal')
  box(x,y+1.48,.121,w*.413,.232,.025,'dbccb5')
  if i==5:
   box(x,y+.568,.124,w-.16,t-y-1.21,.029,'904128')
   for k in range(3):box(x,y+1.56+k*.148,.159,.835,.042,.034,'ecbc73')
 elif i in (6,8):
  for row in [0,1]:
   h=y+.27+.692*row
   box(x,h,.249,w-.145,.064,.172,'d7c6ab')
   for k in range(6):
    X=x+w*(k-2.5)*.142
    H=.26+.084*(k in [2,3])
    box(X,h+.064,.181,.235,H,.068,'e2d4b8')
    for s in [-1,1]:beam(X,h+.095,X+s*.089,h+H,.202,.019,.022,'dbad50','metal')
    box(X,h+.08,.218,.048,.065,.037,'d9a64a','metal')
 elif i==1:
  for a in range(4):
   for j in range(7):box(x+(j-3)*.233,y+.204+a*.302,.18,.196,.23,.062,['9a6b45','d1bd9b','71463b','72786a'][(a+j)%4])
 else:
  for s in [-1,1]:dress12(x+w*.21*s,y+.154,(i+(s>0))%6)
def corner14():
 # Align the existing 12 cm difference over the full width of the pedestrian path.
 def p(x,z,h=0):return (x,-4.889+.032*z+.051*(x-8.38)+h,z)
 l,r=6.3,8.41
 a,b=.056,3.124
 solid('UrszulanskaApron',[np.array(p(x,z,h))@R+A for x in (l,r) for z in (a,b) for h in (0,-.222)])
 quad(p(l,b),p(r,b),p(r,a),p(l,a),'978d7b')
 quad(p(l,b,-.151),p(r,b,-.151),p(r,b),p(l,b),'928671')
 for k in range(8):
  for t in range(12):
   x=l+k*(r-l)/8;X=x+(r-l)/8-.004;z=a+t*(b-a)/12;Z=z+(b-a)/12-.004
   quad(p(x,Z,.003),p(X,Z,.003),p(X,z,.003),p(x,z,.003),['b7ae9f','b8afa0','b3aa9a','b7ad9e'][(k*7+t*t+3*t*k)%4])
def fourteen():
 global A,R
 assert list(map(len,orn14))==[1514,1178]
 for j in [0,1]:
  A,R,L=frame14(j)
  xs=axis14 if not j else [2.3,10.64]
  stucco14(L,[(x,1.428,-.018,2.573) for x in xs],-1.18,4.173,'d7c6a0')
  for i,x in enumerate(xs):window14(x,i if not j else 0,j,j and i==1)
  sections=[(1.63,.98),(3.68,1.92),(7.13,2.7),(9.72,1.19),(12.16,1.92),(14.61,1.59),(17.36,2.81),(20.36,1.18),(23.43,2.85)] if not j else [(2.18,1.24)]
  g=plinth14(L,j,[p for i,p in enumerate(sections) if i in (0,3,5,7)])
  slots=[]
  for i,(x,w) in enumerate(sections):
   y=g(x)+(.073 if i in (0,3,5,7) else .522)
   slots.append((x,w,y,-1.994))
   market14(i if not j else 9,*slots[-1])
  stucco14(L,slots,-6.11,-1.18,'dabca6')
  course14(L,j,slots)
  if not j:
   for row,x,w,s,c,f,sub in [(20,2.65,3.54,'KANTOR','dabca6','263f77','LIBERTY'),(21,3.68,1.746,'TABAK','d4a756','472c19',''),(22,8.29,4.1,'megabrand','27262a','f1ede4','SHOP'),(23,12.12,1.97,'WANA','353236','e6cf99','BUTIK'),(24,14.61,2.47,'SKUP - SPRZEDAŻ','dd8047','38211b','ZŁOTO - SREBRO'),(25,18.75,5.08,'OBRĄCZKI ŚLUBNE','dabca6','493531',''),(26,23.43,2.87,'Jubiler','dabca6','624220',''),(27,.52,.363,'14','333e45','eeeade','')]:
    lines=[(s,'Serif-Bold' if row==26 else 'Sans-Bold',.5,.293 if sub else .46,.546 if sub else .716,f)]
    if sub:lines.append((sub,'Sans-Bold',.5,.793,.35,'cf493c' if row==22 else f))
    sign(row,x,-2.433 if row==21 else -2.296 if row==27 else -1.883,w,.327 if row in (21,27) else .469,c,lines,.297 if row==21 else .407 if row in (20,25,26) else .472)
   flush('K14_Front')
  else:
   box(4.38,-3.727,.433,2.021,1.523,.161,'746255')
   box(4.38,-3.686,.446,1.907,1.436,.078,'cabaa3')
   for k in range(4):box(4.38,-3.417+k*.24,.482,1.64,.073,.072,['717774','93594a'][k%2])
   box(10.301,-4.658,.587,1.453,2.062,.269,'88948b','metal')
   box(10.301,-4.612,.61,.038,1.964,.066,'57645e','metal')
   for y in (-4.362,-2.929):
    for k in range(3):
     for s in (-1,1):box(10.301+s*.354,y+.063*k,.608,.435,.019,.031,'526060')
   for x,y,w,h in [(11.54,-3.63,.712,1.466),(10.64,.47,.912,1.382)]:
    box(x,y,.457,w,h,.173,'e7e2d8')
    for k in range(5):box(x,y+.124+k*.263,.473,w*.85,.087,.038,['985045','427087','5b6661'][k%3])
   box(L-.186,-5.13,.537,.118,9.313,.154,'78604f','metal')
   for k in range(5):box(L-.186,-4.223+k*1.858,.565,.155,.05,.183,'6e5448','metal')
   corner14()
   flush('K14_Urszulanska')
 # Measured roof ridge passes (6.41,6.75,-6.43). Stack position is estimated.
 A,R,L=frame14(0)
 box(6.88,6.16,-5.64,1.065,1.937,.702,'8c4936')
 for k in range(13):
  y=6.76+.102*k
  box(6.88,y,-5.633,1.073,.008,.714,'bc8c75')
  for l in range(3):box(6.477+.265*l+(k%2)*.129,y,-5.631,.009,.101,.715,'b38470')
 box(6.88,8.094,-5.563,1.212,.128,.86,'735043')
 for x in (6.56,6.88,7.2):
  box(x,8.222,-5.846,.254,.198,.278,'a56952')
  box(x,8.42,-5.874,.183,.009,.216,'432b22')
 flush('K14_Chimney')
