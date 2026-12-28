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

func roof_strip(start:int,rows:int,staggered:bool=false):
 for k in range(start,start+rows-1):
  if staggered and (k-start)%2==1:
   for idx in [k-rows,k-rows+1,k+1,k-rows,k+1,k]:surface.add_index(idx)
  else:
   for idx in [k-rows,k-rows+1,k,k,k-rows+1,k+1]:surface.add_index(idx)

const PALACE_STONE=preload("res://k63/stonework.gd")

# Local drift on the front slope. Gently skew the wind channels
# with the broad field, rather than repeating identical wave fronts
# from one end of the palace to the other.
func roof_drift(x:float,z:float,field:FastNoiseLite)->Vector2:
 var broad=field.get_noise_2d(.37*x,.53*z)
 var gust=field.get_noise_2d(x*.81+z*.216,z*1.78+broad*1.34)
 var grains=field.get_noise_2d(x*3.13+gust,z*4.74-broad)
 var scour=1.-smoothstep(-7.93,-5.71,z+broad*.57)
 var eaves=smoothstep(-1.6,-.33,z+.24*gust)
 var h=.115+.055*broad+.042*gust+.013*grains-.012*scour+.008*eaves
 var tone=.767+.139*broad+.103*gust+.042*grains-.142*scour+.080*eaves
 if z< -5.3:
  for stack in PALACE_STONE.STACKS:
   if absf(x-stack[0])>2.42:continue
   var dx=x-stack[0]
   var dz=z-stack[1]
   var gap=Vector2(maxf(.0,absf(dx)-stack[2]*.5),maxf(.0,absf(dz)-stack[3]*.5)).length()
   var contact=1.-smoothstep(.0,.48,gap)
   # Warm flashing clears a narrow band. Snow settles out of the
   # prevailing crosswind to one side and downhill of the stack.
   var lee=Vector2((dx-.53-dz*.41)*.84,(dz-.49)*1.21).length()
   var bank=(1.-smoothstep(.16,1.31,lee))*(1.-contact)
   tone*=1.-.39*contact+.057*bank
   h+=.044*bank-.048*contact
 return Vector2(clampf(h,.052,.186),clampf(tone,.34,.979))

# A thin deposit on the windward rims of the metal chimney caps.
# Keep the centres exposed, and tie the edge coordinates to the same
# measured shaft widths and depths used by the zinc work.
func stack_frost(spec:Array,field:FastNoiseLite):
 var x:float=spec[0]
 var z:float=spec[1]
 var w:float=spec[2]*.5+.062
 var d:float=spec[3]*.5+.062
 var y:float=spec[4]
 var first_row=count
 for side in 4:
  var corners=[Vector2(-1,1),Vector2(1,1),Vector2(1,-1),Vector2(-1,-1)]
  var steps=ceili((w if side%2==0 else d)*2./.096)
  for j in range(steps+1):
   if j==0 and side>0:continue
   var uv:Vector2=corners[side].lerp(corners[(side+1)%4],float(j)/steps)
   var up=Vector2(0.,1.) if side%2==0 else Vector2(1.,0.)
   var h=.041+.034*field.get_noise_2d((x+w*uv.x)*2.5,(z+d*uv.y)*2.5)+.011*uv.y
   var start=count
   var normal=(along*uv.x*up.x+outward*uv.y*up.y).normalized()
   for pair in [[-.153,-.006,-.28,.61],[-.084,h*.94,.02,.92],[-.026,h,.12,.95],[.007,h*.58,.97,.85],[.014,-.006,1.68,.74],[-.019,-.017,2.77,.52]]:
    surface.set_normal(Vector3.UP*cos(pair[2])+normal*sin(pair[2]))
    surface.set_color(Color(.82,.88,.99)*pair[3])
    surface.add_vertex(origin+(x+uv.x*(w+pair[0]))*along+(z+uv.y*(d+pair[0]))*outward+(y+pair[1])*Vector3.UP)
    count+=1
   if start>first_row:roof_strip(start,count-start)

func d658_pitch():
 # Fit to both ridge endpoints and the intervening valley triangles.
 # The original terracotta roll has a radius of 101 mm.
 const CUTS=37
 const COLS=144
 var field=FastNoiseLite.new()
 field.seed=658
 field.frequency=1.
 field.fractal_octaves=3
 field.fractal_gain=.47
 for spec in PALACE_STONE.STACKS:stack_frost(spec,field)
 for i in range(COLS+1):
  var x:=lerpf(.04,37.904,i/float(COLS))
  var z:=-8.929+.02115*(x-.04)
  var top:=17.928+.00132*(x-.04)
  var h:=.096+.049*field.get_noise_2d(x*1.47,z)
  var first=count
  roof_sample(x,top+.035,z-.091,.001,-1.36,.71)
  roof_sample(x,top+.093+h*.59,z-.061,.001,-.64,.935)
  roof_sample(x,top+.099+h*.73,z+.01,.001,.12,1.)
  roof_sample(x,top+.073+h*.59,z+.11,.001,.62,.94)
  for j in range(CUTS+1):
   var d:=lerpf(z+.238,-.04,j/float(CUTS))
   # Stagger the internal rows and use the short diagonal. Aligned
   # diagonals made comb-shaped streaks when looking up the pitch.
   var s:=x
   if i>0 and i<COLS and j>0 and j<CUTS:
    s+=(.065 if j%2==1 else -.065)+.035*field.get_noise_2d(x*6.,d*6.)
    d+=.052*field.get_noise_2d(d*5.,x*4.3)
   var drift:=roof_drift(s,d,field)
   # Soft normals follow the local surface gradient. A fixed world
   # footprint keeps the glancing ridge stable while the camera moves.
   var dx=(roof_drift(s+.154,d,field).x-roof_drift(s-.154,d,field).x)/.308
   var dz=(roof_drift(s,d+.154,field).x-roof_drift(s,d-.154,field).x)/.308
   var y:=12.205+.01473*s-.641*d+drift.x
   roof_sample(s,y,d,.01473+dx,atan(.641-dz),drift.y)
  # Ease into the existing horizontal drift along the gutter. Only
  # the higher west wing has a visible vertical line of roof tiles.
  var lip:=12.205+.01473*x+h
  roof_sample(x,lip,.011,.014,1.08,.81)
  roof_sample(x,minf(lip-.033,12.534),.024,.0,1.54,.71)
  roof_sample(x,minf(lip-.086,12.412),-.061,.0,2.83,.56)
  if i>0:roof_strip(first,count-first,true)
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
