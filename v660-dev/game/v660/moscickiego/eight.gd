extends "res://v660/moscickiego/fronts.gd"

# Facade survey and rectified street photograph in references/start2.md.
# s increases to the west. Heights relative to the rebased GML datum.
const OCHRE=Color("b69071")
const BASE=Color("724539")
const CREAM=Color("e7d6b7")
const REVEAL=Color("87644c")
const DARK=Color("39261e")
const INK=Color("273439")
const PAPER=Color("e9e9dc")
# The retained sidewalk falls 0.78 m vs 1.24 m in the scan.
# Fit the two sill courses and plinth to its midpoint, without
# displacing the registered roof or the west annex.
const LOW=1.94
const HIGH=5.29
var y0

func build(scene,lift):
 d=scene
 key="D760"
 m.group="MOS_D760"
 plane(-221.94,50.93,-249.37,40.14)
 y0=lift-8.6859
 # Replace the three flat triangles, including the depth of the entrance.
 wall_part(0.,1.98,-1.6,9.58)
 wall_part(3.22,span,-1.6,9.58)
 wall_part(1.98,3.22,3.91,9.58)
 for i in 7:
  var x=2.55+4.*i
  if i==3:
   poster(x)
  else:
   if i==0:portal()
   else:opening(x,LOW,1.35,i in [1,2,5])
   opening(x,HIGH,1.4,i in [0,1,2])
  for h in [LOW-.092,HIGH-.092]:
   if h>4. and i==3:continue
   if i==0 and h<4.:
    for side in BOTH:box(2.6+side*1.152,y0+h,.079,1.048,.153,.104,Color("be9c7d"))
   else:box(x,y0+h,.079,3.39,.153,.104,Color("be9c7d"))
  for j in 16:
   box(x+(j-7.5)*.204,y0+8.461,.091,.092,.279,.133,Color("ac8869"))
 for i in 8:
  var x=.55+4.*i
  var w=.723
  if i==0:
   x=.458
   w=.912
  elif i==7:
   x=(span+28.189)*.5
   w=span-28.189
  render_panel(x,y0+4.878,.097,w,7.496,.145,CREAM)
  render_panel(x,y0-.236,.1,w,2.733,.15,BASE)
 box(span*.5,y0+8.863,.103,span,.66,.156,CREAM)
 for i in 142:box((i+.5)*span/142.,y0+9.237,.155,.095,.229,.234,Color("ba9878"))
 for band in [[9.36,.083,.349],[9.46,.125,.402],[9.538,.049,.454]]:
  box(span*.5,y0+band[0],band[2]*.5-.054,span,band[1],band[2],Color("cbb091"))
 tube(Vector3(0.,y0+9.59,.334),Vector3(span,y0+9.57,.334),.084,Color("4c4039"))
 for x in [.158,span-.159]:
  tube(Vector3(x,y0-.53,.229),Vector3(x,y0+9.19,.229),.062,Color("867b71"))
  tube(Vector3(x,y0+9.19,.229),Vector3(x,y0+9.59,.334),.066,Color("6b6158"))
  for i in 5:box(x,y0+.69+1.86*i,.224,.165,.058,.164,SLATE)
 finish_roof()
 rear()
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 var mineral=d.plaster.duplicate()
 mineral.vertex_color_use_as_albedo=true
 mineral.vertex_color_is_srgb=true
 mineral.normal_scale=.51
 for i in node.mesh.get_surface_count():
  if node.mesh.surface_get_material(i)==GEO._material(GEO.POWDER):
   node.set_surface_override_material(i,mineral)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func finish_roof():
 # Use the measured eaves and ridge endpoints for both party walls.
 var w=Vector3(-249.37,y0+9.58,40.14)
 var e=Vector3(-221.94,y0+9.60,50.93)
 var wr=Vector3(-251.88,y0+12.14,46.62)
 var er=Vector3(-224.43,y0+12.15,57.41)
 var wb=Vector3(-254.65,y0+9.50,53.25)
 var eb=Vector3(-227.05,y0+9.52,64.07)
 for edge in [[w,wr,-1.,.51],[wr,wb,-1.,.51],[e,er,1.,.55],[er,eb,1.,.55]]:
  var a=edge[0]
  var b=edge[1]
  var along=a.direction_to(b)
  var across=along.cross(Vector3.UP).normalized()
  var frame=Basis(across,across.cross(along),-along)
  var center=(a+b)*.5+axis*.119*edge[2]
  var h=edge[3]
  m.box(center+Vector3.UP*(h*.5-.093),Vector3(.269,h+.111,a.distance_to(b)+.113),CREAM,1,0.,frame)
  m.box(center+Vector3.UP*h,Vector3(.342,.082,a.distance_to(b)+.088),Color("8b8782"),2,0.,frame)
 for row in [[-223.63,54.39,.60,.7,218.73],[-225.80,59.82,.70,.80,218.67]]:
  var cap=y0+row[4]-206.17
  var base=y0+10.46
  var center=Vector3(row[0],(cap+base)*.5,row[1])
  m.box(center,Vector3(row[2],cap-base,row[3]),Color("b1a695"),1,0.,rot)
  center.y=cap
  m.box(center-Vector3.UP*.054,Vector3(row[2]+.086,.118,row[3]+.086),Color("665f59"),1,0.,rot)
  for side in BOTH:
   m.box(center+axis*side*.141,Vector3(.198,.028,.339),INK,1,0.,rot)
 m.tube(wr,er,.069,Color("636363"),2,10)
 for data in [[-242.18,58.64,217.53],[-241.92,58.75,216.80]]:
  var end=Vector3(data[0],y0+data[2]-206.17,data[1])
  var base=Vector3(data[0],y0+9.256,data[1])
  m.tube(base,end,.096,Color("636465"),2,12)
  m.tube(base,base+normal*.497,.101,Color("636465"),2,12)
  m.tube(end-Vector3.UP*.168,end,.124,SLATE,2,12)
  m.tube(base+Vector3.UP*.224,base+Vector3.UP*.298,.109,SLATE,2,12)
 # Both frames are aligned with the actual retained triangle.
 var faces=d.get_node("MOS_D760_Slopes").mesh.get_faces()
 var mounts=0
 for point in [Vector3(-236.13,10.,47.23),Vector3(-244.1,10.,54.1)]:
  for i in range(0,faces.size(),3):
   var hit=Geometry3D.ray_intersects_triangle(point,Vector3.DOWN,faces[i],faces[i+1],faces[i+2])
   if hit==null:continue
   var up=Plane(faces[i],faces[i+1],faces[i+2]).normal
   if up.y<0.:up=-up
   var z=axis.cross(up).normalized()
   var frame=Basis(up.cross(z),up,z)
   if point.x> -240.:
    m.box(hit+up*.04,Vector3(.611,.229,.741),STONE,1,0.,frame)
    m.box(hit+up*.154,Vector3(.66,.079,.818),Color("ccd6de"),1,0.,frame)
   else:
    m.box(hit+up*.008,Vector3(.904,.116,1.35),Color("b7b9b8"),1,0.,frame)
    m.box(hit+up*.076,Vector3(.78,.047,1.23),Color("485560"),1,0.,frame)
   mounts+=1
   break
 if mounts!=2:push_error("D760 slope fittings")

