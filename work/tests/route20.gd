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
 var c=Vector3(-166.51,0,103.01)
 var f=Vector3(-22.43,0,12.76).normalized()
 var front=f.cross(Vector3.UP)
 var r=Vector3(6.04,0,11.1).normalized()
 var outer=-r.cross(Vector3.UP)
 for id in ["Front","Urszulanska","Chimney"]:
  var part=current_scene.find_child("K14_"+id,true,false)
  check(part is MeshInstance3D and part.is_visible_in_tree() and part.mesh.get_faces().size()>200,"live K14 "+id)
 p.append_array([a+w*1.65,a+n*1.68,b+n*1.68,c+front*1.58,c+outer*1.45,c+r*10.47+outer*1.45,c+outer*1.45,c+front*1.58])
 for x in [1.63,3.68,7.13,9.72,12.16,14.61,17.36,20.36,23.43,25.8]:p.append(c+f*x+front*1.58)
 var d16=Vector3(-188.94,0,115.77)
 var f16=Vector3(-26.9,0,15.6).normalized()
 var n16=f16.cross(Vector3.UP)
 var facade=current_scene.find_child("K16_Front",true,false)
 check(facade is MeshInstance3D and facade.is_visible_in_tree(),"live K16")
 for x in [2.4,6.37,10.94,13.27,16.75,20.96,25.58,28.96,31.0]:p.append(d16+f16*x+n16*1.52)
 var d18=Vector3(-215.84,0,131.37)
 var f18=Vector3(-17.16,0,9.9).normalized()
 var n18=f18.cross(Vector3.UP)
 for key in ["K18_Services","K20_Retail","K20_Corner","K22_Signs"]:
  var part2=current_scene.find_child(key,true,false)
  check(part2 is MeshInstance3D and part2.is_visible_in_tree(),"live "+key)
 for x in [2.4,5.34,7.22,10.41,13.93,17.425,19.65]:p.append(d18+f18*x+n18*1.52)
 var d20=Vector3(-233,0,141.27)
 var f20=Vector3(-14.22,0,8.48).normalized()
 var n20=f20.cross(Vector3.UP)
 for x in [1.44,4.59,6.53,10.01,11.96,15.12,16.56]:p.append(d20+f20*x+n20*1.49)
 var diag=Vector3(-.71,0,3.28).normalized()
 var cn=diag.cross(Vector3.UP)
 var start=Vector3(-247.22,0,149.75)
 for x in [-.45,.21,1.678,3.2,3.95]:p.append(start+diag*x+cn*2.22)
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
   var stopped=0
   for j in 690:
    var d=goal-player.position
    d.y=0
    if d.length()<.135:break
    player.rig.rotation.y=atan2(-d.x,-d.z)
    await physics_frame
    # A running turn around a dead end decelerates through zero before reversing.
    if j>12 and prev.distance_to(player.position)<.001:
     stopped+=1
     if stopped==1:print("slow frame ",player.position," ",player.velocity)
    else:stopped=0
    if stopped>=6:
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
  check(airborne==0 and walked>315.0,"continuous "+direction)
  p.reverse()
 quit(0 if fails==0 else 1)
