extends Node

# One live camera for all starts. Change only orientation and field of view
# while visible, so the lens never travels through a wall between streets.
var hub
var camera
var original
var veil
var transition
var yaw=0.
var pitch=0.
var duration=0.
var shown=-1
var moved_at=0
var city_process
var player_process
var district_process
var disabled=false

# The first two starts are owned by the original Interface. Coordinates
# correspond to measured foot positions, not approximate street centres.
const LEGACY=[
 ["Plac Jana III Sobieskiego",31.,1.286,-28.6,2.71,.11],
 ["Kościół Misjonarzy",-601.12,-12.462,377.11,.63,.21]]

func setup(owner_hub):
 hub=owner_hub
 process_mode=PROCESS_MODE_ALWAYS
 original=get_viewport().get_camera_3d()
 camera=Camera3D.new()
 camera.name="LocationPreview"
 camera.near=.075
 camera.far=1600.
 camera.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
 add_child(camera)
 camera.make_current()
 var a=hub.a
 city_process=a.city.process_mode
 player_process=a.walker.process_mode
 district_process=hub.ext.process_mode
 # Retain the game's own paused state and preserve the original input
 # contract. Only city simulation and environmental effects opt in.
 a.walker.process_mode=PROCESS_MODE_DISABLED
 a.city.process_mode=PROCESS_MODE_ALWAYS
 hub.ext.process_mode=PROCESS_MODE_ALWAYS
 veil=ColorRect.new()
 veil.color=Color("071f29")
 veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
 hub.ui.overlay.add_child(veil)
 hub.ui.overlay.move_child(veil,0)
 veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 veil.modulate.a=0.
 place(hub.places.selected)

func place(index):
 var p=LEGACY[index] if index<2 else hub.PLACES[index]
 var pos=Vector3(p[1],p[2],p[3])
 var ground=hub.a.city.floor_at(pos,pos.y,9.)
 if is_finite(ground):pos.y=ground
 camera.global_position=pos+Vector3.UP*1.72
 duration=0.
 yaw=p[4]
 pitch=p[5]
 # Compose for the visible portion right of the menu. Leave player poses intact.
 if index==4:pitch=.37
 elif index==19:
  yaw+=.37
  pitch=.26
 camera.rotation=Vector3(pitch,yaw,0.)
 camera.fov=73.
 camera.reset_physics_interpolation()
 shown=index
 print("TW_PREVIEW ",index," ",p[0]," delay_ms=",Time.get_ticks_msec()-moved_at if moved_at else 0)

func select(index):
 if disabled:return
 moved_at=Time.get_ticks_msec()
 if transition:transition.kill()
 transition=create_tween()
 transition.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
 transition.set_trans(Tween.TRANS_SINE)
 transition.tween_property(veil,"modulate:a",1.,.15)
 transition.tween_callback(place.bind(index))
 transition.tween_property(veil,"modulate:a",0.,.26)

func _process(dt):
 if disabled or not camera:return
 if not hub.ui.start_menu_open or not hub.ui.overlay.visible:
  stop()
  return
 duration+=minf(dt,.1)
 camera.rotation.y=yaw+.054*sin(duration*.27)
 camera.rotation.x=pitch+.009*sin(duration*.19)
 camera.fov=72.+cos(duration*.23)

func stop():
 if disabled:return
 disabled=true
 if transition:transition.kill()
 original.make_current()
 hub.a.city.process_mode=city_process
 hub.a.walker.process_mode=player_process
 hub.ext.process_mode=district_process
 veil.queue_free()
 queue_free()
