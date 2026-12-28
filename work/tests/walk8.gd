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
 var a=Vector3(-99.05163,0,62.12864)
 var u=Vector3(-23.42,0,13.38).normalized()
 var n=u.cross(Vector3.UP)
 for x in [-.53,0.,.53]:
  player.position=a+u*x+n*2.25-Vector3.UP*2.78
  player.velocity=Vector3.ZERO
  player.rig.rotation.y=atan2(n.x,n.z)
  for i in 30:await physics_frame
  var airborne=0
  for key in ["forward","backward"]:
   Input.action_press(key)
   for i in 421:
    await physics_frame
    if not player.is_on_floor():airborne+=1
   Input.action_release(key)
   for i in 14:await physics_frame
   var z=(player.position-a).dot(n)
   print("K8 ",x," ",key," z=",z," position=",player.position)
   check(z< -14 if key=="forward" else z>1.3,"K8 "+key+" exit "+str(x))
  check(airborne==0,"K8 continuous pavement "+str(x))
 quit(0 if fails==0 else 1)
