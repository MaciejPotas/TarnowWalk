extends RefCounted

# Visible mouth of Sowińskiego. Local X lies along the arrow plate,
# positive Z faces approaching traffic from Mościckiego.
const UP=Vector3.UP
const STEEL=Color("858b91")
const ENAMEL=Color("f2f1e9")
const BLUE=Color("1655a9")
const DARK=Color("303840")
const WALK=preload("res://v660/promenade.gd")
const LIGHTS=[[-201.2,39.8,-202.30,40.10,9.60],[-205.4,21.7,-206.70,21.97,9.90]]
const POSTS=[[-209.89,36.296],[-209.53,37.758]]
const CURB=[Vector2(-209.7,33.6),Vector2(-206.1,35.1),Vector2(-205.3,39.),Vector2(-209.,37.1)]
# Keep motion on the painted parking surface consistent with sow_curb
# in paving.gdshader, including the offset around the southern end.
static func surface(p):
 var across=p.x+214.47-(p.z-24.78)*(.208638 if p.z<24.78 else .227392)
 var west=lerpf(1.59,2.52,smoothstep(24.,33.,p.z))
 west+=1.14*smoothstep(.03,.93,p.z-37.1-.5135*(p.x+209.))
 return minf(across-west,9.24-across)
var m
var city
var rot
var hub

func at(row):
 var p=Vector3(row[0],0.,row[1])
 p.y=WALK.floor_sample(city,p)
 return p

func plate(x,y,z,w,h,b,color,kind=1):
 m.box(hub+rot*Vector3(x,y,z),Vector3(w,h,b),color,kind,0.,rot)

func stroke(a,b,r,color):
 m.tube(hub+rot*Vector3(a.x,a.y,.094),hub+rot*Vector3(b.x,b.y,.094),r,color,1,7,true)

func panel(width,height,color):
 plate(0.,0.,.04,width,height,.036,STEEL,2)
 plate(0.,0.,.059,width-.012,height-.012,.009,ENAMEL)
 plate(0.,0.,.066,width-.046,height-.046,.007,color)
 for y in [-.27,.27]:
  plate(0.,y*height,.012,width*.79,.036,.038,STEEL,2)
  plate(0.,y*height,-.021,.096,.068,.064,STEEL,2)

func parking(p,accessible):
 rot=Basis(UP,.871)
 hub=p+UP*2.83
 m.tube(p-UP*.122,hub+UP*.277,.032,STEEL,2,12)
 panel(.607,.666,BLUE)
 plate(-.115,.0,.08,.079,.417,.016,ENAMEL)
 for y in [.174,-.017]:plate(-.026,y,.08,.132,.068,.016,ENAMEL)
 var center_p=hub+rot*Vector3(.04,.0785,.088)
 var layer=m.layer(1)
 for i in 18:
  var a=(i/18.-.5)*PI
  var b=((i+1)/18.-.5)*PI
  var u=rot.x*cos(a)+UP*sin(a)
  var v=rot.x*cos(b)+UP*sin(b)
  layer.quad(center_p+u*.0615,center_p+u*.1295,center_p+v*.1295,center_p+v*.0615,rot.z,ENAMEL)
 if accessible:
  var left=Vector2(.029,-.127)
  var right=Vector2(.233,-.127)
  var step=Vector2(0.,-.111)
  for line in [[left,right],[left,left+step],[right,right+step],[left+step,right+step],[left,right+step],[left+step,right]]:
   stroke(line[0],line[1],.008,ENAMEL)
 hub-=UP*(.523 if accessible else .473)
 panel(.607,.335 if accessible else .235,ENAMEL)
 if not accessible:return
 var center=Vector2(-.045,-.046)
 for i in 16:
  var a=.43*PI+i*.092*PI
  var b=a+.092*PI
  stroke(center+Vector2(cos(a),sin(a))*.071,center+Vector2(cos(b),sin(b))*.071,.011,DARK)
 var head=hub+rot*Vector3(-.043,.101,.092)
 m.tube(head,head+rot.z*.017,.024,DARK,1,12)
 for segment in [[-.045,.069,-.032,-.023],[-.038,.029,.019,.029],[-.031,-.023,.047,-.023],[.047,-.023,.079,-.087],[.079,-.087,.102,-.081]]:
  stroke(Vector2(segment[0],segment[1]),Vector2(segment[2],segment[3]),.012,DARK)

func lamp(i):
 var row=LIGHTS[i]
 var p=at(row)
 var cap=Vector3(row[2],p.y+row[4]-.083,row[3])
 var arm=Vector3(cap.x-p.x,0.,cap.z-p.z).normalized()
 var xaxis=arm.cross(UP)
 var basis=Basis(xaxis,UP,-arm)
 var post=p+UP*(row[4]-.314)
 m.tube(p-UP*.159,p+UP*.522,.131,STEEL,2,14,true)
 m.tube(p+UP*.519,p+UP*4.,.093,STEEL,2,12)
 m.tube(p+UP*3.99,post,.068,STEEL,2,12,true)
 m.tube(post-UP*.054,cap-arm*.226,.049,STEEL,2,12)
 m.box(cap,Vector3(.279,.117,.639),ENAMEL,1,.035,basis)
 m.box(cap+arm*.031-UP*.067,Vector3(.231,.057,.513),Color("fff0cb"),4,.021,basis)
 city.barrier(p+UP*4.65,Vector3(.216,9.41,.216)).name="SowLamp"+str(i)
 if i==0:
  rot=Basis(UP,.195)
  hub=p+UP*2.672+rot.z*.075
  panel(.611,.625,BLUE)
  plate(0.,-.056,.079,.106,.347,.015,ENAMEL)
  for j in 17:
   plate(0.,.065+.01*j,.078,.342-.019*j,.010,.014,ENAMEL)

