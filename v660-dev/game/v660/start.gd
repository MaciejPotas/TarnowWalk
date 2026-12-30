extends Node
const PLACES=[
 ["Plac Jana III Sobieskiego"],["Kościół Misjonarzy"],
 ["Tramwaj",18.1546,1.02,-23.437,-2.54,.12],
 ["Krakowska",-72.0,-2.03,35.8,-1.06,.025],
 ["Rynek",206.,7.,-87.,-1.42,.37],
 ["Ratusz",241.,6.,-61.,.14,.36],
 ["Bazylika Katedralna",159.,7.64,-115.,.35,.49],
 ["Dom Handlowy Świt",-540.,-12.28,255.,.04,.21],
 ["Targowisko Burek",160.,-6.,125.,-1.13,.025],
 ["Plac Katedralny",173.,8.,-118.,.75,.34],
 ["Targowa",84.,.96,13.,-2.03,.04],
 ["Żydowska",312.,6.,-141.,-1.41,.03],
 ["Bernardyńska",261.,.0,36.,-1.21,.04],
 ["Basteja - Wałowa 25",213.57,6.65,-234.47,2.68,.17],
 ["Wałowa - za zakrętem",311.86,6.,-233.89,-1.96,.07],
 ["Wałowa - zakręt",245.44,6.,-244.108,-1.63,.06],
 ["Wałowa",173.,4.09,-235.,-1.46,.11],
 ["Wałowa - dalsza część",374.,2.05,-203.,-2.16,.08],
 ["Wielkie Schody",211.,3.65,-18.,.28,.19],
 ["Bima Starej Synagogi",319.,4.96,-167.,-.68,.18],
 ["Wekslarska",346.,5.55,-84.,1.88,.085],
 ["Zakątna",330.,5.34,-50.,-1.28,.07],
 ["Rybna",275.,5.51,-205.,.19,.12],
 ["Kręta",354.,4.79,-116.,2.43,.11],
 ["Wałowa - wejście na plac Rybny",281.031,5.2,-240.384,2.961,.11],
 ["Mościckiego – Sowińskiego",-217.,-6.1,51.60,1.211,.12],
 ["Mościckiego – przystanek Pułaskiego",-898.72,-14.,88.04,-1.482,.027],
 ["Mościckiego – Hodowlana",-1877.36,-15.7,-257.14,-1.052,.072]]
const PARK=[
 [-32.,-.80,15.46,-1.071,0],
 [-115.,-3.35,61.77,2.08,1],
 [-419.98,-10.935,259.60,-.941,2],
 [-544.18,-12.06,244.89,-3.1234,3],
 [-641.,-12.77,427.26,-.96159,4],
 [142.25,-1.09,43.82,-2.164,5],
 [244.162,-4.842,44.378,-1.223,6],
 [330.,-2.19,12.98,-1.20854,7],[-547.00,-12.09,244.95,-3.115,1],[-532.91,-11.94,244.69,-3.127,2],
 [-226.6,-6.5,46.15,-1.929,4],
 [-908.4,-14.,84.72,-1.602,0],
 [-1891.15,-15.8,-256.55,-.183,5],
 [-212.952,-6.801,13.45,1.175,1],
 [-212.204,-6.692,16.65,1.134,4],
 [-209.815,-6.328,26.87,1.14,1],
 [-208.267,-6.121,32.18,1.09,0]]
var a
var ui
var ride
var places
var buttons=[]
var chosen=0
var info
var active_menu
var preview
var busy=false
var ext
var original_location
var mos_axis=PackedVector2Array()

func near_moscickiego(p):
 if p.x> -157. or p.z>103. or p.z< -278.:return false
 var q=Vector2(p.x,p.z)
 for i in range(1,mos_axis.size()):
  if q.x>mos_axis[i-1].x+12.:break
  if q.x<mos_axis[i].x-12.:continue
  if q.distance_squared_to(Geometry2D.get_closest_point_to_segment(q,mos_axis[i-1],mos_axis[i]))<144.:return true
 return false

