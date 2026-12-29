extends SceneTree

var fails=0
var frame:Transform3D
var space:PhysicsDirectSpaceState3D

func _initialize():call_deferred("run")

func check(ok,msg):
 print("PASS " if ok else "FAIL ",msg)
 if not ok:fails+=1

func height(x,z):
 var top=frame*Vector3(x,3.8,z)
 var ray=PhysicsRayQueryParameters3D.create(top,top+Vector3.DOWN*4.,1)
 var hit=space.intersect_ray(ray)
 return hit.position.y if hit else -10.

func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 8:await process_frame
 var a=current_scene.get_node("CityLife").environment
 a.study.prepare(a)
 a.study.apply_stage(a,true)
 var coach=a.detail.coach
 # An optional unpacked candidate may be checked against the pinned
 # world before producing a new package. Normal runs use packaged code.
 var source=OS.get_environment("TW_COACH_CANDIDATE")
 if source:
  coach.enable(false)
  coach=load(source).new()
  coach.setup(current_scene)
  coach.enable(true)
 frame=coach.detail.global_transform
 check_rivets(coach)
 check_lighting(coach)
 space=current_scene.get_viewport().world_3d.direct_space_state
 for i in 2:await physics_frame
 check(coach.furniture.mesh==coach.furniture_after and coach.barriers.shape==coach.collision_after,"Detailed mesh and collision selected together")
 check(absf(height(-1.70,-1.72)-1.687)<.013,"West planter transferred to the left of the entrance")
 check(absf(height(3.50,-1.72)-1.687)<.013,"Other planter retained")
 check(height(-3.302,-2.16)<1.02,"Clear approach from square")
 var lower=height(-3.302,-1.804)
 var upper=height(-3.302,-1.242)
 check(lower>1.04 and lower<1.17 and upper>1.40 and upper<1.53,"Walkable incline follows stair nosings")
 check(height(-2.848,-1.555)>2.0,"Chalkboard prevents passage through the side rail")
 check(height(1.93,2.24)>1.63 and height(1.15,2.24)<1.21,"Bollard solid with a clear pedestrian gap")
 var mask=coach.furniture.mesh.surface_get_arrays(3)[Mesh.ARRAY_VERTEX]
 var count=0
 for v in mask:
  var soil=frame.affine_inverse()*(coach.furniture.global_transform*v)
  if absf(soil.x+1.70)<.86:count+=1
 check(count==24,"All west soil corners moved with the collider")
 var body=CharacterBody3D.new()
 var capsule=CollisionShape3D.new()
 var walker=current_scene.get_node("Walker")
 capsule.shape=walker.get_node("Body").shape
 capsule.transform=walker.get_node("Body").transform
 body.add_child(capsule)
 body.collision_mask=walker.collision_mask
 body.collision_layer=0
 body.floor_snap_length=.17
 current_scene.add_child(body)
 body.global_position=frame*Vector3(-3.302,height(-3.302,-2.75)+.018,-2.75)
 for i in 86:
  await physics_frame
  body.velocity=frame.basis.z*1.66+Vector3.DOWN*.38
  body.move_and_slide()
 var local=frame.affine_inverse()*body.global_position
 print("Door approach ",local)
 check(local.z> -1.56 and local.z< -1.335 and local.y>1.29 and body.is_on_floor(),"Walker capsule climbs the stair and stops at the closed door")
 body.queue_free()
 coach.enable(false)
 for i in 2:await physics_frame
 check(not coach.detail.visible and coach.cafe.mesh==coach.cafe_before and coach.tram.mesh==coach.imported,"Comparison restores original glass, tables and luminaires")
 check(coach.furniture.mesh==coach.furniture_before and coach.barriers.shape==coach.collision_before,"Original resources restored")
 check(height(-3.302,-1.72)>1.58 and height(-1.70,-1.72)<1.1,"No duplicate collision after switching back")
 coach.enable(true)
 for i in 2:await physics_frame
 check(coach.detail.visible and coach.cafe.mesh==coach.cafe_after and coach.tram.mesh==coach.rebuilt,"Detailed fittings reappear with their glazing")
 check(height(-3.302,-1.72)<1.30 and height(-1.70,-1.72)>1.58,"Reopening the detail profile restores access")
 quit(1 if fails else 0)

