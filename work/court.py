# Geometry helpers from facade.py. X increases to the observer's right, Z faces outward.
def axes(dx,dz):
 u=np.array([dx,0,dz])/math.hypot(dx,dz)
 return np.array([u,[0,1,0],[-u[2],0,u[0]]])
def solid(name,coords):
 plan.setdefault('solids',[]).append(dict(id=name,points=np.array(coords).tolist()))
def square8():
 global A,R
 A=np.array([-110.715,0.,68.792]);R=axes(5.92,11.39)
 for a,b,y,Y in [(0,3.166,11.316,13.056),(3.166,6.414,13.056,14.836),(6.414,12.836,14.836,11.306)]:
  quad((a,-3.9,.015),(b,-3.9,.015),(b,Y,.015),(a,y,.015),'ddc59c')
  beam(a,y,b,Y,.106,.114,.186,'66594b','metal')
  beam(a,y-.102,b,Y-.102,.064,.089,.111,'b29d7c')
 l=12.836
 quad((0,-3.87,.047),(l,-3.87,.047),(l,-2.58,.047),(0,-2.75,.047),'756f67')
 beam(0,-2.75,l,-2.58,.074,.054,.084,'968d80')
 # Covered landing. Preserve the sidewalk at grade until a cellar model is available.
 box(5.12,-3.29,.138,1.58,2.184,.175,'332f27')
 for i in [-1,1]:
  box(5.12+i*.369,-3.19,.171,.683,1.95,.062,'474847')
  box(5.12+i*.369,-2.99,.179,.592,1.474,.031,'283232')
 sign(16,5.12,-.184,2.331,.543,'245388',[('TELEFONY','Sans-Bold',.5,.225,.412,'eeeeea'),('KOMÓRKOWE','Sans-Bold',.5,.69,.371,'eeeeea')],.142)
 for x in [3.97,6.27]:
  box(x,-3.41,2.293,.277,.717,2.291,'8e8980')
  box(x,-2.731,2.325,.325,.099,2.315,'b1a99c')
  for j in range(10):box(x,-2.643,.136+j*.229,.029,.664,.033,'403e35','metal')
  box(x,-2.034,2.246,.065,.064,2.183,'413c32','metal')
  box(x,-2.71,2.167,.081,1.789,.081,'484637','metal')
 for j in range(15):
  z=.182+.158*j
  box(5.12,-.796-.096*z,z,2.698,.063,.17,'545758','metal')
  box(5.12,-.744-.096*z,z,2.741,.021,.022,'767877','metal')
 box(5.12,-1.087,2.431,2.785,.14,.123,'393833','metal')
 solid('StairGuard',[A+np.array([x,y,z])@R for x in [3.823,6.417] for z in [0.,2.307] for y in [-3.6,-.83]])
 flush('K8_MuseumGable')
 # OSM way 1032365483. Independent kiosk and two-stage roof.
 q=np.array([[-116.421,0,76.216],[-117.734,0,74.004],[-115.365,0,72.551],[-114.050,0,74.819]])
 C=q.mean(0);g=-3.399
 solid('KioskBody',[pt+[0,y,0] for pt in q for y in [g-.24,g+2.55]])
 for i in range(4):
  a,b=q[(i+1)%4],q[i]
  A=(a+b)*.5+[0,g,0]
  R=axes(*(b-a)[[0,2]])
  w=np.linalg.norm(b-a)
  assert (A-C)@R[2]>1.
  box(0,-.192,.04,w,.437,.156,'827869')
  box(0,.222,.085,w,.746,.161,'793027')
  box(0,.972,.012,w,1.55,.059,'415359')
  for j in range(3):
   for k in range(3):
    x=(j-1)*(w-.116)/3
    box(x,.98+.512*k,.029,(w-.116)/3-.04,.473,.021,['506266','586463','475150','38484b'][(i+j+k)%4])
  for j in range(4):
   box((j-1.5)*(w-.102)/3,.201,.106,.09,2.378,.135,'a13024','metal')
   box(0,.931+j*.514,.125,w,.066,.094,'aa3b29','metal')
  box(0,2.521,.142,w+.176,.067,.196,'50453a')
  if i==1:
   sign(17,0,.32,w-.23,.546,'253936',[('TELEFONY','Sans-Bold',.5,.224,.437,'efd060'),('KOMÓRKOWE','Sans-Bold',.5,.704,.363,'f2d775')],.163)
  if i==0:
   box(0,.376,.129,w-.312,.428,.071,'7994a5')
   for k in range(3):box(0,.483+k*.091,.137,w*(.66-.1*k),.029,.025,'dedccb')
  def ring(p,s,h):return tuple((C+(p-C)*s+[0,g+h,0]-A)@R.T)
  for s,t,y,Y,c in [(1.092,.56,2.56,3.156,'8899a5'),(.56,.56,3.156,3.568,'b3c2c1'),(.56,.62,3.568,3.63,'84877b')]:
   quad(ring(a,s,y),ring(b,s,y),ring(b,t,Y),ring(a,t,Y),c,'metal')
  tri([ring(a,.62,3.63),ring(C,0,4.04),ring(b,.62,3.63)],'7d8b91','metal')
  z=ring(a,.56,3.156)[2]+.035
  for j in [-1,0,1]:box(w*.27*j,3.15,z,.048,.431,.063,'62675f','metal')
  box(0,3.131,z+.03,.61*w,.064,.102,'666a61','metal')
  if i==0:box(0,3.99,ring(C,0,4.)[2]+.039,.078,.157,.078,'4c4a43','metal')
  flush('Kiosk_'+str(i))
