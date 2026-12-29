extends SceneTree
var failures=0
func check(ok,msg):
 print("PASS " if ok else "FAIL ",msg)
 if not ok:failures+=1
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 12:await process_frame
 var c=current_scene.get_node("CityLife")
 var a=c.environment
 var ui=current_scene.get_node("Interface")
 ui.choose_start(false)
 for i in 12:await physics_frame
 var square=a.square
 var plaza=a.plaza
 var snow=a.snowfield
 var key=InputEventKey.new()
 key.keycode=KEY_F5
 key.pressed=true
 var settings=c.settings.values.duplicate()
 var before=a.dark
 var original=a.sky.sky_top_color
 var cover=a.sky.sky_cover
 var prior=a.square.paving.get_active_material(1)
 a._unhandled_key_input(key)
 for i in 12:await physics_frame
 check(a.quick_dusk and a.dark>.7 and a.dark<.78,"F5 preview holds evening")
 check(a.sky.sky_top_color.b>a.sky.sky_top_color.r+.25 and a.sky.sky_top_color.r<.25,"blue sky")
 check(a.window_mat.get_shader_parameter("blue_hour")>.95,"window contrast")
 check(a.sky.sky_cover==plaza.clouds and plaza.clouds.get_image().has_mipmaps(),"dusk has a filtered cloud layer")
 check(a.flakes.emitting and a.last_season==2,"winter snow during preview")
 check(square.fixture_root.visible and square.fixture_root.get_child_count()==14,"four cafe pendants and two bounce lights")
 check(square.lamps.all(func(l):return l.visible and l.light_energy>1.0),"interior lighting")
 check(square.bulb.emission_energy_multiplier>2.,"pendant emission")
 check(square.tram.get_active_material(6).next_pass==a.exposed,"snow on tram roof")
 check(square.paving.get_active_material(1)==square.wet and square.wet.get_shader_parameter("cobbles")!=null,"wet stones use plaza texture")
 check(square.wet.shader.get_shader_uniform_list().size()>=6,"wet stone shader")
 check(a.window_mat.shader.get_shader_uniform_list().size()>=11,"interior shader")
 check(c.settings.values==settings,"F5 preserves settings")
 check(plaza.enabled and plaza.ledges.caps.visible and plaza.ledges.caps.mesh.get_surface_count()==1,"single batch of snow caps")
 check(plaza.masonry.size()==7 and plaza.masonry.all(func(r):return r[0].get_active_material(r[1])==r[3]),"two elevations use relief materials")
 check(plaza.masonry[0][3].shader.get_shader_uniform_list().size()>=9,"facade shader compiles")
 check(plaza.bin_foot.visible and plaza.bin_foot.position.y-plaza.bin_foot.mesh.height*.5<.4027 and plaza.bin_foot.position.y+plaza.bin_foot.mesh.height*.5>.483,"pedestal connects the bin and recessed stones")
 check(a.coating.get_shader_parameter("square_contacts") and snow.walkway.get_shader_parameter("square_contacts"),"continuous contact shadows across kerb")
 check(plaza.arch.frame.visible and plaza.arch.frame.mesh.get_faces().size()==1080,"profiled shop arch")
 check(plaza.cafe.furniture.visible and plaza.cafe.furniture.mesh.get_surface_count()==2 and plaza.cafe.shades.emission_energy_multiplier>1.,"cafe furnishing and table lights")
 check(square.wet.next_pass==snow.rail and square.paving.get_active_material(0).next_pass==snow.flags,"separate flagstone and wet strip snow")
 check(not snow.rail.shader.code.contains("shadows_disabled") and snow.rail.shader.get_shader_uniform_list().size()>=10,"local snow receives shadows")
 check(snow.surfaces.all(func(r):return r[0].get_active_material(r[1])==r[3]),"foreground and palace footpath overrides")
 check(square.wet.get_shader_parameter("arch_light")==1. and square.wet.get_shader_parameter("west_lights")==Vector3.ONE and square.wet.get_shader_parameter("east_lights")==Vector3(1.,1.,0.),"reflection sources follow D658 at 65 percent")
 var sky=a.sky.sky_top_color
 key.echo=true
 a._unhandled_key_input(key)
 check(a.quick_dusk,"key repeat ignored")
 key.echo=false
 a._unhandled_key_input(key)
 for i in 4:await physics_frame
 check(not a.quick_dusk and absf(a.dark-before)<.01 and a.sky.sky_top_color.is_equal_approx(original),"F5 restores daylight")
 check(a.sky.sky_cover==cover,"F5 restores weather panorama")
 check(square.paving.get_active_material(1)==prior,"restore dry paving")
 check(square.tram.get_active_material(6).next_pass==null and not a.flakes.emitting,"remove winter layers")
 check(not plaza.enabled and not plaza.cafe.furniture.visible and not plaza.arch.frame.visible and not plaza.ledges.caps.visible,"no winter geometry after restoring daytime")
 check(snow.surfaces.all(func(r):return r[0].get_active_material(r[1])!=r[3]) and square.wet.next_pass==null,"remove all close-up snow overrides")
 c.settings.change("season",2)
 c.settings.change("weather",2)
 c.settings.change("time",2)
 c.apply(true)
 check(a.sky.sky_top_color.is_equal_approx(sky),"menu and shortcut match")
 a.set_photographic_profile(false)
 check(not square.fixture_root.visible and square.paving.get_active_material(1)!=square.wet,"F6 removes new lighting")
 check(not plaza.enabled and not plaza.ledges.caps.visible and plaza.masonry.all(func(r):return r[0].get_active_material(r[1])!=r[3]),"F6 restores base elevations")
 a.set_photographic_profile(true)
 check(square.fixture_root.visible and square.paving.get_active_material(1)==square.wet,"F6 restores lighting")
 var saved=c.settings.values.duplicate()
 a.study.prepare(a)
 check(c.settings.values==saved,"study preserves player settings")
 var cam=a.study.camera
 check(cam.current and not ui.visible,"fixed camera without HUD")
 var first=cam.global_transform
 a.study.apply_stage(a,false)
 check(square.enabled and a.plaza_detail and not a.refine and a.window_mat.get_shader_parameter("blue_hour")>.95,"baseline for comparison")
 check(a.sky.sky_cover==plaza.clouds,"comparison keeps the same sky")
 check(plaza.enabled and snow.enabled and square.wet.next_pass==snow.rail and not a.detail.enabled,"WIP63p keeps the previous materials")
 a.study.apply_stage(a,true)
 var no_windows=a.study.settings.duplicate()
 no_windows.interiors=0
 a.seasonal(no_windows)
 check(plaza.display_lights.all(func(l):return not l.visible),"no spill from disabled interiors")
 var low=a.study.settings.duplicate()
 low.quality=0
 a.seasonal(low)
 check(plaza.display_lights.all(func(l):return not l.visible),"economy preset skips display lights")
 a.seasonal(no_windows)
 a.update_light(0.,no_windows,a.study.camera,true)
 check(a.detail.snow_layers.all(func(m):return m.get_shader_parameter("display_mask")==Vector4.ZERO),"No snow spill with interiors off")
 check(square.wet.get_shader_parameter("arch_light")==0. and square.wet.get_shader_parameter("west_lights")==Vector3.ZERO and square.wet.get_shader_parameter("east_lights")==Vector3.ZERO,"no ghost reflections without rooms")
 a.study.apply_stage(a,true)
 if a.study.settings.quality>0:
  check(plaza.display_lights.all(func(l):return l.visible and l.light_energy>0. and not l.shadow_enabled),"window bounce without extra shadow maps")
 check(plaza.enabled and plaza.arch_on==1. and square.wet.next_pass==snow.rail,"repeated comparison restores lit profile")
 check(square.enabled and a.plaza_detail and cam.global_transform==first and not a.flakes.visible,"fixed geometry and exposure pair")
 var viewport=cam.get_viewport().get_visible_rect().size
 # Test the original 1280x720 composition independently of the test window.
 var markers=[[Vector3(16.19,16.99,-1.60),Vector2(986,110)],[Vector3(23.95,4.384,-7.5),Vector2(765,419)],[Vector3(26.78,2.06,-19.41),Vector2(343,507)]]
 for m in markers:
  var pos=cam.unproject_position(m[0])-viewport*.5
  pos=pos*720./viewport.y+Vector2(640,360)
  check(pos.distance_to(m[1])<7.,"landmark "+str(pos))
 quit(1 if failures else 0)
