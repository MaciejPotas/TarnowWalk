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

var base_mesh:ArrayMesh
var fitted_mesh:ArrayMesh

# Keep the F9 reference profile at the original 28.057 m axis.
# Swap immutable meshes without another draw call or a rebuild on F9.
func fixed_snow(snow:Material,fitted:bool)->ArrayMesh:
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
 if fitted:d658_pitch()
 for center in [2.412,6.202,9.303,12.256,15.259,18.409,21.757,24.858,28.273 if fitted else 28.057,31.306,35.490]:
  var half_width:=.787 if center in [2.412,18.409,35.490] else .738
  for height in [5.148,9.237]:
   if fitted:palace_frost(center,half_width,height,true)
   else:ridge(center-half_width,center+half_width,height,.296,.091)
  for height in [7.602,11.236]:
   if fitted:palace_frost(center,half_width,height,false)
   else:ridge(center-half_width,center+half_width,height,.232,.064)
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
 surface.set_material(snow)
 return surface.commit()

func setup(world):
 if is_instance_valid(caps):return
 var snow:=StandardMaterial3D.new()
 snow.vertex_color_use_as_albedo=true
 snow.roughness=.91
 snow.metallic_specular=.28
 base_mesh=fixed_snow(snow,false)
 fitted_mesh=fixed_snow(snow,true)
 caps=MeshInstance3D.new()
 caps.name="TW_Sobieski_LedgeSnow"
 caps.mesh=base_mesh
 # Keep only the movable planter's snow on its own transform.
 # The other planter, tram roof and all facade courses stay in caps.
 surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 surface.set_material(snow)
 count=0
 var coach=Vector3(27.983,0,-18.802)
 var across=Vector3(.43837,0,.89879)
 var axis=Vector3(.89879,0,-.43837)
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
 var target=fitted_mesh if moved else base_mesh
 if caps and caps.mesh!=target:caps.mesh=target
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

# The original stone ledges (D658 surfaces 8/9) reach 180 and 155 mm.
# Below each one a second, bevelled fillet projects by another 32 or
# 38 mm, starting 23 mm below the top. Turn the snow underneath into
# the *upper* course instead of suspending an open strip beyond it.
func palace_frost(center:float,half:float,y:float,sill:bool):
 var edge:=.180 if sill else .155
 var spread:=.017 if sill else .014
 var thickness:=.079 if sill else .057
 var start:=center-half+.007
 var end:=center+half-.007
 var seed:=y*7.61+start*1.35
 var exposure:=.86+.14*cos(seed)
 var cuts:=ceili((end-start)/.102)
 for i in range(cuts+1):
  var x:=lerpf(start,end,float(i)/cuts)
  var p:=origin+x*along+y*Vector3.UP
  var taper:=smoothstep(.0,.175,minf(x-start,end-x))
  var wind:=.91+.25*sin(2.78*x+seed)+.16*cos(7.85*x-seed)+.08*sin(13.51*x+y)
  var h:=thickness*wind*exposure*taper
  var lip:=(spread+.005*sin(seed+x*6.28))*taper
  var toe:=edge-.009+taper*.009
  var first=count
  # The first and last sections run fully into the stone. The
  # curved underside remains visible from the pavement below.
  point(p,.023,-.010,-.33,Color(.42,.52,.67))
  point(p,.078,h*.78-.006,-.17,Color(.68,.77,.89))
  point(p,edge-.029,h-.005,.06,Color(.91,.95,1.))
  point(p,toe+lip*.62,h*.66-.005,.70,Color(.87,.92,.99))
  point(p,toe+lip,h*.19-.007,1.39,Color(.79,.86,.96))
  point(p,toe+lip*.89,-.013-.20*lip,1.86,Color(.63,.72,.87))
  point(p,toe+lip*.34,-.024-.18*lip,2.38,Color(.48,.57,.72))
  point(p,edge-.017,-.029,2.92,Color(.31,.38,.51))
  if i>0:roof_strip(first,count-first)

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

# The survey sees the entire front pitch, almost edge-on, from beside
# the tram. The original "palace tiles" have no district snow pass.
# Follow D658/7 under the same visibility switch as all the other snow.
# Rows run from the back of the roll to the eaves. All offsets are in
# the local palace frame, so the colour and drift stay still when walking.
func roof_sample(x:float,y:float,z:float,slope:float,tilt:float,tone:float):
 var normal=(Vector3.UP-along*slope).normalized()
 surface.set_normal((normal*cos(tilt)+outward*sin(tilt)).normalized())
 surface.set_color(Color(.802,.873,.975)*tone)
 surface.add_vertex(origin+x*along+y*Vector3.UP+z*outward)
 count+=1

