extends RefCounted

# Wekslarska 17 at the end of the sightline from the market.
# Axis distances are perspective estimates. The north shop is partly concealed.
const START=Vector3(383.51,0.,-101.65)
const END=Vector3(385.59,0.,-92.55)
const UPPER=[1.046,3.486,6.016,8.021]
const GROUND=[1.061,3.488,6.137,8.017]
var d
var axis=START.direction_to(END)
var normal=axis.cross(Vector3.UP)
var yaw=atan2(-axis.z,axis.x)
var span=START.distance_to(END)
var rail=preload("res://v660/models.gd").new()
var chalk
var dark
var zinc
var cornice
var iron=Color("302f2b")
var bays=[]
var doors=[]

func at(x,y,z):
 return START+axis*x+Vector3.UP*y+normal*z

func box(x,y,z,w,h,t,mat,roll=0.):
 d.box(at(x,y,z),Vector3(w,h,t),mat,yaw,Color.WHITE,0.,roll)

func balcony():
 var x=UPPER[1]
 box(x,7.517,.733,2.822,.189,1.477,cornice)
 box(x,7.622,.753,2.868,.048,1.466,zinc)
 for side in [-1,1]:
  var sx=x+side*1.024
  box(sx,7.344,.654,.222,.184,1.163,cornice)
  d.box(at(sx,7.123,.554),Vector3(.171,.125,1.013),cornice,yaw,Color.WHITE,-.591,0.)
  for z in 8:box(x+side*1.334,8.169,.219+z*.17,.026,1.047,.031,dark)
 for h in [7.699,7.863,8.466,8.664]:
  box(x,h,1.413,2.729,.044,.047,dark)
  for side in [-1,1]:box(x+side*1.334,h,.803,.05,.044,1.219,dark)
 for i in 11:
  var cx=x+(i-5)*.2668
  box(cx,8.172,1.413,.033,1.044,.034,dark)
  if i==10:continue
  for y in [7.781,8.566]:
   rail.ring(at(cx+.133,y,1.413),normal,.079,.011,iron,1,13)
  for side in [-1,1]:
   var start=at(cx+.133,8.16,1.414)
   var last=start
   for k in range(1,13):
    var theta=TAU*k/12.
    var p=start+axis*.104*sin(theta)+Vector3.UP*side*.141*(1.-cos(theta))
    rail.tube(last,p,.013,iron,1,5,false)
    last=p

func opening(k,i,x,w,low,top,door):
 var h=top-low
 var y=(low+top)*.5
 var p=at(x,0.,0.)
 bays.append([k,i,x,w,low,top,door])
 if d.measuring:d.survey_bays.append(["DC35",3,k,i,door,p.x,p.z,y,w,h])
 if door:
  doors.append([x,low])
  d.entrance_points["DC35"].append([p,normal,axis,h])
  if d.measuring:d.survey_doors.append(["DC35",p,normal,axis,h,w,3,i])
 box(x,y,.147,w+(.214 if k==0 else .289),h+.186,.128,chalk if k==1 else dark)
 box(x,y,.219,w+.094,h+.043,.094,dark)
 box(x,y,.279,w-.129,h-.129,.032,d.panes[i%2])
 for s in [-1,1]:
  box(x+s*(w*.5-.014),y,.292,.081,h,.065,dark)
  box(x,y+s*(h*.5-.029),.293,w,.076,.068,dark)
 if w>1.17:box(x,y,.313,.061,h,.062,dark)
 box(x,top-.618,.329,w,.093,.069,dark)
 if k==1:
  box(x,top+.148,.248,w+.525,.141,.327,cornice)
  box(x,top+.253,.208,w+.601,.064,.305,chalk)
  if i!=1:
   box(x,low-.161,.211,w+.291,.242,.243,cornice)
   box(x,low-.039,.247,w+.439,.094,.395,chalk)
  else:box(x,low+.334,.324,w,.593,.061,dark)
 elif door:
  box(x,low+.472,.326,w,.813,.059,dark)
  box(x,low+.482,.357,w-.173,.642,.032,cornice)
  box(x,low+.482,.377,w-.233,.584,.038,dark)
  box(x-.361,low+1.063,.369,.052,.273,.075,zinc)
  box(x,low+.012,.193,w+.127,.062,.386,cornice)
 else:box(x,low-.072,.231,w+.207,.124,.296,zinc)

