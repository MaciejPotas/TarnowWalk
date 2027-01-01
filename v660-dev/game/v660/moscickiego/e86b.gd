extends "res://v660/moscickiego/fronts.gd"

# E86B continues the felt roof over DA70. Same s,t and datum as at the shops.
const BASE=-13.606
const FELT=Color("4b4846")
const FLASH=Color("8b807a")
const CAP=Color("984637")
const EDGE=Color("403b39")

static func low(s,t):
 return lerpf(3.936-.1083*s+.00358*t,4.237-.0792*s-.00447*t,smoothstep(34.46,36.,t))

static func upper(s,t):
 if t<28.48:
  # Constrain the north edge to both end points of the neighbouring surface.
  var seam=5.221-.09285*s
  return lerpf(seam,5.303-.0784*s,smoothstep(21.63,23.76,t))
 return lerpf(5.303-.0784*s,4.842-.1122*s+.0041*t,clampf((t-28.48)/14.,0.,1.))

static func v(s,t,h):
 return [-624.-.999706*s-.024252*t,94.21-.024252*s+.999706*t,h]

static func point(p,q,high):
 # Reuse the measured wall vertices on both faces.
 var s=q[0]
 var t=q[1]
 var h=upper(s,t) if high else low(s,t)
 var target=v(s,t,h)
 for i in 12:
  for a in p[i][1]:
   if absf(a[0]-target[0])<.009 and absf(a[1]-target[1])<.009 and absf(a[2]-h)<.015:return a.duplicate()
 return target

static func prepare(p):
 # The LoD diagonal cuts across the narrow return. Split at the actual step.
 for i in p.size():
  if i in [12,13,14]:
   p[i]=["Skip",[]]
   continue
  for a in p[i][1]:
   var s=-.999706*(a[0]+624.)-.024252*(a[1]-94.21)
   var t=-.024252*(a[0]+624.)+.999706*(a[1]-94.21)
   if a[2]==0.:a[2]=-.52
   elif a[2]<4.:a[2]=low(s,t)
   else:a[2]=upper(s,t)
 var north=[]
 for pair in [[-4.79,21.61],[1.78,21.22],[3.13,21.23],[3.47,28.44],[-1.62,28.46],[-5.01,28.47]]:
  north.append(point(p,pair,true))
 p.append(["Roof",north])
 var strip=[]
 for pair in [[-5.01,28.47],[-1.62,28.46],[-1.24,42.43],[-4.74,42.67],[-4.6,38.32],[-4.96,38.35],[-5.09,30.97]]:
  strip.append(point(p,pair,true))
 p.append(["Roof",strip])
 # Breaks in the membrane on the low wing. Keep the surveyed perimeter.
 for patch in [
  [[-1.62,28.46],[3.47,28.44],[3.56,30.28],[2.67,30.29],[2.67,29.88],[.061,29.88],[.061,30.29],[-1.57,30.29]],
  [[-1.57,30.29],[.061,30.29],[.061,32.26],[1.08,32.26],[1.08,34.46],[-1.458,34.46]],
  [[2.67,30.29],[3.56,30.28],[5.7,30.15],[5.96,34.46],[1.31,34.46],[1.31,32.26],[2.67,32.26]],
  [[1.08,32.26],[1.31,32.26],[1.31,33.08],[1.08,33.08]],
  [[-1.416,36.],[6.053,36.],[6.41,41.92],[-1.24,42.43]]]:
  var piece=[]
  for pair in patch:piece.append(point(p,pair,false))
  p.append(["Roof",piece])

 # Resolve the changing crossfall between the two low roof fits.
 # The return walls use the same edge samples as the membrane.
 for i in 8:
  var left=[]
  var right=[]
  for k in 2:
   var t=34.46+(i+k)*.1925
   var a=lerpf(-1.458,-1.416,(i+k)/8.)
   var b=lerpf(5.96,6.053,(i+k)/8.)
   left.append(v(a,t,low(a,t)))
   right.append(v(b,t,low(b,t)))
  p.append(["Roof",[left[0],right[0],right[1],left[1]]])
  if i==0:
   p[0][1].insert(3,right[0])
   p[10][1].insert(1,left[0])
  p[0][1].insert(3,right[1])
  p[10][1].insert(i+2,left[1])

 # Keep the original coplanar facade above and below each opening.
 var wall=p[2][1]
 var finish=wall[1]
 var start_pt=wall[0]
 var run=Vector2(finish[0]-start_pt[0],finish[1]-start_pt[1]).length()
 var prev=0.
 var bottom=1.617
 var top=3.037
 wall[0][2]=top
 wall[1][2]=top
 for interval in [[1.5445,2.6655],[3.5535,5.0245],[run,run]]:
  for panel in [[prev,interval[0],-.52,top],[interval[0],interval[1],-.52,bottom]]:
   if panel[1]<=panel[0]:continue
   var quad=[]
   for vertex in [[0,2],[1,2],[1,3],[0,3]]:
    var k=panel[vertex[0]]/run
    quad.append([lerpf(start_pt[0],finish[0],k),lerpf(start_pt[1],finish[1],k),panel[vertex[1]]])
   p.append(["Wall",quad])
  prev=interval[1]

