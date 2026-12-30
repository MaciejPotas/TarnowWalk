extends CanvasLayer

# Local geometry preview only. Never enters the player scene or writes formal receipts.
const GROUPS={
 "corner":["twL02-hip","twL02-pitch","twL02-junction","twL02-walowa","walowa-turn","walowa-exit"],
 "square":["E093-square","square-west","square-east","square-wall","square-overview"],
 "walowa":["DB74-front","DB74-door","DB74-east","DB74-forteczna","DB74-west-lower","DB74-west-upper","DB74-roof","DD15-end","DD15-chamfer"]
}
const LOTS=["E090","E091","E093","DD15","DB74","DB73","D7A6","DB72","DAC3","DAC4","DC5F","DABA","DABB"]
var scene
var surface
var views=[]
var group_name
var folder
var deadline

func _ready():
 if OS.get_environment("TW660_ISOLATED")!="1" or not "--spot660" in OS.get_cmdline_user_args():
  get_tree().quit(2)
  return
 deadline=get_tree().create_timer(45.)
 deadline.timeout.connect(func():get_tree().quit(2))
 call_deferred("start")

func start():
 group_name=""
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--area="):group_name=arg.trim_prefix("--area=")
 if group_name!="street" and not GROUPS.has(group_name):
  get_tree().quit(2)
  return
 var lines=FileAccess.get_file_as_string("res://v660/views.gd").split("\n")
 var ids=GROUPS.square+GROUPS.walowa if group_name=="street" else GROUPS[group_name]
 for id in ids:
  for line in lines:
   if not line.strip_edges().begins_with("[\""+id+"\","):continue
   var row=JSON.parse_string(line.strip_edges().trim_suffix(","))
   if row is Array and row.size()==8:views.append(row)
 if views.size()!=ids.size():
  push_error("Missing or repeated local camera")
  get_tree().quit(2)
  return
 print("TW_SPOT begin ",group_name," ",Time.get_ticks_msec())
 surface=SubViewport.new()
 surface.size=Vector2i(1280,720)
 surface.own_world_3d=true
 surface.render_target_update_mode=SubViewport.UPDATE_DISABLED
 add_child(surface)
 scene=preload("res://v660/district.gd").new()
 surface.add_child(scene)
 scene.set_process(false)
 terrain_and_finishes(scene)
 var built=[]
 for row in JSON.parse_string(FileAccess.get_file_as_string("res://v660/blocks.json")):
  if row[0] not in LOTS:continue
  if group_name=="corner" and row[0] not in ["E090","E091","E093"]:continue
  scene.block(row)
  built.append(row[0])
 if group_name!="walowa":
  for row in JSON.parse_string(FileAccess.get_file_as_string("res://v660/eastern.json")):
   if row[0]!="twL02":continue
   corner(scene,row)
   built.append(row[0])
 await scene.finish_joinery()
 if group_name!="corner":
  preload("res://v660/walowa_east.gd").new().build(scene)
  preload("res://v660/walowa_39.gd").new().build(scene)
 preload("res://v660/hungarian_square.gd").new().build(scene)
 scene.flush()
 print("TW_SPOT built ",JSON.stringify(built)," ",Time.get_ticks_msec())
 if DisplayServer.get_name()=="headless":
  print("TW_SPOT geometry only ",views.size())
  get_tree().quit(0)
  return
 folder=OS.get_executable_path().get_base_dir().path_join("spot-"+group_name)
 if DirAccess.dir_exists_absolute(folder) or DirAccess.make_dir_absolute(folder)!=OK:
  get_tree().quit(2)
  return
 await capture()