func run(env):
 a=env
 var roads=JSON.parse_string(FileAccess.get_file_as_string("res://v660/moscickiego/roads.json"))
 for pair in roads.axis:mos_axis.append(Vector2(pair[0],pair[1]))
 # Include the western approach that is part of the junction in the
 # street label. The pedestrian route ends at the intersection itself.
 for link in roads.links:
  if link[0]=="833077265":
   mos_axis.append(Vector2(link[3][0][0],link[3][0][1]))
 process_mode=PROCESS_MODE_ALWAYS
 var world=a.city.get_parent()
 var loader=get_node_or_null("/root/WinterLoading")
 ui=world.get_node("Interface")
 ui.hint.text="WASD  Ruch     Shift  Bieg     Spacja  Skok     V  Widok     B  Deska     E  Auto     F1  Pomoc"
 ui.overlay.color=Color("061a2433")
 original_location=ui.location
 if ResourceLoader.exists("res://v660/district.gd"):
  var script="res://v660/district.gd"
  if loader:
   await loader.stage(34,"Materiały zimowe")
   if ResourceLoader.load_threaded_request(script,"Script")==OK:
    while ResourceLoader.load_threaded_get_status(script)==ResourceLoader.THREAD_LOAD_IN_PROGRESS:
     await get_tree().process_frame
    ext=ResourceLoader.load_threaded_get(script).new()
  if not ext:ext=load(script).new()
  world.add_child(ext)
  await ext.setup(a,loader)
  # Rebuilt district meshes can have fewer surfaces than at registration.
  # F6 must never reapply a photo/seasonal override to a retired slot.
  for records in [a.photo.records,a.snow_surfaces,a.road_surfaces,a.leaf_surfaces]:
   for i in range(records.size()-1,-1,-1):
    var row=records[i]
    if not is_instance_valid(row[0]) or not row[0].mesh or row[1]>=row[0].mesh.get_surface_count():
     print("C105 retired slot ",row[1]," ",row[0])
     records.remove_at(i)
 if loader:await loader.stage(93,"Samochody i deskorolka")
 ride=preload("res://v660/mobility.gd").new()
 ride.name="Mobility"
 world.add_child(ride)
 var park=PARK.duplicate(true)
 for p in park:
  var h=a.city.floor_at(Vector3(p[0],p[1],p[2]),p[1],6.)
  if is_finite(h):p[1]=h
 ride.setup(a,park)
 if ext:preload("res://v660/moscickiego/life.gd").new().setup(ext,self)
 var parish=preload("res://v660/misjonarzy/portal.gd").new()
 parish.name="Parish"
 world.add_child(parish)
 parish.setup(self)
 if loader:await loader.stage(96,"Przygotowanie menu")
 a.diagnostics=preload("res://v660/diagnostics.gd").new()
 add_child(a.diagnostics)
 a.diagnostics.setup(self)
 await get_tree().process_frame
 if loader:await loader.finish()
 if "--qa-startup" in OS.get_cmdline_user_args():
  var startup=load("res://v660/startup_test.gd").new()
  add_child(startup)
  startup.call_deferred("run",self)
 elif "--diag-test" in OS.get_cmdline_user_args() or "--diag-bench" in OS.get_cmdline_user_args():
  var test=load("res://v660/diag_test.gd").new()
  add_child(test)
  test.call_deferred("run",self)
 elif "--qa660" in OS.get_cmdline_user_args():
  var qa=load("res://v660/verify.gd").new()
  add_child(qa)
  qa.call_deferred("run",self)
 elif "--weather-test" in OS.get_cmdline_user_args():
  var weather_test=load("res://v660/weather_test.gd").new()
  add_child(weather_test)
  weather_test.call_deferred("run",self)
 elif "--light-test" in OS.get_cmdline_user_args():
  var test=load("res://v660/light_test.gd").new()
  add_child(test)
  test.call_deferred("run",self)
# Shared with the walk probe. The last station is also node zero of P6.
const WALOWA_EAST=[[281.031, -240.384], [297.943, -237.776], [311.859, -233.888], [325.794, -228.2], [339.711, -221.321], [350.117, -215.217], [350.691, -214.932], [362.912, -208.787], [373.653, -203.036], [384.721, -196.315], [395.331, -188.76], [401.909, -182.242], [403.726, -180.445], [409.892, -168.136], [417.57, -132.845], [419.39, -124.501]]
static func on_walowa(p:Vector2):
 if p.x<281. or p.x>425. or p.y< -247. or p.y> -119.:return false
 for j in range(1,WALOWA_EAST.size()):
  var a=WALOWA_EAST[j-1]
  var b=WALOWA_EAST[j]
  if p.x<a[0]-5.5 or p.x>b[0]+5.5:continue
  var nearest=Geometry2D.get_closest_point_to_segment(p,Vector2(a[0],a[1]),Vector2(b[0],b[1]))
  if p.distance_squared_to(nearest)<=5.5*5.5:return true
 return false