func part(x,y,z,w,h,b,c):
 box(x,y+BASE,z,w,h,b,c)

func rod(x,y,z,u,h,t,r,c):
 tube(Vector3(x,BASE+y,z),Vector3(u,BASE+h,t),r,c)

func broken(x,t,w,b):
 var h=low(x,t)
 part(x,h-.964,-t,w+.26,.235,b+.21,EDGE.darkened(.62))
 for sign0 in BOTH:
  part(x+sign0*w*.5,low(x+sign0*w*.5,t)-.602,-t,.054,1.204,b+.041,SLATE)
  m.box(pt(x,BASE+low(x,t+sign0*b*.5)-.564,-t-sign0*b*.5),Vector3(w,1.146,.074),FELT,1,0.,rot*Basis(Vector3.BACK,atan(-.1083)))
 if w<1.:return
 for s in [.6,1.1]:
  rod(s,low(s,t)-.087,-t-b*.521,s,low(s,t)-.087,-t+b*.52,.034,TIN)
 for j in 23:
  var tone=Color("526b39").darkened(.23+.17*sin(j))
  var s=x+w*.39*sin(13.*j)
  var z=-t+.421*b*cos(4.21*j)
  var cap=h-.714+.264*sin(2.13*j)
  rod(s,h-.99,z,s+.076,cap,z+.08,.016,WOOD)
  for sign0 in BOTH:
   rod(s+.076,cap,z+.08,s+sign0*.119,cap+.124,z+.148,.099,tone)

func stop():
 # Bench and container stand clear of the walking line on the street side.
 for t in [31.046,32.274]:
  for s in [-6.077,-5.802]:part(s,.636,-t,.064,.466,.059,TIN)
  part(-5.947,.802,-t,.425,.048,.061,EDGE)
  part(-5.827,1.04,-t,.047,.515,.053,EDGE)
 for j in 4:part(-6.099+j*.099,.854,-31.66,.083,.061,1.636,WOOD)
 for j in 2:part(-5.821,1.145+j*.116,-31.66,.068,.093,1.636,WOOD)
 d.barrier(pt(-5.947,BASE+.846,-31.66),Vector3(.443,.947,1.651)).rotation.y=yaw
 part(-5.764,1.006,-35.98,.757,.998,1.143,Color("4b5a4b"))
 part(-5.764,1.523,-35.98,.84,.083,1.215,EDGE)
 rod(-5.764,1.491,-35.472,-5.764,1.491,-36.484,.303,TIN)
 part(-6.156,1.227,-35.98,.031,.192,.512,IVORY)
 for t in [35.541,36.409]:
  rod(-6.146,.642,-t,-6.146,.642,-t-.082,.133,EDGE)
 d.barrier(pt(-5.764,BASE+1.166,-35.98),Vector3(.84,1.298,1.211)).rotation.y=yaw

 # D-15 near the end of the bay. Estimated pole axis from the traffic plan.
 var x=-9.346
 var z=-37.616
 rod(x,.292,z,x,2.944,z,.044,TIN)
 d.barrier(pt(x,BASE+1.972,z),Vector3(.099,3.446,.099)).rotation.y=yaw
 var blue=Color("225592")
 part(x,3.308,z,.623,.788,.053,blue)
 for j in BOTH:
  part(x,3.347,z+j*.029,.532,.633,.012,WHITE)
  part(x,3.355,z+j*.039,.411,.183,.012,EDGE)
  for n in 4:part(x-.148+n*.095,3.402,z+j*.05,.078,.067,.014,WHITE)
  for k in BOTH:rod(x+.12*k,3.24,z+j*.044,x+.12*k,3.24,z+j*.059,.043,EDGE)

# Model the 15–25 cm recess in the two western openings. The registered
# collision face stays on the wall line, below the raised window sills.
func lights():
 for a in [[2.105,1.061],[4.289,1.411]]:
  var x=a[0]
  var w=a[1]
  var h=1.356
  var y=2.327
  part(x,y,-.217,w+.111,h+.127,.062,TIN)
  part(x,y,-.178,w,h,.029,Color("52656c"))
  for j in BOTH:
   part(x+j*(w*.5+.064),y,-.095,.079,h+.144,.214,IVORY)
   part(x,y+j*(h*.5+.054),-.097,w+.096,.077,.212,IVORY)
   part(x+j*w*.5,y,-.147,.071,h+.073,.071,IVORY)
   part(x,y+j*h*.5,-.147,w,.068,.071,IVORY)
  part(x,y,-.146,.063,h,.071,IVORY)
  part(x,y+.284,-.146,w,.046,.071,IVORY)
  part(x,1.599,-.026,w+.182,.071,.429,FLASH)

