extends RefCounted

# Imported Cafe Tramwaj. Side glass starts at 2.677 m, pendants at 3.415 m.
const FRAME=Transform3D(Basis(Vector3(.89879,0,-.43837),Vector3.UP,Vector3(.43837,0,.89879)),Vector3(27.983,0,-18.802))
const TOP=2.716
const LAMPS=[Vector2(-2.127,-.702),Vector2(.812,-.702),Vector2(4.157,-.644)]
const WOOD=Color("#653929")
const TRIM=Color("#cb9052")
const CUP=Color("#f9e3be")
var furniture:MeshInstance3D
var shades:=StandardMaterial3D.new()
var batch:SurfaceTool
var offset:=0

func setup(world):
 if is_instance_valid(furniture):return
 var finish:=StandardMaterial3D.new()
 finish.vertex_color_use_as_albedo=true
 finish.vertex_color_is_srgb=true
 finish.roughness=.54
 shades.albedo_color=Color("#f7a856")
 shades.emission_enabled=true
 shades.emission=Color("#ff9739")
 shades.emission_energy_multiplier=0.
 var mesh:=ArrayMesh.new()
 begin(finish)
 # The existing redwood bench panels on either side stop at the sill.
 for x in [-2.5,-.9,.9,2.5]:
  for side in [-1,1]:
   box(x,2.26,.62*side,.765,.15,.43,WOOD)
   box(x,2.735,.889*side,.752,.108,.073,Color("#532427"))
   box(x,2.79,.889*side,.768,.031,.087,WOOD)
   for dx in [-.24,0.,.24]:
    box(x+dx,2.736,.889*side,.215,.107,.087,Color("#703033"))
 # Three walnut tables and a narrow counter behind the end window.
 for x in [-1.77,.33,2.11]:
  table(x,-.45,1.18,.74)
 table(4.135,-.469,.37,.681)
 for x in [-1.74,0.,1.74]:
  table(x,.50,1.07,.63)
 for x in [-2.13,-1.47,.05,.53,1.77,2.47]:
  cup(x,-.47+.086*sin(17.*x))
 for x in [-1.84,.22,1.49,2.06]:
  cup(x,.52)
 for x in [-1.55,2.11]:
  bouquet(x,-.673)
 bouquet(.016,.54)
 for lamp in LAMPS:
  lamp_base(lamp.x,lamp.y)
 batch.commit(mesh)
 begin(shades)
 for lamp in LAMPS:
  lathe(lamp.x,TOP+.193,lamp.y,.070,.133,.137,Color.WHITE,16)
 batch.commit(mesh)
 batch=null
 furniture=MeshInstance3D.new()
 furniture.name="TW_Cafe_Tables"
 furniture.mesh=mesh
 furniture.transform=FRAME.orthonormalized()
 furniture.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 furniture.hide()
 world.get_node("K63").add_child(furniture)

func enable(active:bool):
 if is_instance_valid(furniture):furniture.visible=active

func light(evening:float):
 shades.emission_energy_multiplier=4.4*smoothstep(.04,.67,evening)

func table(x,z,width,depth):
 lathe(x,2.18,z,.041,.067,1.0,WOOD)
 box(x,TOP-.056,z,width,.082,depth,WOOD)
 box(x,TOP-.012,z,width+.007,.008,depth+.007,TRIM)
 box(x,TOP-.0025,z,width+.01,.005,depth+.01,Color("#b16a3b"))

func cup(x,z):
 lathe(x,TOP+.01,z,.092,.071,.017,CUP)
 lathe(x,TOP+.067,z,.061,.038,.099,CUP)
 lathe(x,TOP+.117,z,.052,.052,.005,Color("#432119"))
 box(x+.068,TOP+.074,z,.041,.041,.014,CUP)

func lamp_base(x,z):
 lathe(x,TOP+.012,z,.065,.09,.024,TRIM)
 lathe(x,TOP+.085,z,.012,.024,.13,TRIM)
 lathe(x,TOP+.123,z,.136,.136,.011,TRIM,16)
 lathe(x,TOP+.266,z,.07,.075,.011,TRIM,16)
 lathe(x,TOP+.282,z,.009,.014,.028,TRIM)

func bouquet(x,z):
 lathe(x,TOP+.074,z,.058,.076,.148,Color("#39625b"))
 for i in 5:
  var dx:=.047*(i-2)
  var h:=.142-.024*absf(i-2)+.028*sin(21.*x+i)
  var sprig:=BoxMesh.new()
  sprig.size=Vector3(.014,h+.026,.019)
  append_mesh(sprig,Vector3(x+dx*.5,TOP+.138+h*.5,z),Color("#354b31"),-dx*5.7)
  lathe(x+dx,TOP+.138+h,z,.022,.035,.057,Color("#bd4932") if i%2 else CUP,6)

# Bake the interior once as two surfaces. Only the shades change at dusk.
func begin(material:Material):
 offset=0
 batch=SurfaceTool.new()
 batch.begin(Mesh.PRIMITIVE_TRIANGLES)
 batch.set_material(material)

func box(x,y,z,w,h,d,color):
 var piece:=BoxMesh.new()
 piece.size=Vector3(w,h,d)
 append_mesh(piece,Vector3(x,y,z),color)

func lathe(x,y,z,top,bottom,height,color,steps=10):
 var piece:=CylinderMesh.new()
 piece.top_radius=top
 piece.bottom_radius=bottom
 piece.height=height
 piece.radial_segments=steps
 piece.rings=0
 append_mesh(piece,Vector3(x,y,z),color)

func append_mesh(piece:PrimitiveMesh,at:Vector3,tint:Color,angle:=0.):
 var arrays:=piece.get_mesh_arrays()
 var basis:=Basis(Vector3.BACK,angle)
 for i in arrays[Mesh.ARRAY_VERTEX].size():
  batch.set_normal(basis*arrays[Mesh.ARRAY_NORMAL][i])
  batch.set_color(tint)
  batch.add_vertex(at+basis*arrays[Mesh.ARRAY_VERTEX][i])
 for index in arrays[Mesh.ARRAY_INDEX]:
  batch.add_index(index+offset)
 offset+=arrays[Mesh.ARRAY_VERTEX].size()
