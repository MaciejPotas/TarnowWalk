extends Node
var h
var ui
var a
var bad=[]
var render

func verify(ok,label):
 if not ok:bad.append(label)
 print("WEATHER ",label," ",ok)

func wait_frames(n):
 for i in n:await get_tree().process_frame

func shot(name):
 if not render:return
 await wait_frames(4)
 await RenderingServer.frame_post_draw
 var img=get_viewport().get_texture().get_image()
 verify(img.save_jpg(OS.get_executable_path().get_base_dir()+"/"+name+".jpg",.95)==OK,name)

func pick(box,id):
 box.select(id)
 box.item_selected.emit(id)
 await wait_frames(4)

func click(title):
 for b in ui.panel.find_children("*","Button",true,false):
  if b.text==title:
   b.pressed.emit()
   await wait_frames(6)
   return
 verify(false,title)

func run(controller):
 process_mode=PROCESS_MODE_ALWAYS
 render=DisplayServer.get_name()!="headless"
 h=controller
 ui=h.ui
 a=h.a
 var climate=a.climate
 await wait_frames(12)
 print("WEATHER initial ",climate.time_id(a)," ",climate.weather_id(a))
 await pick(climate.time_box,5)
 await pick(climate.weather_box,2)
 await shot("menu")
 for id in [4,24]:
  if is_instance_valid(h.preview):
   ui.panel.find_child("Quick"+str(id),true,false).pressed.emit()
   await h.preview.transition.finished
   verify(h.preview.shown==id and h.places.selected==id,"shortcut"+str(id))
   await shot("select"+str(id))
  else:h.places.select(id)
  await h.launch()
  for i in 20:await get_tree().physics_frame
  var dest=h.PLACES[id]
  var pos=a.walker.global_position
  print("LAND ",id," ",pos)
  verify(a.walker.is_on_floor() and Vector2(pos.x,pos.z).distance_to(Vector2(dest[1],dest[3]))<.6,"spawn"+str(id))
  await shot("place"+str(id))
  if id==4:
   ui.set_paused(true)
   await wait_frames(4)
   await click("Zmień miejsce startu")
   await wait_frames(8)
   verify(is_instance_valid(h.preview),"return to start")
 ui.set_paused(true)
 await wait_frames(6)
 await click("Ustawienia")
 await click("Miasto i pogoda")
 await shot("settings")
 verify(ui.settings_open and climate.time_box.is_visible_in_tree() and climate.weather_box.is_visible_in_tree(),"normal options")
 await pick(climate.time_box,2)
 verify(not a.golden and a.env.sky.sky_material==a.sky,"evening")
 await pick(climate.time_box,5)
 verify(a.golden and a.env.sky.sky_material==climate.sunset,"golden")
 a.toggle_gold()
 verify(climate.time_box.selected==2 and not a.golden,"G off")
 a.toggle_gold()
 verify(climate.time_box.selected==5 and a.golden,"G on")
 await pick(climate.weather_box,4)
 verify(a.env.fog_density>.015 and not a.flakes.visible,"fog")
 await pick(climate.weather_box,5)
 verify(a.flakes.emitting and climate.applied_wind,"blizzard")
 await pick(climate.weather_box,0)
 verify(a.env.fog_density<.005 and not a.flakes.emitting and not climate.applied_wind,"clear")
 await pick(climate.weather_box,2)
 ui.set_paused(false)
 await wait_frames(6)
 if render:
  ui.hide()
  var camera=Camera3D.new()
  add_child(camera)
  camera.make_current()
  camera.global_position=Vector3(32.,2.2,-16.)
  camera.look_at(Vector3(-10.,10.,8.))
  camera.fov=57.
  for pair in [[2,"gold"],[4,"fog"],[5,"wind"],[0,"clear"]]:
   climate.choose(pair[0],"weather",a)
   if pair[0]==5:await wait_frames(58)
   await shot(pair[1])
  climate.choose(2,"time",a)
  await shot("dusk")
  climate.choose(5,"time",a)
  camera.global_position=Vector3(-11.,1.55,3.41)
  camera.look_at(Vector3(-68.,13.,39.))
  camera.fov=45.
  await shot("avenue")
  camera.global_position=Vector3(266.,9.,-69.)
  camera.look_at(Vector3(222.,22.,-52.))
  camera.fov=64.
  await shot("square")
 climate.choose(2,"weather",a)
 print("WEATHER END ",bad)
 get_tree().quit(0 if bad.is_empty() else 1)
