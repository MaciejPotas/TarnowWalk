extends RefCounted

# East stair at the junction of mapped footways 909984881 and 909984882.
# Heights in metres, reconstructed from the public lane and the island datum.
const A=Vector3(316.542,0.,-189.447)
const U=Vector3(.998535,0.,.054106)
const N=Vector3(.054106,0.,-.998535)
const J=Vector3(339.866,0.,-190.377)
const F=Vector3(.578655,0.,-.815573)
const R=Vector3(.815573,0.,.578655)
const TOP=4.68
const LOW=3.10
const COURSES=10
const TREAD=.36
const HALF=1.36
const RISE=(TOP-LOW)/COURSES
const START=.90
const WALL_T=2.30
const ARCH=-4.045
const OPEN=1.164
const RUN=COURSES*TREAD
var d
var mortar
var clay
var cap
var granite
var basalt
var mesh=preload("res://v660/models.gd").new()
var rng=RandomNumberGenerator.new()

static func at(s,t,y=0.):
 return A+U*s+N*t+Vector3.UP*y

static func flight(x,z,y=0.):
 return J+F*z+R*x+Vector3.UP*y

# Apply only to the public mesh before it is tessellated. Keep original
# survey values for neighbouring walls, thresholds and foundations.
static func level(p,raw):
 var s=(p-A).dot(U)
 var t=(p-A).dot(N)
 var x=(p-J).dot(R)
 var z=(p-J).dot(F)
 var w=smoothstep(-5.41,-.5,s)*(1.-smoothstep(25.8,32.,s))
 w*=smoothstep(-10.4,-3.72,t)*(1.-smoothstep(1.02,2.60,t))
 var h=lerpf(4.789,4.653,smoothstep(16.6,22.9,s))
 var result=lerpf(raw,h,w)
 # Shoulder returning to the lower lane, with a landing at J.
 var apron=smoothstep(-7.3,-2.,z)*(1.-smoothstep(-.31,1.31,z))
 apron*=1.-smoothstep(1.12,4.75,absf(x))
 result=lerpf(result,4.642,apron)
 var cut=(1.-smoothstep(1.44,2.21,absf(x)))*smoothstep(-.21,.86,z)*(1.-smoothstep(3.47,4.57,z))
 result=lerpf(result,minf(result,lerpf(TOP,LOW,clampf((z-START)/RUN,0.,1.))-.337),cut)
 var toe=smoothstep(3.55,4.42,z)*(1.-smoothstep(4.7,5.51,z))*(1.-smoothstep(1.19,1.95,absf(x)))
 return lerpf(result,LOW-.009,toe)

func span_box(a,b,width,height,material,solid=false):
 var v=b-a
 var length=v.length()
 var flat=Vector2(v.x,v.z).length()
 var yaw=atan2(-v.z,v.x)
 var roll=atan2(v.y,flat)
 var size=Vector3(length,height,width)
 d.box((a+b)*.5,size,material,yaw,Color.WHITE,0.,roll)
 if solid:
  var barrier=d.barrier((a+b)*.5,size)
  barrier.rotation=Vector3(0.,yaw,roll)

func rail(side):
 var x=side*1.345
 var color=Color("302e2c")
 for z in [START-.27,START,START+RUN*.5,START+RUN,START+RUN+.25]:
  var y=lerpf(TOP,LOW,clampf((z-START)/RUN,0.,1.))
  mesh.tube(flight(x,z,y-.115),flight(x,z,y+1.),.029,color,1,8)
  mesh.tube(flight(x,z,y-.004),flight(x,z,y+.061),.056,color,1,8)
 for dy in [.48,.994]:
  var a=flight(x,START,TOP+dy)
  var b=flight(x,START+RUN,LOW+dy)
  var r=.036 if dy>.8 else .021
  mesh.tube(a-F*.316,a,r,color,1,10)
  mesh.tube(a,b,r,color,1,10)
  mesh.tube(b,b+F*.315,r,color,1,10)

