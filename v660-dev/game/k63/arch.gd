extends RefCounted

# Joinery for the existing display in D658, UV2 (36, 1). The room shader
# remains visible behind the bars. The entrance to its right is untouched.
const ORIGIN=Vector3(19.36839,0.,-2.754919)
const RIGHT=Vector3(-.908136,0.,.418674)
const OUT=Vector3(-.418674,0.,-.908136)
const SPRING=2.59
const RADIUS=1.008
const LINTEL=2.323
const DARK=Color(.052,.031,.022)
const BRONZE=Color(.34,.18,.066)
var frame:MeshInstance3D
var trim:StandardMaterial3D
var surface:SurfaceTool

func setup(world):
 if is_instance_valid(frame):return
 surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for side in [-1.,1.]:
  rail(Vector2(side*RADIUS,.986),Vector2(side*RADIUS,SPRING),.065,.047)
  rail(Vector2(side*.34,.985),Vector2(side*.34,LINTEL),.044,.053)
  rail(Vector2(side*.694,LINTEL),Vector2(side*.694,3.305),.029,.038)
 # Arch follows the cut reveal. The head and sill are behind the stone lip.
 for i in 28:
  var start:=Vector2.from_angle(PI*i/28.)*RADIUS
  var end:=Vector2.from_angle(PI*(i+1)/28.)*RADIUS
  var rise:=Vector2(0.,SPRING)
  rail(start+rise,end+rise,.064,.047,start/RADIUS,end/RADIUS)
 rail(Vector2(-1.01,LINTEL),Vector2(1.01,LINTEL),.074,.065)
 rail(Vector2(-1.01,1.012),Vector2(1.01,1.012),.065,.057)
 trim=StandardMaterial3D.new()
 trim.vertex_color_use_as_albedo=true
 trim.roughness=.47
 trim.metallic=.23
 trim.emission_enabled=true
 trim.emission=Color("#b96c2d")
 trim.emission_operator=BaseMaterial3D.EMISSION_OP_MULTIPLY
 trim.emission_energy_multiplier=0.
 surface.set_material(trim)
 frame=MeshInstance3D.new()
 frame.name="TW_PalaceArch"
 frame.mesh=surface.commit()
 surface=null
 frame.hide()
 world.get_node("K63").add_child(frame)

func enable(active:bool):
 if is_instance_valid(frame):frame.visible=active

func light(evening:float):
 if trim:trim.emission_energy_multiplier=.86*evening

func point(uv:Vector2,depth:float)->Vector3:
 return ORIGIN+RIGHT*uv.x+Vector3.UP*uv.y+OUT*depth

# Swept oak moulding, with a bronze bevel on both edges.
func rail(a:Vector2,b:Vector2,width:float,depth:float,normal:=Vector2.ZERO,other:=Vector2.ZERO):
 var tangent:=(b-a).normalized()
 if normal==Vector2.ZERO:normal=Vector2(tangent.y,-tangent.x)
 if other==Vector2.ZERO:other=normal
 var profile:=[Vector2(-.5,.008),Vector2(-.5,depth-.008),Vector2(-.28,depth),Vector2(.28,depth),Vector2(.5,depth-.008),Vector2(.5,.008)]
 for i in 5:
  var p:Vector2=profile[i]
  var q:Vector2=profile[i+1]
  var A:=point(a+normal*p.x*width,p.y)
  var B:=point(b+other*p.x*width,p.y)
  var C:=point(b+other*q.x*width,q.y)
  var D:=point(a+normal*q.x*width,q.y)
  surface.set_normal((C-A).cross(B-A).normalized())
  surface.set_color(BRONZE if i==1 or i==3 else DARK)
  for v in [A,B,C,A,C,D]:surface.add_vertex(v)
