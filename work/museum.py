# 1290. Use the actual wall plane from the 62w/Photo01 assembly. It differs from
# the nominal GML rear segment by up to 33 cm. +X points east, +Z to the garden.
AM=np.array([-116.228,0,115.712])
RM=axes(31.302,-17.58)
def museum():
 global A,R
 A,R=AM,RM
 def grade(x,z):
  return .0282857*(A[0]+x*R[0,0]+z*R[2,0])-.120573
 def point(x,z,lift=.013):return (x,grade(x,z)+lift,z)
 def flat(x1,x2,z1,z2,c,h=.013):
  quad(point(x1,z2,h),point(x2,z2,h),point(x2,z1,h),point(x1,z1,h),c)
 def block(name,pts):solid(name,[np.array(p)@R+A for p in pts])
 # Loop in gravel, stone edging and matching access paths. Ground is continuous.
 cx,cz=2.3,-24.47
 rng=np.random.default_rng(1290)
 def pos(t,w):return cx+math.sin(t)*(7.65+w),cz+math.cos(t)*(7.40+w)
 def edge(x,z,v,w,width,col,h):
  m=math.hypot(v-x,w-z);a=(w-z)*width/(2*m);b=(x-v)*width/(2*m)
  quad(point(x+a,z+b,h),point(x-a,z-b,h),point(v-a,w-b,h),point(v+a,w+b,h),col)
 for i in range(144):
  t=i*math.pi/72;s=(i+1)*math.pi/72
  # Close the lawn across the former hardscape seam. Check orientation independently of CPU shading.
  tri([point(cx,cz,.012),point(*pos(s,-1.13),.012),point(*pos(t,-1.13),.012)],'838858')
  for d,e,h,c in [(-1.14,-1.03,.026,'a19478'),(-1.03,1.03,.014,'c3b699'),(1.03,1.14,.026,'96896d')]:
   # Clockwise ring seen from above.
   a,b=pos(t,d),pos(s,d);f,g=pos(t,e),pos(s,e)
   quad(point(*a,h),point(*f,h),point(*g,h),point(*b,h),c)
 for x,z,X,Z in [(0,-11.98,2.3,-17.13),(2.3,-31.74,.01,-33.5)]:
  edge(x,z,X,Z,2.28,'c4b799',.032)
 for j in range(2500):
  x,z=pos(rng.uniform(0,math.tau),rng.uniform(-1,1))
  w=rng.uniform(.012,.036)
  flat(x-w,x+w,z-w*.63,z+w*.63,['b7aa8f','a79b83','938772','d6c9ac'][j%4],.021)
 for j in range(1200):
  a=rng.uniform(0,math.tau);r=math.sqrt(rng.uniform(0,1))
  x=cx+6.46*r*math.cos(a);z=cz+6.21*r*math.sin(a)
  w=rng.uniform(.012,.036)
  flat(x-w,x+w,z-w*.63,z+w*.63,['85895f','797e50','929562'][j%3],.016)
 for items in layers.values():
  for pts,_,_ in items:
   v=np.array(pts)
   assert np.cross(v[2]-v[0],v[1]-v[0])[1]>0
 flush('K10_GravelLoop')
 # West and east portions represented only where windows are documented.
 floor=grade(0,0)+.46
 for a,b in [(-17.92,-.97),(.97,17.92)]:
  quad(point(a,.036,-.1),point(b,.036,-.1),(b,-2.61,.036),(a,-2.61,.036),'8c8a83')
  box((a+b)/2,-2.638,.069,b-a,.055,.086,'b4b1a5')
 for x in [-15.1,-11.45,-8.35,-5.02,-2.6,3.,6.25]:
  y=floor+.66
  box(x,y-.05,.055,1.225,1.54,.083,'726c5c')
  for i in (-1,1):
   for j in range(3):
    box(x+i*.265,y+j*.48,.074,.498,.456,.034,['394449','465458','546362'][j])
  for dx in (-.547,0,.547):box(x+dx,y-.016,.137,.063,1.48,.085,'deddd2')
  for j in range(4):box(x,y-.023+.48*j,.143,1.145,.046,.078,'e5e3d8')
  box(x,y-.12,.246,1.36,.108,.269,'d8d6ca')
  box(x,y+1.452,.142,1.269,.09,.158,'e5e3d8')
 for x in (-13.6,-7.01,4.62):
  box(x,-2.991,.073,.484,.248,.082,'383734')
  for i in range(-3,4):box(x+i*.06,-2.985,.082,.021,.236,.024,'64625c','metal')
 # The doors close at the surveyed masonry line. Do not imply access into an empty model.
 box(0,floor,.084,1.855,2.49,.129,'42372d')
 for side in (-1,1):
  x=.411*side
  box(x,floor,.127,.805,2.341,.058,'704b2b')
  for j in range(17):
   h=floor+.114+.124*j
   beam(side*.058,h,side*.742,h+.153,.147,.112,.026,['966635','875830','986d45','885b32'][j%4])
  for dx in [.039,.78,.89]:box(side*dx,floor,.184,.073,2.373,.094,'734926' if dx<.8 else '9c7348')
  for y in [floor+.045,floor+1.075,floor+2.27]:box(x,y,.192,.784,.074,.083,'a17140')
  box(.145*side,floor+.927,.24,.048,.179,.064,'352e27','metal')
  box(.183*side,floor+1.052,.273,.156,.036,.043,'ba9759','metal')
 box(0,floor+2.319,.219,1.942,.158,.239,'82572f')
 box(0,floor+2.478,.284,2.01,.062,.293,'634223')
 for j in range(3):
  z=.54+j*.331
  top=floor-.148*j
  box(0,-3.622,z,2.27,top+3.622,z+.033,'a19a8b')
  box(0,top-.046,z+.025,2.29,.046,.321,'c0b9a9')
 # Continuous support under the visible stone stairs.
 block('MuseumStairs',[(x,y,z) for x in [-1.12,1.12] for z in [0,.45,1.44] for y in [-3.88,floor if z<.5 else grade(x,z)-.014]])
 z0,z1=.1,1.35
 y0,y1=grade(-8.24,.65)-.019,floor
 def ramp(x):return y0+(y1-y0)*(x+8.24)/7.12
 for i in range(22):
  l=-8.24+i*7.12/22;r=l+7.12/22-.004
  quad((l,ramp(l),z1),(r,ramp(r),z1),(r,ramp(r),z0),(l,ramp(l),z0),'bcb6a6')
  quad(point(l,z1,-.12),point(r,z1,-.12),(r,ramp(r),z1),(l,ramp(l),z1),'a59e8e')
 block('MuseumRamp',[(x,y,z) for x in [-8.24,-1.12] for z in [z0,z1] for y in [-3.91,ramp(x)]])
 for x in np.linspace(-8.17,-1.141,13):box(x,ramp(x),1.361,.038,.901,.047,'373631','metal')
 for h in [.18,.87]:
  beam(-8.17,ramp(-8.17)+h,-1.14,ramp(-1.14)+h,1.387,.046,.072,'36342f','metal')
 block('MuseumRampRail',[(x,y,z) for x in [-8.17,-1.14] for z in [1.315,1.397] for y in [ramp(x)-.06,ramp(x)+.91]])
 # Side handrails. The west side is open for entry from the ramp.
 for z in [.22,.59,.93,1.245]:
  y=floor-.426*(z-.22)
  box(1.123,y-.088,z,.046,1.017,.046,'393732','metal')
 for h in [.22,.887]:
  for side in (-1,1):
   a=1.124+side*.029
   quad((a,floor+h,.22),(a,floor+h-.438,1.245),(a,floor+h-.386,1.245),(a,floor+h+.052,.22),'36342f','metal')
 block('MuseumStairRail',[(x,y,z) for x in [1.082,1.169] for z in [.21,1.24] for y in [-3.7,floor+.92]])
 # Under-eave boards and water goods.
 for x in np.arange(-17.75,17.95,.408):
  box(x,-.154,.632,.401,.067,.652,'816446')
 box(0,-.17,.758,36.57,.106,.137,'493c33','metal')
 for x in (-12.64,12.07):
  y=grade(x,.153)
  box(x,y,.162,.116,-.206-y,.138,'634637','metal')
  for h in [-2.45,-.91]:box(x,h,.178,.14,.059,.148,'46372f','metal')
  box(x,-.284,.747,.112,.115,.684,'573a2d','metal')
 # Shallow eyebrow dormer. Follow the actual roof profile at its rear seam.
 for j in range(36):
  def peak(x):return .864+.935*max(.0001,1-(x/1.696)**2)**.71
  a=(j-18)*1.695/18;b=(j-17)*1.695/18
  quad((a,.792,.205),(b,.792,.205),(b,peak(b),.205),(a,peak(a),.205),'d5d3c7')
  for m in range(6):
   t=m/6;s=(m+1)/6
   def skin(x,t):return (x,peak(x)+.098+(2.342-peak(x)-.098)*t,.233-1.719*t)
   quad(skin(a,t),skin(b,t),skin(b,s),skin(a,s),['66594e','594c40','615447'][m%3],'metal')
  beam(a,peak(a)+.045,b,peak(b)+.045,.242,.099,.156,'59483b')
  if abs(a)<1.07 and abs(b)<1.07:
   quad((a,.864,.233),(b,.864,.233),(b,peak(b)-.229,.233),(a,peak(a)-.229,.233),'38464d')
 box(0,.841,.301,2.06,.078,.164,'d0cfc5')
 for i in (-1,0,1):box(i*.58,.878,.26,.055,.71-.148*abs(i),.079,'d8d5c8')
 flush('K10_RearPortal')
 for j in range(45):
  z=j*.232
  w=17.88 if j<15 else 1.24
  x=-w
  while x<w-.035:
   r=min(w,x+rng.uniform(.198,.362))
   flat(x+.005,r-.005,z+.004,z+.225,['948879','a79885','ae9f8c','897e6f','928371'][rng.integers(5)],.014)
   x=r
 flush('K10_Cobbles')