func _process(_dt):
 if not ui or not is_instance_valid(ride) or not a.diagnostics:return
 if ui.overlay.visible and not ui.start_menu_open:a.climate.sync_panel(self)
 if ui.start_menu_open and ui.overlay.visible:
  if not is_instance_valid(active_menu) or active_menu.get_parent()!=ui.panel:
   menu()
 elif ui.overlay.visible and not ui.settings_open:
  if not ui.panel.has_node("RideHelp"):
   var l=ui.label("F1   Sterowanie     •     B   Deska     •     E   Auto",14,Color("d9b882"))
   l.name="RideHelp"
   ui.panel.add_child(l)
   ui.panel.move_child(l,1)
 elif ride.active:
  ui.plaque.visible=ride.mode==0
  if ride.mode==0:
   var p=a.walker.global_position
   if p.x>110 and p.x<200 and p.z< -104 and p.z> -177:ui.location.text="Plac Katedralny"
   elif p.x>57 and p.x<187 and p.z> -7 and absf(p.z-.436*p.x+23.5)<9.:ui.location.text="Ulica Targowa"
   elif p.x>130 and p.z>86 and p.x<223:ui.location.text="Targowisko Burek"
   elif near_moscickiego(p):ui.location.text="Mościckiego / Hodowlana" if p.x< -1840 else "Ulica Mościckiego"
   elif p.x< -515 and p.x> -575 and p.z<275:ui.location.text="Dom Handlowy Świt"
   elif p.distance_to(Vector3(281.,5.,-240.))<8.:ui.location.text="Wałowa / Rybna"
   elif on_walowa(Vector2(p.x,p.z)):
    ui.location.text="Wałowa / Lwowska" if Vector2(p.x,p.z).distance_to(Vector2(419.39,-124.501))<=5.5 else "Ulica Wałowa"
   elif p.z< -208 and p.x>175 and p.x<360:ui.location.text="Wałowa - Basteja" if p.x<235 else "Ulica Wałowa"
   elif p.x>270 and p.z< -119:ui.location.text="Ulica Żydowska"
   elif p.x>285 and p.z< -32:ui.location.text="Ulica Zakątna"
   elif p.x>185 and p.z> -30:ui.location.text="Ulica Bernardyńska"
func panel_style(c:String):
 var bg=StyleBoxFlat.new()
 bg.bg_color=Color(c)
 bg.set_corner_radius_all(5)
 bg.set_content_margin_all(10)
 return bg
func option(t:String,cb:Callable):
 var b=Button.new()
 b.text=t
 b.custom_minimum_size.y=42
 b.add_theme_font_size_override("font_size",16)
 b.add_theme_stylebox_override("normal",panel_style("274549"))
 b.add_theme_stylebox_override("hover",panel_style("446267"))
 b.add_theme_stylebox_override("pressed",panel_style("b3915b"))
 b.pressed.connect(cb)
 return b
# Keep the stable C105 numerical IDs used by the game and QA scripts.
# Only the presentation order is grouped by neighbourhood.
class LocationPicker:
 extends VBoxContainer
 signal item_selected(index)
 const GROUPS=[
  ["Plac Sobieskiego i Krakowska",[0,2,3,7,1]],
  ["Rynek i katedra",[4,5,6,9]],
  ["Wałowa i Basteja",[24,16,13,15,14,17]],
  ["Dawna dzielnica żydowska",[11,19,22,23,20,21]],
  ["Wielkie Schody i Burek",[18,12,10,8]],
  ["Mościckiego",[25,26,27]]]
 var area=OptionButton.new()
 var street=OptionButton.new()
 var selected=0
 var locations
 func setup(rows,style):
  locations=rows
  for box in [area,street]:
   box.custom_minimum_size.y=44
   box.add_theme_font_size_override("font_size",17)
   box.add_theme_stylebox_override("normal",style)
   add_child(box)
  for group in GROUPS:area.add_item(group[0])
  area.item_selected.connect(change_area)
  street.item_selected.connect(change_street)
  select(0)
 func change_area(index):
  select(GROUPS[index][1][0])
  item_selected.emit(selected)
 func change_street(index):
  selected=street.get_item_id(index)
  item_selected.emit(selected)
 func select(index):
  for i in GROUPS.size():
   if index not in GROUPS[i][1]:continue
   selected=index
   area.select(i)
   street.clear()
   for id in GROUPS[i][1]:street.add_item(locations[id][0],id)
   street.select(street.get_item_index(index))
   return

