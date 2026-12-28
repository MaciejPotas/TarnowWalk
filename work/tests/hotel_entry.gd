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
 var shop=a.detail.shop
 frame=shop.HOTEL
 space=current_scene.get_viewport().world_3d.direct_space_state
 for i in 3:await physics_frame
 check(shop.removed_apron==6,"Grocery entry is open below glazing")
 check(shop.steps.collision_layer==1,"Hotel stair collision enabled")
 check(absf(height(-4.981,.41)-1.997)<.019,"Level landing")
 check(height(-4.981,1.08)>1.59 and height(-4.981,1.08)<1.835,"Stair pitch")
 check(height(-4.23,1.)>2.42,"Handrail blocks sideways clipping")
 check(height(-3.87,1.)<1.46,"Pavement beyond handrail unobstructed")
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
 check(height(-4.981,1.08)<1.45 and height(-4.23,1.)<1.45,"No residual stair or rail collision")
 shop.enable(true)
 for i in 2:await physics_frame
 check(height(-4.981,1.08)>1.59 and height(-4.23,1.)>2.42,"Reopening restores stair")
 quit(1 if fails else 0)
