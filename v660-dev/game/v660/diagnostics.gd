extends CanvasLayer
# Snapshot only properties actually edited. Daylight, pose, input and simulation
# remain owned by the game. A new experiment first rolls back the old one.
const BUILD="W660C105-DIAGNOSTICS"
const NAMES=["ORIGINAL","ALL AA OFF","TAA","FXAA","MSAA 2x","MSAA 4x","MSAA 8x",
 "MIPMAP +0.5","MIPMAP +1.0","MIPMAP +1.5","ANISOTROPIC","DEPTH PRECISION",
 "SHADOWS OFF","STABLE SHADOWS","SPECULAR OFF","NORMAL MAPS OFF","SNOW DETAIL OFF",
 "SCREEN SPACE OFF","NATIVE RESOLUTION","LOD DIAGNOSTICS","MAXIMUM STABILITY",
 "QUALITY BALANCED","MAXIMUM QUALITY","F8 STABILIZACJA"]
var hub
var a
var vp
var panel=Label.new()
var toast=Label.new()
var active=0
var selected=0
var comparing=false
var before_f8=0
var edits=[]
var notes=[]
var materials={}
var backend
var until=0
var next=0
var saving=false
var results=preload("res://v660/diag_store.gd").new()
var rollback_errors=0
var frame_ms=0.
var previous=0
var last_settings=false
var cached_counts={}
var verified=0

func setup(start):
 hub=start
 a=hub.a
 vp=get_viewport()
 backend=RenderingServer.get_current_rendering_method()
 layer=109
 process_mode=PROCESS_MODE_ALWAYS
 process_priority=900
 for label in [panel,toast]:
  label.mouse_filter=Control.MOUSE_FILTER_IGNORE
  label.position=Vector2(12,44)
  label.add_theme_stylebox_override("normal",hub.panel_style("0b2029df"))
  label.add_theme_font_size_override("font_size",15 if label==panel else 18)
  label.add_theme_color_override("font_color",Color("e5f5f6") if label==panel else Color("ffdb91"))
  add_child(label)
  label.hide()

func title():
 return "%02d  %s"%[active,NAMES[active]] if active!=23 else NAMES[23]

func flash(message):
 toast.text=message
 until=Time.get_ticks_msec()+3000
 toast.position.y=panel.position.y+panel.size.y+6 if panel.visible else 44
 toast.show()

func read(obj,key):
 return obj.get_shader_parameter(key) if obj is ShaderMaterial else obj.get(key)

func same(x,y):
 if x==null or y==null:return x==y
 return is_equal_approx(x,y) if typeof(x)==TYPE_FLOAT else x==y

func write(obj,key,value):
 if obj is ShaderMaterial:obj.set_shader_parameter(key,value)
 else:obj.set(key,value)

func change(obj,key,value):
 if not (obj is ShaderMaterial) and not key in obj:
  warn("Brak "+key)
  return
 var old=read(obj,key)
 if same(old,value):return
 edits.append([obj,key,old,value])
 write(obj,key,value)
 if not same(read(obj,key),value):warn("Odrzucono "+key)

func warn(s):
 if not s in notes:notes.append(s)

func restore():
 for i in range(edits.size()-1,-1,-1):
  var row=edits[i]
  if not is_instance_valid(row[0]):continue
  write(row[0],row[1],row[2])
  if not same(read(row[0],row[1]),row[2]):
   rollback_errors+=1
   push_error("C105 restore "+row[1])
 edits.clear()
 cached_counts.clear()
 verified=0
 a.stability=false

func scan():
 materials.clear()
 for node in a.city.get_parent().find_children("*","MeshInstance3D",true,false):
  if not node.mesh:continue
  for i in node.mesh.get_surface_count():
   var mat=node.get_active_material(i)
   while mat and not materials.has(mat):
    materials[mat]=true
    mat=mat.next_pass
 for mat in [a.coating,a.exposed]:materials[mat]=true

func material_test(id):
 scan()
 for m in materials:
  if m is BaseMaterial3D:
   if id==10 and m.albedo_texture:
    change(m,"texture_filter",BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC)
   if id==14:change(m,"metallic_specular",0.)
   if id==15 and m.normal_enabled:change(m,"normal_enabled",false)
  elif m is ShaderMaterial and m.shader:
   var shader_name=m.shader.resource_path.get_file().get_basename()
   if id==15 and shader_name in ["masonry","lime","market_lime","concrete","fieldstone"]:change(m,"diag_normal_off",true)
   if id==16 and shader_name in ["snow","snow_local","paving"]:change(m,"diag_grain_off",true)
 materials.clear()

