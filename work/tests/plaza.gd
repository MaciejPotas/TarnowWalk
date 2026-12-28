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
 var sp=current_scene.get_world_3d().direct_space_state
 var a=Vector3(-110.715,0,68.792)
 var u=Vector3(5.92,0,11.39).normalized()
 var n=u.cross(Vector3.UP)
 var center=Vector3(-115.892,-2.24,74.398)
 for dir in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
  var hit=sp.intersect_ray(PhysicsRayQueryParameters3D.create(center+dir*2.5,center))
  check(not hit.is_empty() and hit.collider.name=="KioskBody","Kiosk perimeter "+str(dir))
 var corner=a+u*5.12-Vector3.UP*2.1
 var guard=sp.intersect_ray(PhysicsRayQueryParameters3D.create(corner+n*3.1,corner))
 check(not guard.is_empty() and guard.collider.name=="StairGuard","Landing collision")
 var group=current_scene.get_node("K63")
 for tag in ["K8_MuseumGable","K8_Rear","K8_GalleryReturn","K8_CourtyardPaving","K8_RearWing"]:
  check(group.has_node(tag) and group.get_node(tag).is_visible_in_tree(),"visible "+tag)
 var p=[Vector3(-110.14,-3.,65.81),Vector3(-112.7,0,67.48),a+n*3.62,a+u*7.7+n*3.62,a+u*12.98+n*3.62]
 player.position=p[0]
 player.velocity=Vector3.ZERO
 for i in 70:await physics_frame
 for direction in ["museum","street"]:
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
  check(airborne==0 and walked>16.5,"continuous "+direction)
  p.reverse()
 quit(0 if fails==0 else 1)
