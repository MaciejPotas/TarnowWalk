extends RefCounted

# Imported Cafe Tramwaj. Side glass starts at 2.677 m, pendants at 3.415 m.
const FRAME=Transform3D(Basis(Vector3(.89801,0,-.43996),Vector3.UP,Vector3(.43996,0,.89801)),Vector3(27.983,0,-18.802))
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
 # Bentwood bench rails, padded seats and individual backrest slats.
 for x in [-2.5,-.9,.9,2.5]:
  for side in [-1,1]:
   box(x,2.26,.62*side,.765,.15,.43,WOOD)
   box(x,2.735,.889*side,.752,.086,.051,Color("#532427"))
   box(x,2.787,.889*side,.768,.026,.067,WOOD)
   for dx in [-.322,.322]:
    box(x+dx,2.56,.889*side,.033,.458,.046,WOOD)
   for i in 4:
    box(x,2.42+.069*i,.889*side,.728,.052,.043,Color("#90452b"))
 # Three walnut tables and a narrow counter behind the end window.
 for x in [-1.77,.33,2.11]:
  table(x,-.45,1.18,.74)
 table(4.135,-.469,.37,.681)
 counter()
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
 lathe(x,TOP+.007,z,.085,.059,.014,CUP,18)
 lathe(x,TOP+.031,z,.042,.024,.034,CUP,16)
 lathe(x,TOP+.068,z,.05,.042,.042,CUP,16)
 lathe(x,TOP+.09,z,.045,.045,.0025,Color("#432119"),16)
 var handle=TorusMesh.new()
 handle.inner_radius=.013
 handle.outer_radius=.021
 handle.rings=12
 handle.ring_segments=6
 append_mesh(handle,Vector3(x+.052,TOP+.059,z),CUP,0.,PI*.5)

func counter():
 # Service end seen through the windscreen. Maintain a clear view over
 # the grinder and the cup rail towards the opposite end of the car.
 table(-4.172,0.,.567,1.311)
 var steel=Color("#b9b1a3")
 var black=Color("#292225")
 var oxide=Color("#6f2820")
 box(-4.052,TOP+.031,.14,.319,.06,.579,black)
 box(-3.992,TOP+.071,.14,.221,.024,.534,steel)
 box(-4.148,TOP+.187,.14,.152,.333,.549,oxide)
 box(-4.055,TOP+.292,.14,.351,.119,.588,steel)
 box(-4.055,TOP+.35,.14,.357,.019,.592,black)
 box(-4.055,TOP+.368,.14,.35,.017,.588,TRIM)
 for i in 8:
  box(-4.229,TOP+.242,-.083+i*.064,.019,.174,.02,TRIM)
 for z in [.0,.28]:
  lathe(-3.957,TOP+.218,z,.048,.045,.055,black,16)
  box(-3.876,TOP+.197,z,.143,.017,.014,TRIM)
  lathe(-3.957,TOP+.12,z,.042,.029,.074,CUP,16)
 for i in 5:
  var z=-.08+.109*i
  for j in (2 if i%2 else 1):
   lathe(-4.145,TOP+.406+j*.042,z,.025,.041,.058,CUP,14)
 for i in 7:
  var z=-.376+.115*i
  var height=.164+.062*sin(i*2.35)
  var syrup=[Color("#5e301b"),Color("#235445"),Color("#581e29")][i%3]
  lathe(-4.364,TOP+height*.5,z,.04,.04,height,syrup,12)
  lathe(-4.364,TOP+height+.021,z,.015,.04,.043,syrup,12)
  lathe(-4.364,TOP+height+.068,z,.015,.015,.051,syrup,12)
  lathe(-4.364,TOP+height+.1,z,.018,.018,.019,TRIM,12)
  lathe(-4.364,TOP+height*.47,z,.041,.041,.081,CUP if i%2 else TRIM,12)
 lathe(-4.044,TOP+.107,-.41,.076,.085,.214,black,16)
 lathe(-4.044,TOP+.223,-.41,.083,.086,.026,steel,16)
 lathe(-4.044,TOP+.299,-.41,.081,.036,.13,Color("#4e3023"),16)
 lathe(-4.044,TOP+.372,-.41,.084,.085,.017,black,16)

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

func append_mesh(piece:PrimitiveMesh,at:Vector3,tint:Color,angle:=0.,pitch:=0.):
 var arrays:=piece.get_mesh_arrays()
 var basis:=Basis(Vector3.BACK,angle)*Basis(Vector3.RIGHT,pitch)
 for i in arrays[Mesh.ARRAY_VERTEX].size():
  batch.set_normal(basis*arrays[Mesh.ARRAY_NORMAL][i])
  batch.set_color(tint)
  batch.add_vertex(at+basis*arrays[Mesh.ARRAY_VERTEX][i])
 for index in arrays[Mesh.ARRAY_INDEX]:
  batch.add_index(index+offset)
 offset+=arrays[Mesh.ARRAY_VERTEX].size()