func shoulders():
 # Join both sides of the upper landing to the skew wing walls. All
 # triangles share the top plane with their collision counterpart.
 var patches=[
  [at(20.,.129,4.687),at(20.,2.087,4.687),flight(-2.672,.9,TOP),flight(-HALF,-.82,TOP)],
  [flight(-HALF,-.82,TOP),flight(-2.672,.9,TOP),flight(-HALF,.9,TOP),flight(-HALF,.02,TOP)],
  [flight(HALF,-.82,TOP),flight(HALF,.9,TOP),at(25.85,2.073,4.619),at(25.85,.129,4.619)],
  [at(25.85,.129,4.619),at(25.85,2.073,4.619),at(32.,2.073,3.035),at(32.,.129,3.147)]]
 var shape=PackedVector3Array()
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for patch in patches:
  var indices=[0,1,2] if patch==patches[1] else [0,1,2,0,2,3]
  for i in indices:
   surface.add_vertex(patch[i])
   shape.append(patch[i])
  for i in 4:
   var p=patch[i]
   var q=patch[(i+1)%4]
   for vertex in [p,q,q-Vector3.UP*.813,p,q-Vector3.UP*.813,p-Vector3.UP*.813]:
    surface.add_vertex(vertex)
 surface.generate_normals()
 var item=MeshInstance3D.new()
 item.name="CourtShoulders"
 item.mesh=surface.commit()
 item.material_override=granite
 d.add_child(item)
 var body=StaticBody3D.new()
 body.name="WaskaShoulders"
 var cs=CollisionShape3D.new()
 cs.shape=ConcavePolygonShape3D.new()
 cs.shape.set_faces(shape)
 cs.shape.backface_collision=true
 body.add_child(cs)
 d.add_child(body)

func stairs():
 var angle=atan2(-R.z,R.x)
 var start=flight(0.,START,TOP)
 var finish=flight(0.,START+RUN,LOW)
 var basis=Basis(R,Vector3.UP,-F).orthonormalized()*Basis(Vector3.RIGHT,-atan2(TOP-LOW,RUN))
 var ramp=d.barrier((start+finish)*.5-basis.y*.118,Vector3(HALF*2.,.236,start.distance_to(finish)))
 ramp.name="WaskaStairs"
 ramp.basis=basis
 var landing=d.barrier(flight(0.,START-.86,TOP-.141),Vector3(2.*HALF,.282,1.72))
 landing.name="WaskaLanding"
 landing.rotation.y=angle
 d.box(landing.position,Vector3(HALF*2.,.28,1.72),granite,angle)
 for k in COURSES:
  var y=TOP-(k+.5)*RISE
  var z=START+(k+.5)*TREAD
  var depth=y-2.774
  d.box(flight(0.,z,(2.774+y)*.5),Vector3(2.*HALF,depth,TREAD+.001),basalt,angle)
  var count=4+k%2
  for i in count:
   var width=2.*HALF/count
   var p=flight((i+.5)*width-HALF,z+.009,y-.024)
   d.box(p,Vector3(width-.006,.053,TREAD+.022),granite,angle,Color.WHITE.darkened(rng.randf_range(.021,.164)))
  d.box(flight(0.,z+.176,y-.074),Vector3(2.*HALF,.048,.047),mortar,angle)
 for side in [-1,1]:
  var x=side*1.432
  span_box(flight(x,START-.07,TOP+.014),flight(x,START+RUN+.047,LOW+.014),.177,.299,granite)
  var guard=d.barrier((start+finish)*.5+R*x+Vector3.UP*.397,Vector3(.174,1.172,start.distance_to(finish)+.444))
  guard.basis=basis
  rail(side)

func stone(c,u,n,radius,height):
 var center=c+n*.116
 var tint=Color(["92816e","aa9983","7e7163","958673","887661","ab947e"][rng.randi_range(0,5)])
 var points=[]
 for j in 8:
  var a=TAU*(j+rng.randf_range(-.114,.114))/8.
  points.append(c+u*radius*cos(a)+Vector3.UP*height*sin(a))
 for j in 8:
  var a=points[j]
  var b=points[(j+1)%8]
  var p=a.lerp(center,.249)+n*.06
  var q=b.lerp(center,.249)+n*.06
  mesh.layer(0).quad(a,b,q,p,n,tint.darkened(.16))
  if j%2==0:
   var r=points[(j+2)%8].lerp(center,.249)+n*.06
   mesh.layer(0).quad(p,q,r,center,n,tint)

