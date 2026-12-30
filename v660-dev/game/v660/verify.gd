extends Node
var t
var hub
var log
var dir
var bad=0
var frame=0
func tick(n):
 for i in n:
  await t.physics_frame
  frame+=1
  if not t.paused:record("sample")
func record(id,extras={}):
 var r=hub.ride.telemetry()
 r.merge(extras)
 var c=get_viewport().get_camera_3d()
 var p=c.global_position
 var rot=c.global_rotation
 var vp=get_viewport()
 if id.begins_with("views/") or id.begins_with("historic-"):
  var climate=hub.a.city.settings.values
  r["lighting"]=[climate.time,climate.season,climate.weather,hub.a.quick_dusk,hub.a.dark]
 r.merge({"id":id,"frame":frame,"camera":[p.x,p.y,p.z],"angles":[rot.x,rot.y,rot.z],"fov":c.fov,"size":[vp.size.x,vp.size.y],"isolated":OS.has_environment("TW660_ISOLATED"),"triangles":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),"fullscreen":DisplayServer.window_get_mode(),"quality":hub.a.city.settings.values.quality,"profile":hub.ui.config.get_value("display","quality"),"version":ProjectSettings.get_setting("application/config/version"),"adapter":RenderingServer.get_video_adapter_name(),"renderer":RenderingServer.get_current_rendering_method(),"fps":Engine.get_frames_per_second(),"time_us":Time.get_ticks_usec(),"memory":Performance.get_monitor(Performance.MEMORY_STATIC),"video_bytes":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"objects":Performance.get_monitor(Performance.OBJECT_COUNT)})
 log.store_line(JSON.stringify(r))
func nearby_walker(camera):
 for person in hub.a.city.people.actors:
  if not is_instance_valid(person) or not person.is_visible_in_tree():continue
  var center=person.global_position+Vector3.UP*.94
  if center.distance_squared_to(camera.global_position)>42.25:continue
  if camera.is_position_in_frustum(center) or camera.is_position_in_frustum(center+Vector3.UP*.63):return true
 return false

func camera_gap(id):
 # Physical clearance of the actual camera, including below overhangs.
 var camera=get_viewport().get_camera_3d()
 var space=camera.get_world_3d().direct_space_state
 var origin=camera.global_position
 var ball=SphereShape3D.new()
 ball.radius=.23
 var check=PhysicsShapeQueryParameters3D.new()
 check.shape=ball
 check.collision_mask=1
 check.transform=Transform3D(Basis.IDENTITY,origin)
 var overlaps=[]
 for hit in space.intersect_shape(check):overlaps.append(str(hit.collider.get_path()))
 var ray=PhysicsRayQueryParameters3D.create(origin,origin+Vector3.UP,1)
 ray.hit_back_faces=true
 var samples=[]
 for i in 16:
  var a=TAU*i/16.
  ray.to=origin+Vector3(cos(a),0.,sin(a))*3.
  var hit=space.intersect_ray(ray)
  samples.append([origin.distance_to(hit.position),str(hit.collider.get_path())] if hit else null)
 print("TW660 camera gap ",JSON.stringify([id,[origin.x,origin.y,origin.z],ball.radius,overlaps,samples]))

func shot(id:String):
 # The board is sampled on a physics tick. Three presentation frames
 # at low FPS can otherwise advance the whole arc before readback.
 # Keep the measured pose for one draw, including failed launches.
 var hold_board=id in ["board10","board21","board36","ollie","board"]
 var ticking=hub.ride.is_physics_processing() if hold_board else false
 if hold_board:
  hub.ride.set_physics_process(false)
 else:
  for i in 3:await t.process_frame
 await RenderingServer.frame_post_draw
 if id in ["views/D7D1-left","views/DDB4-detail","views/D7CE-detail","views/E154-detail","views/D888-control","views/D887-control","views/D889-control"]:
  var camera=get_viewport().get_camera_3d()
  var waited=0
  var budget=280 if id=="views/D889-control" else 120
  while waited<budget and nearby_walker(camera):
   for i in 4:await RenderingServer.frame_post_draw
   waited+=4
  print("TW660 foreground ",JSON.stringify([id,waited,nearby_walker(camera)]))
 var img=get_viewport().get_texture().get_image()
 if id.begins_with("views/DDB9-"):
  var cover=hub.a.city.get_parent().get_node("OldTownEast/WSD_StandingSeam")
  var finish=cover.get_active_material(0)
  print("TW660 WSD live ",JSON.stringify([id,cover.is_visible_in_tree(),finish.resource_name,finish.get_shader_parameter("winter")]))
 if id.begins_with("views/") and id.get_slice("/",1).rsplit("-",true,1)[0] in ["twB24","twB24a","E86D","DD1B","DDB9","D678","D647","D887","D888","D889","D760","D749","osm-221182520","osm-910126414","osm-913610792","E154","D7CC","CEA2","osm-221182652","osm-1034601500","DE05","osm-1570125472","DD20","DD51","osm-229322837","osm-942539756","E3B3","E3B4","E424","DDC3","E2B5","DDB2","DDE6","DE03","E16F"]:
  camera_gap(id)
 elif id.begins_with("views/") and id.get_slice("/",1).rsplit("-",true,1)[0] in ["DCF8","DCF9","DCFA","E08C","E08E","E0B4","D648","DC31","DC32","DC33","DC34"]:
  camera_gap(id)
 elif id.begins_with("views/DB7B-") or id.begins_with("views/D63D-"):
  camera_gap(id)
 elif id.begins_with("views/D76E-") or id.begins_with("views/E167-") or (id.begins_with("views/") and id.get_slice("/",1).rsplit("-",true,1)[0] in preload("res://v660/door_audit.gd").IDS):
  camera_gap(id)
 # This controls QA storage only. Keep the unscaled full-screen image and rendering profile.
 if img.save_jpg(dir+"/"+id+".jpg",.89)!=OK:bad+=1
 record(id)
 if hold_board:hub.ride.set_physics_process(ticking)
 log.flush()
