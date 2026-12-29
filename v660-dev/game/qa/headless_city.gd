extends SceneTree
# Launch the unpacked main scene. No QA resources are injected into the PCK.
func _initialize():
 call_deferred("exercise")

func exercise():
 var scene=ProjectSettings.get_setting("application/run/main_scene")
 if change_scene_to_file(scene)!=OK:
  quit(1)
  return
 var hub
 for tick in 240:
  await process_frame
  hub=root.find_child("Explore",true,false)
  if hub and is_instance_valid(hub.places) and is_instance_valid(hub.ride):break
 if not hub or not is_instance_valid(hub.places):
  print("Missing city menu")
  quit(1)
  return
 var failed=0
 var grove=hub.ext.get_node("Riparian")
 var cells={}
 for stem in grove.get_node("Roots").get_children():
  var p=stem.position
  cells["Meadow_%d_%d"%[floori(p.x/42.),floori(p.z/42.)]]=true
 var count=0
 for cell in cells:
  var obj=grove.get_node_or_null(cell)
  if obj and obj.mesh and obj.mesh.get_surface_count()==2 and obj.mesh.surface_get_material(1)!=null:
   count+=1
 print("MEADOW ",count,"/",cells.size())
 if count!=cells.size() or cells.is_empty():failed+=1
 if hub.a.city.settings.values.quality!=2 or hub.places.item_count!=13:failed+=1
 for i in hub.places.item_count:
  hub.places.select(i)
  hub.choose(0)
  await hub.launch()
  for frame in 16:await physics_frame
  var p=hub.a.walker.global_position
  var dest=hub.PLACES[i]
  var ok=hub.a.walker.is_on_floor() and (i<2 or Vector2(p.x,p.z).distance_to(Vector2(dest[1],dest[3]))<1.5)
  if not ok:failed+=1
  print("SPAWN ",i," ",ok)
 for mode in [1,2]:
  await hub.begin(3 if mode==2 else 2,mode)
  for frame in 18:await physics_frame
  var prev=hub.ride.telemetry().odometer
  Input.action_press("forward")
  for frame in 72:await physics_frame
  Input.action_release("forward")
  var distance=hub.ride.telemetry().odometer-prev
  print("DRIVE ",mode," ",distance)
  if hub.ride.mode!=mode or distance<=.5:failed+=1
 print("CITY failures=",failed)
 quit(0 if failed==0 else 1)
