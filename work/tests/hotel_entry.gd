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

# The collision is a walking ramp. Check the visible stone itself as
# well, since the ramp alone cannot detect an open riser or a seam.
func intersects(triangles:PackedVector3Array,a:Vector3,b:Vector3)->bool:
 # The outer tread triangles are only 27 x 35 mm. A 4 mm segment
 # against them falls below the segment test's determinant epsilon
 # in metres. Convert both mesh and probes to millimetres.
 a*=1000.
 b*=1000.
 for i in range(0,triangles.size(),3):
  if Geometry3D.segment_intersects_triangle(a,b,triangles[i],triangles[i+1],triangles[i+2])!=null:return true
 return false

func stonework(shop,verts:PackedVector3Array):
 var stair=PackedVector3Array()
 var door=PackedVector3Array()
 for i in range(0,verts.size(),3):
  var ls=verts[i].min(verts[i+1]).min(verts[i+2])
  var hi=verts[i].max(verts[i+1]).max(verts[i+2])
  if ls.y>2.05 or hi.y<1.17:continue
  if ls.x< -4.13 and hi.x> -5.84 and hi.z>.14:
   for j in 3:stair.append(verts[i+j]*1000.)
  if ls.x< -18.52 and hi.x> -20.65 and hi.z>.34:
   for j in 3:door.append(verts[i+j]*1000.)
 var full=true
 for x in [-20.56,-20.218,-19.607,-19.233,-18.611]:
  var p=Vector3(x,0.,.561)
  var grade=shop.course_grade(p)
  for level in [grade-.012,grade+.003,1.732,1.748,1.819]:
   p.y=level
   if not intersects(door,p+Vector3.BACK*.034,p+Vector3.FORWARD*.017):full=false
  var top=Vector3(x,1.85334,.501)
  if not intersects(door,top+Vector3.UP*.002,top-Vector3.UP*.002):full=false
 check(full,"Grocery sill seated along the full slope and top lands at kick plate")
 var returns=true
 var faces=true
 for j in 4:
  var end=.813+.301*j
  var top=1.997-.164*j
  for x in [-.749,-.162,.014,.685]:
   for drop in [.028,.064,.123,.155]:
    var p=Vector3(x-shop.AXIS,top-drop,end)
    if not intersects(stair,p+Vector3.BACK*.043,p+Vector3.FORWARD*.014):faces=false
   var nosing=Vector3(x-shop.AXIS,top+.001,end+.009)
   if not intersects(stair,nosing+Vector3.UP*.002,nosing-Vector3.UP*.002):faces=false
  for sign_x in [-1.,1.]:
   # Both banks of the former 17 mm gap as well as its centre.
   for dz in [-.037,-.019,-.008]:
    var foot=Vector3(-shop.AXIS+sign_x*.792,0.,end+dz)
    for level in [shop.course_grade(foot)-.012,shop.course_grade(foot)+.006,top-.084]:
     foot.y=level
     if not intersects(stair,foot+Vector3.RIGHT*.012,foot-Vector3.RIGHT*.012):returns=false
 check(faces,"Front risers and nosings meet the four tread planes")
 for sign_x in [-1.,1.]:
  var keyed=true
  var axis=Vector3.RIGHT*sign_x
  for j in 3:
   var z=.813+.301*j-.068
   for k in range(j+1,4):
    var bed=Vector3(-shop.AXIS+sign_x*.792,shop.LANDING-.164*k,z)
    if not intersects(stair,bed-axis*.003,bed-axis*.007):keyed=false
    var slab=bed+Vector3.UP*.021
    if not intersects(stair,slab-axis*.001,slab+axis*.001):keyed=false
  check(keyed,"Mortar recessed 3-7 mm below each tread on side "+str(sign_x))
 check(returns,"Both stair cheeks extend across all former gaps down past grade")

