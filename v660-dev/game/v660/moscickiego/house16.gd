extends "res://v660/moscickiego/fronts.gd"

# NID 512388. Front runs from corner 5 towards 0. The return is read
# from Malczewskiego towards the corner, so its opening offsets reverse.
const PLASTER=Color("dfd6cc")
const FACET=Color("d4c7b9")
const SHADOW=Color("aaa095")
const FRAME=Color("75452b")
const EDGE=Color("494043")
const BRONZE=Color("976740")
const PALE=Color("ebe4d9")
const ASHLAR=[Color("88776c"),Color("958477"),Color("8b7c72"),Color("9e9082"),Color("907f72")]
var y0

func build(scene,datum,polygons):
 d=scene
 key="DF80"
 m.group="MOS_DF80"
 y0=datum
 # Smooth stucco panels alternate with thin recessed shadow joints.
 plane(-365.06,41.06,-371.43,43.25)
 street_wall([1.37,4.39],[1.84,1.71],10.98)
 stone([1.69,4.65])
 spout(span-.18,10.96)
 plane(-361.77,39.6,-365.16,40.77)
 street_wall([1.65],[1.07],11.84)
 stone([])
 portal()
 for side in BOTH:
  box(span*(side+1.)*.5,y0+1.548,-.035,.112,3.211,.398,ASHLAR[2])
 spout(.137,11.86)
 plane(-353.72,51.69,-356.98,38.28)
 street_wall([span-11.45,span-7.5,span-4.],[1.97,1.27,1.96],10.98,2.14)
 stone([span-12.1,span-8.3,span-4.6])
 spout(.133,10.95)
 # On the short return there is a blind pier behind the corner rail.
 box(span-1.09,y0+7.13,-.092,2.18,7.81,.18,PLASTER)
 box(span-.879,y0+10.825,.298,2.62,.286,.647,FACET)
 tube(Vector3(span-2.174,y0+10.989,.63),Vector3(span+.584,y0+10.989,.63),.094,COPPER,2)
 tube(Vector3(span-2.174,y0+10.989,.281),Vector3(span-2.174,y0+10.989,.63),.094,COPPER,2)
 for level in [3.27,7.04]:
  box(span-.91,y0+level+.33,.332,2.04,.641,.61,PLASTER)
  box(span-.86,y0+level-.039,.286,2.24,.146,.756,EDGE)
  box(span-1.87,y0+level+1.89,.249,.42,3.72,.622,PLASTER)
  box(span-.899,y0+level-.039,.656,2.351,.145,.096,EDGE)
  box(span-1.36,y0+level+.889,.575,.414,.238,.031,Color("5a5149"))
  box(span-1.36,y0+level+.889,.596,.367,.186,.021,PALE)
  for s in BOTH:box(span-1.36,y0+level+.889+s*.034,.613,.243,.023,.013,EDGE)
 plane(-356.98,38.28,-361.67,39.89)
 stone([2.21])
 for j in 2:
  var x=3.63+j*.512
  box(x,y0+1.47,.167,.46,.91,.068,Color("c4bcb0"))
  box(x,y0+1.47,.21,.376,.81,.032,Color("b1aca6"))
  box(x+.11,y0+1.58,.242,.043,.045,.036,SLATE)
 loggias()
 roofwork(polygons)
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 print("TW_MOS DF80 ",y0," ",d.entrance_points.get(key,[]).size())

func stone(slits):
 box(span*.5,y0+1.343,.021,span,3.7,.192,Color("76675f"))
 var count=ceili(span/1.39)
 for j in 6:
  for i in count:
   var w=span/count
   box((i+.5)*w,y0+.175+j*.546,.119,w-.012,.533,.066,ASHLAR[(j*3+i*7+i*j)%5])
 for x in slits:
  box(x,y0+1.862,.158,.573,1.572,.036,Color("695547"))
  box(x,y0+1.862,.183,.464,1.451,.045,Color("342f30"))
  for i in [-1,0,1]:
   box(x+i*.116,y0+1.862,.216,.021,1.454,.031,COPPER)
 box(span*.5,y0+3.163,.151,span+.089,.121,.386,EDGE)

