extends RefCounted

var masonry=[]
var thresholds=[]
var arch_on=0.
var enabled=false
var cafe=preload("res://k63/cafe_tables.gd").new()
var arch=preload("res://k63/arch.gd").new()
var ledges=preload("res://k63/ledge_snow.gd").new()
var wet:ShaderMaterial
var last_blue=-1.
var last_dark=-1.

func setup(world,paving,window_mat):
 wet=paving
 cafe.setup(world)
 arch.setup(world)
 ledges.setup(world)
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
 cafe.enable(active)
 arch.enable(active)
 var density=v.window_pct*.01 if active and v.interiors==1 else 0.
 var lit=thresholds.map(func(t):return 1. if t<density else 0.)
 arch_on=lit[3]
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
 cafe.light(smoothstep(.04,.67,dark))
 arch.light(blue*arch_on)
 for rec in masonry:rec[3].set_shader_parameter("twilight",blue)
