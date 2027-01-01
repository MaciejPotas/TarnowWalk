extends "res://v660/moscickiego/fronts.gd"

# DF12. ALS defines recesses and steps. Joinery and plaster finishes are estimates.
const KEY="DF12"
const BASE=-13.996
const PLASTER=Color("e3d2b9")
const SAND=Color("a08b7c")
const PLINTH=Color("716861")
const TRIM=Color("efe3c9")
const FRAME=Color("f4f1eb")
const TIN=Color("52393a")
const IRON=Color("393539")
const RED=Color("983e30")
var faces=[]
var count=0

static func v(s,t,h):
 return [-913.28+s,71.22-t,BASE+h]

func side(s,t,u,r):
 var a=v(s,t,0.)
 var b=v(u,r,0.)
 plane(a[0],a[1],b[0],b[1])

func part(x,y,z,w,h,b,c):
 m.box(pt(x,BASE+y,z),Vector3(w,h,b),c,GEO.PAINT if c in [PLASTER,SAND,PLINTH,TRIM] else GEO.MATTE,0.,rot)

func rod(x,y,z,u,h,t,r,c):
 tube(Vector3(x,BASE+y,z),Vector3(u,BASE+h,t),r,c)

func solid(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,BASE+y,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name=KEY+"_"+id

func fill(a,b,low,high,c,z=0.):
 if b<=a or high<=low:return
 part((a+b)*.5,(low+high)*.5,z-.207,b-a,high-low,.414,c)

func window(x,w,h,top,depth):
 count+=1
 var y=(h+top)*.5
 var z=-depth
 var height=top-h
 part(x,y,z-.067,w+.04,height+.024,.106,IRON)
 glazing(x,BASE+y,z+.012,w-.106,height-.112,count==3)
 for e in BOTH:
  part(x+e*(w*.5-.043),y,z+.034,.086,height,.118,FRAME)
  part(x,y+e*(height*.5-.044),z+.035,w,.088,.121,FRAME)
  part(x+e*(w*.5+.054),y,.015,.11,height+.146,.067,TRIM)
  part(x+e*(w*.5+.04),y,z*.5,.078,height,depth,PLASTER)
 part(x,y,z+.046,.074,height,.096,FRAME)
 part(x,top-.496,z+.045,w,.073,.105,FRAME)
 part(x,h-.064,z*.5+.048,w+.285,.128,depth+.227,TIN)
 part(x,top+.07,z*.5+.031,w+.275,.14,depth+.16,TRIM)

func door(x,w,h,top,depth,id):
 var y=(h+top)*.5
 var z=-depth
 var height=top-h
 var frame=Color("4b332a") if id!=1 else Color("534b46")
 part(x,y,z-.077,w,height,.146,frame)
 for e in BOTH:
  part(x+e*(w*.5-.042),y,z+.009,.084,height,.094,frame)
  part(x+e*(w*.5+.047),y,z*.5,.092,height,depth,PLASTER)
  part(x+e*(w*.5+.061),y,.027,.123,height,.077,TRIM)
 part(x,top+.072,z*.5+.026,w+.301,.144,depth+.177,TRIM)
 part(x,top-.234,z+.003,w-.231,.314,.03,SLATE)
 part(x,top-.461,z+.036,w,.093,.118,frame)
 var bottom=h+(.191 if id==1 else .798)
 glazing(x,BASE+(top-.552+bottom)*.5,z+.022,w-.28,top-.552-bottom,false)
 if id!=1:
  for j in 3:part(x+(j-1)*w*.227,h+.412,z+.018,w*.191,.544,.048,Color("624638"))
 part(x+w*.33,h+1.073,z+.116,.047,.334,.059,TIN)
 part(x+w*.29,h+1.153,z+.179,.16,.03,.051,TRIM)
 var name="Door"+str(id)
 solid(x,y,z-.047,w,height,.142,name)
 d.entrance_points[key].append([pt(x,BASE+y,z+.024),normal,axis,height])
 var levels=[[.183,.339,.493],[.187,.334,.48],[.129,.305,.487]][id]
 for j in 3:
  var left=[-.672,-.388,-.115][j] if id!=2 else [-.848,-.582,-.265][j]
  var right=[-.388,-.115,depth+.066][j] if id!=2 else [-.582,-.265,depth+.066][j]
  var at=-(left+right)*.5
  var b=right-left
  var width=w+(.35 if j<2 else .013)
  var high=levels[j]
  part(x,high-.354,at,width,.622,b,SAND)
  part(x,high-.044,at+.013,width+.018,.088,b+.026,PLINTH)
  solid(x,high-.333,at,width,.666,b,"Step"+str(id)+"_"+str(j))

func facade(front):
 if front:side(.004,-.058,14.379,-.058)
 else:side(13.661,10.105,-.857,10.105)
 var ceiling=4.361 if front else 4.251
 var tone=PLASTER if front else Color("ccc2ae")
 var holes=[[2.39,1.207,1.319,3.126,.498,-1],[4.26,1.182,1.319,3.126,.459,-1],[7.1,1.384,.493,3.153,.488,0],[10.25,1.131,.48,3.153,.644,1],[12.35,1.614,1.194,3.153,.219,-1]] if front else [[6.821,1.216, .487,3.047,.424,2]]
 var edge=0.
 var start=0.
 for a in holes:
  var left=a[0]-a[1]*.5
  var right=a[0]+a[1]*.5
  fill(edge,left,.635,ceiling,tone)
  fill(left,right,.635,a[2],tone)
  fill(left,right,a[3],ceiling,tone)
  if a[5]<0:
   window(a[0],a[1],a[2],a[3],a[4])
  else:
   jamb(start,left)
   door(a[0],a[1],a[2],a[3],a[4],a[5])
   start=right
  edge=right
 fill(edge,span,.635,ceiling,tone)
 jamb(start,span)
 for x in [.246,span-.194]:
  if x<1. and front:continue
  rod(x,.188,.094,x,3.69,.094,.064,TIN)
  rod(x,3.69,.094,x,4.049,.498,.069,TIN)
  for y in [.49,2.29,3.519]:part(x,y,.111,.169,.054,.145,IRON)
 part(span*.5,3.978,.057,span,.121,.155,TRIM)
 part(span*.5,3.885,.028,span,.073,.099,SAND)
 if front:
  part(8.341,2.48,.041,.417,.312,.082,Color("3a4759"))
  kana_label("45",8.341,BASE+2.48,.088,.00366,FRAME)
  part(8.34,2.728,.062,.386,.034,.163,TIN)
  part(8.342,1.59,.056,.152,.317,.103,IRON)
  for i in 3:part(8.341,1.671-.071*i,.116,.107,.033,.019,TRIM)

func jamb(a,b):
 fill(a,b,-1.24,.635,PLINTH,.021)
 part((a+b)*.5,.638,.049,b-a,.074,.11,SAND)
 solid((a+b)*.5,1.814,-.168,b-a,5.614,.372,"Jamb"+str(int(a)))

func gable():
 side(14.378,-.058,13.661,10.105)
 fill(0.,span,-1.24,.635,PLINTH,.018)
 fill(0.,span,.635,4.25,PLASTER)
 m.layer(GEO.PAINT).quad(pt(0.,BASE+4.242,0.),pt(span,BASE+4.242,0.),pt(4.977,BASE+7.427,0.),pt(4.977,BASE+7.437,0.),normal,PLASTER)
 part(span*.5,4.14,.021,span,.112,.087,TRIM)
 solid(span*.5,2.308,-.164,span,6.411,.339,"East")
 part(1.217,2.936,.236,.862,.066,.496,TIN)
 for x in [.843,1.593]:rod(x,2.61,.011,x,2.912,.406,.022,IRON)
 side(-.85,10.03,0.,0.)
 fill(0.,span,-1.,4.364,SAND,-.036)
 solid(span*.5,2.,-.169,span,6.,.32,"West")

func roofs():
 side(0.,0.,14.26,0.)
 var a=v(.051,-.6,4.067)
 var b=v(14.634,-.6,4.054)
 var c=v(14.243,4.893,7.44)
 var e=v(-.416,4.916,7.465)
 var f=v(-.894,10.57,4.039)
 var g=v(13.836,10.57,4.)
 faces.append(["Roof",[a,b,c,e]])
 faces.append(["Roof",[f,g,c,e]])
 for pair in [[a,b],[a,e],[b,c],[e,c],[f,g],[f,e],[g,c]]:
  var p=pair[0]
  var q=pair[1]
  var ridge=p==e and q==c
  var gutter=p in [a,f] and q in [b,g]
  m.tube(Vector3(p[0],p[2],p[1]),Vector3(q[0],q[2],q[1]),.101 if ridge else .072,TIN if gutter else RED,1,10)
 for front in [true,false]:
  var t=.324 if front else -10.331
  var angle=.5521 if front else -.544
  m.box(pt(7.092 if front else 6.473,BASE+(4.13 if front else 4.047),t),Vector3(14.53,.129,.679),TIN,GEO.MATTE,0.,rot*Basis(Vector3.RIGHT,angle))
  for s in [2.55,3.4]:
   var z=-1.8 if front else -8.15
   var h=5.543 if front else 5.492
   var slope=rot*Basis(Vector3.RIGHT,angle)
   var center=pt(s,BASE+h,z)
   m.box(center,Vector3(.813,.099,1.361),TIN,GEO.MATTE,0.,slope)
   m.box(center+slope.y*.061,Vector3(.711,.049,1.237),FRAME,GEO.MATTE,0.,slope)
   m.box(center+slope.y*.087,Vector3(.598,.021,1.104),SLATE,GEO.MATTE,0.,slope)
 for j in 3:
  var x=[5.965,8.315,13.516][j]
  var z=[-5.48,-5.61,-8.11][j]
  var top=[8.2,8.22,6.27][j]
  var w=[.61,.51,.46][j]
  var depth=[.94,.92,.52][j]
  part(x,top-1.11,z,w,2.088,depth,RED if j==0 else SAND)
  part(x,top-.074,z,w+.091,.148,depth+.093,TIN)
  for k in 2:part(x,top,z+(k-.5)*depth*.453,w*.531,.035,depth*.272,IRON)

func yard():
 for x in [10.617,12.832]:
  for t in [15.62,18.271]:
   var h=2.176-.08*(t-16.939)
   solid(x,(h-.114)*.5,-t,.132,h+.114,.129,"Post"+str(x)+"_"+str(t))
   part(x,(h-.114)*.5,-t,.132,h+.114,.129,TIN)
 for i in 15:
  part(10.633+i*.156,.971,-18.298,.143,2.218,.084,Color("614634"))
 m.box(pt(11.727,BASE+2.238,-16.939),Vector3(2.626,.129,3.081),Color("764f41"),GEO.MATTE,0.,rot*Basis(Vector3.RIGHT,-.08))
 solid(11.727,1.029,-18.298,2.358,2.141,.089,"Storage")

func record(scene):
 d=scene
 key=KEY
 m.group="MOS_DF12"
 d.entrance_points[key]=[]
 facade(true)
 facade(false)
 gable()
 roofs()
 yard()
 faces.append(["Wall",[v(.44,0.,0.),v(.44,9.91,0.),v(.44,9.91,4.31),v(.44,0.,4.42)]])
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in node.mesh.get_surface_count():
  if node.mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS DF12 ",count," ",d.entrance_points[key].size())
 return [BASE,faces]