func street_wall(windows,widths,top,cut=0.):
 var width=span-cut
 box(width*.5,y0+(3.19+top)*.5,.068,width,top-3.19,.075,SHADOW)
 var joints=[0.]
 for i in windows.size():
  joints.append(windows[i]-widths[i]*.5-.243)
  joints.append(windows[i]+widths[i]*.5+.243)
  for level in [4.18,7.85]:
   timber(windows[i],level,widths[i],1.96,.144)
 joints.append(width)
 for i in range(1,joints.size()):
  var x=(joints[i]+joints[i-1])*.5
  var w=joints[i]-joints[i-1]-.042
  if w<.04:continue
  for band in [[3.217,6.875],[6.907,7.135],[7.165,top]]:
   box(x,y0+(band[0]+band[1])*.5,.123,w,band[1]-band[0],.065,PLASTER)
 for y in [6.9,7.14]:
  box(width*.5,y0+y,.17,width,.039,.049,SHADOW)
 box(span*.5,y0+top-.146,.141,span,.252,.281,FACET)
 box(span*.5,y0+top-.06,.219,span,.112,.379,EDGE)
 tube(Vector3(-.052,y0+top,.306),Vector3(span+.067,y0+top,.306),.095,COPPER,2)

func timber(x,sill,w,h,z):
 var y=y0+sill+h*.5
 box(x,y,z+.013,w+.157,h+.123,.095,Color("674f40"))
 glazing(x,y,z+.069,w,h,x>4.)
 var count=3 if w>1.5 else 2
 for j in count+1:
  var u=x+w*(float(j)/count-.5)
  box(u,y,z+.128,.087,h+.056,.125,FRAME)
  box(u+.023,y,z+.193,.019,h+.021,.018,BRONZE)
 for yy in [-h*.5,h*.5-.53,h*.5]:
  box(x,y+yy,z+.142,w+.08,.096,.101,FRAME)
 box(x,y-h*.5-.059,z+.183,w+.28,.069,.269,SHADOW)
 box(x,y+h*.5+.099,z+.178,w+.22,.107,.099,FACET)

func portal():
 var x=1.62
 var foot=entrance(x,.387,1.44,2.367)
 var y=(foot+y0+3.03)*.5
 var h=y0+3.03-foot
 box(x,y,.203,1.91,h+.103,.146,Color("493832"))
 box(x,y+.012,.291,1.702,h+.052,.066,Color("736456"))
 box(x,y,.326,1.495,h,.046,Color("857b71"))
 for s in BOTH:
  box(x+s*.853,y,.314,.176,h,.289,Color("8a7769"))
  box(x+s*.342,y,.362,.647,h-.111,.058,Color("b8ad9f"))
  box(x+s*.342,y-h*.5+.156,.404,.65,.209,.029,Color("8f867d"))
  for dy in [-.77,.77]:box(x+s*.687,y+dy,.407,.031,.129,.034,EDGE)
 box(x,y,.383,.044,h,.047,EDGE)
 box(x,y+h*.5-.027,.352,1.833,.092,.218,COPPER)
 box(x-.084,y-.091,.474,.031,.475,.051,BRONZE)
 for s in BOTH:box(x-.084,y-.091+s*.209,.431,.031,.031,.096,BRONZE)
 var step=d.barrier(pt(x,foot+.032,.347),Vector3(1.86,.24,.362))
 step.rotation.y=yaw
 step.name="DF80_Step"
 box(x+1.17,y+.386,.202,.409,.516,.053,PALE)
 kana_label("16",x+1.17,y+.39,.238,.0033,EDGE)
 box(x,foot+.048,.298,1.87,.155,.435,SHADOW)
 box(x,foot+.13,.288,1.86,.047,.428,Color("b9a998"))

func spout(x,top):
 var y=WALK.floor_sample(d,pt(x,0.,.242))
 tube(Vector3(x,y+.19,.297),Vector3(x,y+.082,.46),.066,COPPER,2)
 tube(Vector3(x,y+.158,.297),Vector3(x,y0+top,.302),.068,COPPER,2)
 for h in [1.32,3.31,5.48,7.02,9.43]:
  tube(Vector3(x,y0+h,.295),Vector3(x,y0+h+.068,.295),.084,EDGE,2)

func loggias():
 # Cut the two upper-storey bays out of the survey skin. The inset
 # wall is behind the facade plane, with full-depth returns and lintel.
 box(2.36,y0+7.13,-1.013,5.25,7.88,.191,FACET)
 box(4.71,y0+7.13,-.39,.523,7.81,1.161,PLASTER)
 box(.027,y0+7.13,-.515,.292,7.81,1.05,PLASTER)
 box(2.312,y0+10.819,-.157,5.24,.311,1.501,PLASTER)
 box(2.163,y0+10.974,.415,5.62,.133,.375,EDGE)
 var elbow=Vector3(-356.98,y0+10.989,38.28)+Vector3(.9717,0.,-.2362)*.63-Vector3(.2362,0.,.9717)*.584
 m.tube(elbow,pt(-.733,y0+10.996,.581),.095,COPPER,2)
 tube(Vector3(-.733,y0+10.996,.581),Vector3(span,y0+10.996,.581),.092,COPPER,2)
 for level in [3.27,7.04]:
  var y=y0+level
  box(2.02,y,-.211,5.165,.172,1.569,PLASTER)
  box(1.957,y-.063,.504,5.327,.149,.209,EDGE)
  box(-.476,y-.06,.24,.51,.155,.65,EDGE)
  box(2.02,y+.351,.449,5.14,.632,.207,PLASTER)
  box(2.02,y+.682,.449,5.17,.064,.239,PALE)
  box(-.311,y+1.853,.262,.527,3.713,.531,PLASTER)
  box(.625,y+1.856,-.486,.738,3.583,.928,FACET)
  timber(2.781,level+.26,2.156,2.505,-.919)
  for height in [.747,1.051]:
   tube(Vector3(-.193,y+height,.462),Vector3(4.57,y+height,.462),.023,EDGE,2)
  for x in [.032,1.489,2.971,4.409]:
   tube(Vector3(x,y+.677,.461),Vector3(x,y+1.052,.461),.024,EDGE,2)