func shortcut(id):
 places.select(id)
 show_preview(id)

func menu():
 for n in ui.panel.get_children():
  ui.panel.remove_child(n)
  n.queue_free()
 ui.panel.add_theme_constant_override("separation",8)
 active_menu=ui.label("T A R N Ó W    /    Z I M A                         %s"%ProjectSettings.get_setting("application/config/checkpoint","W660C108"),13,Color("deb987"))
 ui.panel.add_child(active_menu)
 var title=ui.label("Tarnów Walk",40)
 title.add_theme_font_override("font",ui.title_font)
 ui.panel.add_child(title)
 ui.panel.add_child(HSeparator.new())
 ui.panel.add_child(ui.label("MIEJSCE STARTU",13,Color("deb987")))
 places=LocationPicker.new()
 places.setup(PLACES,panel_style("29494c"))
 places.item_selected.connect(show_preview)
 ui.panel.add_child(places)
 var quick=HBoxContainer.new()
 ui.panel.add_child(quick)
 for id in [4,24]:
  var jump=option("Rynek" if id==4 else "Wałowa / plac Rybny",shortcut.bind(id))
  jump.name="Quick"+str(id)
  jump.custom_minimum_size.y=34
  jump.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  jump.size_flags_stretch_ratio=1. if id==4 else 2.
  quick.add_child(jump)
 var captions=HBoxContainer.new()
 ui.panel.add_child(captions)
 for caption in ["PORA DNIA","POGODA"]:
  var heading=ui.label(caption,13,Color("deb987"))
  heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  captions.add_child(heading)
 var daylight=HBoxContainer.new()
 ui.panel.add_child(daylight)
 for key in ["time","weather"]:a.climate.picker(daylight,key,self)
 ui.panel.add_child(ui.label("SPOSÓB PORUSZANIA SIĘ",13,Color("deb987")))
 var row=HBoxContainer.new()
 ui.panel.add_child(row)
 buttons.clear()
 for i in 3:
  var b=option(["Pieszo","Samochód","Deskorolka"][i],choose.bind(i))
  b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  buttons.append(b)
  row.add_child(b)
 info=ui.label("",15)
 info.custom_minimum_size.y=78
 ui.panel.add_child(info)
 choose(chosen)
 var go=option("Rozpocznij",launch)
 go.add_theme_stylebox_override("normal",panel_style("e9c38b"))
 go.add_theme_color_override("font_color",Color("153336"))
 go.add_theme_color_override("font_focus_color",Color("153336"))
 go.add_theme_font_size_override("font_size",19)
 ui.panel.add_child(go)
 go.grab_focus()
 var space=Control.new()
 space.size_flags_vertical=Control.SIZE_EXPAND_FILL
 ui.panel.add_child(space)
 ui.panel.add_child(ui.label("G   Złota godzina     •     F1   Pomoc     •     Esc   Menu",14))
 ui.panel.add_child(ui.label("GUGiK  CC BY 4.0     •     © OpenStreetMap  ODbL",12,Color("9fbcb7")))
 if is_instance_valid(preview):preview.stop()
 preview=preload("res://v660/promenade_menu.gd").new()
 add_child(preview)
 preview.setup(self)
func show_preview(index):
 if is_instance_valid(preview):preview.select(index)