func rear():
 plane(-254.65,53.25,-227.05,64.07)
 # The 2017 returns distinguish two registers, not the former three.
 # Three lower reveals continue down towards the terrace. The precise
 # joinery and layout beyond this wall are not known.
 var axes=[3.4,7.,10.7,15.3,19.,22.6,26.8]
 var last=0.
 var paint=Color("c4ab90")
 for i in axes.size():
  var x=axes[i]
  var wide=i in [1,3,6]
  var foot=1.006 if wide else LOW
  var left=x-.665
  render_panel((left+last)*.5,y0+3.915,.062,left-last,11.02,.163,paint)
  last=x+.665
  var lower=-1.595
  for hole in [[foot,3.55],[HIGH,6.83],[9.425,9.425]]:
   if i==4 and hole[0]==foot:continue
   render_panel(x,y0+(lower+hole[0])*.5,.062,1.33,hole[0]-lower,.163,paint)
   lower=hole[1]
   if hole[1]==hole[0]:continue
   var h=hole[1]-hole[0]
   var center=y0+(hole[0]+hole[1])*.5
   box(x,center,.026,1.33,h,.039,DARK)
   glazing(x,center,.065,1.178,h-.163)
   for s in BOTH:
    box(x+s*.612,center,.094,.084,h,.073,WOOD)
    box(x,center+s*(h*.5-.046),.094,1.244,.087,.073,WOOD)
   box(x,center,.102,.049,h,.063,WOOD)
   box(x,center+h*.224,.103,1.173,.055,.059,WOOD)
   if h<2.:box(x,y0+hole[0]-.042,.128,1.46,.079,.273,STONE)
 render_panel((span+last)*.5,y0+3.915,.062,span-last,11.02,.163,paint)
 box(span*.5,y0+9.441,.086,span,.135,.299,CREAM)
 box(span*.5,y0-.506,.093,span,2.116,.134,BASE)
 tube(Vector3(0.,y0+9.516,.25),Vector3(span,y0+9.516,.25),.081,SLATE)
 for x in [.21,span-.21]:
  tube(Vector3(x,y0-.99,.231),Vector3(x,y0+9.51,.231),.061,Color("897e72"))
  for k in 6:box(x,y0+.38+1.66*k,.216,.159,.05,.164,SLATE)

