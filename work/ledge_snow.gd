extends RefCounted

# Measured on City/D658 and Targowa 1 DC6D. Coordinates in metres along
# each facade, above street datum, and out from the wall respectively.
var caps:MeshInstance3D
var origin:Vector3
var along:Vector3
var outward:Vector3
var surface:SurfaceTool
var count:=0
var rims:MeshInstance3D

func setup(world):
 if is_instance_valid(caps):return
 surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 count=0
 facade(Vector3(-.5,0,6.17),Vector3(-.418674,0,-.908136))
 ridge(0.,38.001,4.312,.224,.098)
 for center in [15.28,21.65]:
  ridge(center-1.,center+1.,4.785,.60,.083)
 # The higher central section interrupts the eaves.
 ridge(0.,13.192,12.504,.338,.145)
 ridge(23.874,38.001,12.504,.338,.145)
 ridge(13.192,23.874,13.,.506,.15)
 for center in [2.412,6.202,9.303,12.256,15.259,18.409,21.757,24.858,28.057,31.306,35.490]:
  var half_width:=.787 if center in [2.412,18.409,35.490] else .738
  for height in [5.148,9.237]:
   ridge(center-half_width,center+half_width,height,.296,.091)
  for height in [7.602,11.236]:
   ridge(center-half_width,center+half_width,height,.232,.064)
 facade(Vector3(34.,0,-9.760),Vector3(-.428232,0,-.903669))
 ridge(0.,17.584,6.282,.127,.067)
 ridge(0.,17.584,16.403,.296,.141)
 for center in [1.811,4.537,7.350,10.322,13.153,15.808]:
  for height in [7.082,12.197]:
   ridge(center-.99,center+.99,height,.283,.102)
  for height in [10.442,15.557]:
   ridge(center-1.02,center+1.02,height,.161,.044)
 # Snow along both roof edges and on the two rails of each wooden box.
 # Face each lip outwards to keep the rolled edge on the correct side.
 var coach=Vector3(27.983,0,-18.802)
 var across=Vector3(.43837,0,.89879)
 var axis=Vector3(.89879,0,-.43837)
 for side in [-1.,1.]:
  facade(coach+across*.89*side,across*side)
  ridge(-4.25,4.25,4.027,.179,.088)
  facade(coach+across*.58*side,across*side)
  ridge(-3.39,3.39,4.277,.138,.101)
  for centre in [3.5]:
   facade(coach+axis*centre+across*(-1.723+.37*side),across*side)
   ridge(-.894,.894,1.602,.073,.046)
   facade(coach+axis*(centre+.823*side)-across*1.723,axis*side)
   ridge(-.406,.406,1.602,.075,.039)
 var snow:=StandardMaterial3D.new()
 snow.vertex_color_use_as_albedo=true
 snow.roughness=.91
 snow.metallic_specular=.28
 surface.set_material(snow)
 caps=MeshInstance3D.new()
 caps.name="TW_Sobieski_LedgeSnow"
 caps.mesh=surface.commit()
 # Keep only the movable planter's snow on its own transform.
 # The other planter, tram roof and all facade courses stay in caps.
 surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 surface.set_material(snow)
 count=0
 for side in [-1.,1.]:
  facade(coach-axis*3.5+across*(-1.723+.37*side),across*side)
  ridge(-.894,.894,1.602,.073,.046)
  facade(coach+axis*(-3.5+.823*side)-across*1.723,axis*side)
  ridge(-.406,.406,1.602,.075,.039)
 rims=MeshInstance3D.new()
 rims.name="TW_WestPlanterRim"
 rims.mesh=surface.commit()
 caps.add_child(rims)
 surface=null
 caps.hide()
 world.get_node("K63").add_child(caps)

func align_planter(moved:bool):
 if rims:rims.position=Vector3(.89879,0,-.43837)*1.80 if moved else Vector3.ZERO

func enable(active:bool):
 if is_instance_valid(caps):caps.visible=active

func facade(start:Vector3,normal:Vector3):
 origin=start
 outward=normal.normalized()
 along=outward.cross(Vector3.UP)

func point(p:Vector3,depth:float,h:float,tilt:float,tint:Color):
 surface.set_normal(Vector3.UP*cos(tilt)+outward*sin(tilt))
 surface.set_color(tint)
 surface.add_vertex(p+depth*outward+h*Vector3.UP)
 count+=1

# Five points across a drift. The rolled edge tucks back inside the stone.
# Vary the actual silhouette at several scales, with no animated noise.
func ridge(a:float,b:float,y:float,depth:float,thickness:float):
 var segments:=ceili((b-a)/.19)
 var seed:=y*7.61+a*1.35
 var exposure:=.86+.14*cos(seed)
 for i in range(segments+1):
  var x:=lerpf(a,b,float(i)/segments)
  var p:=origin+x*along+y*Vector3.UP
  var taper:=smoothstep(0.,.26,minf(x-a,b-x))
  var wind:=.91+.25*sin(2.78*x+seed)+.16*cos(7.85*x-seed)+.08*sin(13.51*x+y)
  var h:=thickness*wind*exposure*taper
  var lip:=h*(.34+.12*cos(seed+5.13*x))
  var j:=count
  point(p,.015,h*.71-.005,-.25,Color(.57,.65,.79))
  point(p,depth*.72,h-.005,.06,Color(.91,.95,1.))
  point(p,depth+lip*.48-.007,h*.68-.005,.72,Color(.87,.92,.99))
  point(p,depth+lip-.004,h*.18-.009,1.55,Color(.74,.82,.95))
  point(p,depth-.016,-.013-.65*lip,2.77,Color(.38,.47,.61))
  if i==0:continue
  for k in range(j,j+4):
   for index in [k-5,k-4,k,k,k-4,k+1]:
    surface.add_index(index)
