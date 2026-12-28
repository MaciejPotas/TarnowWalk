extends RefCounted

var glow=ShaderMaterial.new()
var pool=[]
var halo:MeshInstance3D
var count=0

# Only use real street fixtures. The remaining light entries include
# architectural floodlights, which have no suspended lantern.
func build(owner,lamps,route_count,singles):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in route_count:
  # In the pinned base scene entries 35..47 are church facade washes.
  if i>=35 and i<singles:continue
  var lamp=lamps[i]
  var pos=lamp.position
  if i<singles:
   beacon(st,pos+Vector3(0,.275,0))
  else:
   beacon(st,pos+Vector3(.55,-.066,0))
   beacon(st,pos+Vector3(-.55,-.066 if pos.x<0 else -.686,0))
  pool.append([lamp,lamp.light_color,lamp.omni_range,lamp.omni_attenuation])
 halo=MeshInstance3D.new()
 halo.name="TW_LampMist"
 halo.mesh=st.commit()
 halo.extra_cull_margin=3.0
 halo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 glow.shader=preload("res://citylife/mist.gdshader")
 halo.material_override=glow
 owner.add_child(halo)

func beacon(st,p):
 count+=1
 for uv in [Vector2.ZERO,Vector2.DOWN,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.RIGHT]:
  st.set_uv(uv)
  st.add_vertex(p)

func refresh(active,dark,weather):
 if not halo:return
 halo.visible=active and dark>.045
 glow.set_shader_parameter("strength",smoothstep(.045,.97,dark))
 glow.set_shader_parameter("haze",[.12,.33,.74,1.][weather])
 for i in pool.size():
  var row=pool[i]
  var lamp=row[0]
  if active:
   lamp.light_color=[Color("#ffcd96"),Color("#ffe0b6"),Color("#ffc48b")][(i*7+i/4)%3]
   lamp.omni_range=11.6
   lamp.omni_attenuation=1.28
  else:
   lamp.light_color=row[1]
   lamp.omni_range=row[2]
   lamp.omni_attenuation=row[3]