func check_lighting(coach):
 var data=coach.detail.mesh.surface_get_arrays(0)
 var vertices:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
 var colours:PackedColorArray=data[Mesh.ARRAY_COLOR]
 var plates=[false,false]
 var arms=[false,false]
 var bulbs=[0,0]
 var opals=[false,false,false,false]
 var rims=[false,false,false,false]
 for i in vertices.size():
  var p=vertices[i]
  var alpha=colours[i].a
  var brass=absf(alpha-coach.SPUN.a)<.006
  if absf(p.x)<.09 and p.y>3.04 and p.y<3.27:
   var s=int(p.z>0.)
   var depth=absf(p.z)
   # Backplate touches the .9525 m inner face of the existing
   # fluting, and the short arm ends below the frosted glass.
   if brass and depth>.953 and depth<.962:plates[s]=true
   if absf(alpha-coach.MILK.a)<.006 and absf(depth-.811)<.064:bulbs[s]+=1
  if absf(p.z)>.22 or p.y<3.36 or p.y>3.47:continue
  var lamp=roundi((p.x+2.49)/1.66)
  if lamp<0 or lamp>3:continue
  var radius=Vector2(p.x-(-2.49+1.66*lamp),p.z).length()
  if alpha>.99 and absf(p.y-3.368)<.002 and radius<.002:opals[lamp]=true
  if brass and radius>.21 and radius<.216 and absf(p.y-3.427)<.002:rims[lamp]=true
 # Require a triangle spanning the gap. Separate discs near the two
 # endpoints should not be enough to pass this check.
 var ids:PackedInt32Array=data[Mesh.ARRAY_INDEX]
 for i in range(0,ids.size(),3):
  if absf(colours[ids[i]].a-coach.SPUN.a)>.006:continue
  var lo=1.
  var hi=0.
  for j in 3:
   var p=vertices[ids[i+j]]
   if absf(p.x)>.015 or p.y<3.054 or p.y>3.126:continue
   lo=minf(lo,absf(p.z))
   hi=maxf(hi,absf(p.z))
  if lo<.823 and hi>.934:arms[int(vertices[ids[i]].z>0.)]=true
 check(plates.all(func(b):return b) and arms.all(func(b):return b),"Both reading lamps seated at fluted piers")
 check(bulbs[0]>=80 and bulbs[1]>=80,"Both reading diffusers stay behind the panes")
 check(opals.all(func(b):return b) and rims.all(func(b):return b),"Four shallow opals with rolled brass rims in the existing batch")
 var glazing=coach.tram.get_active_material(4)
 coach.light(0.,0.)
 check(glazing.get_shader_parameter("evening")==0. and coach.trims.get_shader_parameter("evening")==0. and coach.shades.get_shader_parameter("evening")==0.,"Glass, opals and shades follow daylight")
 coach.light(1.,0.)
 check(glazing.get_shader_parameter("evening")==1. and coach.trims.get_shader_parameter("evening")==1. and coach.shades.get_shader_parameter("evening")==1.,"Glass, opals and shades follow blue hour")

# In the two oblique views 39 and 114 the camera sees the outside
# edge of a brass head with the sky or pavement directly behind it.
# Check the backing, inner rivet face and outer face independently in
# the plane of each cab. Convert to mm for the small eight-sided heads.
func cab_triangles(mesh,layer:int,xf:Transform3D,finish:Color=Color.TRANSPARENT)->PackedVector3Array:
 var data=mesh.surface_get_arrays(layer)
 var verts=xf*data[Mesh.ARRAY_VERTEX]
 var faces=PackedVector3Array()
 var ids=data[Mesh.ARRAY_INDEX]
 if ids==null or ids.size()==0:ids=range(verts.size())
 for i in range(0,ids.size(),3):
  var p=verts[ids[i]]
  if absf(p.x)<3.94 or p.y<1.53 or p.y>4.01:continue
  # Layer 0 of the moulding mesh also contains the dark glazing
  # frame, whose face is at -24 + 102/2 = 27 mm. It is behind the
  # timber post. Isolate the bronze heads before probing both sides.
  if finish.a>0.:
   var color=data[Mesh.ARRAY_COLOR][ids[i]]
   if absf(color.r-finish.r)>.005 or absf(color.g-finish.g)>.005:continue
  for j in 3:faces.append(verts[ids[i+j]])
 return faces

func first_contact(tris:PackedVector3Array,x:float,y:float,rear:bool)->float:
 var point=Vector3(x+.00172,y+.00285,0.)
 var start=1000.*point+Vector3.BACK*(.5 if rear else 82.)
 var end=1000.*point+Vector3.BACK*(82. if rear else .5)
 var distance=end.z
 for i in range(0,tris.size(),3):
  var a=tris[i]
  if absf(a.x-point.x)>1.21 or absf(a.y-point.y)>1.06:continue
  var b=tris[i+1]
  var c=tris[i+2]
  if point.x<minf(a.x,minf(b.x,c.x)) or point.x>maxf(a.x,maxf(b.x,c.x)):continue
  if point.y<minf(a.y,minf(b.y,c.y)) or point.y>maxf(a.y,maxf(b.y,c.y)):continue
  var hit=Geometry3D.segment_intersects_triangle(start,end,a*1000.,b*1000.,c*1000.)
  if hit!=null:distance=minf(distance,hit.z) if rear else maxf(distance,hit.z)
 return distance

func check_rivets(coach):
 var nails=cab_triangles(coach.detail.mesh,0,Transform3D.IDENTITY,coach.BRONZE)
 var before=frame.affine_inverse()*coach.tram.global_transform
 var lower=cab_triangles(coach.rebuilt,2,before)
 var middle=cab_triangles(coach.rebuilt,7,before)
 var fascia=cab_triangles(coach.rebuilt,5,before)
 for side in [-1.,1.]:
  var seated=0
  for across in [-1.,0.,1.]:
   var front=across==0.
   var out=Vector3(side,0.,0.) if front else Vector3(.495*side,0.,.59*across).normalized()
   var origin=Vector3(4.65*side,0.,0.) if front else Vector3(4.355*side,0.,.7925*across)
   var width=1.09 if front else Vector2(.495,.59).length()
   var view=Transform3D(Basis(Vector3.UP.cross(out),Vector3.UP,out),origin).affine_inverse()
   var heads=view*nails
   var bases=[view*lower,view*middle,view*fascia]
   for s in [-1.,1.]:
    for y in [1.825,2.514,2.842,3.575,3.82]:
     var panel=bases[0 if y<2.6 else (1 if y<3.75 else 2)]
     var x=(width*.5-.012)*s
     var seat=first_contact(panel,x,y,false)
     var rear=first_contact(heads,x,y,true)
     var cap=first_contact(heads,x,y,false)
     if seat-rear>1.5 and seat-rear<4.5 and cap-seat>4.5 and cap-seat<7.5:seated+=1
     else:print("Rivet ",side," ",across," ",s," ",y," panel/rear/cap (mm) ",[seat,rear,cap])
  check(seated==30,"All brass rivets penetrate both stiles and fascia of cab "+str(side))
