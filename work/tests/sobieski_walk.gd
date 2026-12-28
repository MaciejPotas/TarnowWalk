extends SceneTree
var failures=0
func check(ok,msg):
 print("PASS " if ok else "FAIL ",msg)
 if not ok:failures+=1

func press(a,code):
 var key=InputEventKey.new()
 key.keycode=code
 key.pressed=true
 a._unhandled_key_input(key)

func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 6:await process_frame
 var city=current_scene.get_node("CityLife")
 var walker=current_scene.get_node("Walker")
 var a=city.environment
 var initial=city.settings.values.duplicate()
 if "--sobieski-walk" not in OS.get_cmdline_user_args():a.study.launch_walk(a)
 for i in 75:await physics_frame
 var detail=a.detail
 check(a.study.launch_ready and not paused and city.initialized,"Playable showcase starts directly")
 check(walker.is_on_floor(),"Square spawn is on the ground")
 var cam=root.get_camera_3d()
 check(cam.global_position.distance_to(a.study.POSITION)<.035,"Walking camera matches the study position "+str(cam.global_position))
 check(cam.global_rotation.distance_to(a.study.VIEW)<.002,"Walking camera matches the study angle "+str(cam.global_rotation))
 check(a.refine and a.quick_dusk and a.dark>.7 and a.flakes.emitting,"New winter look starts with snowfall")
 check(initial==city.settings.values,"Showcase preserves menu choices")
 check(detail.stonework.detail.visible and detail.stonework.detail.mesh.get_surface_count()==3,"Stonework in three batches")
 check(detail.coach.detail.visible and detail.coach.detail.mesh.get_surface_count()==1,"Single batch for brass and surrounds")
 check(detail.banks.details.visible and detail.banks.details.mesh.get_surface_count()==2,"Two batches for snowbanks and planters")
 check(detail.coach.surfaces.all(func(s):return detail.coach.tram.get_active_material(s[0])==s[2]),"Coach overrides active")
 check(detail.coach.tram.get_active_material(4).shader.get_shader_uniform_list().size()==1,"Glazing shader compiled")
 check(detail.coach.trims.shader.get_shader_uniform_list().size()==3,"Coach shader compiled")
 check(detail.fields.size()==4 and detail.surfaces.size()==12,"Shared maps for two facades and the street")
 for k in detail.fields:
  var tex=detail.fields[k].get_image()
  check(tex.has_mipmaps() and tex.get_mipmap_count()>=9,"Filtered map "+str(k))
 var field=detail.fields.ground.get_image()
 var coach=field.get_pixel(716,338)
 var clear=field.get_pixel(915,433)
 check(coach.r>clear.r+.20,"Sky occlusion below the tram "+str(coach)+" vs "+str(clear))
 check(detail.surfaces.all(func(s):return s[0].get_shader_parameter("relief_pass") and s[0].get_shader_parameter("visibility_map")==detail.fields[s[1]]),"All visibility fields bound")
 if RenderingServer.get_current_rendering_method()=="forward_plus":
  check(detail.soft_sun and root.use_debanding and a.sun.light_angular_distance>.5 and a.env.ssr_enabled and a.env.ssil_enabled,"High preset and filtered shadows")
 check(detail.snow_layers.all(func(m):return m.get_shader_parameter("display_mask")==Vector4.ONE),"Snow receives the four shop lights")
 var mm=detail.coach.detail.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 var supports=0
 for v in mm:
  if v.x< -5.70 and v.y<.8 and absf(v.z)<.75:supports+=1
 check(supports>=8,"Support below the downhill end of the rails")
 var saved=detail.fields.duplicate()
 press(a,KEY_F9)
 check(not detail.enabled and not detail.soft_sun and not detail.stonework.detail.visible and not detail.banks.details.visible,"F9 restores previous geometry")
 check(detail.coach.surfaces.all(func(s):return detail.coach.tram.get_active_material(s[0])!=s[2]),"Restored coach materials")
 check(a.plaza.enabled and a.quick_dusk and not a.window_mat.get_shader_parameter("winter_glass"),"Previous profile retains twilight")
 press(a,KEY_F9)
 check(detail.enabled and detail.fields==saved and detail.banks.details.visible,"F9 restores details without allocation")
 var before=walker.global_position
 Input.action_press("forward")
 for i in 50:await physics_frame
 Input.action_release("forward")
 check(walker.is_on_floor() and walker.global_position.distance_to(before)>1.,"Walk from the tram into the square")
 press(a,KEY_F5)
 check(not a.quick_dusk and initial==city.settings.values,"F5 returns to previous weather")
 if initial.season!=2:
  check(detail.stonework.detail.visible and detail.coach.detail.visible and not detail.banks.details.visible,"Architecture and coach remain outside winter")
 press(a,KEY_F6)
 check(not detail.enabled and not detail.soft_sun and not detail.banks.details.visible,"F6 removes new layers")
 press(a,KEY_F6)
 check(detail.enabled and detail.coach.detail.visible,"F6 reactivates details")
 quit(1 if failures else 0)
