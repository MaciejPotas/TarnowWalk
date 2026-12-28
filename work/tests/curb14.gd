extends SceneTree
var fails=0
func _initialize():call_deferred("run")
func check(ok:bool,what:String):
 print("PASS " if ok else "FAIL ",what)
 if not ok:fails+=1
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 5:await process_frame
 current_scene.get_node("Interface").choose_start(false)
 for i in 10:await physics_frame
 var player=current_scene.get_node("Walker")
 var city=current_scene.get_node("CityLife")
 city.settings.change("people",0)
 city.settings.change("traffic",0)
 city.apply(true)
 var p=[]
 var a=Vector3(-160.47,0,114.11)
 var u=Vector3(-6.04,0,-11.1).normalized()
 var n=u.cross(Vector3.UP)
 var sp=current_scene.get_world_3d().direct_space_state
 for z in [0.83,1.45,2.52]:
  var prev=0.
  var step=0.
  for i in 121:
   var q=a+u*(5.1+i*.04)+n*z
   var hit=sp.intersect_ray(PhysicsRayQueryParameters3D.create(q-Vector3.UP*2,q-Vector3.UP*8))
   if hit.is_empty():
    check(false,"gap in sidewalk "+str(z))
    quit(1)
    return
   var h=hit.position.y
   if i>0:step=maxf(step,absf(prev-h))
   prev=h
  print("curb ",z," max 4cm sample delta ",step)
  check(step<.018,"level transition "+str(z))
 p=[a+u*5.25+n*.83,a+u*9.9+n*.83,a+u*9.9+n*2.52,a+u*5.25+n*2.52]
 p[0].y=-4.
 player.position=p[0]
 player.velocity=Vector3.ZERO
 for i in 70:await physics_frame
 for direction in ["west","east"]:
  var airborne=0
  var walked=0.
  var prev=player.position
  Input.action_press("forward")
  Input.action_press("sprint")
  for goal in p.slice(1):
   for j in 690:
    var d=goal-player.position
    d.y=0
    if d.length()<.135:break
    player.rig.rotation.y=atan2(-d.x,-d.z)
    await physics_frame
    if j>12 and prev.distance_to(player.position)<.001:
     for k in player.get_slide_collision_count():
      var hit=player.get_slide_collision(k)
      print(hit.get_collider().get_path(), " ",hit.get_position())
     print("blocked ",player.position)
     quit(1)
     return
    if not player.is_on_floor():
     airborne+=1
     print("AIR ",player.position," ",prev)
    walked+=player.position.distance_to(prev)
    prev=player.position
   print(direction," ",goal," ",player.position)
   check(((goal-player.position)*Vector3(1,0,1)).length()<.145,"reach segment "+direction)
  Input.action_release("forward")
  Input.action_release("sprint")
  for i in 15:await physics_frame
  print("travel ",walked," airborne ",airborne)
  check(airborne==0 and walked>10.,"continuous "+direction)
  p.reverse()
 quit(0 if fails==0 else 1)