func wall(a,b,base_y,crown,step=0):
 var w=a.distance_to(b)
 var along=a.direction_to(b)
 var out=-along.cross(Vector3.UP)
 var split=base_y+1.317
 var h=split-2.27
 span_box(a+Vector3.UP*(2.27+h*.5),b+Vector3.UP*(2.27+h*.5),.578,h,mortar)
 var count=ceili(w/.294)
 var pitch=w/count
 for j in 6:
  var n=ceili(w/rng.randf_range(.294,.524))
  var start=0.
  for k in n:
   var end=(k+1.+rng.randf_range(-.207,.207))*w/n if k<n-1 else w
   var p=a+along*(start+end)*.5+out*.287+Vector3.UP*(split-.131-.25*j+rng.randf_range(-.049,.049))
   stone(p,along,out,(end-start)*.57,rng.randf_range(.108,.199))
   start=end
 # Cover exposed end faces at the turns and at both stair abutments.
 for sign_ in [-1,1]:
  var edge=a if sign_<0 else b
  for j in 6:
   var y=split-.129-.246*j
   for k in [-1,1]:
    var center=edge+along*(sign_*.291)+out*.135*k+Vector3.UP*(y+.017*k)
    stone(center,out,along*sign_,.153,rng.randf_range(.123,.167))
 var runs=4 if step else 1
 for k in runs:
  var top=crown-.116*(k if step>0 else runs-1-k)
  var y=(top+split)*.5
  var c=a.lerp(b,float(k)/runs)
  var e=a.lerp(b,float(k+1)/runs)
  span_box(c+Vector3.UP*y,e+Vector3.UP*y,.593,top-split+.009,clay)
  var block=d.barrier((c+e)*.5+Vector3.UP*(top+2.35)*.5,Vector3(w/runs,top-2.27,.672))
  block.rotation.y=atan2(-along.z,along.x)
 for j in count:
  var k=mini(runs-1,floori((j+.5)*runs/count))
  var top=crown-.116*(k if step>0 else runs-1-k)
  var p=a+along*((j+.5)*pitch)+Vector3.UP*(top+.036+rng.randf_range(-.006,.006))
  d.box(p,Vector3(pitch-.006,.087,.629),cap,atan2(-along.z,along.x),Color.WHITE.darkened(rng.randf_range(.012,.205)))

func portal():
 var yaw=atan2(-U.z,U.x)
 var spring=6.773
 var top=8.734
 var rear=WALL_T+.704
 var width=1.927
 for side in [-1,1]:
  var pos=at(ARCH+side*(width+OPEN)*.5,rear,(spring+3.513)*.5)
  var size=Vector3(width-OPEN,spring-3.513,2.026)
  d.box(pos,size,clay,yaw)
  d.barrier(pos,size).rotation.y=yaw
  for i in 6:
   var y=spring-.172-i*.18
   var x=ARCH+side*(OPEN+.113)
   d.box(at(x,rear-1.026,y),Vector3(.231,.159,.059),cap,yaw,Color.WHITE.darkened(rng.randf()*.27))
 var shell=SurfaceTool.new()
 shell.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 36:
  var a=PI*j/36.
  var b=PI*(j+1)/36.
  var p=at(ARCH+OPEN*cos(a),rear-1.012,spring+OPEN*sin(a))
  var q=at(ARCH+OPEN*cos(b),rear-1.012,spring+OPEN*sin(b))
  var r=Vector3(q.x,top,q.z)
  var t=Vector3(p.x,top,p.z)
  var depth=N*2.024
  shell.set_normal(-U*cos(a)-Vector3.UP*sin(a))
  for v in [p,q,q+depth,p,q+depth,p+depth]:shell.add_vertex(v)
  for delta in [Vector3.ZERO,depth]:
   shell.set_normal(-N if delta==Vector3.ZERO else N)
   for v in [p,q,r,p,r,t]:shell.add_vertex(v+delta)
  var angle=(a+b)*.5
  var center=at(ARCH+(OPEN+.125)*cos(angle),rear-1.034,spring+(OPEN+.125)*sin(angle))
  for delta in [0.,2.068]:
   d.box(center+N*delta,Vector3(.107,.246,.083),cap,yaw,Color.WHITE.darkened(rng.randf_range(.0,.32)),0.,angle-PI*.5)
  var x=ARCH+OPEN*(cos(a)+cos(b))*.5
  var h=top-spring-OPEN*minf(sin(a),sin(b))
  d.barrier(at(x,rear,top-h*.5),Vector3(OPEN*(cos(a)-cos(b)),h,2.022)).rotation.y=yaw
 var curve=MeshInstance3D.new()
 curve.name="WestArch"
 curve.mesh=shell.commit()
 curve.material_override=clay
 d.add_child(curve)
 for side in [-1,1]:
  d.box(at(ARCH+side*(width+OPEN)*.5,rear,(spring+top)*.5),Vector3(width-OPEN,top-spring,2.026),clay,yaw)
 d.box(at(ARCH,rear,top-.036),Vector3(2.*width,.117,2.062),clay,yaw)
 for i in 15:
  d.box(at(ARCH+(i-7)*.263,rear,top+.063),Vector3(.257,.091,2.108),cap,yaw,Color.WHITE.darkened(rng.randf_range(.021,.259)))