func build(d,model):
 city=d
 m=model
 m.group="SowinskiegoParking"
 for i in 2:
  var p=at(POSTS[i])
  parking(p,i==0)
  city.barrier(p+UP*1.58,Vector3(.106,3.257,.106)).name="SowPark"+str(i)
  lamp(i)

# Physics and mesh share the same triangulation. Check that the ground
# under the four street items and both wheel tracks is public terrain.
func check(d):
 city=d
 var space=city.get_world_3d().direct_space_state
 var query=PhysicsShapeQueryParameters3D.new()
 var capsule=CapsuleShape3D.new()
 capsule.radius=.38
 capsule.height=1.76
 query.shape=capsule
 var anchors=0
 for i in 4:
  var post=i<2
  var p=at(POSTS[i] if post else LIGHTS[i-2])
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.RIGHT*.5+UP,p+UP))
  if not hit or hit.collider.name!=("SowPark" if post else "SowLamp")+str(i%2):
   push_error("Sow equipment "+str([i,p,hit]))
   return false
  for side in [-.219,.219]:
   var q=at([p.x+side,p.z])
   if not floor_hit(space,q) or absf(q.y-p.y)>.041:return false
   anchors+=1
 var positions=0
 var steep=0.
 for track in [.762,1.072,6.877,7.746,8.651]:
  var previous=null
  for k in 161:
   var z=40.2-.19*k
   var x=-214.47+(z-24.78)*(.208638 if z<24.78 else .227392)+track
   var p=at([x,z])
   if not floor_hit(space,p):
    push_error("Sow support "+str([track,k,p]))
    return false
   if previous!=null:steep=maxf(steep,absf(previous-p.y)/.19)
   previous=p.y
   query.transform=Transform3D(Basis.IDENTITY,p+UP*.968)
   if not space.intersect_shape(query,1).is_empty():
    push_error("Sow clearance "+str([track,p]))
    return false
   positions+=1
 var bay=0
 for j in 17:
  var a=CURB[0].lerp(CURB[1],j/16.)
  var b=CURB[3].lerp(CURB[2],j/16.)
  for k in 17:
   var uv=a.lerp(b,k/16.)
   var pos=at([uv.x,uv.y])
   if not floor_hit(space,pos):return false
   query.transform=Transform3D(Basis.IDENTITY,pos+UP*.971)
   if not space.intersect_shape(query,1).is_empty():
    push_error("Sow bay "+str([j,k,pos]))
    return false
   bay+=1
 print("TW_MOS parking ",anchors," ",positions," ",bay," ",steep)
 return steep<.127

func floor_hit(space,p):
 var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+UP*.354,p-UP*.164))
 return hit and str(hit.collider.name).begins_with("Public_") and absf(p.y-hit.position.y)<.004 and hit.normal.y>.983

# Four foreground cars use the regular player fleet. The accessible
# stall stays empty. Verify each wheel and the live body before driving.
static func fleet(ride):
 var count=0
 var wheels=0
 var space=ride.get_world_3d().direct_space_state
 for car in ride.cars:
  var p=car.global_position
  if p.x< -216. or p.x> -206. or p.z<12. or p.z>33.:continue
  var contact=ride._wheels(car)
  for j in 4:
   var wheel=car.get_child(0).get_node("Axle%d"%j).global_position
   var road=ride._floor(wheel,car,.16,1.)
   if not road or ride._material_at(road)!="asfalt" or surface(wheel)<.133:
    push_error("Sow pavement "+str([p,j,wheel,surface(wheel)]))
    return false
  if contact.n!=4 or contact.kerb or absf(contact.y-p.y)>.012:
   push_error("Sow wheels "+str([p,contact]))
   return false
  var q=PhysicsShapeQueryParameters3D.new()
  q.shape=car.get_child(1).shape
  q.transform=car.get_child(1).global_transform
  q.exclude=[car.get_rid()]
  q.margin=.035
  if not space.intersect_shape(q,1).is_empty():
   push_error("Sow hull "+str(p))
   return false
  wheels+=contact.n
  count+=1
 var box=BoxShape3D.new()
 box.size=Vector3(1.96,1.8,4.84)
 var query=PhysicsShapeQueryParameters3D.new()
 query.shape=box
 query.margin=.071
 var lanes=0
 for k in 141:
  var z=39.6-.197*k
  var x=-214.47+(z-24.78)*(.208638 if z<24.78 else .227392)+7.746
  var floor_ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x,-3.,z),Vector3(x,-9.,z)))
  if not floor_ray or not str(floor_ray.collider.name).begins_with("Public_"):return false
  if ride._material_at(floor_ray)!="asfalt" or surface(floor_ray.position)<1.232:return false
  var center=floor_ray.position+UP*1.211
  query.transform=Transform3D(Basis(UP,.221 if z>24.78 else .206),center)
  var hits=space.intersect_shape(query,1)
  if not hits.is_empty():
   push_error("Sow pass "+str([k,center,hits]))
   return false
  lanes+=1
 print("TW_MOS parked row ",count," ",wheels," ",lanes)
 return count==4 and wheels==16
