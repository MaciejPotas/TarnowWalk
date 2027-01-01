extends "res://v660/moscickiego/fronts.gd"

# D870. Local datum H 200.85. The upper door is inferred from the stair flight.
const KEY="D870"
const BASE=-13.996
const PLASTER=Color("e2d9bf")
const SAND=Color("a08b7c")
const PLINTH=Color("88817c")
const TRIM=Color("efe3c9")
const FRAME=Color("f4f1eb")
const TIN=Color("493d38")
const IRON=Color("393539")
const RED=Color("373539")
var faces=[]
var count=0

static func v(s,t,h):
 return [-932.01+.9867*s-.1625*t,51.68-.1625*s-.9867*t,BASE+h]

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
 part((a+b)*.5,(low+high)*.5,z-.081,b-a,high-low,.162,c)

func pane(x,w,h,top,depth):
 count+=1
 var y=(h+top)*.5
 var z=-depth
 var height=top-h
 part(x,y,z-.067,w+.04,height+.024,.106,IRON)
 glazing(x,BASE+y,z+.012,w-.106,height-.112,count in [1,6])
 for e in BOTH:
  part(x+e*(w*.5-.043),y,z+.034,.086,height,.118,FRAME)
  part(x,y+e*(height*.5-.044),z+.035,w,.088,.121,FRAME)
  part(x+e*(w*.5+.04),y,z*.5,.078,height,depth,PLASTER)
 part(x,y,z+.046,.074,height,.096,FRAME)
 part(x,top-.398,z+.045,w,.073,.105,FRAME)
 part(x,h-.046,z*.5+.042,w+.156,.093,depth+.164,TIN)
 part(x,top+.033,z*.5,w+.128,.066,depth+.025,TRIM)

func band(a,b,bottom,top):
 fill(a,b,bottom,top,PLASTER)
 for h in [4.966,7.976]:
  if bottom<h and top>h:part((a+b)*.5,h,.024,b-a,.065,.073,TIN)

func wall(axes,high,id):
 var edge=0.
 var n=0
 for a in axes:
  var left=a[0]-a[1]*.5
  var right=a[0]+a[1]*.5
  if left>edge:
   fill(edge,left,-1.47,1.128,PLINTH,.021)
   band(edge,left,1.128,high)
   var slim=id=="Front" and n==0
   solid((edge+left)*.5,3.98,-.088 if slim else -.199,left-edge,10.74,.176 if slim else .401,id+str(n))
  var y=-1.47
  for h in a[2]:
   if h<2.1:
    fill(left,right,y,h,PLINTH)
    entry(a[0],h)
    y=h+2.142
   else:
    if y<0.:
     fill(left,right,y,1.128,PLINTH,.021)
     y=1.128
    band(left,right,y,h)
    var height=.604 if h>8.9 else 1.259 if h>8. else 1.463
    pane(a[0],a[1],h,h+height,.252)
    y=h+height
  if a[2][0]>2.1:solid(a[0],3.98,-.199,a[1],10.74,.401,id+"W"+str(n))
  band(left,right,y,high)
  edge=right
  n+=1
 if edge<span:
  fill(edge,span,-1.47,1.128,PLINTH,.021)
  band(edge,span,1.128,high)
  solid((edge+span)*.5,3.98,-.199,span-edge,10.74,.401,id+"End")

func entry(x,h):
 var y=h+1.071
 var wood=Color("614634")
 var width=1.068
 part(x,y,-.211,width,2.142,.143,wood)
 for sign0 in BOTH:
  part(x+sign0*(width*.5-.041),y,-.086,.082,2.142,.183,TIN)
  part(x+sign0*(width*.5+.047),y,.017,.106,2.215,.066,TRIM)
 part(x,y+1.08,-.075,width+.105,.083,.212,TIN)
 glazing(x,BASE+y+.344,-.125,width-.322,1.121,false)
 for k in 4:part(x+(k-1.5)*.198,y-.651,-.121,.164,.521,.048,TIN)
 part(x+width*.319,y,-.064,.194,.039,.096,TRIM)
 solid(x,y,-.183,width,2.142,.139,"Landing")
 d.entrance_points[key].append([pt(x,BASE+y,-.1135),normal,axis,2.142])