const LINE=Vector3(.16605,0.,.98612)
const RIGHT=Vector3(.98612,0.,-.16605)
const SEATS=[25.891,29.338]
const BLACK=Color("343332")

static func path(s,x):
 return A+LINE*s+RIGHT*x

func grade(p):
 return court_grade(d,p)

static func court_grade(town,p):
 var x=floori(p.x)
 var z=floori(p.z)
 var u=p.x-x
 var v=p.z-z
 var result=0.
 for q in [[x,z,1.-maxf(u,v)],[x+1,z+1,minf(u,v)],[x+1,z,maxf(0.,u-v)],[x,z+1,maxf(0.,v-u)]]:
  var y=town.height(q[0],q[1])
  if q[0]>=310 and q[0]<=350 and q[1]>=-198 and q[1]<=-167:
   y=level(Vector3(q[0],0.,q[1]),y)
  result+=q[2]*y
 return result

func furniture():
 var timber=d.material("674331",.811)
 var yaw=atan2(-LINE.z,LINE.x)
 for s in SEATS:
  for side in [-1,1]:
   var p=path(s,side*1.897)
   var seat=grade(p)+.471
   var body=d.barrier(p+Vector3.UP*(seat-.229),Vector3(1.896,.519,.537))
   body.name="CourtBench"+str(s)+"_"+str(side)
   body.rotation.y=yaw
   for j in 4:
    var mid=p+RIGHT*(j-1.5)*.136+Vector3.UP*seat
    d.box(mid,Vector3(1.929,.061,.123),timber,yaw,Color.WHITE.darkened(rng.randf_range(.017,.168)))
    for k in [-1,1]:
     var bolt=mid+LINE*k*.712
     mesh.tube(bolt,bolt+Vector3.UP*.036,.013,BLACK,1,6)
   for k in [-1,1]:
    var b=p+LINE*k*.712
    d.box(b+Vector3.UP*(seat-.052),Vector3(.084,.057,.549),basalt,yaw)
    for sign_ in [-1,1]:
     var foot=b+RIGHT*(sign_*.224)
     var base=foot+Vector3.UP*grade(foot)
     mesh.tube(base-Vector3.UP*.079,b+RIGHT*sign_*.091+Vector3.UP*(seat-.059),.044,BLACK,1,8)
     mesh.tube(base-Vector3.UP*.047,base+Vector3.UP*.044,.069,BLACK,1,8)
    mesh.ring(b+Vector3.UP*(seat-.171),LINE,.103,.027,BLACK,1,15)
 var bin_at=path(27.632,1.897)
 var foot_bin=bin_at+Vector3.UP*grade(bin_at)
 d.barrier(foot_bin+Vector3.UP*.397,Vector3(.564,.856,.564)).name="CourtBin"
 mesh.tube(foot_bin-Vector3.UP*.096,foot_bin+Vector3.UP*.808,.306,Color("968878"),1,16)
 mesh.ring(foot_bin+Vector3.UP*.812,Vector3.UP,.242,.043,Color("b1aca1"),1,24)
 mesh.tube(foot_bin+Vector3.UP*.808,foot_bin+Vector3.UP*.816,.21,BLACK,1,24)
 var lamp=path(23.122,1.744)
 var foot=lamp+Vector3.UP*grade(lamp)
 d.barrier(foot+Vector3.UP*1.89,Vector3(.283,3.98,.283)).name="CourtLantern"
 for ring in [[-.102,.18,.194],[.18,.748,.121],[.748,.81,.157],[.81,3.858,.061],[3.854,3.991,.105],[3.991,4.039,.176]]:
  mesh.tube(foot+Vector3.UP*ring[0],foot+Vector3.UP*ring[1],ring[2],BLACK,1,10)
 for y in [.199,.673,.864,3.589,3.964]:
  mesh.ring(foot+Vector3.UP*y,Vector3.UP,.122 if y<1. else .082,.021,BLACK,1,17)
 for j in 6:
  var dir=LINE*cos(j*TAU/6.)+RIGHT*sin(j*TAU/6.)
  mesh.tube(foot+Vector3.UP*4.021+dir*.145,foot+Vector3.UP*4.573+dir*.229,.019,BLACK,1,6)
 mesh.tube(foot+Vector3.UP*4.029,foot+Vector3.UP*4.579,.168,Color("f7dfb0"),0,6)
 for i in 9:mesh.tube(foot+Vector3.UP*(4.568+i*.022),foot+Vector3.UP*(4.59+i*.022),.271-i*.027,BLACK,1,6)
 mesh.tube(foot+Vector3.UP*4.751,foot+Vector3.UP*4.891,.035,BLACK,1,8)
 # Keep the low shrubs on the E090 return, clear of the Bima plinth.
 for i in 9:
  var p=Vector3(349.413+.094*i,0.,-171.01-i*.87)
  var root=p+Vector3.UP*grade(p)
  var h=rng.randf_range(1.104,1.5)
  mesh.tube(root-Vector3.UP*.117,root+Vector3.UP*.44,.054,Color("564437"),1,6)
  for tier in 7:
   var y=root+Vector3.UP*(.161+h*.118*tier)
   var radius=.341-.033*tier
   for j in 11:
    var angle=TAU*j/11.+tier*.26
    var u=Vector3(cos(angle),0.,sin(angle))
    var v=Vector3(-u.z,0.,u.x)
    var center=y+u*radius*rng.randf_range(.87,1.13)
    var high=y+Vector3.UP*(.332-.017*tier)
    mesh.layer(0).quad(center-v*radius*.389,high-v*.038,high+v*.038,center+v*radius*.389,u,Color("365746").lightened(rng.randf_range(.012,.139)))

