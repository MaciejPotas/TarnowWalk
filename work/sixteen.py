# 128D. Preserve the upper floor and most existing consoles.
def frame16():
 return np.array([-188.94,0,115.77]),axes(-26.9,15.60),math.hypot(26.9,15.6)
def strip16(n,v,idx,col):
 B,M,L=frame16()
 p=((v-B)@M.T)[idx];a=p.min(1);b=p.max(1);mid=(a+b)*.5
 wall=(a[:,0]>-.011)&(b[:,0]<L+.012)&(a[:,2]>-.011)&(b[:,2]<.86)
 if '/wall' in n:return wall&(b[:,2]<.008)&(a[:,1]<-6)&(b[:,1]>4)
 if '/lime' in n:return wall&(a[:,1]<-1.6)&(b[:,1]<=-1.554)
 lower=wall&(b[:,1]<-1.625)&(a[:,1]>-6.03)
 if '/rooms' in n:return lower&(mid[:,0]>22)&((mid[:,0]<24)|(mid[:,0]>27))
 if '/metal' in n:return lower&(a[:,0]>19.8)&(b[:,0]<22)
 if '/oak' in n:return lower&((a[:,0]>19.78)&(b[:,0]<24.07)|(a[:,0]>27.03)&(b[:,0]<30.6)|(a[:,0]>14.4)&(b[:,0]<19.05)&(a[:,2]>.45))
 cc=np.round(col[idx[:,0],:3]*255).astype('u1').copy().view('V3').ravel()
 return lower&np.isin(cc,[np.void(bytes.fromhex(c)) for c in ('e2d3bc','bc1006','900f05')]) | (lower&((a[:,0]>19.78)&(b[:,0]<24.07)|(a[:,0]>27.03)&(b[:,0]<30.6))&np.isin(cc,[np.void(bytes.fromhex(c)) for c in ('af987a','614e39','383027')]))
def gallery16(x,w,y,depth,h):
 # Interior visible from pavement only. The original street collision remains in place.
 box(x,y,-depth,w,h,.064,'231d1a')
 for s in (-1,1):
  box(x+s*(w*.5+.032),y,.042,.076,h,depth+.045,'988172')
  box(x+s*(w*.5+.003),y,-.56,.058,h,depth-.5,'695547')
 box(x,y+h,-.002,w,.12,depth,'66513f')
 box(x,y-.103,.34,w,.116,depth+.342,'6a5b4f')
def entry16():
 x=20.96;y=-5.883;h=2.691;r=1.09
 gallery16(x,2*r,y,2.14,h+.02)
 box(x,y+h,.162,2*r,.133,.206,'482e21')
 for k in range(32):
  a=k*math.pi/32;b=(k+1)*math.pi/32
  def p(t,z,R):return (x+R*math.cos(t),y+h+R*math.sin(t),z)
  # Fill only the two corners outside the arch, leaving the fanlight recessed.
  corner=(x+(r if k<16 else -r),y+h+r,.341)
  assert np.cross(np.subtract(p(b,.341,r),corner),np.subtract(p(a,.341,r),corner))[2]>0
  tri([corner,p(a,.341,r),p(b,.341,r)],'dfd5bf')
  tri([(x,y+h,.058),p(b,.058,r),p(a,.058,r)],'2f2723')
  for R,z,d,c in [(r,.29,.12,'4b3426'),(r+.135,.439,.158,'d1bea2'),(r+.232,.505,.042,'eadfcb'),(.44,.215,.052,'78563c')]:
   beam(*p(a,z,R)[:2],*p(b,z,R)[:2],z,d,.165,c)
  if k%4==0:beam(x,y+h,*p(a,0,r)[:2],.205,.038,.102,'896849')
 for s in (-1,1):
  box(x+s*1.163,y,.436,.154,h+.025,.211,'d1bda0')
  box(x+s*1.246,y,.493,.045,h,.21,'f1dfbf')
  box(x+s*1.139,y+h-.14,.501,.284,.162,.302,'e2d0b4')
  box(x+s*1.037,y,.333,.108,h,.239,'563b2c')
 # Left leaf, inset raised panels and brass pull.
 box(x-.547,y+.027,.212,1.077,h-.046,.144,'5d3b2a')
 for k in range(3):
  b=y+.181+k*.797
  box(x-.547,b,.243,.84,.708,.053,'3f291d')
  box(x-.547,b+.058,.255,.73,.583,.036,'76513a')
  box(x-.547,b+.103,.271,.638,.493,.035,'62422e')

 # Open leaf rotated into the recess about right hinge.
 for k in range(12):
  t=k/12;T=t+.083
  def vert(t,h):return (x+1.009-.396*t,y+h,.171-.907*t)
  quad(vert(T,.04),vert(t,.04),vert(t,2.652),vert(T,2.652),'533723' if k%2 else '644530')
 sign(31,20.91,-1.823,1.23,.181,'302824',[('OSKAR','Sans-Regular',.5,.447,.821,'e8794e')],.487)
 for X in (19.226,23.931):
  box(X,-3.39,.471,.268,.222,.145,'344958')
  beam(X-.066,-3.342,X-.066,-3.22,.483,.017,.024,'f5f1da')
  beam(X-.101,-3.259,X-.066,-3.222,.482,.017,.024,'f5f1da')
  for a,b,c,d in [(.076,.097,.012,.097),(.012,.097,.012,-.027),(.012,-.027,.082,-.027),(.082,-.027,.082,.038),(.082,.038,.012,.038)]:
   beam(X+a,-3.319+b,X+c,-3.319+d,.482,.017,.025,'f5f1da')
