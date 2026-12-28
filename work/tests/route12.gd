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
 var p=[Vector3(-3.08,-.09,5.55),Vector3(-42.24,0,28.16),Vector3(-60.32,0,38.34),Vector3(-88.22,0,53.79),Vector3(-99.99,0,60.51),Vector3(-103.72,0,62.12),Vector3(-110.14,0,65.81),Vector3(-119.73,0,71.22),Vector3(-124.51,0,77.3),Vector3(-132.63,0,86.5)]
 var a=Vector3(-147.855,0,89.122)
 var b=Vector3(-156.925,0,94.092)
 var u=(b-a).normalized()
 var n=u.cross(Vector3.UP)
 var side=Vector3(13.44,0,24.57).normalized()
 var m=side.cross(Vector3.UP)
 var wall=Vector3(12.44,0,22.82).normalized()
 var w=-wall.cross(Vector3.UP)
 for id in ["Front","Museum","Urszulanska","Chimney0","Chimney1","Chimney2"]:
  var part=current_scene.find_child("K12_"+id,true,false)
  check(part is MeshInstance3D and part.is_visible_in_tree() and part.mesh.get_faces().size()>200,"live K12 "+id)
 p.append_array([a+w*1.65,a+wall*7.3+w*1.65,a+wall*1.45+w*1.22,a+w*1.65,a+n*1.68,b+n*1.68,b+m*1.62,b+side*9.+m*1.62,b+side*25.+m*1.62])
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
  check(airborne==0 and walked>175.0,"continuous "+direction)
  p.reverse()
 quit(0 if fails==0 else 1)