func build(host):
 d=host.d
 rng.seed=131660
 clay=host.brick.duplicate()
 clay.set_shader_parameter("weathered_front",false)
 cap=d.material("a6533d",.916)
 granite=d.material("b2a695",.965)
 mortar=d.material("73685b",.996)
 basalt=d.material("867967",.915)
 portal()
 wall(at(ARCH+1.927,WALL_T),at(4.,WALL_T),4.013,6.374,-1)
 wall(at(4.,WALL_T),at(17.5,WALL_T),3.548,6.374)
 wall(at(17.5,WALL_T),at(20.,WALL_T),3.292,6.374,1)
 wall(at(20.,WALL_T),flight(-2.712,START),3.212,6.026,1)
 wall(flight(-2.712,START),flight(-1.6,START),3.212,5.678)
 wall(flight(1.6,START),at(25.85,WALL_T),3.122,5.897,-1)
 wall(at(25.85,WALL_T),at(34.,WALL_T),2.864,5.897,1)
 # A narrow, paved cap covers the DEM transition behind the brickwork.
 var a=at(-.63,1.108,4.676)
 var b=at(17.08,1.108,4.676)
 span_box(a,b,1.958,.254,granite,true)
 span_box(b,at(20.,1.108,4.56),1.958,.254,granite,true)
 stairs()
 shoulders()
 furniture()
 for part in mesh.bake().values():
  if part.get_surface_count():preload("res://v660/models.gd")._add(d,"shell",part,129.)
 if d.measuring or "--spot660" in OS.get_cmdline_user_args():
  print("TW_COURT ",JSON.stringify([COURSES,TREAD,RISE,HALF,OPEN,TOP,LOW]))

