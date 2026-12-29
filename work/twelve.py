# 128F. Surveyed wall endpoints in game space, clockwise from each street.
def frame12(j):
 pts=[[-147.855,89.122],[-156.925,94.092],[-143.485,118.662],[-135.415,111.942]]
 a,b=[(pts[0],pts[1]),(pts[3],pts[0]),(pts[1],pts[2])][j]
 A=np.array([a[0],0,a[1]]);dx,dz=np.subtract(b,a)
 return A,axes(dx,dz),math.hypot(dx,dz)
def k12edit(n,i,v,idx,col):
 mask=np.zeros(len(idx),bool)
 for j in range(3):
  B,M,L=frame12(j)
  p=((v-B)@M.T)[idx];lo=p.min(1);hi=p.max(1);mid=(lo+hi)*.5
  wall=(mid[:,0]>-.06)&(mid[:,0]<L+.06)&(lo[:,2]>-.095)&(hi[:,2]<.92)
  if 'rooms' in n:
   if j==0:mask|=wall&(mid[:,1]<0)
   if j==1:mask|=wall&(mid[:,0]>17.6)&((mid[:,1]<0)|(mid[:,0]>23.6))
   if j==2:mask|=wall&(mid[:,0]<2.21)
  else:
   if j==1:
    sign=wall&(mid[:,0]>13)&(mid[:,0]<21)&(lo[:,1]>-1)&(hi[:,1]<0)&((hi[:,2]>.554)|((np.abs(lo[:,1]+.927)<.002)&(np.abs(hi[:,1]+.151)<.002)))
    assert sign.sum()==176,sign.sum()
    mask|=sign
   else:
    cc=np.round(col[idx[:,0],:3]*255).astype('u1').copy().view('V3').ravel()
    mask|=wall&(hi[:,1]<-.93)&np.isin(cc,[np.void(bytes.fromhex(c)) for c in ('dcc9a9','75522a','080b0d','673a1f','21180f','55422f','715940')])
 if 'rooms' in n:assert mask.sum()==16,mask.sum()
 return mask
def name12(x,y,f):
 # Individually raised TATUUM letters without an advertising panel.
 strokes={'T':[(0,1,.75,1),(.375,1,.375,0)],'A':[(0,0,.375,1),(.375,1,.75,0),(.143,.364,.607,.364)],'U':[(0,1,0,.205),(0,.205,.117,.034),(.117,.034,.375,0),(.375,0,.61,.039),(.61,.039,.75,.205),(.75,.205,.75,1)],'M':[(0,0,0,1),(0,1,.397,.296),(.397,.296,.796,1),(.796,1,.796,0)]}
 for j,c in enumerate('TATUUM'):
  for l,b,r,t in strokes[c]:beam(x+(j-2.88+l)*f,y+b*f,x+(j-2.88+r)*f,y+t*f,.536,.091*f,.098,'292728','metal')
def show12(x,y,w,kind):
 h=-1.263-y
 c='433e36' if kind!='window' else 'f2eadc'
 box(x,y,.442,w,h,.163,'344043')
 for s in (-1,1):
  box(x+s*(w*.5+.076),y-.064,.477,.134,h+.114,.193,'efe7d5')
  box(x+s*(w*.5-.027),y,.503,.072,h,.062,c)
 box(x,y+h,.502,w+.34,.139,.205,'e9dfca')
 box(x,y-.124,.536,w+.358,.14,.262,'e2d5be')
 box(x,y+h-.48,.497,w,.056,.084,c)
 box(x,y,.495,w,.064,.091,c)
 box(x,y,.507,.064,h,.082,c)
 if kind=='window':
  for s in (-1,1):box(x+s*w*.25,y+.107,.452,w*.41,h-.64,.019,'3d4643' if s==1 else '414845')
 if kind=='entry':
  for s in (-1,1):box(x+s*.092,y+.879,.582,.029,.478,.094,'b1a482','metal')
 if kind=='store':
  for s in (-1,1):
   X=x+s*w*.251
   box(X,y+.071,.454,w*.459,h-.574,.021,'978a79' if s==1 else 'b5ad9b')
   box(X,y+.075,.473,w*.45,.129,.036,'675441')
   dress12(X,y+.211,(4 if w<3 else 2 if x>5 else 0)+int(s>0))