func aa(taa,samples,screen):
 if backend=="forward_plus":change(vp,"use_taa",taa)
 if backend!="gl_compatibility":change(vp,"screen_space_aa",screen)
 change(vp,"msaa_3d",samples)

func stable_sun():
 if not a.sun.shadow_enabled:warn("Cienie słońca nieaktywne")
 change(a.sun,"directional_shadow_mode",DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS)
 change(a.sun,"directional_shadow_blend_splits",true)
 change(a.sun,"directional_shadow_max_distance",80.)
 change(a.sun,"directional_shadow_split_1",.10)
 change(a.sun,"directional_shadow_split_2",.28)
 change(a.sun,"directional_shadow_split_3",.55)

func verify():
 cached_counts.clear()
 verified=0
 for row in edits:
  if not is_instance_valid(row[0]) or not same(read(row[0],row[1]),row[3]):
   warn("Nieaktywne: "+row[1])
  else:
   verified+=1
   cached_counts[row[1]]=cached_counts.get(row[1],0)+1

func apply(id,announce=true):
 restore()
 active=id
 notes.clear()
 var lights=a.city.get_parent().find_children("*","Light3D",true,false) if id in [12,14] else []
 match id:
  1,2,3,4,5,6:
   if id==2 and backend!="forward_plus" or id==3 and backend=="gl_compatibility":
    warn("Wymaga startu Forward+")
   else:
    aa(id==2,maxi(0,id-3),1 if id==3 else 0)
  7,8,9:change(vp,"texture_mipmap_bias",(id-6)*.5)
  10:
   if "anisotropic_filtering_level" in vp:
    change(vp,"anisotropic_filtering_level",0 if vp.anisotropic_filtering_level==4 else 4)
   else:material_test(10)
  11:
   for c in a.city.get_parent().find_children("*","Camera3D",true,false):
    change(c,"near",.24)
    change(c,"far",850.)
  12:
   for light in lights:change(light,"shadow_enabled",false)
  13:stable_sun()
  14:
   for light in lights:change(light,"light_specular",0.)
   material_test(id)
  15,16:material_test(id)
  17:
   if backend!="forward_plus":warn("Wymaga startu Forward+")
   else:
    for key in ["ssao_enabled","ssil_enabled","ssr_enabled"]:change(a.env,key,false)
  18:
   change(vp,"scaling_3d_mode",0)
   change(vp,"scaling_3d_scale",1.)
  19:change(vp,"mesh_lod_threshold",0.)
  20,21,22:
   aa(backend=="forward_plus",1,1 if backend=="mobile" else 0)
   change(vp,"texture_mipmap_bias",[1.,.5,0.][id-20])
   change(vp,"scaling_3d_scale",1.)
   if id==22 and "anisotropic_filtering_level" in vp:change(vp,"anisotropic_filtering_level",4)
   if id==20:stable_sun()
  23:
   change(vp,"texture_mipmap_bias",maxf(.45,vp.texture_mipmap_bias))
   if backend=="forward_plus":
    change(vp,"use_taa",true)
    change(vp,"screen_space_aa",0)
   elif backend=="mobile":change(vp,"screen_space_aa",1)
   a.stability=true
 verify()
 if id and edits.is_empty() and notes.is_empty():warn("Bez zmian względem 00")
 if announce:
  refresh()
  flash(title()+("  /  "+notes[0] if notes else ""))

func legacy():
 if active==23:
  selected=before_f8
 else:
  before_f8=active
  selected=23
 comparing=false
 apply(selected)

func reset():
 comparing=false
 selected=0
 before_f8=0
 apply(0)

func _input(e):
 if not e is InputEventKey or not e.pressed or e.echo or get_tree().paused or not hub.ride.active:return
 if saving:return
 var k=e.keycode
 if k==KEY_F2:
  panel.visible=not panel.visible
  toast.hide()
  until=0
  refresh()
 elif k==KEY_F3:
  selected=posmod((0 if selected==23 else selected)+(-1 if e.shift_pressed else 1),23)
  comparing=false
  apply(selected)
 elif k==KEY_F4:
  if e.shift_pressed:reset()
  elif selected:
   comparing=not comparing
   apply(0 if comparing else selected)
  else:flash("00 ORIGINAL  /  Najpierw wybierz wariant F3")
 elif panel.visible and k>=KEY_1 and k<=KEY_5:
  if not saving:rate(k-KEY_1+1)
 else:return
 vp.set_input_as_handled()

