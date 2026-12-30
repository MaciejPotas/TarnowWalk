extends RefCounted

# DAC2, edge 8. World heights use the same local datum as gold.gd.
# Width and recess depth estimated from the dressed portal and two treads.
const LEVEL=3.752
const HALF=1.215
const HEAD=3.658
const BACK=-.94
const END=.321
const TREAD=.318
const RISE=.146

# Exact signatures (5 mm tolerance, independent of vertex winding) in the
# original survey tile. Only these triangles cross the new gate opening.
const BACKING=[Vector3(297.54,18.864,-244.71),Vector3(301.34,2.104,-244.20),
 Vector3(297.54,2.104,-244.71),Vector3(298.9,16.794,-244.531),Vector3(301.34,17.024,-244.20)]

static func legacy_face(a,b,c):
 var mask=0
 for v in [a,b,c]:
  for i in BACKING.size():
   if v.distance_squared_to(BACKING[i])<.000025:mask|=1<<i
 return mask in [7,11,26]

static func cut_face(row,face):
 if row[0]!="DAC2" or face[0]!="Wall":return false
 var points=face[1]
 return points[0].slice(0,2)==row[1][7] and points[1].slice(0,2)==row[1][8]

static func quad(faces,a,b,c,d):
 faces.append_array(PackedVector3Array([a,b,c,a,c,d]))

static func collision(scene,faces,mid,along,n,length,low,high):
 var width=length*.5
 var u=Vector3.UP
 var left=mid-along*HALF
 var right=mid+along*HALF
 var roof=u*(LEVEL+HEAD)
 var back=n*BACK
 var origin=mid+n*(END+TREAD*2.)
 var landing=scene.height(origin.x,origin.z)+RISE*2.
 # Three masonry panels, reveals, soffit and the recessed door.
 for limits in [[-width,-HALF,low],[HALF,width,low],[-HALF,HALF,LEVEL+HEAD]]:
  var a=mid+along*limits[0]
  var b=mid+along*limits[1]
  quad(faces,a+u*limits[2],b+u*limits[2],b+u*high,a+u*high)
 for edge in [left,right]:
  quad(faces,edge+u*low,edge+back+u*low,edge+back+roof,edge+roof)
 quad(faces,left+roof,right+roof,right+roof+back,left+roof+back)
 quad(faces,left+back+u*low,right+back+u*low,right+back+roof,left+back+roof)
 for step in 2:
  var y=landing-RISE*step
  var z=BACK if step==0 else END
  var a=n*z+u*y
  var b=n*(END+step*TREAD)+u*y
  quad(faces,left+a,right+a,right+b,left+b)
  quad(faces,left+b,right+b,right+b-u*RISE,left+b-u*RISE)
  for edge in [left,right]:quad(faces,edge+a,edge+b,edge+b-u*(y-low),edge+a-u*(y-low))
 if not scene.entrance_points.has("DAC2"):scene.entrance_points["DAC2"]=[]
 var h=LEVEL+HEAD-landing
 scene.entrance_points["DAC2"].append([mid+back+u*(landing+.5*h),n,along,h])
 if scene.measuring or "--spot660" in OS.get_cmdline_user_args():
  print("TW_GOLD_GATE ",JSON.stringify([length,HALF*2.,BACK,landing,END,TREAD,RISE]))

static func fit(g):
 var x=g.L*.5
 var front=.153
 var back=BACK-front
 var entry=g.pt(x,0.,END+TREAD*2.-front)
 var base=g.d.height(entry.x,entry.z)+RISE*2.-LEVEL
 var wall=Color("b3a28e")
 var stone=Color("a77b60")
 var frame=Color("887f78")
 var steel=Color("4e5053")
 var top=HEAD
 var y=(base+top)*.5
 var length=END-BACK
 var center=(END+BACK)*.5-front
 var w=2.*HALF
 g.box(x,y,back-.032,w,top-base,.064,frame)
 g.box(x,top-.291,back+.012,w-.157,.412,.018,steel)
 g.box(x,top-.569,back+.044,w,.109,.114,frame)
 g.box(x,top-.321,back+.043,.059,.441,.098,frame)
 for side in [-1.,1.]:
  var px=x+side*HALF*.5
  g.d.box(g.pt(px,y-.284,back+.018),Vector3(HALF-.149,top-base-.776,.028),g.d.glass,g.f.basis.get_euler().y)
  g.box(px,base+.159,back+.055,HALF-.07,.182,.047,frame)
  g.box(x+.103*side,base+1.178,back+.115,.037,.387,.096,g.GILD,2)
  var jamb=x+side*HALF
  g.box(jamb+side*.051,(top-.647)*.5,center,.102,top+.647,length,wall)
  var rail=jamb-side*.102
  var p=Vector3(rail,base+1.027,-.536)
  var q=Vector3(rail,base+.736,.561)
  g.beam(p,q,.028,steel,2,9)
  for t in [.07,.57]:
   var a=p.lerp(q,t)
   g.beam(a,a+Vector3.RIGHT*side*.108,.026,steel,2,8)
 g.box(x,y-.286,back+.061,.067,top-base-.612,.079,frame)
 for i in [-1,1]:
  g.box(x+i*.788,y-.286,back+.061,.061,top-base-.612,.083,frame)
  g.box(x+i*.11,base+.964,back+.122,.102,.136,.021,Color("eed798"))
 g.box(x-.198,base+1.647,back+.103,.336,.191,.043,Color("b2b7ae"))
 g.box(x,top+.05,center,w,.1,length,wall)
 for i in 2:
  var level=base-i*RISE
  var depth=length if i==0 else TREAD
  var z=END+i*TREAD-front
  g.box(x,level-.093,z-.5*depth,w,.185,depth,stone)
  g.box(x,level-.018,z-.5*depth,w+.015,.036,depth+.019,stone.lightened(.19))