def dress12(x,y,style):
 # Narrow display recess. Elliptical sections for the head, clothing and limbs.
 def loft(x,levels,c,z=.477):
  prev=None
  for h,rx,rz in levels:
   cur=[(x+rx*math.cos(a),y+h,z+rz*math.sin(a)) for a in np.arange(12)*math.pi/6]
   if prev:
    for i in range(12):quad(prev[i-1],cur[i-1],cur[i],prev[i],c)
   prev=cur
 col,leg=[('d2c2a3','373638'),('794639','5e3a32'),('465952','33302b'),('ede3d1','776d63'),('534449','c9b391'),('b28566','453b38')][style]
 box(x,y,.478,.044,.48,.022,'767165','metal')
 box(x,y,.504,.331,.023,.047,'473d34')
 for s in (-1,1):
  loft(x+s*.089,[(.07,.053,.011),(.52,.064,.012),(.85,.082,.015)],leg)
  beam(x+s*.181,y+1.251,x+s*.271,y+.982,.485,.115,.019,col)
  beam(x+s*.269,y+.996,x+s*.301,y+.775,.484,.085,.016,col)
  beam(x+s*.301,y+.785,x+s*.305,y+.722,.481,.062,.015,'cfb697')
 hem=[.725,.36,.83,.705,.546,.68][style]
 loft(x,[(hem,.255 if hem<.6 else .208,.02),(.88,.183,.017),(1.016,.156,.016),(1.18,.204,.023),(1.259,.214,.02),(1.303,.086,.013)],col)
 loft(x,[(1.263,.059,.009),(1.345,.061,.009),(1.38,.074,.011),(1.489,.098,.016),(1.542,.085,.014),(1.581,.055,.01),(1.59,.002,.001)],'d3c3a9')
 if style%2==0:
  for s in [-1,1]:beam(x+s*.092,y+1.296,x,y+1.108,.504,.032,.01,'e9dfcc')
  for j in range(3):box(x,y+.905+j*.08,.502,.018,.018,.007,'473b2f')
 else:box(x,y+.99,.501,.311,.029,.013,leg)
def twelve():
 global A,R
 for j in range(3):
  A,R,L=frame12(j)
  if j==1:
   # Replace the withdrawn sign, keep the separate entrance facing the museum.
   box(17.356,-.932,.419,6.818,.802,.107,'dbc6a3')
   for k in (6,7,8):
    x=L*(k+.5)/9;g=-3.947-.0129*x
    box(x,g-.105,.439,2.38,-1.01-g,.17,'dbc6a3')
    show12(x,g+.13 if k==8 else g+1.081,1.828 if k==8 else 1.378,'entry' if k==8 else 'window')
   box(24.547,1.791,.533,1.397,2.186,.16,'e0ceb4')
   # Shallow round medallion centered in the curved parapet.
   for r,z,c in [(.458,.605,'bdac90'),(.377,.624,'e8deca'),(.284,.639,'d3bfa0')]:
    for k in range(36):
     def p(a):return (L*.5+r*math.cos(a),6.062+r*math.sin(a),z)
     tri([(L*.5,6.062,z),p((k+1)*math.pi/18),p(k*math.pi/18)],c)
   flush('K12_Museum')
   continue
  def grade(x):return -4.259-.0347*x if j==0 else -4.65+.018*x
  for k in range(32):
   l=L*k/32;r=L*(k+1)/32
   b=grade(l);B=grade(r)
   quad((l,b-.33,.442),(r,B-.33,.442),(r,B+.404,.442),(l,b+.404,.442),'aa946d')
   beam(l,b+.431,r,B+.431,.47,.064,.123,'b7a178')
   quad((l,b+.456,.425),(r,B+.456,.425),(r,-.973,.425),(l,-.973,.425),'dbc6a3')
  if j==0:
   for x in [L*.238,L*.735]:show12(x,grade(x)+.59,3.54,'store')
   name12(L/2,-.796,.421)
   sign(18,.588,-1.581,.32,.249,'324545',[('12','Sans-Bold',.5,.46,.715,'ffffff')],.534)
  else:
   for k in range(9):
    x=(k+.5)*L/9
    show12(x,grade(x)+(.64 if k==0 else 1.025),2.156 if k==0 else 1.244,'store' if k==0 else 'window')
   name12(L/18,-.783,.328)
   box(L/18,1.751,.534,1.354,2.217,.124,'914f4e')
   sign(19,L/18,2.047,1.29,1.66,'914f4e',[('TATUUM','Sans-Regular',.5,.235,.13,'f2e8d1'),('SALE','Serif-Regular',.5,.597,.236,'f6ecda')],.552)
  flush('K12_Front' if j==0 else 'K12_Urszulanska')
 a=np.array([-149.775,0,96.272]);b=np.array([-139.825,0,114.352])
 for i,(t,w,h,count) in enumerate(((.14,.91,1.26,2),(.48,1.45,1.49,3),(.77,.74,1.01,2))):
  A=a+(b-a)*t;R=axes(*(b-a)[[0,2]])
  box(0,8.05,.345,w,h+.43,.69,'a24e3d')
  for k in range(1,round(h/.123)):box(0,8.48+k*.123,.349,w+.011,.009,.698,'c78b6f')
  box(0,8.48+h,.431,w+.17,.122,.862,'a56550')
  for k in range(count):
   x=w*((k+.5)/count-.5)
   box(x,8.598+h,.143,.221,.167,.286,'844536')
   box(x,8.76+h,.109,.167,.009,.218,'39241f')
  flush('K12_Chimney'+str(i))
