extends SceneTree
var fails=0
func check(ok,label):
 print("PASS " if ok else "FAIL ",label)
 if not ok:fails+=1
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 6:await process_frame
 current_scene.get_node("Interface").choose_start(false)
 var c=current_scene.get_node("CityLife")
 for k in ["traffic","people","weather","season"]:c.settings.change(k,2)
 c.settings.change("time",3)
 c.apply(true)
 for i in 110:await physics_frame
 var walls=current_scene.find_children("TW_Facade_*","MeshInstance3D",true,false)
 check(walls.size()==10,"ten backdrop elevations")
 for wall in walls:
  check(wall.mesh.get_surface_count()==1 and wall.mesh.get_faces().size()>150 and wall.global_transform.basis.determinant()>.99,wall.name)
 var a=c.environment
 for material in [a.wet_road,a.residential,a.lamp_mist.glow,a.flake_mat,a.coating,a.window_mat]:
  check(not material.shader.get_shader_uniform_list().is_empty(),"shader uniforms "+material.shader.resource_path)
 check(a.lamp_mist.halo.visible and a.lamp_mist.count==51,"35 single lamps and eight twin lamps")
 check(a.lamp_mist.halo.mesh.get_faces().size()==306,"single batch of light halos")
 check(a.lamp_mist.glow.get_shader_parameter("strength")>.5,"night lamp strength")
 check(a.residential.get_shader_parameter("night")>.5,"background occupancy at night")
 check(a.road_surfaces.size()==9 and a.road_surfaces.all(func(r):return r[0].get_active_material(r[1])==a.wet_road),"nine wet road meshes")
 check(a.flakes.amount==4900 and a.flakes.process_material.scale_min<a.flakes.process_material.scale_max and a.flake_mat.get_shader_parameter("photographic"),"lit variable-size particles")
 var vp=a.get_viewport()
 var start_filter=[vp.texture_mipmap_bias,vp.use_taa,vp.screen_space_aa]
 var key=InputEventKey.new()
 key.keycode=KEY_F8
 key.pressed=true
 a._unhandled_key_input(key)
 check(a.stability and vp.texture_mipmap_bias>.4,"F8 mipmap stability")
 a._unhandled_key_input(key)
 check(not a.stability and start_filter==[vp.texture_mipmap_bias,vp.use_taa,vp.screen_space_aa],"F8 restores viewport")
 check(current_scene.find_children("TW_Twigs","MeshInstance3D",true,false).size()>10,"branched linden crowns")
 var hats=c.find_children("TW_head","BoneAttachment3D",true,false)
 var cars=c.find_children("TW_chassis","BoneAttachment3D",true,false)
 print("Hats ",hats.size()," cars ",cars.size()," lamps ",a.lamps.size()," snow ",a.snow_surfaces.size())
 for part in hats+cars:
  var mesh=part.get_parent().get_child(0).mesh
  check(mesh.has_meta("tw_refined") and mesh.surface_get_arrays(0)[Mesh.ARRAY_WEIGHTS].size()>0,"detailed mesh preserves skin weights")
 check(hats.size()>0,"walkers dressed")
 check(cars.size()>0,"vehicles detailed")
 check(a.dark>.65 and a.flakes.emitting and a.flakes.draw_pass_1 is QuadMesh,"winter night and billboard flakes")
 check(a.lamps.any(func(l):return l.visible and l.light_energy>1.),"lit street lamps")
 for h in hats:check(h.visible and h.get_child_count()>=2 and h.position.y>1.0,"head joint follows actor")
 for car in cars:check(car.get_child_count()==7 and car.get_parent().get_node("TW_axle_front").get_child_count()==10,"mirrors and wheels")
 var contacts=c.find_children("TW_Contact","MeshInstance3D",true,false)
 check(contacts.size()>=hats.size()+cars.size(),"contact under each detailed actor")
 var walker=current_scene.get_node("Walker")
 var start=walker.position
 Input.action_press("forward")
 for i in 78:await physics_frame
 Input.action_release("forward")
 print("Walked ",walker.position.distance_to(start)," prints ",a.tracks.steps.size())
 check(a.tracks.steps.size()>=2,"grounded walk leaves tracks")
 check(a.tracks.image.get_used_rect().has_area() and a.tracks.image.get_data().count(0)<512*512,"footprint mask populated")
 if a.tracks.steps.size()>1:check(a.tracks.steps[-1][2]!=a.tracks.steps[-2][2],"alternate feet")
 c.settings.change("season",0)
 c.apply(true)
 for i in 60:await physics_frame
 var summer=c.find_children("TW_head","BoneAttachment3D",true,false)
 check(summer.size()>0 and summer.all(func(n):return not n.visible),"summer removes hats")
 check(not a.flakes.emitting,"summer stops snowfall")
 check(a.tracks.steps.is_empty() and a.tracks.image.get_data().count(0)==512*512,"summer clears impressions")
 c.settings.change("time",1)
 c.settings.change("weather",0)
 c.apply(true)
 check(not a.lamp_mist.halo.visible and a.residential.get_shader_parameter("night")==0.,"daylight turns off lamp mist and room emission")
 check(a.road_surfaces.all(func(r):return r[0].get_active_material(r[1])!=a.wet_road),"dry streets recover materials")
 c.settings.change("time",3)
 c.settings.change("weather",3)
 c.apply(true)
 a.set_photographic_profile(false)
 check(not a.lamp_mist.halo.visible and a.road_surfaces.all(func(r):return r[0].get_active_material(r[1])!=a.wet_road),"F6 restores lamps and roads")
 a.set_photographic_profile(true)
 check(a.lamp_mist.halo.visible and a.wet_road.get_shader_parameter("water")>.99,"F6 restores night profile")
 quit(0 if fails==0 else 1)
