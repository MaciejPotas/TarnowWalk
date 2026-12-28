extends RefCounted

var masonry=[]
var thresholds=[]
var arch_on=0.
var enabled=false
var bin_foot:MeshInstance3D
var display_lights=[]
var cafe=preload("res://k63/cafe_tables.gd").new()
var arch=preload("res://k63/arch.gd").new()
var ledges=preload("res://k63/ledge_snow.gd").new()
var sky_original:Texture2D
var clouds:Texture2D
var wet:ShaderMaterial
var last_blue=-1.
var last_dark=-1.

func setup(world,paving,window_mat):
 wet=paving
 cafe.setup(world)
 arch.setup(world)
 ledges.setup(world)
 # The paired iron base now sits on the paving beside the curb.
 var foot=CylinderMesh.new()
 foot.top_radius=.151
 foot.bottom_radius=.171
 foot.height=.105
 foot.radial_segments=12
 foot.rings=1
 foot.material=world.get_node("City/Benches planters and lanterns").get_active_material(1)
 bin_foot=MeshInstance3D.new()
 bin_foot.name="TW_BinPedestal"
 bin_foot.mesh=foot
 bin_foot.position=preload("res://v660/motion_bollards.gd").BIN_TO-Vector3.UP*.041
 world.get_node("K63").add_child(bin_foot)
 # Short-range bounce from the three street-facing displays and the arch.
 # Fade the lights out beyond the plaza, without additional shadow maps.
 for pane in [Vector3(28.02,2.1,-6.74),Vector3(25.19,2.1,-5.44),Vector3(22.15,2.2,-4.04),Vector3(19.37,2.4,-2.75)]:
  var lamp=OmniLight3D.new()
  lamp.light_color=Color("#ffb061")
  lamp.omni_range=3.45
  lamp.omni_attenuation=1.65
  lamp.light_specular=.36
  lamp.distance_fade_enabled=true
  lamp.distance_fade_begin=27.
  lamp.distance_fade_length=8.
  lamp.position=pane+Vector3(-.418674,-.37,-.908136)*.68
  lamp.hide()
  world.get_node("K63").add_child(lamp)
  display_lights.append(lamp)
 # Derive the seven display switches from the same lookup as the room shader.
 var lookup=window_mat.get_shader_parameter("rooms").get_image()
 if lookup.is_compressed():lookup.decompress()
 for x in range(33,40):
  var rank=(lookup.get_pixel(x,1).g8+.5)/256.
  thresholds.append(.70*rank if lookup.get_pixel(x+256,1).r8!=7 else 1.)
 register(world.get_node("City/Pałac Sanguszków D658"),[0,1,5,6,8,9],true)
 register(world.get_node("City/Targowa 1 DC6D"),[1],false)

func register(node,indices,palace):
 for i in indices:
  var original=node.get_active_material(i)
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://citylife/facade.gdshader")
  mat.set_shader_parameter("palace",palace)
  mat.set_shader_parameter("moulding",i in [1,8,9] and palace)
  mat.set_shader_parameter("pale_stone",not original.albedo_texture)
  if original.albedo_texture:mat.set_shader_parameter("stone_map",original.albedo_texture)
  masonry.append([node,i,node.get_surface_override_material(i),mat])

func enable(active,v):
 enabled=active
 last_blue=-1.
 last_dark=-1.
 ledges.enable(active)
 bin_foot.visible=active
 cafe.enable(active)
 arch.enable(active)
 var density=v.window_pct*.01 if active and v.interiors==1 else 0.
 var lit=thresholds.map(func(t):return 1. if t<density else 0.)
 arch_on=lit[3]
 for i in display_lights.size():
  display_lights[i].visible=lit[i]>0. and v.quality>0
 wet.set_shader_parameter("plaza_detail",active)
 wet.set_shader_parameter("west_lights",Vector3(lit[0],lit[1],lit[2]))
 wet.set_shader_parameter("east_lights",Vector3(lit[4],lit[5],lit[6]))
 wet.set_shader_parameter("arch_light",arch_on)
 for rec in masonry:
  if active:
   var current=rec[0].get_surface_override_material(rec[1])
   if current!=rec[3]:rec[2]=current
   rec[3].set_shader_parameter("arch_light",arch_on)
   rec[0].set_surface_override_material(rec[1],rec[3])
  elif rec[0].get_surface_override_material(rec[1])==rec[3]:
   rec[0].set_surface_override_material(rec[1],rec[2])

func light(blue,dark):
 if not enabled or (blue==last_blue and dark==last_dark):return
 last_blue=blue
 last_dark=dark
 wet.set_shader_parameter("twilight",blue)
 for i in display_lights.size():
  display_lights[i].light_energy=blue*(1.72 if i==3 else 1.24)
 cafe.light(smoothstep(.04,.67,dark))
 arch.light(blue*arch_on)
 for rec in masonry:rec[3].set_shader_parameter("twilight",blue)

# Only for the fixed winter dusk preset. The continuous day cycle uses
# the weather profile's own sky, avoiding transitions at a threshold.
func update_sky(sky:ProceduralSkyMaterial,preset:bool):
 if enabled and preset:
  if clouds==null:
   var bytes=FileAccess.get_file_as_bytes("res://k63/dusk.rgba")
   var image=Image.create_from_data(1536,768,false,Image.FORMAT_RGBA8,bytes)
   image.generate_mipmaps()
   clouds=ImageTexture.create_from_image(image)
  if sky.sky_cover!=clouds:
   sky_original=sky.sky_cover
   sky.sky_cover=clouds
 elif clouds and sky.sky_cover==clouds:
  sky.sky_cover=sky_original