func sprig(x,y,z,side,tone):
 for j in 7:
  var h=y+(j-3)*.061
  var u=x+side*(.136-.011*(j-3)*(j-3))
  box(u,h,z-.021,.022,.087,.082,tone,side*(j-3)*.26)
  box(u+.057*side,h+.024,z-.019,.108,.041,.084,tone,.57*side)
  if j%2==0:box(u-.053*side,h+.022,z-.021,.087,.039,.077,tone,-.61*side)

func render_panel(x,y,z,w,h,depth,tone):
 m.box(pt(x,y,z),Vector3(w,h,depth),tone,GEO.POWDER,0.,rot)

func wall_part(a,b,base,top):
 var c=(a+b)*.5
 var y=y0+(base+top)*.5
 var w=b-a
 # Face strips leave a physical reveal at each aperture.
 render_panel(c,y,-.251,w,top-base,.104,OCHRE)
 var left=a
 for i in 7:
  if i==3:continue
  var x=2.55+i*4.
  var lo=maxf(x-.581,a)
  var hi=minf(x+.581,b)
  if lo>=hi:continue
  if lo>left:render_panel((lo+left)*.5,y,-.083,lo-left,top-base,.236,OCHRE)
  var bottom=base
  for gap in [[LOW,LOW+1.35],[HIGH,HIGH+1.4],[top,top]]:
   var stop=gap[0]
   if stop>bottom:
    render_panel((lo+hi)*.5,y0+(bottom+stop)*.5,-.083,hi-lo,stop-bottom,.236,OCHRE)
   bottom=maxf(bottom,gap[1])
  left=hi
 if b>left:render_panel((b+left)*.5,y,-.083,b-left,top-base,.236,OCHRE)
 if base<0.:render_panel(c,y0-.236,.033,w,2.735,.029,BASE)
 d.barrier(pt(c,y,-.076),Vector3(w,top-base,.264)).rotation.y=yaw

func opening(x,h,height,clear):
 var y=y0+h+height*.5
 var cap=y0+h+1.97
 # Stepped hood, return shadow and narrow sill. Blind fields
 # retain a painted recess without glazing or a projecting frame.
 box(x,cap-.069,.126,1.84,.138,.202,CREAM)
 for s in BOTH:
  box(x+s*.854,cap-.265,.126,.14,.269,.202,CREAM)
  box(x+s*.998,cap-.447,.128,.421,.131,.204,CREAM)
  box(x+s*.588,y,-.045,.04,height+.021,.169,REVEAL)
 box(x,y+height*.5,-.053,1.185,.051,.177,REVEAL)
 if not clear:
  render_panel(x,y,-.127,1.16,height,.161,Color("b58c69"))
  return
 box(x,y,-.17,1.167,height,.107,DARK)
 glazing(x,y,-.093,.991,height-.152)
 for s in BOTH:
  box(x+s*.541,y,-.067,.087,height,.082,DARK)
  box(x,y+s*(height*.5-.041),-.067,1.036,.088,.082,DARK)
 box(x,y,-.05,.026,height-.14,.035,DARK)
 box(x,y+.277,-.05,1.,.026,.035,DARK)
 box(x,y0+h-.032,.051,1.28,.071,.364,Color("654a39"))

