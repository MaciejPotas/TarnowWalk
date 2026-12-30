extends Node
const PLACES=[
 ["Plac Jana III Sobieskiego"],["Kościół Misjonarzy"],
 ["Tramwaj",18.1546,1.02,-23.437,-2.54,.12],
 ["Krakowska",-72.0,-2.03,35.8,-1.06,.025],
 ["Rynek",206.,7.,-87.,-1.42,.12],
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
 ["Wałowa - zakręt",245.44,6.,-244.108,-1.63,.06]]
const PARK=[
 [-32.,-.80,15.46,-1.071,0],
 [-115.,-3.35,61.77,2.08,1],
 [-419.98,-10.935,259.60,-.941,2],
 [-544.18,-12.06,244.89,-3.1234,3],
 [-641.,-12.77,427.26,-.96159,4],
 [142.25,-1.09,43.82,-2.164,5],
 [244.162,-4.842,44.378,-1.223,6],
 [330.,-2.19,12.98,-1.20854,7],[-547.00,-12.09,244.95,-3.115,1],[-532.91,-11.94,244.69,-3.127,2]]
var a
var ui
var ride
var places
var buttons=[]
var chosen=0
var info
var active_menu
var busy=false
var ext
var original_location
func run(env):
 a=env
 process_mode=PROCESS_MODE_ALWAYS
 var world=a.city.get_parent()
 ui=world.get_node("Interface")
 ui.hint.text="WASD  Ruch     Shift  Bieg     Spacja  Skok     V  Widok     B  Deska     E  Auto     F1  Pomoc"
 ui.overlay.color=Color("061a2433")
 original_location=ui.location
 if ResourceLoader.exists("res://v660/district.gd"):
  ext=load("res://v660/district.gd").new()
  world.add_child(ext)
  ext.setup(a)
  # Rebuilt district meshes can have fewer surfaces than at registration.
  # F6 must never reapply a photo/seasonal override to a retired slot.
  for records in [a.photo.records,a.snow_surfaces,a.road_surfaces,a.leaf_surfaces]:
   for i in range(records.size()-1,-1,-1):
    var row=records[i]
    if not is_instance_valid(row[0]) or not row[0].mesh or row[1]>=row[0].mesh.get_surface_count():
     print("C105 retired slot ",row[1]," ",row[0])
     records.remove_at(i)
 ride=preload("res://v660/mobility.gd").new()
 ride.name="Mobility"
 world.add_child(ride)
 var park=PARK.duplicate(true)
 for p in park:
  var h=a.city.floor_at(Vector3(p[0],p[1],p[2]),p[1],6.)
  if is_finite(h):p[1]=h
 ride.setup(a,park)
 a.diagnostics=preload("res://v660/diagnostics.gd").new()
 add_child(a.diagnostics)
 a.diagnostics.setup(self)
 await get_tree().process_frame
 if "--diag-test" in OS.get_cmdline_user_args() or "--diag-bench" in OS.get_cmdline_user_args():
  var test=load("res://v660/diag_test.gd").new()
  add_child(test)
  test.call_deferred("run",self)
 elif "--qa660" in OS.get_cmdline_user_args():
  var qa=load("res://v660/verify.gd").new()
  add_child(qa)
  qa.call_deferred("run",self)
func _process(_dt):
 if not ui or not is_instance_valid(ride):return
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
   elif p.x< -515 and p.x> -575 and p.z<275:ui.location.text="Dom Handlowy Świt"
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
func menu():
 for n in ui.panel.get_children():
  ui.panel.remove_child(n)
  n.queue_free()
 ui.panel.add_theme_constant_override("separation",13)
 active_menu=ui.label("T A R N Ó W    /    Z I M A                         C105  DIAG",13,Color("deb987"))
 ui.panel.add_child(active_menu)
 var title=ui.label("Tarnów Walk",40)
 title.add_theme_font_override("font",ui.title_font)
 ui.panel.add_child(title)
 ui.panel.add_child(HSeparator.new())
 ui.panel.add_child(ui.label("MIEJSCE STARTU",13,Color("deb987")))
 places=OptionButton.new()
 places.custom_minimum_size.y=47
 places.add_theme_font_size_override("font_size",18)
 places.add_theme_stylebox_override("normal",panel_style("29494c"))
 for p in PLACES:places.add_item(p[0])
 ui.panel.add_child(places)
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
 info.custom_minimum_size.y=99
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
 ui.panel.add_child(ui.label("F1   Pomoc     •     Esc   Menu     •     F12   Zdjęcie",14))
 ui.panel.add_child(ui.label("GUGiK  CC BY 4.0     •     © OpenStreetMap  ODbL",12,Color("9fbcb7")))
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
 ride.start(0)
 ui.choose_start(index==1)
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
 busy=false
var help_layer
var was_paused
var mouse
func _input(e):
 if not (e is InputEventKey and e.pressed and not e.echo):return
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
  panel.add_child(ui.label("TARNÓW WALK     /     STEROWANIE\n\nPieszo      WASD ruch     Shift bieg     Spacja skok     V kamera\n\nAuto         E wsiądź lub wysiądź     W gaz     S hamulec i cofanie\n                  A / D skręt     Spacja ręczny     C kamera     L światła     R odzyskaj auto\n\nDeska       B wyciągnij lub schowaj     W odpychanie     S hamowanie\n                  A / D skręt     S + A / D obrót     Spacja ollie     C kamera\n\nWidok       Mysz rozglądanie     F5 zmierzch     F6 profil     F8 stabilizacja\n                  F7 nagranie     F9 zgłoś widok     F12 zdjęcie     Esc menu\n\nDiagnostyka   F2 panel     F3 dalej     Shift+F3 wstecz     F4 A/B\n                     Shift+F4 oryginał     1-5 ocena z panelem     F10 detale\n\nF1 lub Esc     Zamknij pomoc",18))
