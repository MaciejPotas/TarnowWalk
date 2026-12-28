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
 var group=current_scene.get_node("K63")
 check(group.get_node("PassageWalls").get_child_count()==16,"walls, ceilings and iron grille")
 check(group.get_node("Thresholds").get_child_count()==11,"eleven thresholds")
 check(current_scene.get_node("Krakowska/rooms650_200").mesh.surface_get_arrays(0)[0].size()==16,"four live panes on K4")
 for kind in [2,4,6]:
  var a=Vector3(-.485,0,6.202) if kind==2 else Vector3(-41.315,0,29.772)
  var u=Vector3(-40.83,0,23.57).normalized() if kind==2 else Vector3(-18.10,0,10.19).normalized()
  if kind==6:
   a=Vector3(-59.415,0,39.962)
   u=Vector3(-27.88,0,15.45).normalized()
  var normal=u.cross(Vector3.UP)
  var cx=22.94 if kind==2 else 10.385
  if kind==6:cx=16.531
  var center=a+u*cx
  var start=center+normal*2.35
  start.y=-.51 if kind==2 else -1.41
  if kind==6:start.y=-2.13
  player.global_position=start
  player.velocity=Vector3.ZERO
  player.rig.rotation.y=atan2(normal.x,normal.z)
  for i in 25:await physics_frame
  check(player.is_on_floor(),"K%d approach on pavement"%kind)
  Input.action_press("forward")
  for i in 182:await physics_frame
  Input.action_release("forward")
  var length=(player.position-center).dot(normal)
  print("K",kind," inner position ",player.position," depth ",length)
  var end=-3.29 if kind==2 else -4.08
  if kind==6:end=-3.96
  check(length>end and length<end+.51 and player.is_on_floor(),"K%d stops before inner wall"%kind)
  Input.action_press("backward")
  for i in 145:await physics_frame
  Input.action_release("backward")
  check((player.position-center).dot(normal)>1.54 and player.is_on_floor(),"K%d walk back to sidewalk"%kind)
  var first=a+u*1.35+normal*1.86
  first.y=0 if kind==2 else -1.22
  if kind==6:first.y=-1.75
  player.position=first
  player.velocity=Vector3.ZERO
  player.rig.rotation.y=atan2(-u.x,-u.z)
  for i in 30:await physics_frame
  Input.action_press("forward")
  Input.action_press("sprint")
  var steps=502 if kind==2 else 210
  if kind==6:steps=329
  for i in steps:await physics_frame
  Input.action_release("sprint");Input.action_release("forward")
  var reached=(player.position-a).dot(u)
  print("K",kind," pavement end ",reached)
  check(reached>(44 if kind==2 else (18 if kind==4 else 29)) and player.is_on_floor(),"K%d sidewalk clear"%kind)
 quit(0 if fails==0 else 1)