func roof():
 # Standing seams on the street slope. Both surveyed eaves and ridge are retained.
 var mat=d.material("68766e",.742,.23)
 var sheet=Color("788077")
 for i in 19:
  var x=i*.487+.263
  var y=12.485+.0054*x
  var center=at(x,y+1.246,-2.14)
  d.box(center,Vector3(.031,.041,4.913),mat,yaw,Color.WHITE,.529,0.)
 for i in 18:
  var a=.263+i*.487
  var b=a+.487
  var y=12.474+.0054*a
  var p=at(a,y,0.)
  var q=at(b,y+.0026,0.)
  var rise=Vector3.UP*2.48-normal*4.273
  var n=(Vector3.UP+normal*.58).normalized()
  rail.layer(1).quad(p,q,q+rise,p+rise,n,sheet)
 for x in [2.089,7.839]:
  box(x,13.553,-1.654,1.042,1.288,1.526,mat)
  box(x,13.686,-.866,.754,.804,.131,dark)
  box(x,13.691,-.789,.643,.704,.052,d.panes[0])
  box(x,13.624,-.742,.054,.691,.057,dark)
  box(x,14.197,-1.724,1.257,.113,2.007,zinc)

func build(scene):
 d=scene
 chalk=d.material("ded6c9",.939)
 dark=d.material("39342f",.821)
 zinc=d.material("514e47",.623,.283)
 cornice=d.material("b2a68f",.898)
 if not d.entrance_points.has("DC35"):d.entrance_points["DC35"]=[]
 box(span*.5,7.452,.081,span,10.031,.076,d.material("afa99f",.922))
 box(span*.5,3.636,.119,span,1.495,.049,d.material("8e654e",.941))
 for band in [[7.149,.123,.241],[7.434,.223,.348],[11.804,.171,.293],[12.141,.186,.344],[12.364,.164,.426]]:
  box(span*.5,band[0],.109+band[2]*.5,span,band[1],band[2],chalk)
 for i in 4:
  opening(1,i,UPPER[i],1.266,7.678 if i==1 else 8.462,10.872,false)
  var door=i==1 or i==3
  var x=GROUND[i]
  var y=preload("res://v660/promenade.gd").floor_sample(d,at(x,0.,.521))
  opening(0,i,x,[1.403,1.253,2.185,1.091][i],y if door else y+.903,6.389,door)
 balcony()
 roof()
 box(6.719,6.781,.274,3.432,.614,.214,dark)
 box(6.719,6.777,.393,3.351,.536,.053,chalk)
 var title=Label3D.new()
 title.name="Wekslarska17"
 title.text="F R Y Z J E R"
 title.font_size=92
 title.pixel_size=.00494
 title.outline_size=0
 title.modulate=Color("862d27")
 title.position=at(6.719,6.769,.437)
 title.rotation.y=yaw
 title.double_sided=false
 title.visibility_range_end=57.
 d.add_child(title)
 for x in [.095,span-.161]:
  var y=preload("res://v660/promenade.gd").floor_sample(d,at(x,0.,.328))
  box(x,(12.485+y)*.5,.341,.118,12.485-y,.141,zinc)
  for h in [4.579,6.748,8.611,10.904]:box(x,h,.281,.154,.064,.336,dark)
 for mesh in rail.bake().values():
  if mesh.get_surface_count():preload("res://v660/models.gd")._add(d,"shell",mesh,102.)
 if d.measuring or "--spot660" in OS.get_cmdline_user_args():
  print("TW_17_BAYS ",JSON.stringify([bays,doors,span]))

static func probes(space):
 var along=START.direction_to(END)
 var face=along.cross(Vector3.UP)
 var capsule=CapsuleShape3D.new()
 capsule.radius=.348
 capsule.height=1.77
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=capsule
 q.collision_mask=1
 var lanes=[]
 for offset in [.518,1.163]:
  var heights=[]
  for i in 47:
   var p=START.lerp(END,i/46.)+face*offset
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*5.96,p+Vector3.UP*1.381,1))
   if not hit:return false
   q.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.976)
   if not space.intersect_shape(q,1).is_empty():
    push_error("Wekslarska 17 blocked "+str(p))
    return false
   heights.append(hit.position.y)
  lanes.append(heights)
 var checks=[]
 for x in GROUND:
  var p=START+along*x
  var h=p+Vector3.UP*5.576
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(h+face*.974,h-face*.214,1))
  if not hit or hit.collider.name!="Lot_DC35":return false
  var start=p+face*.521
  var ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(start+Vector3.UP*5.96,start+Vector3.UP*1.381,1))
  if not ray:return false
  checks.append([x,hit.position.distance_to(h),ray.position.y])
 print("TW_17_WALK ",JSON.stringify([lanes,checks]))
 return true