func stairs():
 side(0.,0.,5.17,0.)
 for j in 11:
  var h=.165+.1672*j-.026*maxf(0.,1.-j*.25)
  var x=.816+j*.311 if j<10 else 4.536
  var w=.311 if j<10 else 1.531
  part(x,h*.5-.101,.762,w,h+.109,1.473,PLINTH)
  part(x,h-.046,.762,w+.029,.092,1.491,SAND)
  solid(x,h*.5-.064,.762,w,h+.128,1.473,"Tread"+str(j))
  if j%2==0:rod(x,h-.076,1.428,x,h+.959,1.428,.031,IRON)
 rod(.731,1.079,1.428,3.859,2.758,1.428,.047,TIN)
 rod(3.859,2.758,1.428,5.147,2.758,1.428,.047,TIN)
 for j in 23:
  var x=.833+j*.131
  var h=.157+(x-.8)*.537
  rod(x,h-.144,1.426,x,h+.923,1.426,.017,IRON)
 for i in 10:rod(3.859+i*.127,1.824,1.426,3.859+i*.127,2.758,1.426,.018,IRON)
 for i in 11:
  var x=.816+i*.311 if i<10 else 4.458
  solid(x,.167*(i+1)+.447,1.428,.311 if i<10 else 1.375,.934,.057,"Rail"+str(i))
 side(5.17,0.,5.17,-1.42)
 wall([[.729,1.068,[1.837,5.762,8.782]]],12.279,"Return")
 for e in BOTH:
  m.box(pt(.721+e*.355,BASE+4.282,.552),Vector3(.793,.102,1.261),RED,GEO.MATTE,0.,rot*Basis(Vector3.BACK,-e*.411))
  rod(.721+e*.648,3.951,.017,.721+e*.648,4.117,.97,.033,TIN)
 part(.721,4.078,.549,1.438,.087,1.218,TIN)
 for e in BOTH:
  rod(.721,4.418,1.157,.721+e*.716,4.103,1.157,.039,TIN)
 solid(.721,4.074,.549,1.438,.089,1.218,"Canopy")
 side(5.17,-1.42,10.03,-1.42)
 wall([[3.413,1.261,[2.816,5.762,8.782]]],10.431,"Front")
 side(0.,0.,5.17,0.)
 for a in [[-2.45,2.1,3.41],[-1.05,1.98,4.02],[7.76,2.72,3.56],[8.73,2.44,3.53],[9.62,2.4,3.61],[10.39,2.69,3.66]]:
  shrub(a[0],a[1],a[2])

func shrub(x,z,h):
 var y=WALK.floor_sample(d,pt(x,0.,z))-BASE
 m.tube(pt(x,BASE+y-.093,z),pt(x,BASE+y+.03,z),.429,Color("3f3429"),1,15)
 rod(x,y-.229,z,x,h-.18,z,.071,WOOD)
 solid(x,(h+y)*.5,z,.573,h-y,.578,"Shrub"+str(x))
 for i in 23:
  var t=i/23.
  var r=.39*pow(1.-t,.498)
  for j in 7:
   var a=j*.8976+i*2.399
   var dir=Vector3(cos(a),0.,sin(a))
   var v0=Vector3(-dir.z,0.,dir.x)
   var level=y+.166+(h-y-.418)*t
   var tip=pt(x,BASE+level+.315,z)+dir*r*.889
   var p=pt(x,BASE+level-.11,z)+dir*r*(.987+.191*sin(4.29*i+j))
   var q=pt(x,BASE+level-.016,z)+dir*r*.334
   var c=Color("2d4518").lightened(.041+.044*sin(i*1.14+j))
   m.layer(1).quad(q,p-v0*r*.548,tip,tip,(dir-v0*.44).normalized(),c)
   m.layer(1).quad(q,tip,tip,p+v0*r*.548,(dir+v0*.44).normalized(),c)
   m.layer(1).quad(p-v0*r*.548,p+v0*r*.548,tip,tip,dir,c.darkened(.101))

func cap(a,b,h,y,z):
 var p=pt(a,BASE+h-.012,0.)
 var q=pt(b,BASE+h-.012,0.)
 m.layer(GEO.PAINT).quad(p,q,pt(b,BASE+z,0.),pt(a,BASE+y,0.),normal,PLASTER)