func choose(i):
 chosen=i
 for j in 3:
  buttons[j].add_theme_stylebox_override("normal",panel_style("e4c698" if i==j else "29494c"))
  buttons[j].add_theme_color_override("font_color",Color("102729" if i==j else "e5eee7"))
 info.text=["WASD   Spacer      Shift   Bieg\nSpacja   Skok      V   Kamera\nE   Wsiądź do auta      B   Wyciągnij deskę","WASD   Jazda i cofanie      Spacja   Ręczny\nC   Kamera      L   Światła      E   Wysiądź\nStart przy najbliższym dostępnym aucie.","W   Odepchnij się      S   Hamuj\nA / D   Skręcaj      Spacja   Ollie\nC   Kamera      B   Schowaj deskę"][i]
func launch():
 await begin(places.selected,chosen)
func begin(index:int,how:int):
 if busy:return
 busy=true
 var fade=null
 if is_instance_valid(preview):
  if not OS.has_environment("TW660_ISOLATED") and DisplayServer.get_name()!="headless" and OS.get_cmdline_user_args().is_empty():
   fade=CanvasLayer.new()
   fade.layer=95
   add_child(fade)
   var shade=ColorRect.new()
   shade.color=Color("071f29")
   fade.add_child(shade)
   shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
   shade.modulate.a=0.
   await create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).tween_property(shade,"modulate:a",1.,.12).finished
  preview.stop()
  preview=null
 ride.start(0)
 ui.choose_start(index==1)
 if OS.has_environment("TW660_ISOLATED"):Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 var player=a.walker
 await get_tree().physics_frame
 if index>1:
  var p=PLACES[index]
  var pos=Vector3(p[1],p[2],p[3])
  var h=a.city.floor_at(pos,pos.y,9.)
  if is_finite(h):
   pos.y=h+.06
   player.restart_at(pos,p[4],p[5])
   player.reset_physics_interpolation()
  else:push_error("Missing ground "+p[0])
 for i in 4:await get_tree().physics_frame
 ride.start(how)
 if fade:
  var tween=create_tween()
  tween.tween_property(fade.get_child(0),"modulate:a",0.,.21)
  tween.tween_callback(fade.queue_free)
 print("TW_BOOT control_ms=",Time.get_ticks_msec()," index=",index," mode=",ride.mode)
 busy=false
var help_layer
var was_paused
var mouse
func _input(e):
 if not a or not a.diagnostics:return
 if not (e is InputEventKey and e.pressed and not e.echo):return
 if e.keycode==KEY_G and not is_instance_valid(help_layer) and not ui.settings_open:
  a.toggle_gold()
  get_viewport().set_input_as_handled()
  return
 if e.keycode==KEY_F1 or (e.keycode==KEY_ESCAPE and is_instance_valid(help_layer)):
  get_viewport().set_input_as_handled()
  if is_instance_valid(help_layer):
   help_layer.queue_free()
   help_layer=null
   get_tree().paused=was_paused
   Input.mouse_mode=mouse
   return
  was_paused=get_tree().paused
  mouse=Input.mouse_mode
  get_tree().paused=true
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
  help_layer=CanvasLayer.new()
  help_layer.layer=100
  add_child(help_layer)
  var center=CenterContainer.new()
  help_layer.add_child(center)
  center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  var panel=PanelContainer.new()
  var s=panel_style("132e34fa")
  s.set_content_margin_all(36)
  panel.add_theme_stylebox_override("panel",s)
  center.add_child(panel)
  panel.add_child(ui.label("TARNÓW WALK     /     STEROWANIE\n\nPieszo      WASD ruch     Shift bieg     Spacja skok     V kamera\n\nAuto         E wsiądź lub wysiądź     W gaz     S hamulec i cofanie\n                  A / D skręt     Spacja ręczny     C kamera     L światła     R odzyskaj auto\n\nDeska       B wyciągnij lub schowaj     W odpychanie     S hamowanie\n                  A / D skręt     S + A / D obrót     Spacja ollie     C kamera\n\nWidok       Mysz     G złota godzina     F5 zmierzch     F6 profil     F8 stabilizacja\n                  F7 nagranie     F9 zgłoś widok     F12 zdjęcie     Esc menu\n\nDiagnostyka   F2 panel     F3 dalej     Shift+F3 wstecz     F4 A/B\n                     Shift+F4 oryginał     1-5 ocena z panelem     F10 detale\n\nF1 lub Esc     Zamknij pomoc",18))