func roof_strip(start:int,rows:int):
 for k in range(start,start+rows-1):
  for idx in [k-rows,k-rows+1,k,k,k-rows+1,k+1]:
   surface.add_index(idx)

func d658_pitch():
 # Fit to both ridge endpoints and the intervening valley triangles.
 # The original terracotta roll has a radius of 101 mm.
 const CUTS=19
 for i in 97:
  var x:=lerpf(.04,37.904,i/96.)
  var z:=-8.929+.02115*(x-.04)
  var top:=17.928+.00132*(x-.04)
  var h:=.096+.021*sin(x*2.7)+.008*cos(x*8.2)
  var first=count
  roof_sample(x,top+.035,z-.091,.001,-1.36,.71)
  roof_sample(x,top+.093+h*.59,z-.061,.001,-.64,.935)
  roof_sample(x,top+.099+h*.73,z+.01,.001,.12,1.)
  roof_sample(x,top+.073+h*.59,z+.11,.001,.62,.94)
  for j in range(CUTS+1):
   var d:=lerpf(z+.238,-.04,j/float(CUTS))
   var drift:=.023*sin(3.1*d+.23*x)+.016*cos(d*6.6+x*.71)+.011*sin(9.1*x-1.6*d)
   var lee:=.5+.5*cos(.94*x+.47*d)
   var depth:=h+.024*lee+drift
   var y:=12.205+.01473*x-.641*d+depth
   var slope:=.01473+.0053*cos(3.1*d+.23*x)-.0114*sin(d*6.6+x*.71)
   # Wind scour between the ridge and gutter exposes a darker crust.
   # The lee above the last row catches a thicker, brighter drift.
   var crust:=.047*cos(d*4.4+.22*sin(x))+.023*sin(3.21*x+.83*d)
   var scour:=.134*(1.-smoothstep(-7.95,-5.71,d))
   var eaves:=.085*smoothstep(-1.6,-.33,d)
   var tint:=.731+.069*lee+drift*1.21+crust-scour+eaves
   roof_sample(x,y,d,slope,.57+.046*sin(3.1*d+.23*x),tint)
  # Ease into the existing horizontal drift along the gutter. Only
  # the higher west wing has a visible vertical line of roof tiles.
  var lip:=12.205+.01473*x+h
  roof_sample(x,lip,.011,.014,1.08,.81)
  roof_sample(x,minf(lip-.033,12.534),.024,.0,1.54,.71)
  roof_sample(x,minf(lip-.086,12.412),-.061,.0,2.83,.56)
  if i>0:roof_strip(first,count-first)
 # Both sloping sides of the central pediment end at a common summit.
 # This short, rolled lip is in front of the plaster, not a projected
 # bright stripe, and returns into the 375 mm deep upper course.
 for side in [[12.995,13.541,18.459,15.904],[18.459,15.904,24.12,13.541]]:
  var slope:float=(side[3]-side[1])/(side[2]-side[0])
  for i in 33:
   var x:=lerpf(side[0],side[2],i/32.)
   var y:=lerpf(side[1],side[3],i/32.)
   var h:=.093+.017*cos(4.64*x)+.012*sin(9.12*x)
   var first=count
   roof_sample(x,y-.018,.014,slope,-.60,.66)
   roof_sample(x,y+h*.96,.153,slope,-.07,.91)
   roof_sample(x,y+h,.35,slope,.15,1.)
   roof_sample(x,y+h*.61,.394,slope,.75,.91)
   roof_sample(x,y+.005,.408,slope,1.46,.83)
   roof_sample(x,y-.034,.361,slope,2.81,.59)
   if i>0:roof_strip(first,count-first)

 # Fold over the 52 cm western valley apron without crossing the
 # painted front of the pediment. Return beneath the adjoining tiles.
 for i in 7:
  var x:=lerpf(24.109,24.731,i/6.)
  # Roll around the mitre onto the projecting 375 mm cornice.
  var bend:=1.-smoothstep(24.109,24.285,x)
  var y:=13.586-(x-24.133)*.31-.042*bend
  var h:=.091+.017*cos(4.64*x)+.012*sin(9.12*x)
  var first=count
  roof_sample(x,y-.07,-1.421,-.31,-.68,.56)
  roof_sample(x,y+.048,-1.318,-.31,-.21,.78)
  roof_sample(x,y+.063,-.619,-.31,-.02,.82)
  roof_sample(x,y+h,-.074,-.31,.08,.91)
  roof_sample(x,y+h*.89,.024+.309*bend,-.31,.33,.93)
  roof_sample(x,y+h*.32,.085+.326*bend,-.31,1.08,.88)
  roof_sample(x,y-.026,.055+.303*bend,-.31,2.52,.62)
  if i>0:roof_strip(first,count-first)