func portal():
 # The van obscures the joinery. The recess and sill are from ALS.
 var foot=y0+.742
 var top=y0+3.91
 var h=top-foot
 var y=(foot+top)*.5
 for s in BOTH:
  box(2.6+s*.598,y,-.35,.052,h,.664,REVEAL)
  box(2.6+s*.532,y,-.537,.084,h,.146,DARK)
 box(2.6,top-.041,-.34,1.238,.091,.679,DARK)
 box(2.6,y,-.632,1.227,h,.096,DARK)
 glazing(2.6,y+.205,-.553,.961,h-.671)
 for v in [foot+.52,top-.694]:
  box(2.6,v,-.485,1.038,.106,.083,DARK)
 box(2.993,foot+1.073,-.451,.041,.361,.057,BRASS)
 for k in 2:
  var high=foot-k*.186
  var z=-.374+.358*k
  box(2.6,high-.351,z,1.239,.702,.358,STONE)
  d.barrier(pt(2.6,high-.351,z),Vector3(1.24,.702,.358)).rotation.y=yaw
 var leaf=d.barrier(pt(2.6,y,-.614),Vector3(1.235,h,.15))
 leaf.rotation.y=yaw
 leaf.name="MOS_Entry_D760"
 if not d.entrance_points.has(key):d.entrance_points[key]=[]
 d.entrance_points[key].append([pt(2.6,y,-.539),normal,axis,h])
 var text=sign_text("PIÙ",2.57,y0+4.794,.069)
 text.pixel_size=.0097
 text.modulate=WHITE
 var sub=sign_text("MUSIC\nPUB",2.57,y0+4.296,.069)
 sub.pixel_size=.0049
 sub.modulate=WHITE
 sprig(2.074,y0+4.584,.09,-1.,WHITE)
 for s in BOTH:
  var plate=sign_text("PIÙ",3.741+s*.054,y0+4.053,.397)
  plate.rotation.y+=s*PI*.5
  plate.pixel_size=.0041
  plate.modulate=Color("dfbd7f")
 for j in 13:
  var a=PI*j/12.
  box(3.741,y0+4.31+.136*sin(a),.366+.194*cos(a),.051,.051,.064,DARK)
 box(3.741,y0+4.027,.385,.085,.511,.71,INK)
 for v in [3.754,4.299]:
  box(3.741,y0+v,.359,.055,.048,.707,DARK)

func art(x,y,z,w,h,depth,tone,tilt=0.):
 # All parts of the illustration share a backing. The smallest
 # layer spacing is 1.5 mm. Keep the border close in oblique views.
 var back=.089
 var front=.122+(z+depth*.5-.16)*.173
 box(x,y,(back+front)*.5,w,h,front-back,tone,tilt)

