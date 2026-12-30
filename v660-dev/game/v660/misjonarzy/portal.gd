extends CanvasLayer
var hub
var hint
var view
var cam
var nave
var previous_mouse
const DOOR=Vector2(-610,365.5)

func setup(controller):
 hub=controller
 var exterior=preload("res://v660/misjonarzy/exterior.gd").new()
 get_parent().add_child(exterior)
 exterior.build()
 process_mode=PROCESS_MODE_ALWAYS
 layer=105
 hint=Label.new()
 hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
 hint.position=Vector2(-198,-78)
 hint.add_theme_font_size_override("font_size",19)
 hint.add_theme_constant_override("outline_size",7)
 hint.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(hint)
 hint.hide()

func at_door():
 if get_tree().paused or hub.busy or not hub.ride.active or hub.ride.mode!=0:return false
 var pos=hub.a.walker.global_position
 return Vector2(pos.x,pos.z).distance_to(DOOR)<5.4 and abs(pos.y+12.5)<3

func enter():
 previous_mouse=Input.mouse_mode
 get_tree().paused=true
 view=SubViewportContainer.new()
 add_child(view)
 view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 view.stretch=true
 view.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var vp=SubViewport.new()
 vp.own_world_3d=true
 vp.msaa_3d=Viewport.MSAA_2X
 view.add_child(vp)
 nave=preload("res://v660/misjonarzy/nave.gd").new()
 vp.add_child(nave)
 cam=Camera3D.new()
 nave.add_child(cam)
 cam.position=Vector3(0,1.66,15.7)
 cam.rotation.x=.12
 cam.fov=71
 cam.near=.04
 var env=Environment.new()
 env.background_mode=Environment.BG_COLOR
 env.background_color=Color("2d2431")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("e5ebff")
 env.ambient_light_energy=.156
 env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
 env.ssao_enabled=true
 env.ssao_radius=1.23
 env.ssao_light_affect=.66
 env.ssao_detail=1.78
 env.ssao_intensity=4.2
 env.glow_enabled=true
 env.glow_intensity=.45
 cam.environment=env
 nave.furnish()
 move_child(hint,-1)
 if hub and not "--qa660" in OS.get_cmdline_user_args():Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func leave():
 view.queue_free()
 view=null
 cam=null
 nave=null
 get_tree().paused=false
 Input.mouse_mode=previous_mouse

func _input(e):
 if not view:
  if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F and at_door():
   get_viewport().set_input_as_handled()
   enter()
  return
 if e is InputEventMouseMotion:
  cam.rotation.y-=e.relative.x*.002
  cam.rotation.x=clamp(cam.rotation.x-e.relative.y*.002,-1.45,1.5)
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_ESCAPE or (e.keycode==KEY_F and cam.position.z>14 and abs(cam.position.x)<2.5):
   leave()
 get_viewport().set_input_as_handled()

func _process(dt):
 if not hub:return
 if not view:
  hint.visible=at_door()
  hint.text="F   Wejdź do kościoła Świętej Rodziny"
  return
 hint.visible=cam.position.z>14 and abs(cam.position.x)<2.5
 hint.text="WASD   Spacer     F / Esc   Wyjdź"
 var direction=Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
 var delta=direction.normalized().rotated(Vector3.UP,cam.rotation.y)*min(dt,.06)*2.65
 var p=cam.position
 if nave.clear_at(p+Vector3.RIGHT*delta.x):p.x+=delta.x
 if nave.clear_at(p+Vector3.BACK*delta.z):p.z+=delta.z
 p.y=nave.eye_height(p)
 cam.position=p