func state():
 var c=vp.get_camera_3d()
 var sun=a.sun
 var cfg=a.city.settings.values
 return {"build":BUILD,"engine":Engine.get_version_info().string,
  "gpu":RenderingServer.get_video_adapter_name(),"renderer":backend,
  "driver":RenderingServer.get_current_rendering_driver_name(),"api":RenderingServer.get_video_adapter_api_version(),
  "pixels":[vp.size.x,vp.size.y],"window":str(DisplayServer.window_get_size()),
  "taa":vp.use_taa,"msaa":[0,2,4,8][vp.msaa_3d],"screen_aa":vp.screen_space_aa,
  "bias":vp.texture_mipmap_bias,"aniso_level":vp.get("anisotropic_filtering_level"),
  "scale":vp.scaling_3d_scale,"scale_mode":vp.scaling_3d_mode,"near":c.near,"far":c.far,
  "lod":vp.mesh_lod_threshold,"occlusion":vp.use_occlusion_culling,
  "ssao":a.env.ssao_enabled,"ssil":a.env.ssil_enabled,"ssr":a.env.ssr_enabled,
  "sun_shadows":sun.shadow_enabled,"shadow_mode":sun.directional_shadow_mode,
  "distance":sun.directional_shadow_max_distance,"splits":[sun.directional_shadow_split_1,sun.directional_shadow_split_2,sun.directional_shadow_split_3],
  "blend":sun.directional_shadow_blend_splits,"specular":sun.light_specular,
  "profile":a.photo.enabled,"weather":[cfg.time,cfg.season,cfg.weather,a.quick_dusk],
  "debanding":vp.use_debanding,"shadow_opacity":sun.shadow_opacity,"shadow_bias":sun.shadow_bias,
  "changes":cached_counts.duplicate(),"requested_changes":edits.size(),"readback":verified,"notes":notes.duplicate()}

func yn(flag):
 return "ON" if flag else "OFF"

func refresh():
 var s=state()
 var text="TARNÓW WALK   /   DIAGNOSTYKA\n"+("%02d/22  %s"%[active,NAMES[active]] if active<23 else title())
 if comparing:text+="  A / B %02d"%selected
 text+="\n"+s.gpu.trim_suffix(" Laptop GPU").left(37)+"\n"+backend+"  /  "+s.driver
 text+="\n%d FPS   %.1f ms   %d x %d"%[Engine.get_frames_per_second(),frame_ms,vp.size.x,vp.size.y]
 text+="\nTAA %s   MSAA %s   FXAA %s"%[yn(s.taa),str(s.msaa)+"x" if s.msaa else "OFF",yn(s.screen_aa==1)]
 text+="\nMip %+.2f   Cienie %s   %d%%"%[s.bias,yn(s.sun_shadows),roundi(s.scale*100)]
 text+="\nZ %.3f / %d   LOD %.1f   AF %s"%[s.near,int(s.far),s.lod,["OFF","2x","4x","8x","16x"][s.aniso_level] if s.aniso_level!=null else "-"]
 text+="\n"+(notes[0] if notes else "Potwierdzone zmiany: %d"%verified)
 text+="\nF3 dalej   Shift+F3 wstecz   F2 ukryj\nF4 A/B   Shift+F4 oryginał\n1 miga mocno   ·   5 stabilnie"
 panel.text=text
 panel.reset_size()

func _process(_dt):
 if hub.ui.settings_open and not last_settings and active:reset()
 last_settings=hub.ui.settings_open
 var now=Time.get_ticks_msec()
 if previous:frame_ms=lerpf(frame_ms,float(now-previous),.12) if now-previous<250 else 0.
 previous=now
 if now>=until:toast.hide()
 if now<next:return
 next=now+400
 if edits.size() and panel.visible:verify()
 if panel.visible:refresh()

func vec(p):
 return [p.x,p.y,p.z]

func rate(value):
 saving=true
 var cam=vp.get_camera_3d()
 verify()
 var r={"id":active,"name":NAMES[active],"rating":value,"date":Time.get_datetime_string_from_system(),
 "position":hub.ride.telemetry().position,"mode":hub.ride.mode,"camera":vec(cam.global_position),
 "rotation_rad":vec(cam.global_rotation),"fov":cam.fov,"fps":Engine.get_frames_per_second(),"ms":frame_ms,"settings":state()}
 visible=false
 await RenderingServer.frame_post_draw
 var image=vp.get_texture().get_image()
 visible=true
 var ok=results.save(r,image)
 saving=false
 flash(("Zapisano %d/5  ·  "%value+("Diagnostics" if results.path.begins_with(OS.get_executable_path().get_base_dir()) else results.path)) if ok else "Błąd zapisu Diagnostics - sprawdź dysk")

func video(path,timeline):
 results.video(path,timeline)