func poster(x):
 # Original two-tone illustration of a compact car and a street arcade.
 # No photograph, external font or raster asset is bundled.
 var y=y0+2.325
 var sky=Color("738d94")
 var tint=Color("9fb3b0")
 box(x,y+2.845,.069,3.23,5.69,.097,INK)
 art(x,y+2.843,.151,3.153,5.617,.022,sky)
 for i in 6:
  var u=x-1.397+i*.388
  var top=5.644-i*.318
  art(u,y+top*.5,.17,.382,top,.014,tint if i%2 else PAPER)
  for j in 3:
   art(u,y+top-.447-j*.927,.186,.216,.625,.022,sky)
   art(u,y+top-.786-j*.927,.198,.332,.074,.021,PAPER)
  art(u,y+1.071,.19,.319,1.754,.018,INK)
 art(x,y+.694,.216,3.148,1.266,.018,PAPER)
 for i in 6:art(x-.927+i*.12,y+.209+i*.152,.23,1.301,.043,.017,tint,.107)
 art(x+.791,y+1.39,.238,1.461,1.131,.026,PAPER)
 art(x+.882,y+1.613,.274,1.268,.566,.023,INK)
 art(x+.469,y+1.593,.294,.041,.614,.02,PAPER,-.123)
 art(x+.419,y+.849,.253,2.273,.839,.027,sky)
 art(x+.442,y+.704,.281,2.197,.313,.018,INK)
 art(x+.386,y+1.13,.301,2.313,.113,.024,PAPER)
 for cx in [x-.421,x+1.19]:
  tube(Vector3(cx,y+.864,.118),Vector3(cx,y+.864,.151),.188,PAPER)
  tube(Vector3(cx,y+.864,.147),Vector3(cx,y+.864,.155),.135,tint)
  art(cx,y+.398,.268,.321,.472,.022,INK)
 for k in 3:art(x+.361,y+.632+k*.074,.317,.923,.024,.021,PAPER)
 for s in BOTH:
  art(x+s*1.512,y+2.825,.356,.025,5.523,.018,PAPER)
  art(x,y+2.825+s*2.751,.356,3.01,.023,.018,PAPER)
 var label=sign_text("S O P R A N O",x,y0+8.874,.214)
 label.pixel_size=.0114
 label.modulate=INK
 label.visibility_range_end=70.
 for s in BOTH:
  sprig(x+1.755*s,y0+8.885,.224,s,INK)
  box(x-1.026+s*.268,y0+1.51,.075,.512,.329,.082,Color("855b34"))
  box(x-1.026+s*.268,y0+1.51,.123,.456,.291,.029,Color("e5b253"))
  box(x-1.026+s*.268,y0+1.51,.145,.071,.029,.026,DARK)

func check(scene):
 d=scene
 plane(-221.94,50.93,-249.37,40.14)
 var space=d.get_world_3d().direct_space_state
 var query=PhysicsShapeQueryParameters3D.new()
 var capsule=CapsuleShape3D.new()
 capsule.radius=.38
 capsule.height=1.76
 query.shape=capsule
 var walls=0
 var walks=0
 for i in 145:
  var x=.29+i*.2
  var h=space.intersect_ray(PhysicsRayQueryParameters3D.create(pt(x,-4.,.781),pt(x,-9.,.781)))
  if not h or not str(h.collider.name).begins_with("sidewalk"):
   push_error("D760 walk "+str([x,h]))
   return false
  query.transform=Transform3D(Basis.IDENTITY,h.position+Vector3.UP*.969)
  for s in BOTH:
   query.motion=axis*s*.2
   if space.intersect_shape(query,1) or space.cast_motion(query)[0]<.999:
    push_error("D760 obstruction "+str([x,s]))
    return false
   walks+=1
  for y in [-4.94,-4.23,-1.47,1.92]:
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pt(x,y,.693),pt(x,y,-.99)))
   var depth=-.539 if x>1.98 and x<3.22 and y< -2.7 else .056
   if not hit or hit.position.distance_to(pt(x,y,depth))>.007:
    push_error("D760 depth "+str([x,y,depth,hit]))
    return false
   walls+=1
 var steps=0
 for x in [2.22,2.6,2.98]:
  var previous=-INF
  for z in [.177,.08,-.28]:
   var h=space.intersect_ray(PhysicsRayQueryParameters3D.create(pt(x,-4.,z),pt(x,-9.,z)))
   if not h or previous!=-INF and not (h.position.y-previous>.131 and h.position.y-previous<.19):return false
   previous=h.position.y
   steps+=1
 var rear_hits=0
 var rear_points=[Vector3(-218.61,-2.61,64.82),Vector3(-221.67,-2.61,65.72),Vector3(-226.27,-2.61,67.04)]
 for i in 2:
  var a=rear_points[i]
  var b=rear_points[i+1]
  var out=Vector3.UP.cross(a.direction_to(b))
  for j in 12:
   var p=a.lerp(b,(j+.5)/12.)
   var h=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+out*.424,p-out*.14))
   if not h or h.position.distance_to(p)>.003 or h.normal.dot(out)<.99:
    push_error("D760 annex "+str([p,h]))
    return false
   rear_hits+=1
 print("TW_MOS rear8 ",rear_hits)
 var bounds=d.get_node("MOS_D760").get_aabb()
 if absf(bounds.end.y-6.16)>.18:return false
 if d.get_node("MOS_D760_Slopes").mesh.get_faces().size()!=42:return false
 print("TW_MOS eight ",walls," ",walks," ",steps," ",bounds.end.y)
 return true
