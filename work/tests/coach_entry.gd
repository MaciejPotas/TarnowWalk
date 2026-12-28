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
 check(coach.furniture.mesh==coach.furniture_before and coach.barriers.shape==coach.collision_before,"Original resources restored")
 check(height(-3.302,-1.72)>1.58 and height(-1.70,-1.72)<1.1,"No duplicate collision after switching back")
 coach.enable(true)
 for i in 2:await physics_frame
 check(height(-3.302,-1.72)<1.30 and height(-1.70,-1.72)>1.58,"Reopening the detail profile restores access")
 quit(1 if fails else 0)
