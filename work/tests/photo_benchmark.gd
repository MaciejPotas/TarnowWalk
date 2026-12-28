extends SceneTree
# Time real submitted frames, including engine work and presentation.
# No image readback, file writes or console output in the measured interval.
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
 for i in 24:await physics_frame
 var smoke="--short-run" in OS.get_cmdline_user_args()
 var n=12 if smoke else 180
 var samples=PackedFloat64Array()
 samples.resize(n)
 RenderingServer.render_loop_enabled=true
 for i in (4 if smoke else 45):await RenderingServer.frame_post_draw
 var start=walker.global_position
 var peak=0
 var memory=0
 Input.action_press("forward")
 var before=Time.get_ticks_usec()
 for i in n:
  if i==72:walker.rig.target_pitch=.035
  if i>=72 and i<148:walker.rig.rotation.y+=.009
  await RenderingServer.frame_post_draw
  var after=Time.get_ticks_usec()
  samples[i]=(after-before)*.001
  before=after
  peak=maxi(peak,int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)))
  memory=maxi(memory,int(Performance.get_monitor(Performance.MEMORY_STATIC)))
 Input.action_release("forward")
 var ordered=samples.duplicate()
 ordered.sort()
 var span=0.
 for ms in ordered:span+=ms
 var result={"engine":Engine.get_version_info().string,"os":OS.get_name(),"adapter":RenderingServer.get_video_adapter_name(),"renderer":RenderingServer.get_current_rendering_method(),"driver":RenderingServer.get_current_rendering_driver_name(),"viewport":str(root.get_texture().get_size()),"window_pixels":str(DisplayServer.window_get_size()),"viewport_pixels":str(root.size),"taa":root.use_taa,"msaa":root.msaa_3d,"scale":root.scaling_3d_scale,"short":smoke,"frame_ms":samples,"p50_ms":(ordered[n/2-1]+ordered[n/2])*.5,"p95_ms":ordered[ceili(.95*n)-1],"mean_ms":span/n,"static_peak_bytes":memory,"render_peak_bytes":peak,"distance":walker.global_position.distance_to(start),"grounded":walker.is_on_floor()}
 var log=FileAccess.open(out.path_join("benchmark.json"),FileAccess.WRITE)
 if not log:
  quit(1)
  return
 log.store_string(JSON.stringify(result,"  "))
 log.close()
 print("Benchmark ",result.p50_ms," / ",result.p95_ms," ms")
 quit(0 if walker.is_on_floor() and result.distance>(.1 if smoke else 2.) else 1)