def rear8():
 global A,R
 # Widths and elevations from the visible openings of E5C4-K8 on the 2012 imagery.
 def pane(x,y,w,h,tone='d8d5c6',n=2):
  box(x,y,.066,w+.108,h+.093,.064,'a8a497')
  box(x,y,.082,w,h,.043,'353535')
  for j in range(n):
   dx=x+w*((j+.5)/n-.5)
   box(dx,y+.061,.096,w/n-.065,h-.123,.036,'314655' if j==0 else '495964')
   box(dx,y+h*.687,.098,w/n-.069,h*.264,.034,'59686a')
  for j in range(n+1):box(x+w*(j/n-.5),y,.128,.057,h,.061,tone)
  for yy in (y,y+h*.661,y+h):box(x,yy,.13,w+.067,.06,.062,tone)
  box(x,y-.1,.214,w+.186,.094,.222,'a8a69e')
 def deck(start,end,d,railend):
  for y in [1.43,6.21]:
   box((start+end)/2,y-.169,d,end-start,.169,d+.021,'a8a7a1')
   box((start+railend)/2,y-.097,d+.017,railend-start,.089,.056,'bebfb9')
   for k in [y+.09,y+1.064]:
    box((start+railend)/2,k,d+.057,railend-start,.045,.066,'deded6','metal')
   for i,x in enumerate(np.linspace(start,railend,round((railend-start)/.134)+1)):
    box(x,y,d+.046,.042 if i%13==0 else .024,1.067,.041,'e0dfd6','metal')
   for x in np.linspace(start+.6,railend-.55,round((railend-start)/1.8)):
    box(x,y-.252,d,.119,.092,d,'898c86','metal')
    for side in (-1,1):
     xx=x+side*.046
     q=[(xx,y-.76,.086),(xx,y-.283,1.106),(xx,y-.283,.086)]
     tri(q if side==1 else q[::-1],'898981','metal')
    quad((x-.046,y-.76,.086),(x+.046,y-.76,.086),(x+.046,y-.283,1.106),(x-.046,y-.283,1.106),'97958a','metal')
 def eave(l,r,y):
  box((l+r)/2,y-.143,.467,r-l,.092,.48,'716b60')
  box((l+r)/2,y-.054,.562,r-l,.074,.126,'8b4f37','metal')
  for x in np.arange(l+.3,r,.662):box(x,y-.343,.539,.127,.208,.541,'918573')
 A=np.array([-98.455,0,76.452]);R=axes(10.66,-6.26)
 # Derive the aperture from the passage itself. The rear wall runs in the opposite direction.
 portal=A8-R8[2]*12.655
 center=(portal-A)@R[0]
 assert abs((portal-A)@R[2])<.01 and abs(center-6.588)<.004
 for l,r,b in [(-7.353,center-1.179,-3.81),(center+1.179,12.363,-3.81),(center-1.179,center+1.179,.241)]:
  quad((l,b,.024),(r,b,.024),(r,11.331+.003*r,.024),(l,11.331+.003*l,.024),'e4e3dc')
  if b<0:box((l+r)/2,-3.58,.074,r-l,1.079+.024*(l+r)/2,.094,'807c74')
 for j in range(24):
  x=2*j/24-1;xx=x+2/24
  quad((center+1.184*x,.249-.179*x*x,.119),(center+1.184*xx,.249-.179*xx*xx,.119),(center+1.184*xx,.36,.119),(center+1.184*x,.36,.119),'e0dfd6')
 box(center,.517,.181,1.335,.13,.173,'a6a496')
 box(center,.545,.23,1.206,.078,.073,'fff7db')
 for x in [center-1.21,center+1.21]:
  box(x,-2.879,.199,.122,3.126,.236,'d1d1c5')
  for y in [-2.27,-1.03,-.19]:box(x,y,.23,.118,.104,.126,'898b85','metal')
 for x,w,y,h,n in [(2.03,1.42,1.79,2.62,2),(3.94,.76,2.35,1.91,1),(5.71,1.03,1.98,2.53,1),(8.57,.96,.06,1.02,2),(8.57,.95,4.21,.98,2),(8.57,.95,6.62,1.25,2),(11.54,1.31,1.79,2.58,2),(11.16,1.19,-1.89,1.28,2)]:
  pane(12.36-x,y,w,h,n=n)
 for x,w,col in [(1.98,1.61,'895635'),(4.39,1.09,'97a8ae'),(6.14,.91,'5b5146')]:
  pane(12.36-x,6.302,w,2.74,col,2 if x<2 else 1)
 for x in [1.92,4.85]:box(12.36-x,9.82,.074,.62,.406,.063,'43392e')
 for x in np.linspace(.688,1.712,9):box(x,-1.898,.193,.026,1.305,.03,'d7d4be','metal')
 for x in (.935,1.465):
  for d in (-1,1):
   for j in (-1,1):beam(x+.249*d,-1.25,x,-1.25+.549*j,.22,.025,.032,'cacbc4','metal')
 for x,c,w in [(4.73,'b0ada4',.094),(4.55,'c1a036',.04)]:
  box(x,-2.73,.19,w,13.93,.085,c,'metal')
  for y in range(-2,11,2):box(x,y,.205,w+.039,.051,.133,'908b80','metal')
 box(8.08,9.21,.17,6.54,.034,.054,'c4a03e','metal')
 box(5.114,.727,.16,1.128,.041,.046,'c4a03e','metal')
 for x,y in [(1.08,.44),(2.18,.44),(3.27,.44),(4.35,.44),(9.695,.31),(9.13,1.51),(10.46,1.51),(11.64,1.51)]:
  x=12.36-x
  box(x,y,.507,.773,.602,.466,'c8c8c1','metal')
  for j in range(24):
   def pt(k):return (x-.084+.227*math.cos(k*math.pi/12),y+.303+.227*math.sin(k*math.pi/12),.518)
   tri([(x-.084,y+.303,.518),pt(j+1),pt(j)],'656b65','metal')
  for dx in np.linspace(-.2,.2,11):
   h=math.sqrt(.227**2-dx**2)
   box(x-.084+dx,y+.303-h,.539,.012,2*h,.025,'aead9f','metal')
  box(x+.254,y+.41,.523,.122,.041,.03,'7c8784')
 deck(-7.35,12.35,1.23,10.96)
 eave(-7.353,12.367,11.322)
 # A solid visual triangle cannot occupy the passage even when collision data is clear.
 for items in layers.values():
  for pts,_,_ in items:
   q=np.array(pts)
   assert q[:,1].min()>-.05 or q[:,0].max()<center-1.11 or q[:,0].min()>center+1.11,pts
 flush('K8_Rear')
 def pt(x,z):return (x,-2.745+.0244*(x-center)+.01433*z+.014,z)
 for j in range(20):
  z=.1+j*.403
  for i in range(28):
   x=-5.51+i*.606
   quad(pt(x,z+.4),pt(x+.602,z+.4),pt(x+.602,z),pt(x,z),['928b79','a29b8c','97907f','a19882','968e7a'][(j*i+i*i+j*7)%5])
 flush('K8_CourtyardPaving')
 A=np.array([-87.795,0,70.192]);R=axes(1.65,3.9)
 box(2.115,-3.34,.036,4.234,14.62,.059,'deded7')
 box(2.115,-3.34,.06,4.23,1.101,.086,'827b71')
 deck(1.236,4.227,1.229,4.227)
 for y in (1.43,6.21):
  for k in [0.,1.021]:
   box(4.211,y+k,1.254,.049,.048,1.26,'deded6','metal')
  for z in np.arange(.074,1.222,.135):box(4.21,y,z,.031,1.064,.033,'e0dfd6','metal')
 eave(0,4.23,11.291)
 flush('K8_GalleryReturn')
 A=np.array([-87.535,0,74.712]);R=axes(1.25,2.45)
 box(1.375,-3.4,.035,2.75,13.786,.076,'e2e1db')
 box(1.375,-3.4,.069,2.75,1.16,.093,'7e786e')
 for y in [-1.86,2.04,6.61]:pane(1.271,y,1.181,2.582,'4d3930',1)
 flush('K8_RearWing')
