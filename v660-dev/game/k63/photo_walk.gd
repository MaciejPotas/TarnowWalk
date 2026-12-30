extends SceneTree
# Sample a real, uninterrupted player trajectory every ten physics ticks.
# Slow rasterizers may skip draws, never simulation ticks or collisions.
# C105 records the real controller trajectory once, then replays it
# with the simulation frozen. Every variant receives the same camera samples.
static func trace(hub,place,mode,count):
 await hub.begin(place,mode)
 for i in 12:await hub.get_tree().physics_frame
 if mode!=hub.ride.mode:return []
 if mode:hub.ride.command(KEY_C)
 Input.action_press("forward")
 for i in 20:await hub.get_tree().physics_frame
 var path=[]
 for i in count:
  await hub.get_tree().physics_frame
  var c=hub.get_viewport().get_camera_3d()
  path.append([c.global_transform,c.fov,c.near,c.far])
 Input.action_release("forward")
 return path

func _initialize():call_deferred("run")
func run():
 var out=OS.get_environment("PHOTO_OUT")
 if out.is_empty() or DisplayServer.get_name()=="headless":
  quit(2)
  return
 DirAccess.make_dir_recursive_absolute(out)
 RenderingServer.render_loop_enabled=false
 change_scene_to_file("res://world/walk.tscn")
 for i in 6:await process_frame
 var a=current_scene.get_node("CityLife").environment
 var walker=a.walker
 await a.study.launch_walk(a)
 var bank="--hotel-walk" in OS.get_cmdline_user_args()
 var side="--batorego-walk" in OS.get_cmdline_user_args()
 if side and bank:
  quit(2)
  return
 if side:a.study.side_start(a)
 if bank:a.study.bank_start(a)
 var clear_air="--no-flakes" in OS.get_cmdline_user_args()
 var stabilize="--stability" in OS.get_cmdline_user_args()
 if a.stability!=stabilize:a.toggle_stability()
 for i in 24:await physics_frame
 var cam=root.get_camera_3d()
 var log=FileAccess.open(out.path_join("motion.jsonl"),FileAccess.WRITE)
 var begin=walker.global_position
 var driver=RenderingServer.get_video_adapter_name()
 var method=RenderingServer.get_current_rendering_method()
 var interval=10
 if "--full-rate" in OS.get_cmdline_user_args():interval=1
 var action="right" if side else "forward"
 Input.action_press(action)
 for i in 181:
  if side:a.study.side_input(walker,i)
  else:a.study.route_input(walker,i,bank)
  await physics_frame
  if i%interval:continue
  # Keep the deposited snow and the weather lighting identical.
  # Only the particle pass is excluded from this controlled walk.
  if clear_air:
   a.flakes.emitting=false
   a.flakes.hide()
  var start=Time.get_ticks_usec()
  RenderingServer.force_draw(false,interval/60.)
  var frame=root.get_texture().get_image()
  var ms=(Time.get_ticks_usec()-start)*.001
  if frame.is_empty() or frame.save_png(out.path_join("walk-%03d.png"%i))!=OK:
   quit(1)
   return
  var position=cam.global_position
  var rec={"version":a.study.BUILD_ID,"tick":i,"adapter":driver,"method":method,"draw_readback_ms":ms,"position":[position.x,position.y,position.z],"rotation_rad":[cam.global_rotation.x,cam.global_rotation.y,cam.global_rotation.z],"fov":cam.fov,"taa":root.use_taa,"msaa":root.msaa_3d,"render_bytes":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),"static_bytes":Performance.get_monitor(Performance.MEMORY_STATIC),"grounded":walker.is_on_floor(),"snow":a.flakes.emitting,"distance":walker.global_position.distance_to(begin)}
  rec.merge({"route":"batorego" if side else ("hotel" if bank else "tram"),"stability":a.stability,"mip_bias":root.texture_mipmap_bias,"screen_aa":root.screen_space_aa,"actual_size":[frame.get_width(),frame.get_height()]})
  log.store_line(JSON.stringify(rec))
  log.flush()
  print("WALK ",i," ",position," ",ms)
 Input.action_release(action)
 log.close()
 if side:
  var end_side=a.detail.corner.STREET.affine_inverse()*walker.global_position
  if end_side.x<7.7 or end_side.z<2.8 or end_side.z>4.2:
   push_error("Unexpected position at Batorego: "+str(end_side))
   quit(1)
   return
 if bank:
  var hotel=a.detail.shop
  var end=hotel.HOTEL.affine_inverse()*walker.global_position
  if absf(end.y-hotel.LANDING)>.018 or end.z>.736:
   push_error("Player stopped before the hotel landing: "+str(end))
   quit(1)
   return
 quit(0 if walker.is_on_floor() and walker.global_position.distance_to(begin)>2.0 else 1)