static func probes(space):
 var legs={
  "alley":[path(31.,0.),path(22.,0.)],
  "stairs":[J,Vector3(343.781,0.,-195.895)],
  "south":[Vector3(344.556,0.,-174.817),Vector3(340.241,0.,-187.297),J],
  "lip":[flight(-1.85,0.),flight(1.85,0.)],
  "join":[at(18.,1.08),at(20.,1.08),flight(-1.85,0.),J,flight(1.85,0.),at(25.85,1.08),at(33.1,1.08)],
  "court":[Vector3(319.658,0.,-170.941),A,Vector3(335.957,0.,-188.395),Vector3(337.42,0.,-189.134),J],
  "portal":[Vector3(312.342,0.,-189.269),Vector3(313.421,0.,-199.358),Vector3(311.385,0.,-199.926),Vector3(310.003,0.,-192.364)],
  "west":[Vector3(309.952,0.,-189.161),Vector3(312.342,0.,-189.269),A],
  "cross":[Vector3(325.153,0.,-204.305),Vector3(343.781,0.,-195.895),Vector3(352.412,0.,-191.705)],
  "island":[Vector3(326.985,0.,-183.24),Vector3(326.73,0.,-188.894)]}
 var capsule=CapsuleShape3D.new()
 capsule.radius=.348
 capsule.height=1.77
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=capsule
 q.collision_mask=1
 var ok=true
 for key in legs:
  var offsets=[-.79,0.,.79] if key=="stairs" else [0.]
  for lateral in offsets:
   var samples=[]
   var last=null
   var peak=0.
   for i in range(1,legs[key].size()):
    var a=legs[key][i-1]+R*lateral
    var b=legs[key][i]+R*lateral
    var n=ceili(a.distance_to(b)/.127)
    for k in range(0 if i==1 else 1,n+1):
     var p=a.lerp(b,k/float(n))
     var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*5.96,p+Vector3.UP*1.72,1))
     if not hit:
      push_error("No court floor "+key+" "+str(p))
      return false
     var y=hit.position.y
     q.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*1.004)
     var block=space.intersect_shape(q,1)
     if not block.is_empty():
      if ok:push_error("Court blocked "+key+" "+str(hit.position)+" "+str(block[0].collider.name))
      ok=false
     if last!=null:
      peak=maxf(peak,absf(last-y))
      if absf(last-y)>.166:
       if ok:push_error("Court step "+key+" "+str(hit.position)+" "+str(last))
       ok=false
     samples.append(y)
     last=y
   print("TW_COURT_WALK ",JSON.stringify([key,lateral,samples.size(),peak,samples.min(),samples.max()]))
 var occupied=[]
 for s in SEATS:
  for side in [-1,1]:
   var p=path(s,side*1.897)
   var ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*7.7,p+Vector3.UP*3.1,1))
   if not ray or not str(ray.collider.name).begins_with("CourtBench"):return false
   occupied.append(ray.position.y)
 for item in [[27.632,1.897,"CourtBin"],[23.122,1.744,"CourtLantern"]]:
  var p=path(item[0],item[1])
  var ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*11.,p+Vector3.UP*3.1,1))
  if not ray or ray.collider.name!=item[2]:return false
  occupied.append(ray.position.y)
 print("TW_COURT_SEATS ",JSON.stringify(occupied))
 var steps=[]
 for i in COURSES:
  for x in [-.79,0.,.79]:
   var p=flight(x,START+(i+.5)*TREAD,TOP-(i+.5)*RISE)
   var ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.381,p-Vector3.UP*.38,1))
   if not ray or ray.collider.name!="WaskaStairs" or absf(ray.position.y-p.y)>.012:
    push_error("Stair mismatch "+str(p))
    return false
   steps.append(ray.position.y)
 print("TW_COURT_STEPS ",JSON.stringify(steps))
 return ok