func elevations():
 side(0.,0.,5.17,0.)
 wall([[2.423,1.546,[2.812,5.798,8.934]]],9.628,"South")
 cap(0.,5.087,9.628,9.683,12.446)
 cap(5.087,5.17,9.628,12.446,12.391)
 side(5.17,-1.42,10.03,-1.42)
 cap(0.,2.016,10.431,12.389,11.178)
 cap(2.016,4.86,10.431,11.178,10.529)
 side(-.05,8.17,0.,0.)
 wall([[2.152,1.39,[2.812,5.798]],[5.782,1.354,[2.812,5.798]]],9.601,"Street")
 kana_label("Wilsona 1",7.283,BASE+1.736,.033,.005,IRON)
 side(10.03,-1.42,10.02,7.7)
 wall([[2.325,1.4,[2.812,5.798]],[7.358,1.292,[2.812,5.798]]],10.457,"East")
 side(10.02,7.7,-.05,8.17)
 wall([[2.017,1.422,[2.812,5.798]],[5.,1.362,[2.812,5.798]],[8.013,1.346,[2.812,5.798]]],9.612,"North")
 cap(0.,2.756,9.612,10.559,11.198)
 cap(2.756,4.89,9.612,11.198,12.461)
 cap(4.89,span,9.612,12.461,9.622)
 for x in [.175,span-.177]:
  var roof=10.444 if x<1. else 9.327
  var offset=-.717 if x<1. else .798
  rod(x,-1.272,.097,x,roof-.399,.097,.077,TIN)
  rod(x,roof-.399,.097,x+offset,roof,.093,.074,TIN)

func roofs():
 side(0.,0.,5.17,0.)
 var a=v(-.662,-.661,9.351)
 var b=v(4.743,-1.778,12.308)
 var c=v(5.07,-1.778,12.478)
 var e=v(7.178,-1.778,11.192)
 var f=v(10.592,-1.778,10.414)
 var g=v(-.662,8.642,9.297)
 var h=v(5.152,8.422,12.486)
 var k=v(7.278,8.342,11.203)
 var l=v(10.589,8.215,10.453)
 faces.append(["Roof",[a,b,c,h,g]])
 faces.append(["Roof",[c,e,k,h]])
 faces.append(["Roof",[e,f,l,k]])
 for pair in [[a,b],[b,c],[c,e],[e,f],[f,l],[l,k],[k,h],[h,g],[g,a],[c,h]]:
  var p=pair[0]
  var q=pair[1]
  m.tube(Vector3(p[0],p[2],p[1]),Vector3(q[0],q[2],q[1]),.086 if p==c and q==h else .064,RED,1,10)
 for item in [[8.39,.65,2.067,1.204,12.77],[8.085,4.192,1.949,.621,12.66],[7.54,7.299,1.268,.913,12.99]]:
  var x=item[0]
  var z=-item[1]
  var w=item[2]
  var depth=item[3]
  var top=item[4]
  part(x,top-1.304,z,w,2.488,depth,PLINTH)
  part(x,top-.074,z,w+.112,.148,depth+.113,TIN)
  for n in 3:part(x+(n-1)*w*.301,top,z,w*.211,.035,depth*.559,IRON)
 for i in 2:
  var tilt=rot*Basis(Vector3.BACK,.5 if i==0 else -.541)
  var center=pt(1.76 if i==0 else 6.24,BASE+(10.677 if i==0 else 11.828),-6.094)
  m.box(center,Vector3(.874,.136,1.262),TIN,GEO.MATTE,0.,tilt)
  m.box(center+tilt.y*.078,Vector3(.733,.03,1.141),FRAME,GEO.MATTE,0.,tilt)
  m.box(center+tilt.y*.098,Vector3(.631,.029,1.024),SLATE,GEO.MATTE,0.,tilt)
 for x in [-.058,10.144]:
  var height=9.33 if x<0. else 10.376
  var z=.065 if x<0. else 1.519
  rod(x,-.216,z,x,height-.292,z,.079,TIN)
  rod(x,height-.292,z,x+(-.547 if x<0. else .338),height,z,.081,TIN)

func fence():
 side(-3.17,8.54,-3.17,-2.324)
 for j in 6:
  var x=span*j/5.
  var h=WALK.floor_sample(d,pt(x,0.,0.))-BASE
  part(x,h+.649,0.,.32,2.164,.323,PLASTER)
  part(x,h+1.748,0.,.389,.084,.397,TIN)
  if j==5:break
  part(x+span*.1,h-.077,0.,span*.2,.654,.25,PLINTH)
  for k in 13:part(x+.229+k*.14,h+.835,0.,.039,1.158,.048,IRON)
  for y in [.382,1.267]:part(x+span*.1,h+y,0.,span*.2,.061,.071,IRON)
 solid(span*.5,.014,0.,span,2.809,.269,"Fence")
func record(scene):
 d=scene
 key=KEY
 m.group="MOS_D870"
 d.entrance_points[key]=[]
 elevations()
 stairs()
 roofs()
 fence()
 faces.append(["Wall",[v(.44,0.,0.),v(.44,7.71,0.),v(.44,7.71,4.31),v(.44,0.,4.42)]])
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in node.mesh.get_surface_count():
  if node.mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS D870 ",count," ",d.entrance_points[key].size())
 return [BASE,faces]
