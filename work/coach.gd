extends RefCounted

# Local frame measured on the long sides of the imported coach.
const FRAME=Transform3D(Basis(Vector3(.89801,0,-.43996),Vector3.UP,Vector3(.43996,0,.89801)),Vector3(27.983,0,-18.802))
const DARK=Color(.037,.013,.008,.28)
const WOOD=Color(.181,.032,.011,.28)
const GOLD=Color(.74,.401,.126,.78)
const BRONZE=Color(.367,.151,.049,.76)
const IRON=Color(.034,.039,.043,.68)
const STEEL=Color(.132,.129,.124,.68)
const LIGHT=Color(1.,.425,.078,1.)
var tram:MeshInstance3D
var detail:MeshInstance3D
var surfaces=[]
var trims:ShaderMaterial
var shades:ShaderMaterial
var cafe:MeshInstance3D
var batch:SurfaceTool
var count:=0
var enabled=false
var last=-1.

func finish(layer:float):
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://citylife/coach.gdshader")
 mat.set_shader_parameter("layer",layer)
 return mat

func setup(world):
 if is_instance_valid(detail):return
 tram=world.get_node("City/Cafe Tramwaj")
 for entry in [[2,0],[3,1],[7,2],[9,3],[1,4]]:
  var mat=finish(entry[1])
  if entry[0]==9:mat.set_shader_parameter("enamel_map",tram.mesh.surface_get_material(9).albedo_texture)
  surfaces.append([entry[0],null,mat])
 var glazing=ShaderMaterial.new()
 glazing.shader=preload("res://citylife/glazing.gdshader")
 surfaces.append([4,null,glazing])
 cafe=world.get_node_or_null("K63/TW_Cafe_Tables")
 shades=finish(6)
 batch=SurfaceTool.new()
 batch.begin(Mesh.PRIMITIVE_TRIANGLES)
 trims=finish(5)
 batch.set_material(trims)
 for side in [-1.,1.]:
  flank(side)
  for x in [-2.30,2.30]:
   axle(x,side)
 # A level rail on the downhill side sat up to 14 cm above the paving.
 # Narrow steel webs bear on oak sleepers. The underside runs below grade.
 for sign_z in [-1.,1.]:
  bar(-2.885,.881,sign_z*.502,6.115,.233,.057,IRON)
  bar(-2.885,.983,sign_z*.502,6.114,.029,.108,STEEL)
  bar(-.008,1.574,sign_z*.898,5.51,.086,.084,IRON)
  for wheel_x in [-2.30,2.30]:
   for i in 3:
    bar(wheel_x,1.613-.038*i,sign_z*.941,.792-i*.138,.025,.048,STEEL)
 for i in 11:
  var x=-5.838+.581*i
  bar(x,.871,0.,.177,.198,1.42,Color(.106,.066,.044,.28))
  for sign_z in [-1.,1.]:
   disc(Vector3(x,.978,sign_z*.612),.023,.025,STEEL,0.,8)
 # The pendant diffusers are tucked into the imported brass shades.
 for x in [-2.49,-.83,.83,2.49]:
  disc(Vector3(x,3.419,0),.172,.028,LIGHT)
  disc(Vector3(x,3.458,0),.18,.020,GOLD)
  disc(Vector3(x,3.561,0),.064,.024,BRONZE)
 for p in [Vector2(-2.127,-.702),Vector2(.812,-.702),Vector2(4.157,-.644)]:
  disc(Vector3(p.x,2.835,p.y),.132,.014,LIGHT)
  disc(Vector3(p.x,2.974,p.y),.073,.012,GOLD)
  disc(Vector3(p.x,2.731,p.y),.092,.024,GOLD)
 detail=MeshInstance3D.new()
 detail.name="TW_Coach_Mouldings"
 detail.mesh=batch.commit()
 batch=null
 detail.transform=FRAME.orthonormalized()
 detail.hide()
 world.get_node("K63").add_child(detail)

func enable(active:bool):
 enabled=active
 last=-1.
 detail.visible=active
 if is_instance_valid(cafe):cafe.set_surface_override_material(1,shades if active else null)
 for e in surfaces:
  var former=tram.get_surface_override_material(e[0])
  if active and former!=e[2]:
   e[1]=former
   tram.set_surface_override_material(e[0],e[2])
  elif not active and former==e[2]:
   tram.set_surface_override_material(e[0],e[1])

func light(blue,dark):
 if not enabled:return
 var energy=maxf(blue,smoothstep(.03,.70,dark))
 if energy==last:return
 last=energy
 trims.set_shader_parameter("evening",energy)
 shades.set_shader_parameter("evening",energy)
 for e in surfaces:e[2].set_shader_parameter("evening",energy)