func check(id,ok):
 if not ok:bad+=1
 print("QA660 ",id," ", "PASS" if ok else "FAIL")
 record(("PASS " if ok else "FAIL ")+id)
 log.flush()
func run(controller):
 process_mode=PROCESS_MODE_ALWAYS
 hub=controller
 t=get_tree()
 dir=OS.get_executable_path().get_base_dir()+"/captures"
 DirAccess.make_dir_recursive_absolute(dir)
 var flags=OS.get_cmdline_user_args()
 var view_start=-1
 var count=1
 for flag in flags:
  if flag.begins_with("--views="):view_start=int(flag.split("=")[1])
  if flag.begins_with("--count="):count=int(flag.split("=")[1])
 var combined="--after-smoke" in flags and view_start>=0 and "--all-places" in flags
 var filename="telemetry.jsonl" if view_start<0 or combined else "view-%04d.jsonl"%view_start
 log=FileAccess.open(dir+"/"+filename,FileAccess.WRITE)
 if "--fleet-views" in flags:
  await load("res://v660/fleet_views.gd").new().run(self)
  return
 if "--cadence" in flags:
  await preload("res://v660/cadence.gd").run(self)
  return
 if view_start>=0 and not combined:
  var views=preload("res://v660/views.gd").new()
  add_child(views)
  await views.run(self,view_start,count)
  return
 for i in 9:await t.process_frame
 await shot("menu")
 check("startup",DisplayServer.window_get_mode()==(0 if OS.has_environment("TW660_ISOLATED") else 3) and hub.ui.config.get_value("display","quality")==2 and hub.a.city.settings.values.quality==2 and is_instance_valid(hub.places))
 print("PARK ",hub.ride.cars.map(func(c):return c.global_position))
 var list=[2,4,5,6,7,10,3,8,11,12,9,0,1] if "--all-places" in OS.get_cmdline_user_args() else [2,4,5,6,7,3]
 for index in list:
  hub.places.select(index)
  hub.choose(0)
  await hub.launch()
  await tick(16)
  var p=hub.a.walker.global_position
  var dest=hub.PLACES[index]
  check("spawn"+str(index),hub.a.walker.is_on_floor() and (index<2 or Vector2(p.x,p.z).distance_to(Vector2(dest[1],dest[3]))<1.5))
  await shot("place%02d"%index)
 var drive=preload("res://v660/drive_checks.gd").new(self) if "--all-places" in flags else null
 await hub.begin(3,2)
 await tick(8)
 check("board",hub.ride.mode==2)
 Input.action_press("forward")
 await tick(10)
 await shot("board10")
 await tick(11)
 await shot("board21")
 await tick(15)
 await shot("board36")
 Input.action_press("jump")
 await tick(14)
 Input.action_release("jump")
 await shot("ollie")
 await tick(37)
 Input.action_release("forward")
 await shot("board")
 if drive:await drive.roll()
 hub.ride.command(KEY_B)
 await tick(5)
 if drive:drive.mark("board/walk")
 await hub.begin(2,1)
 await tick(8)
 check("car",hub.ride.mode==1)
 await shot("car")
 Input.action_press("forward")
 await tick(72)
 Input.action_release("forward")
 check("driving",hub.ride.speed>1.)
 hub.ride.command(KEY_C)
 hub.ride.command(KEY_L)
 await tick(14)
 await shot("interior")
 if drive:await drive.exercise()
 print("QA660 END failures=",bad)
 log.close()
 if combined and bad==0:
  if "--inspect-city" in flags:
   # Restore the walking capsule and use the same hotel traversals,
   # collision samples and mesh export as the standalone headless probe.
   await hub.begin(2,0)
   for i in 12:await t.physics_frame
   var probe=load("res://v660/probe.gd").new()
   probe.a=hub.a
   add_child(probe)
   await probe.check_hotel()
   for i in 12:await t.physics_frame
   preload("res://v660/inspect.gd").run(hub.a,OS.get_executable_path().get_base_dir())
   probe.queue_free()
  # views.run resets the player through the normal launch path.
  dir+="/survey"
  DirAccess.make_dir_recursive_absolute(dir)
  log=FileAccess.open(dir+"/view-%04d.jsonl"%view_start,FileAccess.WRITE)
  if log==null:
   push_error("Could not start survey log")
   t.quit(1)
   return
  var survey=preload("res://v660/views.gd").new()
  add_child(survey)
  await survey.run(self,view_start,count)
  return
 if "--diag-test" in flags:return
 t.quit(1 if bad else 0)
