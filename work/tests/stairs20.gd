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
 var u=Vector3(-.71,0,3.28).normalized()
 var n=u.cross(Vector3.UP)
 var a=Vector3(-247.22,0,149.75)+u*1.678
 for offset in [0.,-.49,.49]:
  player.position=a+u*offset+n*2.85-Vector3.UP*6.79
  player.velocity=Vector3.ZERO
  for i in 45:await physics_frame
  var base=player.position.y
  for dir in [-1,1]:
   player.rig.rotation.y=atan2(-n.x*dir,-n.z*dir)
   var air=0
   Input.action_press("forward")
   for k in range(120):
    await physics_frame
    if not player.is_on_floor():air+=1
    var d=n.dot(player.position-a)
    if (dir<0 and d<.72) or (dir>0 and d>2.82):break
   Input.action_release("forward")
   for i in 21:await physics_frame
   var z=n.dot(player.position-a)
   print("offset ",offset," z ",z," y ",player.position.y," air ",air)
   check(air==0,"continuous contact")
   if dir<0:
    var top=player.position.y
    check(z<.83 and z>.3 and absf(top+6.326)<.095 and top-base>.54,"reach K20 landing")
   else:
    check(z>2.75 and absf(player.position.y-base)<.044,"return to pavement")
 quit(0 if fails==0 else 1)