func flank(side):
 # Each casement has a recessed dark fillet, walnut step and brass return.
 for span in [[-4.235,-3.05],[-2.83,-.98],[-.98,.98],[.98,2.83],[3.05,4.235]]:
  var mid=(span[0]+span[1])*.5
  var w=span[1]-span[0]
  var depth=1.134 if absf(mid)>3. else 1.108
  for x in span:
   if absf(mid)<.01:continue # Shared with the two adjacent bays.
   bar(x,3.19,side*depth,.078,1.07,.045,DARK)
   bar(x,3.19,side*(depth+.023),.052,1.046,.026,WOOD)
   bar(x+.021,3.19,side*(depth+.038),.010,1.024,.008,BRONZE)
  bar(mid,3.692,side*depth,w-.078,.092,.046,DARK)
  bar(mid,3.684,side*(depth+.023),w-.079,.058,.021,WOOD)
  bar(mid,3.659,side*(depth+.038),w-.080,.011,.009,BRONZE)
  bar(mid,2.687,side*depth,w-.079,.077,.068,WOOD)
  bar(mid,2.718,side*(depth+.031),w-.078,.015,.019,GOLD)
  bar(mid,2.657,side*(depth+.038),w-.078,.018,.009,DARK)
 # Lower panels and exposed handles on both entrance leaves.
 for end in [-1.,1.]:
  bar(3.58*end,2.138,side*1.117,.842,.765,.029,WOOD)
  bar(3.58*end,2.142,side*1.134,.779,.696,.016,DARK)
  bar(3.58*end,2.142,side*1.144,.747,.659,.014,Color(.211,.018,.018,.28))
  bar(3.90*end,2.38,side*1.19,.027,.29,.031,GOLD)
  for y in [2.26,2.50]:
   bar(3.90*end,y,side*1.165,.046,.041,.070,BRONZE)
  for x in [3.052,4.135]:
   bar(x*end,2.14,side*1.082,.031,.916,.042,BRONZE)
  for x in [1.70,2.97]:
   bar(x*end,2.16,side*1.081,.018,.746,.019,DARK)
  for y in [1.781,2.554]:
   bar(3.58*end,y,side*1.146,.85,.016,.018,GOLD)
 bar(0,3.798,side*1.067,8.52,.036,.066,GOLD)
 bar(0,1.744,side*1.106,6.12,.021,.022,DARK)
 bar(0,1.788,side*1.106,6.12,.011,.022,DARK)
 bar(0,3.837,side*1.070,8.53,.022,.059,DARK)
 bar(0,1.678,side*1.057,8.51,.051,.041,IRON)
 # Brass plaque mounting. The original texture remains inside this frame.
 for sign_side in [-1.,1.]:
  bar(.825*sign_side,2.257,side*1.063,.028,.434,.034,DARK)
  bar(0,2.257+sign_side*.209,side*1.063,1.623,.021,.032,DARK)
  for y in [2.089,2.424]:
   disc(Vector3(.781*sign_side,y,side*1.078),.016,.031,GOLD,PI*.5,8)

func axle(x,side):
 for row in [[.285,.813,.086,IRON],[.245,.864,.017,STEEL],[.226,.879,.018,IRON],[.089,.899,.027,STEEL],[.062,.918,.023,IRON]]:
  disc(Vector3(x,1.367,side*row[1]),row[0],row[2],row[3],PI*.5)
 for i in 6:
  var a=PI*i/3.
  disc(Vector3(x+.144*cos(a),1.367+.144*sin(a),side*.895),.016,.019,STEEL,PI*.5,6)

func bar(x,y,z,w,h,d,c):
 var m=BoxMesh.new()
 m.size=Vector3(w,h,d)
 append(m,Vector3(x,y,z),c,0.)

func disc(p,r,h,c,angle=0.,steps=16):
 var m=CylinderMesh.new()
 m.top_radius=r
 m.bottom_radius=r
 m.height=h
 m.radial_segments=steps
 m.rings=0
 append(m,p,c,angle)

func append(m:PrimitiveMesh,p:Vector3,c:Color,angle:float):
 var a=m.get_mesh_arrays()
 var rot=Basis(Vector3.RIGHT,angle)
 for i in a[Mesh.ARRAY_VERTEX].size():
  batch.set_normal(rot*a[Mesh.ARRAY_NORMAL][i])
  batch.set_color(c)
  batch.add_vertex(p+rot*a[Mesh.ARRAY_VERTEX][i])
 for j in a[Mesh.ARRAY_INDEX]:batch.add_index(j+count)
 count+=a[Mesh.ARRAY_VERTEX].size()