func roofwork(polygons):
 for row in [[-359.93,44.46,15.56,1.60,.7,.33],[-365.89,46.35,15.52,1.85,.95,.33],[-369.28,48.68,15.86,1.86,.774,1.876],[-359.,53.42,15.73,2.65,.75,.374]]:
  var top=Vector3(row[0],y0+row[2],row[1])
  var frame=Basis(Vector3.UP,row[5])
  m.box(top-Vector3.UP*2.35,Vector3(row[3],4.63,row[4]),Color("514844"),1,.021,frame)
  m.box(top-Vector3.UP*.052,Vector3(row[3]+.106,.108,row[4]+.12),EDGE,1,.016,frame)
  for i in 4:
   m.box(top+frame.x*(i-1.5)*row[3]*.226+Vector3.UP*.012,Vector3(row[3]*.146,.025,row[4]*.51),Color("29282a"),1,0.,frame)
 var count=0
 for p in [[-368.81,44.92],[-365.47,43.75],[-359.84,41.85],[-358.22,43.21],[-357.49,45.99],[-356.66,49.52],[-367.01,49.68],[-364.50,48.84],[-361.32,48.75],[-361.16,49.63]]:
  var c=Vector3(p[0],0.,p[1])
  for face in polygons:
   if face[0]!="Roof":continue
   var outline=PackedVector2Array()
   var world=[]
   for v in face[1]:
    outline.append(Vector2(v[0],v[1]))
    world.append(Vector3(v[0],v[2]+y0,v[1]))
   if not Geometry2D.is_point_in_polygon(Vector2(c.x,c.z),outline):continue
   var n=Vector3.ZERO
   for j in world.size():n+=(world[j-1]-world[0]).cross(world[j]-world[0])
   n=n.normalized()
   if n.y<0.:n=-n
   c.y=n.dot(world[0]-c)/n.y
   var u=Vector3.UP.cross(n).normalized()
   var frame=Basis(u,n,u.cross(n))
   m.box(c+n*.076,Vector3(.874,.133,1.107),EDGE,1,0.,frame)
   m.box(c+n*.152,Vector3(.714,.035,.92),Color("536579"),2,0.,frame)
   count+=1
   break
 # Service walkway and step treads on the slope below the ridge.
 var frame=Basis(Vector3.UP,-2.81)*Basis(Vector3.RIGHT,.667)
 var seat=Vector3(-365.89,y0+15.088,46.35)+frame.z*.996
 var eave=Vector3(-356.98,y0+11.01,38.28)
 var slope=Vector3(-14.45,-.01,4.97).cross(Vector3(-12.98,3.96,9.63)).normalized()
 for s in BOTH:
  for t in BOTH:
   var foot=seat+frame.x*s*.78+frame.z*t*.13
   support(foot,eave,slope)
 for s in BOTH:
  m.box(seat+frame.z*s*.17,Vector3(2.03,.061,.053),EDGE,1,0.,frame)
 for i in 16:
  m.box(seat+frame.x*(i-7.5)*.122+frame.y*.035,Vector3(.055,.058,.426),SHADOW,1,0.,frame)
 for i in 5:
  var tread=seat+frame.x*.841+frame.z*(.457+i*.389)
  m.box(tread,Vector3(.453,.051,.157),EDGE,1,0.,rot)
  for s in BOTH:
   var a=tread+frame.x*(s*.154)
   support(a,eave,slope)
 print("TW_MOS DF80 lights ",count)

func support(a,eave,slope):
 var run=slope.dot(a-eave)/slope.y
 if run<.02 or run>.58:push_error("Roof support outside slope "+str(run))
 m.tube(a-Vector3.UP*(run+.036),a,.024,EDGE,1,8)