func flank():
 broken(1.3655,31.07,2.609,2.38)
 broken(1.195,33.77,.23,1.38)
 for j in 14:
  var s=-1.173+j*.492
  var t=34.51 if j<9 else 30.46
  for end in [34.46,34.845,35.23,35.615,36.,41.894]:
   if end<=t:continue
   rod(s,low(s,t)+.009,-t,s,low(s,end)+.009,-end,.017,FELT.lightened(.139))
   t=end
 for t in [29.21,32.67,36.,39.06]:
  rod(-1.313,low(-1.313,t)+.014,-t,3.376,low(3.376,t)+.014,-t,.032,FLASH)
 for s in [-.72,1.515]:
  var t=36.02 if s<0. else 35.88
  var w=.56 if s<0. else 1.07
  var y=low(s,t)
  var h=5.352 if s<0. else 5.257
  part(s,y-.043,-t,w+.21,.217,.782,EDGE)
  part(s,(h+y)*.5,-t,w,h-y,.474,IVORY)
  part(s,h-.116,-t,w+.021,.113,.511,EDGE)
  part(s,h-.041,-t,w+.112,.081,.621,FLASH)
  for j in BOTH:part(s+j*w*.236,h+.005,-t,w*.298,.012,.273,EDGE.darkened(.45))
 for patch in [[-.656,29.442,.651,.356],[2.116,33.73,.421,.281],[.446,34.025,.331,.503],[1.691,37.342,.839,.462],[2.884,39.917,.731,.873]]:
  var s=patch[0]
  var t=patch[1]
  m.box(pt(s,BASE+low(s,t)+.014,-t),Vector3(patch[2],.062,patch[3]),FLASH,1,0.,rot*Basis(Vector3.BACK,-.093))
 for j in 7:
  var s=-4.421+j*1.196
  rod(s,upper(s,21.61)+.011,-21.59,s,upper(s,28.46)+.011,-28.461,.019,FELT.lightened(.153))
 for j in 4:
  var s=-4.416+j*.721
  rod(s,upper(s,28.51)+.018,-28.54,s,upper(s,42.26)+.018,-42.25,.022,EDGE)

func billboard(x,w,y,h,red):
 var tone=Color("a52a50") if red else Color("423e41")
 part(x,y,.089,w+.117,h+.116,.191,EDGE)
 part(x,y,.192,w,h,.036,tone)
 for j in BOTH:
  part(x+j*w*.5,y,.215,.056,h+.104,.07,FLASH)
  part(x,y+j*h*.5,.221,w,.061,.084,FLASH)
  part(x+j*w*.371,y+h*.5+.108,.13,.117,.154,.241,TIN)
 if red:
  for j in BOTH:rod(x+j*w*.212,y+h*.437,.226,x-.04,y-h*.436,.226,.139,WHITE)
  for j in 11:
   var u=x-.451+.093*j
   rod(u,y-.691,.251,u+.262,y+.672+.367*cos(j*.741),.252,.064,Color("d87387") if j%2 else WOOD)
 else:
  for j in 13:
   var u=x-w*.408+j*.066*w
   part(u,y-.521,.219,w*.055,1.37+.569*sin(17.*j),.013,Color("8c7762").darkened(.54+.24*sin(j)))
  for j in 3:part(x,y+.912-j*.184,.242,w*(.713-.094*j),.052,.014,IVORY)

const TIN=Color("746f69")
func build(scene,row):
 d=scene
 key="E86B"
 m.group="MOS_E86B"
 var ring=row[1]
 for i in [1,2,3,6,7]:
  var a=ring[i]
  var b=ring[i-1]
  plane(a[0],a[1],b[0],b[1])
  part(span*.5,.465,.023,span,.978,.086,Color("87796d"))
  if i in [6,7]:
   part(span*.5,5.561,.003,span,.271,.155,Color("96887c"))
  if i==3:lights()
  if i==6:
   billboard(3.761,5.833,2.947,3.392,true)
   rod(.086,.18,.082,.086,5.598,.082,.06,FLASH)
  if i==7:billboard(3.669,6.901,2.982,3.253,false)
 plane(-624.,94.21,-633.99706,93.96748)
 flank()
 stop()
 rod(-4.793,5.758,-21.61,-5.015,5.752,-28.481,.092,CAP)
 rod(-5.015,5.752,-28.481,-5.094,5.724,-30.969,.092,CAP)
 rod(-5.094,5.724,-30.969,-4.964,5.65,-38.35,.092,CAP)
 rod(-4.963,5.668,-38.313,-4.59,5.668,-38.313,.089,CAP)
 rod(-4.59,5.668,-38.313,-4.734,5.599,-42.651,.091,CAP)
 rod(-1.241,upper(-1.241,42.43),-42.43,-4.734,upper(-4.734,42.651),-42.651,.066,FLASH)
 for j in 9:
  var s=1.881+j*.153
  var h=4.929-.34595*(s-3.831)
  var y=upper(s,21.23)
  part(s,(h+y)*.5-.026,-21.324,.156,h-y+.069,.138,Color("c9c4ba"))
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 print("TW_MOS E86B felt 2 2")