def steps16():
 x=28.96;y=-6.001
 gallery16(x,1.34,y,2.31,3.719)
 for k in range(5):
  box(x,y+k*.146,.398-k*.307,1.318,.147,.329,'938879')
  box(x,y+.115+k*.146,.411-k*.307,1.32,.031,.07,'b9af9d')
 box(x,y+.597,-1.133,1.341,.133,1.184,'7f7363')
 for s in (-1,1):
  X=x+s*.574
  box(x+s*.734,y,.408,.128,3.761,.237,'d7c6a9')
  for k in [0,2,4]:box(X,y+.139+k*.146,.243-k*.307,.033,.867,.036,'39302a','metal')
  for k in range(14):box(X,y+.974+k*.052,.317-k*.11,.044,.069,.128,'433b31','metal')
 box(x,-2.33,.429,1.669,.14,.204,'dfd1b8')
def sixteen():
 global A,R
 A,R,L=frame16()
 # Remove the old solid backing only at the two visible recesses.
 for l,r in [(0,19.87),(22.05,28.29),(29.63,L)]:box((l+r)*.5,-7.42,-.017,r-l,5.864,.049,'ad977c')
 box(L*.5,-1.556,-.032,L,5.671,.053,'ae997f')
 box(20.96,-3.193,.012,2.186,1.635,.039,'dfd5bf')
 box(28.96,-2.282,.009,1.352,.73,.031,'decdb7')
 slots=[(4.61,7.63,-5.281,-2.16),(10.94,1.64,-5.79,-2.15),(13.265,.954,-5.37,-2.35),(16.75,4.269,-5.455,-2.18),(20.96,2.18,-5.886,-2.102),(25.58,1.744,-5.291,-2.313),(28.96,1.34,-6.004,-2.282)]
 stucco14(L,slots,-7.48,-1.556,'dfd5bf')
 for l,r in [(0,10.12),(11.76,19.87),(22.05,28.29),(29.63,L)]:
  box((l+r)*.5,-6.57,.352,r-l,1.038,.14,'968673')
 entry16();steps16()
 for s in (-1,1):
  box(25.58+s*1.161,-5.958,.534,.274,3.859,.28,'ddcdb7')
  box(25.58+s*1.161,-2.225,.664,.435,.169,.364,'e5d6be')
 for k in range(24):
  def pt(i):return (24.47+2.22*i/24,-1.951-.261*math.sin(math.pi*i/24))
  beam(*pt(k),*pt(k+1),.573,.044,.12,'a59072')
 sign(30,0,0,4.42,.451,'dfd5bf',[('GERRY WEBER','Sans-Regular',.5,.477,.813,'312820')],artonly=True)
 top=(30*256+5)/8192;bot=top+246/8192
 quad((14.54,-2.112,.357),(18.96,-2.112,.357),(18.96,-1.661,.357),(14.54,-1.661,.357),'ffffff','paint',[(.018,bot),(.982,bot),(.982,top),(.018,top)])
 # Two low jewellery trays below the right balcony, deliberately neutral.
 for k in range(2):
  box(25.58,-5.191+.428*k,.219,1.597,.042,.116,'756753')
  for l in range(5):
   box(25.58+(l-2)*.303,-5.149+.428*k,.178,.207,.19+.046*((k+l)%2),.052,'95846b')
 for k in range(3):
  X=15.48+k*1.273
  box(X,-5.35,.143,1.201,2.51,.026,['9d9180','b2a58b','9e8d77'][k])
  box(X,-5.383,.212,1.226,.146,.11,'715642')
  dress12(X,-5.21,[2,5,0][k])
 for k in range(3):
  X=2.125+2.472*k
  box(X,-5.223,.139,2.332,2.411,.026,'535548')
  for j in range(3):
   box(X,-5.132+j*.69,.219,2.321,.056,.11,'a99e7f')
   for i in range(7):
    box(X+(i-3)*.304,-5.071+j*.69,.169,.245,.21+((i+k*j)%4)*.078,.028,['c3b792','a59167','627871','7c6449','847557'][(i*3+j+k)%5])
 flush('K16_Front')
