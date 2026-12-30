extends SceneTree
var hub
func _initialize():
 node_added.connect(detect)
 call_deferred("run")
func detect(n):
 if n.get_script() and n.get_script().resource_path=="res://v660/start.gd":
  hub=n
func run():
 var scene=ProjectSettings.get_setting("application/run/main_scene")
 print("SCENE ",scene)
 if change_scene_to_file(scene)!=OK:
  quit(2)
  return
 for j in 180:
  await process_frame
  if is_instance_valid(hub) and is_instance_valid(hub.places):break
 if not is_instance_valid(hub) or not is_instance_valid(hub.places):
  print("MENU FAILED")
  quit(3)
  return
 print("MENU ",hub.ride.cars.size())
 print("DISTRICT panes=",hub.ext.panes.size()," lights=",hub.ext.night_lights.size())
 var bad=0
 if not is_instance_valid(hub.ext) or hub.ext.panes.size()<2 or not is_instance_valid(hub.ext.lit) or hub.ext.night_lights.is_empty():
  push_error("Incomplete district setup")
  quit(4)
  return
 for i in [2,4,5,6,7,10,3,8,11,12,9,0,1]:
  hub.places.select(i)
  hub.choose(0)
  await hub.launch()
  for j in 16:await physics_frame
  var p=hub.a.walker.global_position
  var d=hub.PLACES[i]
  var ok=hub.a.walker.is_on_floor() and (i<2 or Vector2(p.x,p.z).distance_to(Vector2(d[1],d[3]))<1.5)
  print("PLACE ",i," ",ok)
  if not ok:bad+=1
 await hub.begin(3,2)
 for j in 8:await physics_frame
 print("BOARD ",hub.ride.mode)
 if hub.ride.mode!=2:bad+=1
 hub.ride.command(KEY_B)
 for j in 5:await physics_frame
 await hub.begin(2,1)
 for j in 8:await physics_frame
 print("CAR ",hub.ride.mode)
 if hub.ride.mode!=1:bad+=1
 Input.action_press("forward")
 for j in 72:await physics_frame
 Input.action_release("forward")
 print("DRIVING ",hub.ride.speed)
 if hub.ride.speed<=1.:bad+=1
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--survey-dir="):
   var folder=arg.trim_prefix("--survey-dir=")
   if not folder.is_absolute_path() or DirAccess.make_dir_absolute(folder)!=OK:
    push_error("Survey requires a new absolute directory")
    quit(5)
    return
   preload("res://v660/inspect.gd").run(hub.a,folder)
 print("DONE bad=",bad)
 quit(1 if bad else 0)