func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 8:await process_frame
 var a=current_scene.get_node("CityLife").environment
 a.study.prepare(a)
 a.study.apply_stage(a,true)
 var shop=a.detail.shop
 frame=shop.HOTEL
 space=current_scene.get_viewport().world_3d.direct_space_state
 for i in 3:await physics_frame
 check(shop.removed_apron==6,"Grocery entry is open below glazing")
 var before=shop.old_shell.surface_get_arrays(34)
 var after=shop.open_shell.surface_get_arrays(34)
 var hotel_frame=frame.affine_inverse()*shop.hotel.global_transform
 var remaining=PackedInt32Array()
 var removed_count=0
 for i in before[Mesh.ARRAY_INDEX]:
  var vertex=hotel_frame*before[Mesh.ARRAY_VERTEX][i]
  if vertex.y>3.67 and vertex.y<3.94 and absf(vertex.x+5.344)<.027 and absf(vertex.z+.254)<.03:
   removed_count+=1
  else:remaining.append(i)
 check(removed_count==36 and remaining==after[Mesh.ARRAY_INDEX],"Only the disused high pull is absent from the glass")
 check(shop.steps.collision_layer==1,"Hotel stair collision enabled")
 check(absf(height(-4.981,.41)-1.997)<.019,"Level landing")
 check(height(-4.981,1.08)>1.59 and height(-4.981,1.08)<1.835,"Stair pitch")
 check(height(-4.23,1.)>2.42,"Handrail blocks sideways clipping")
 check(height(-3.87,1.)<1.46,"Pavement beyond handrail unobstructed")
 var arrays=shop.detail.mesh.surface_get_arrays(0)
 var inv=frame.affine_inverse()
 var walk_mesh=shop.detail.mesh
 var vertices=inv*arrays[Mesh.ARRAY_VERTEX]
 stonework(shop,vertices)
 var mm=vertices.duplicate()
 for i in mm.size():mm[i]*=1000.
 for side in [-1.,1.]:
  for y in [2.963,3.361]:
   var junction=Vector3(-shop.AXIS+side*.079,y,-.269)
   var end=Vector3.UP*.021
   check(intersects(mm,junction+end,junction-end),"Standoff reaches bank door at "+str(junction))
 var feet={}
 var centres={}
 for idx in arrays[Mesh.ARRAY_VERTEX].size():
  var pt=inv*arrays[Mesh.ARRAY_VERTEX][idx]
  var j=roundi((shop.LANDING+.001-pt.y)/.164)
  if j<0 or j>3 or absf(shop.LANDING+.001-.164*j-pt.y)>.0004 or absf(pt.z-.701-.301*j)>.0004:continue
  var x=pt.x+shop.AXIS
  var value=arrays[Mesh.ARRAY_COLOR][idx].r
  if absf(x)<.001:centres[j]=value
  if absf(absf(x)-.748)<.001:feet[2*j+int(x>0)]=value
 for i in 8:
  check(feet.get(i,1.)<.65*centres.get(i>>1,0.),"Contact under rail foot "+str(i))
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
 body.global_position=frame*Vector3(-4.981,height(-4.981,2.4)+.01,2.4)
 for direction in [-1,1]:
  var air=0
  for i in 87:
   await physics_frame
   body.velocity=frame.basis.z*1.65*direction+Vector3.DOWN*.4
   body.move_and_slide()
   if i>5 and not body.is_on_floor():air+=1
  var local=frame.affine_inverse()*body.global_position
  print("Hotel approach ",local," air ",air)
  check(air==0,"Continuous stair contact")
  if direction<0:check(local.z<.736 and local.z>-.08 and absf(local.y-shop.LANDING)<.012,"Walker reaches landing")
  else:check(local.z>2.11 and local.y<1.37,"Walker returns to pavement")
 body.queue_free()
 shop.enable(false)
 for i in 2:await physics_frame
 check(not shop.detail.visible and shop.hotel.mesh==shop.old_shell,"F9 restores unmodified hotel")
 check(height(-4.981,1.08)<1.45 and height(-4.23,1.)<1.45,"No residual stair or rail collision")
 shop.enable(true)
 for i in 2:await physics_frame
 check(shop.detail.visible and shop.detail.mesh==walk_mesh and shop.hotel.mesh==shop.open_shell,"F9 restores same treads and door aperture")
 check(height(-4.981,1.08)>1.59 and height(-4.23,1.)>2.42,"Reopening restores stair")
 quit(1 if fails else 0)
