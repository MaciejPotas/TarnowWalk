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
 var key=InputEventKey.new()
 key.keycode=KEY_F5
 key.pressed=true
 var settings=c.settings.values.duplicate()
 var before=a.dark
 var original=a.sky.sky_top_color
 var prior=a.square.paving.get_active_material(1)
 a._unhandled_key_input(key)
 for i in 12:await physics_frame
 check(a.quick_dusk and a.dark>.7 and a.dark<.78,"F5 preview holds evening")
 check(a.sky.sky_top_color.b>a.sky.sky_top_color.r+.25 and a.sky.sky_top_color.r<.25,"blue sky")
 check(a.window_mat.get_shader_parameter("blue_hour")>.95,"window contrast")
 check(a.flakes.emitting and a.last_season==2,"winter snow during preview")
 check(square.fixture_root.visible and square.fixture_root.get_child_count()==14,"four cafe pendants and two bounce lights")
 check(square.lamps.all(func(l):return l.visible and l.light_energy>1.0),"interior lighting")
 check(square.bulb.emission_energy_multiplier>2.,"pendant emission")
 check(square.tram.get_active_material(6).next_pass==a.exposed,"snow on tram roof")
 check(square.paving.get_active_material(1)==square.wet and square.wet.get_shader_parameter("cobbles")!=null,"wet stones use plaza texture")
 check(square.wet.shader.get_shader_uniform_list().size()==2,"wet stone shader")
 check(a.window_mat.shader.get_shader_uniform_list().size()>=11,"interior shader")
 check(c.settings.values==settings,"F5 preserves settings")
 var sky=a.sky.sky_top_color
 key.echo=true
 a._unhandled_key_input(key)
 check(a.quick_dusk,"key repeat ignored")
 key.echo=false
 a._unhandled_key_input(key)
 for i in 4:await physics_frame
 check(not a.quick_dusk and absf(a.dark-before)<.01 and a.sky.sky_top_color.is_equal_approx(original),"F5 restores daylight")
 check(square.paving.get_active_material(1)==prior,"restore dry paving")
 check(square.tram.get_active_material(6).next_pass==null and not a.flakes.emitting,"remove winter layers")
 c.settings.change("season",2)
 c.settings.change("weather",2)
 c.settings.change("time",2)
 c.apply(true)
 check(a.sky.sky_top_color.is_equal_approx(sky),"menu and shortcut match")
 a.set_photographic_profile(false)
 check(not square.fixture_root.visible and square.paving.get_active_material(1)!=square.wet,"F6 removes new lighting")
 a.set_photographic_profile(true)
 check(square.fixture_root.visible and square.paving.get_active_material(1)==square.wet,"F6 restores lighting")
 var saved=c.settings.values.duplicate()
 a.study.prepare(a)
 check(c.settings.values==saved,"study preserves player settings")
 var cam=a.study.camera
 check(cam.current and not ui.visible,"fixed camera without HUD")
 var first=cam.global_transform
 a.study.apply_stage(a,false)
 check(not square.enabled and a.window_mat.get_shader_parameter("blue_hour")==0.,"baseline for comparison")
 a.study.apply_stage(a,true)
 check(square.enabled and cam.global_transform==first and not a.flakes.visible,"fixed geometry and exposure pair")
 var viewport=cam.get_viewport().get_visible_rect().size
 # Test the original 1280x720 composition independently of the test window.
 var markers=[[Vector3(16.19,16.99,-1.60),Vector2(986,110)],[Vector3(23.95,4.384,-7.5),Vector2(765,419)],[Vector3(26.78,2.06,-19.41),Vector2(343,507)]]
 for m in markers:
  var pos=cam.unproject_position(m[0])-viewport*.5
  pos=pos*720./viewport.y+Vector2(640,360)
  check(pos.distance_to(m[1])<7.,"landmark "+str(pos))
 quit(1 if failures else 0)
