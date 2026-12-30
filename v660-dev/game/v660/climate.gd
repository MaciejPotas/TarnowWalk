extends RefCounted

# Keep the four CityLife weather indices and five native clock indices
# valid for every consumer (including the road moisture table).
const FILE="user://tw_climate.cfg"
const TIMES=["Rano","Dzień","Wieczór","Noc","Cykl dobowy","Złota godzina"]
const WEATHER=["Bezchmurnie","Pochmurno","Lekki śnieg","Gęsty śnieg","Mgła","Zawieja"]
const GOLD=5
const FOG=4
const WIND=5
var effect=0
var sunset:ShaderMaterial
var original_fog=-1.
var applied_wind=false
var connected_panel
var time_box
var weather_box
var season_box

func read(a):
 var config=ConfigFile.new()
 if config.load(FILE)!=OK:return
 var v=a.city.settings.values
 var t=int(config.get_value("sky","time",GOLD))
 var w=int(config.get_value("sky","weather",2))
 if t<0 or t>=TIMES.size() or w<0 or w>=WEATHER.size():return
 a.golden=t==GOLD
 v.time=2 if a.golden else t
 v.weather=[0,1,2,3,1,3][w]
 effect=w if w>=FOG else 0
 v.season=clampi(int(config.get_value("sky","season",2)),0,2)

func time_id(a):
 return GOLD if a.golden and a.city.settings.values.time==2 and not a.quick_dusk else (2 if a.quick_dusk else int(a.city.settings.values.time))

func weather_id(a):
 return 2 if a.quick_dusk else (effect if effect else int(a.city.settings.values.weather))

func save(a):
 var config=ConfigFile.new()
 config.set_value("sky","time",time_id(a))
 config.set_value("sky","weather",weather_id(a))
 config.set_value("sky","season",a.city.settings.values.season)
 if config.save(FILE)!=OK:push_warning("Cannot save weather preference")

func choose(index,key,a):
 var v=a.city.settings.values
 a.quick_dusk=false
 if key=="time":
  a.golden=index==GOLD
  v.time=2 if a.golden else index
 else:
  effect=index if index>=FOG else 0
  v.weather=[0,1,2,3,1,3][index]
  if index==WIND:
   v.season=2
   if is_instance_valid(season_box):season_box.select(2)
 a.city.apply(true)
 a.update_light(0.,v,a.get_viewport().get_camera_3d(),true)
 save(a)
 reflect_choices(a)

func reflect_choices(a):
 if is_instance_valid(time_box):time_box.select(time_id(a))
 if is_instance_valid(weather_box):weather_box.select(weather_id(a))

func picker(root,key,hub,source=null):
 var box=OptionButton.new()
 box.name="SkyTime" if key=="time" else "SkyWeather"
 var choices=TIMES if key=="time" else WEATHER
 for i in choices.size():
  var title=source.get_item_text(i) if source and i<source.item_count else choices[i]
  box.add_item(title,i)
 box.custom_minimum_size.y=34
 box.add_theme_font_size_override("font_size",16)
 if source:
  source.hide()
  box.theme=source.theme
 else:
  box.add_theme_stylebox_override("normal",hub.panel_style("29494c"))
  box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 if key=="time":time_box=box
 else:weather_box=box
 root.add_child(box)
 box.item_selected.connect(choose.bind(key,hub.a))
 box.tooltip_text="Pora dnia" if key=="time" else "Pogoda"
 reflect_choices(hub.a)

func season_changed(_index,a):
 var v=a.city.settings.values
 if v.season!=2 and effect==WIND:effect=0
 a.quick_dusk=false
 a.city.apply(true)
 save(a)
 reflect_choices(a)
 connected_panel=null

func sync_panel(hub):
 var panel=hub.ui.panel
 if not panel.get_child_count() or connected_panel==panel.get_child(0):return
 connected_panel=panel.get_child(0)
 for n in panel.get_children():
  if n is Button and n.text=="Settings":n.text="Ustawienia"
  if n is Label and " · " in n.text and time_id(hub.a)==GOLD and n.text.ends_with("Wieczór"):
   n.text=n.text.replace("Wieczór","Złota godzina")
 if not hub.ui.settings_open:return
 for old in panel.find_children("*","OptionButton",true,false):
  if old.name in ["SkyTime","SkyWeather"]:continue
  var row=old.get_parent()
  if not row.get_child(0) is Label:continue
  var label=row.get_child(0).text
  if label=="Pora roku":
   season_box=old
   var cb=season_changed.bind(hub.a)
   if not old.item_selected.is_connected(cb):old.item_selected.connect(cb,CONNECT_DEFERRED)
  if label not in ["Pora dnia","Pogoda"]:continue
  if row.has_node("SkyTime") or row.has_node("SkyWeather"):continue
  picker(row,"time" if label=="Pora dnia" else "weather",hub,old)

func wind(a,v):
 var on=effect==WIND and not a.quick_dusk and v.season==2
 if applied_wind==on:return
 applied_wind=on
 var p=a.flakes.process_material
 p.direction=Vector3(.92,-1.,-.24) if on else Vector3(.14,-1.,.06)
 p.spread=25. if on else 13.
 p.initial_velocity_max=5.1 if on else 2.9
 p.initial_velocity_min=3.7 if on else 1.9
 p.gravity=Vector3(.95,-.84,-.23) if on else Vector3(.12,-.58,.05)
 p.emission_box_extents=Vector3(17.,.4,15.) if on else Vector3(12.,.4,12.)
 a.flakes.restart()

func sky_profile(a,v,amber):
 if original_fog<0.:original_fog=a.env.fog_sky_affect
 var e=0 if a.quick_dusk else effect
 if amber:
  if not sunset:
   sunset=ShaderMaterial.new()
   sunset.shader=preload("res://v660/afterglow.gdshader")
  if a.env.sky.sky_material!=sunset:a.env.sky.sky_material=sunset
  var clouds=[.0,.62,.18,.81][int(v.weather)]
  if sunset.get_shader_parameter("cloudiness")!=clouds:sunset.set_shader_parameter("cloudiness",clouds)
  var axis=a.sun.global_basis.z.normalized()
  if sunset.get_shader_parameter("sun_axis")!=axis:sunset.set_shader_parameter("sun_axis",axis)
 elif sunset and a.env.sky.sky_material==sunset:
  a.env.sky.sky_material=a.sky
 a.env.fog_sky_affect=.055 if amber else original_fog
 if e in [FOG,WIND]:
  var gale=e==WIND
  a.env.fog_enabled=true
  a.env.fog_density=.011 if gale else .018
  a.env.fog_sky_affect=.87 if gale else .96
  var mist=Color("abb9cb" if gale else "d4d0c8").lerp(Color("445069"),a.dark)
  a.env.fog_light_color=mist.lerp(Color("f9b887"),.31 if amber else 0.)
  a.sun.light_energy=minf(a.sun.light_energy,.44 if gale else .31)

