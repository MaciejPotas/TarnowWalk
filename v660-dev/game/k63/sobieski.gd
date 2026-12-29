extends RefCounted

# Coordinates measured on the imported Cafe Tramwaj shell.
const ORIGIN=Vector3(27.983,0,-18.802)
const AXIS=Vector3(.89879,0,-.43837)
const ACROSS=Vector3(.43837,0,.89879)
var tram
var paving
var fixture_root
var bulb=StandardMaterial3D.new()
var warm_glass
var shell
var roof
var wet=ShaderMaterial.new()
var paving_original
var lamps=[]
var enabled=false

func setup(world,snow):
 tram=world.get_node("City/Cafe Tramwaj")
 paving=world.get_node("City/Tram apron and square paving")
 wet.shader=preload("res://citylife/sobieski_stone.gdshader")
 wet.set_shader_parameter("cobbles",paving.mesh.surface_get_material(1).albedo_texture)
 warm_glass=tram.mesh.surface_get_material(4).duplicate()
 warm_glass.albedo_color=Color(.44,.55,.67,.24)
 warm_glass.roughness=.14
 warm_glass.emission_enabled=true
 warm_glass.emission=Color("#ffa352")
 shell=tram.mesh.surface_get_material(2).duplicate()
 shell.albedo_color=Color("#ae2228")
 shell.clearcoat_enabled=true
 shell.clearcoat=.69
 shell.clearcoat_roughness=.24
 roof=tram.mesh.surface_get_material(6).duplicate()
 roof.next_pass=snow
 fixture_root=Node3D.new()
 fixture_root.name="TW_Cafe"
 world.get_node("K63").add_child(fixture_root)
 fixture_root.transform=Transform3D(Basis(AXIS,Vector3.UP,ACROSS).orthonormalized(),ORIGIN)
 var brass=StandardMaterial3D.new()
 brass.albedo_color=Color("#ae7740")
 brass.metallic=.67
 brass.roughness=.31
 bulb.albedo_color=Color("#ffe3b4")
 bulb.emission_enabled=true
 bulb.emission=Color("#ffb459")
 # Pendants, lower diffusers and warm bounce inside the coach.
 for x in [-2.49,-.83,.83,2.49]:
  cylinder(x,3.719,.009,.009,.35,brass)
  cylinder(x,3.495,.056,.182,.12,brass)
  cylinder(x,3.428,.157,.14,.026,bulb)
 for x in [-1.66,1.66]:
  var light=OmniLight3D.new()
  fixture_root.add_child(light)
  light.position=Vector3(x,3.18,0)
  light.light_color=Color("#ffb366")
  light.omni_range=3.75
  light.omni_attenuation=1.42
  light.distance_fade_enabled=true
  light.distance_fade_begin=30.
  light.distance_fade_length=12.
  light.shadow_enabled=false
  lamps.append(light)
 fixture_root.hide()

func cylinder(x,y,top,bottom,height,mat):
 var n=MeshInstance3D.new()
 var mesh=CylinderMesh.new()
 mesh.radial_segments=12
 mesh.rings=1
 mesh.top_radius=top
 mesh.bottom_radius=bottom
 mesh.height=height
 mesh.material=mat
 n.mesh=mesh
 n.position=Vector3(x,y,0.)
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 fixture_root.add_child(n)

func season(active,v):
 enabled=active
 fixture_root.visible=active
 tram.set_surface_override_material(2,shell if active else null)
 tram.set_surface_override_material(4,warm_glass if active else null)
 tram.set_surface_override_material(6,roof if active and v.season==2 else null)
 var current=paving.get_surface_override_material(1)
 if current!=wet:paving_original=current
 if active and v.season==2 and v.weather>=2:
  paving.set_surface_override_material(1,wet)
 elif current==wet:
  paving.set_surface_override_material(1,paving_original)

func light(dark,quality,twilight=0.):
 if not enabled:return
 var on=smoothstep(.04,.67,dark)
 bulb.emission_energy_multiplier=on*lerpf(3.25,5.25,twilight)
 warm_glass.emission_energy_multiplier=on*lerpf(.115,.025,twilight)
 warm_glass.albedo_color=Color(.44,.55,.67,.24).lerp(Color(.26,.34,.47,.19),twilight)
 shell.roughness=lerpf(.82,.36,twilight)
 for lamp in lamps:
  lamp.visible=on>.01 and quality>0
  lamp.light_energy=on*lerpf(1.78,2.52,twilight)
 wet.set_shader_parameter("evening",on)