func terrain_and_finishes(d):
 var file=FileAccess.open("res://v660/terrain.bin",FileAccess.READ)
 var dims=file.get_buffer(16).to_int32_array()
 d.X=dims[0]
 d.Z=dims[1]
 d.W=dims[2]
 d.H=dims[3]
 d.data=file.get_buffer(file.get_length()-16).to_float32_array()
 var image=Image.create_from_data(512,512,false,Image.FORMAT_RGBA8,FileAccess.get_file_as_bytes("res://k63/powder.rgba"))
 image.generate_mipmaps()
 var powder=ImageTexture.create_from_image(image)
 d.a={"detail":{"fields":{"powder":powder}}}
 d.mat.shader=preload("res://v660/paving.gdshader")
 d.mat.set_shader_parameter("stone",preload("res://world/district_setts.jpg"))
 d.mat.set_shader_parameter("slabs",preload("res://world/district_walk41.jpg"))
 d.mat.set_shader_parameter("powder",powder)
 var center=Vector2i(410,-166) if group_name=="corner" else Vector2i(364,-196)
 for x in range(center.x-d.X-72,center.x-d.X+72,48):
  for z in range(center.y-d.Z-72,center.y-d.Z+72,48):d.terrain(x,z)
 for warm in [false,true]:
  var pane=ShaderMaterial.new()
  pane.shader=preload("res://v660/panes.gdshader")
  pane.set_shader_parameter("powder",powder)
  pane.set_shader_parameter("warm",warm)
  d.panes.append(pane)
 d.glass=d.material("344858",.23,.29)
 d.lit=d.material("c19867",.29,.17)
 d.trim=d.material("d6c9b2",.84)
 d.plaster=d.material("ffffff",.83)
 d.plaster.normal_enabled=true
 d.plaster.normal_texture=preload("res://world/market_market60_mineral_normal.png")
 d.plaster.normal_scale=.25
 d.plaster.uv1_triplanar=true
 d.plaster.uv1_scale=Vector3.ONE*.55
 d.tile=d.material("714739",.78)
 d.metal=d.material("303c43",.49,.47)

func corner(d,row):
 var ring=PackedVector2Array()
 var grades=[]
 for p in row[1]:
  ring.append(Vector2(p[0],p[1]))
  grades.append(d.height(p[0],p[1]))
 grades.sort()
 row[2]=grades[grades.size()/2]
 d.block(row)
 preload("res://v660/lwowska_corner_roof.gd").new().build(d,ring,row[2]+row[3],row[4]-row[3],d.roof_material("a04832"))
 var street=preload("res://v660/lwowska.gd").new()
 street.d=d
 street.rng.seed=1878
 street.address=2
 street.ground=row[2]
 street.eave_y=row[2]+row[3]
 street.m.group="Lwowska_twL02"
 street.grades[street.m.group]=street.ground
 street.plane(ring[6],ring[5])
 street.corner_house()
 street.install_fronts()

func capture():
 var sky=Environment.new()
 sky.background_mode=Environment.BG_COLOR
 sky.background_color=Color("acc6de")
 sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 sky.ambient_light_color=Color("d4e4ff")
 sky.ambient_light_energy=.57
 sky.tonemap_mode=Environment.TONE_MAPPER_FILMIC
 surface.world_3d.environment=sky
 var sun=DirectionalLight3D.new()
 sun.light_color=Color("ffead5")
 sun.light_energy=1.09
 sun.shadow_enabled=true
 sun.directional_shadow_max_distance=94.
 surface.add_child(sun)
 sun.look_at(Vector3(.85,-1.,.51))
 var c=Camera3D.new()
 c.near=.066
 c.far=1400.
 surface.add_child(c)
 c.make_current()
 var panel=TextureRect.new()
 panel.texture=surface.get_texture()
 panel.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 add_child(panel)
 panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for v in views:
  c.position=Vector3(v[1],v[2],v[3])
  c.look_at(Vector3(v[4],v[5],v[6]))
  c.fov=v[7]
  c.reset_physics_interpolation()
  surface.render_target_update_mode=SubViewport.UPDATE_ONCE
  await RenderingServer.frame_post_draw
  var img=surface.get_texture().get_image()
  if not img or img.save_jpg(folder.path_join(v[0]+".jpg"),.95)!=OK:
   get_tree().quit(2)
   return
  print("TW_SPOT shot ",v[0]," ",Time.get_ticks_msec())
 print("TW_SPOT preview only ",views.size())
 get_tree().quit(0)
