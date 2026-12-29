extends SceneTree

var failures := 0

func _initialize():
 call_deferred("run")

func check(condition: bool, message: String):
 print("PASS " if condition else "FAIL ",message)
 if not condition:
  failures += 1

func run():
 change_scene_to_file("res://world/walk.tscn")
 for frame in 6:
  await process_frame
 var world := current_scene
 var ui = world.get_node("Interface")
 var walker = world.get_node("Walker")
 check(paused and ui.start_menu_open,"The WIP62w start selector is preserved")
 ui.choose_start(true)
 for frame in 40:
  await physics_frame
 check(walker.is_on_floor(),"Church spawn resolves to a walkable surface")
 check(Vector2(walker.position.x,walker.position.z).distance_to(Vector2(-601.12,377.11)) < .2,
       "Church spawn location is unchanged")
 var city = world.get_node("CityLife")
 check(city.initialized,"CityLife initializes after leaving the start menu")
 if not city.initialized:
  quit(1)
  return

 city.settings.preset("A")
 city.settings.change("people",0)
 city.settings.change("traffic",0)
 city.apply(true)
 var atmosphere = city.environment
 var profile = atmosphere.photo
 check(profile.enabled,"Visual profile is enabled by default")
 check(profile.records.size() > 25,"PBR materials registered on visible city meshes: "+str(profile.records.size()))
 check(atmosphere.window_mat.get_shader_parameter("photographic"),"Windows opt into the updated glass")
 var record = profile.records[0]
 check(record[0].get_active_material(record[1]) != record[2],"A visible mesh uses a PBR variant")

 var toggle := InputEventKey.new()
 toggle.pressed = true
 toggle.keycode = KEY_F6
 atmosphere._unhandled_key_input(toggle)
 check(not profile.enabled,"F6 switches to legacy look")
 check(record[0].get_active_material(record[1]) == record[2],"F6 restores original material")
 check(atmosphere.env.tonemap_mode == profile.original_environment["tonemap_mode"],"F6 restores original tone mapper")
 atmosphere._unhandled_key_input(toggle)
 check(profile.enabled,"F6 switches back with no scene reload")

 city.settings.change("season",2)
 city.settings.change("weather",2)
 city.apply(true)
 var snowy = 0
 for row in atmosphere.snow_surfaces:
  if row[0].get_active_material(row[1]).next_pass != null:
   snowy += 1
 check(snowy > 60 and atmosphere.flakes.emitting,"Winter retains the snow coating and snowfall")
 city.settings.change("time",3)
 city.apply(true)
 check(atmosphere.dark > .65,"Night lighting is preserved")
 city.settings.change("weather",0)
 city.settings.change("season",0)
 city.settings.change("time",1)
 city.apply(true)
 check(atmosphere.dark < .15 and not atmosphere.flakes.emitting,"Clear summer light and no snow")
 var energy: float = atmosphere.sun.light_energy
 for frame in 35:
  await physics_frame
 check(absf(atmosphere.sun.light_energy-energy) < .15,"Sun energy stays stable after the day change")
 ui.choose_start(false)
 for frame in 40:
  await physics_frame
 check(walker.is_on_floor() and Vector2(walker.position.x,walker.position.z).distance_to(Vector2(31,-28.6)) < .2,
       "Original center spawn remains walkable")
 quit(0 if failures == 0 else 1)
