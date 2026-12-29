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
func record(id):
 var r=hub.ride.telemetry()
 var c=get_viewport().get_camera_3d()
 var p=c.global_position
 var rot=c.global_rotation
 var vp=get_viewport()
 r.merge({"id":id,"frame":frame,"camera":[p.x,p.y,p.z],"angles":[rot.x,rot.y,rot.z],"fov":c.fov,"size":[vp.size.x,vp.size.y],"fullscreen":DisplayServer.window_get_mode(),"quality":hub.a.city.settings.values.quality,"profile":hub.ui.config.get_value("display","quality"),"version":ProjectSettings.get_setting("application/config/version"),"adapter":RenderingServer.get_video_adapter_name(),"renderer":RenderingServer.get_current_rendering_method(),"fps":Engine.get_frames_per_second(),"time_us":Time.get_ticks_usec(),"memory":Performance.get_monitor(Performance.MEMORY_STATIC),"video_bytes":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"objects":Performance.get_monitor(Performance.OBJECT_COUNT)})
 log.store_line(JSON.stringify(r))
func shot(id:String):
 for i in 3:await t.process_frame
 await RenderingServer.frame_post_draw
 var img=get_viewport().get_texture().get_image()
 # This controls QA storage only. Keep the unscaled full-screen image and rendering profile.
 if img.save_jpg(dir+"/"+id+".jpg",.89)!=OK:bad+=1
 record(id)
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
 var filename="telemetry.jsonl" if view_start<0 else "view-%04d.jsonl"%view_start
 log=FileAccess.open(dir+"/"+filename,FileAccess.WRITE)
 if "--fleet-views" in flags:
  await load("res://v660/fleet_views.gd").new().run(self)
  return
 if "--cadence" in flags:
  await preload("res://v660/cadence.gd").run(self)
  return
 if view_start>=0:
  var views=preload("res://v660/views.gd").new()
  add_child(views)
  await views.run(self,view_start,count)
  return
 for i in 9:await t.process_frame
 await shot("menu")
 check("startup",DisplayServer.window_get_mode()==3 and hub.ui.config.get_value("display","quality")==2 and hub.a.city.settings.values.quality==2 and is_instance_valid(hub.places))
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
 hub.ride.command(KEY_B)
 await tick(5)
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
 print("QA660 END failures=",bad)
 log.close()
 t.quit(1 if bad else 0)
