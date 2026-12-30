extends RefCounted

# Krakowska 48, OSM 1570125472. Front and door from the city photograph
# "Przerwa techniczna w otwarciu kasy ZDiK". +Z faces the stop.
const X=-666.5655
const Z=454.09625
const YAW=-2.49330937
var orient=Basis(Vector3.UP,YAW)
const ID="osm-1570125472"
var d
var origin
var wood
var steel
var finish
var glaze
var navy
var warm
var body

func in_booth(p):
 var v=orient.transposed()*(p-Vector3(X,-12.846,Z))
 return v.x> -1.93 and v.x<2.61 and absf(v.z)<1.50 and v.y> -.29 and v.y<3.6

func retire(world):
 var rows=retire_parts(world,["render650_1590","roof650_8","wall650_1590"],in_booth)
 print("TW660 Planty retired ",JSON.stringify(rows))

static func retire_parts(world,parts,belongs:Callable):
 var rows={}
 for node in world.get_node("Krakowska").get_children():
  if not node is MeshInstance3D or not node.mesh or not node.visible:continue
  var name0=str(node.name)
  if name0 not in parts:continue
  var rebuilt=ArrayMesh.new()
  var cut=0
  var retained=0
  for i in node.mesh.get_surface_count():
   var arr=node.mesh.surface_get_arrays(i)
   var vertices=arr[Mesh.ARRAY_VERTEX]
   var ids=arr[Mesh.ARRAY_INDEX]
   if ids==null or ids.is_empty():ids=PackedInt32Array(range(vertices.size()))
   var keep=PackedInt32Array()
   var eligible={}
   for j in vertices.size():
    if belongs.call(node.to_global(vertices[j])):eligible[j]=true
   for j in range(0,ids.size(),3):
    if eligible.has(ids[j]) and eligible.has(ids[j+1]) and eligible.has(ids[j+2]):
     cut+=1
    else:
     for k in 3:keep.append(ids[j+k])
   retained+=keep.size()
   if keep.is_empty():continue
   arr[Mesh.ARRAY_INDEX]=keep
   rebuilt.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
   rebuilt.surface_set_material(rebuilt.get_surface_count()-1,node.mesh.surface_get_material(i))
  if cut==0:continue
  if retained==0:node.hide()
  else:node.mesh=rebuilt
  var collision_count=0
  for shape in node.find_children("*","CollisionShape3D",true,false):
   if not shape.shape is ConcavePolygonShape3D:continue
   var corners=shape.shape.get_faces()
   var kept=PackedVector3Array()
   for j in range(0,corners.size(),3):
    if belongs.call(shape.to_global(corners[j])) and belongs.call(shape.to_global(corners[j+1])) and belongs.call(shape.to_global(corners[j+2])):
     collision_count+=1
    else:
     for i in 3:kept.append(corners[j+i])
   if kept.is_empty():shape.disabled=true
   elif kept.size()!=corners.size():
    var changed=shape.shape.duplicate()
    changed.set_faces(kept)
    shape.shape=changed
  rows[name0]=[cut,collision_count]
 return rows

func box(x,y,z,w,h,depth,mat,color=Color.WHITE):
 d.box(origin+orient*Vector3(x,y,z),Vector3(w,h,depth),mat,YAW,color)

func caption(value,x,y,z,size):
 var label=Label3D.new()
 label.text=value
 label.modulate=Color("f7f5e7")
 label.font_size=72
 label.pixel_size=size/72.
 label.outline_size=0
 label.rotation.y=YAW
 label.position=origin+orient*Vector3(x,y,z)
 label.visibility_range_end=52.
 d.add_child(label)

func build(district):
 d=district
 origin=Vector3(X,preload("res://v660/promenade.gd").floor_sample(d,Vector3(X,0.,Z))+.052,Z)
 retire(d.get_parent())
 body=d.barrier(origin+Vector3.UP*1.345,Vector3(3.472,2.95,1.784))
 body.name="Lot_"+ID
 body.rotation.y=YAW
 wood=d.material("ffffff",.49)
 steel=d.material("2b333d",.35,.55)
 finish=d.material("d5d0c4",.67)
 navy=d.material("21416a",.59)
 warm=d.material("ffedc5",.65)
 warm.emission_enabled=true
 warm.emission=Color("ffdaa2")
 warm.emission_energy_multiplier=1.6
 glaze=d.material("81969a",.105,.18)
 glaze.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 glaze.albedo_color=Color(.44,.55,.63,.235)
 glaze.cull_mode=BaseMaterial3D.CULL_BACK
 # Enclosed plinth, interior ceiling and a thin folded cap.
 box(0.,-.052,0.,3.472,.27,1.784,steel)
 box(0.,.079,0.,3.42,.022,1.748,finish)
 box(0.,2.518,0.,3.463,.112,1.77,finish)
 box(0.,2.72,0.,3.535,.312,1.878,wood,Color("824327"))
 box(0.,2.893,0.,3.586,.043,1.91,steel)
 box(0.,2.926,0.,3.5,.04,1.818,d.roof_material("5a5955"))
 box(0.,2.51,.891,3.54,.095,.147,steel)
 box(0.,2.51,0.,3.53,.1,1.83,steel)
 var back=MeshInstance3D.new()
 back.name="Envelope"
 back.mesh=BoxMesh.new()
 back.mesh.size=Vector3(3.469,2.518,.133)
 back.mesh.material=finish
 back.position=Vector3(0.,1.26-1.345,-.826)
 body.add_child(back)
 box(-1.658,1.258,0.,.126,2.524,1.769,finish)
 var pigments=["864826","844322","914e2b","9b5531","8c4827","844225"]
 for j in 59:
  var x=(j-29)*.059
  var tone=Color(pigments[(j*5+j/7)%6])
  box(x,1.285,-.906,.057,2.578,.057,wood,tone)
  box(x,2.719,.945,.058,.312,.019,wood,tone)
 for j in 30:
  var z=(j-14.5)*.061
  var tone=Color(pigments[(j*5+j/3)%6])
  box(-1.749,1.251,z,.066,2.531,.059,wood,tone)
  if j<10:box(1.727,1.262,z,.085,2.539,.059,wood,tone)
 for j in 5:box(-1.635+j*.059,1.284,.91,.057,2.594,.136,wood,Color(pigments[j]))
 # Glazing and two printed leaves facing the bus stop.
 for x in [-1.354,-.603,.151,.907,1.664]:
  box(x,1.273,.84,.079,2.401,.129,steel)
  box(x,1.273,.911,.054,2.398,.022,wood,Color("a25b31"))
 for y in [.129,2.402]:
  box(.155,y,.838,3.092,.09,.13,steel)
  box(.155,y,.914,3.09,.064,.03,wood,Color("b26b39"))
 for x in [-.98,-.226,.529,1.285]:
  box(x,1.268,.848,.703,2.208,.016,navy if x<0. else glaze)
 caption("KASA",-.98,2.113,.865,.216)
 caption("ZARZĄD DRÓG",-.98,.598,.865,.083)
 caption("I KOMUNIKACJI",-.98,.48,.865,.079)
 caption("W TARNOWIE",-.98,.363,.865,.082)
 caption("ZDiK",-.98,1.401,.865,.177)
 for y in [1.207,1.563]:box(-.98,y,.862,.419,.01,.004,finish)
 for i in 3:
  for j in 8:
   var x=-.226+(i-1)*.201
   var y=.33+j*.264+(i%2)*.082
   box(x,y,.859,.088,.051,.003,finish,Color("99aebc"))
   box(x,y+.008,.862,.06,.021,.003,navy)
   for side in [-1,1]:box(x+side*.025,y-.029,.861,.014,.014,.003,finish)
 # Right-hand glazed door, fixed pull handle and weather seals.
 for z in [-.279,.836]:
  box(1.68,1.268,z,.118,2.425,.111,steel)
  box(1.749,1.259,z,.044,2.346,.078,wood,Color("854420"))
 for z in [-.18,.74]:box(1.697,1.258,z,.074,2.252,.102,wood,Color("aa5d30"))
 for y in [.154,2.34]:box(1.697,y,.28,.089,.148,1.046,wood,Color("9d552e"))
 box(1.678,1.25,.28,.021,2.044,.829,glaze)
 box(1.696,1.58,.28,.009,.256,.197,finish)
 for i in 5:box(1.702,1.663-.029*i,.28,.004,.012,.141 if i==0 else .104,navy)
 box(1.813,1.103,.745,.032,.331,.033,steel)
 for y in [.961,1.246]:box(1.772,y,.745,.104,.024,.024,steel)
 box(1.623,1.203,-.605,.124,2.505,.622,finish)
 box(1.436,2.728,.981,.153,.197,.082,steel)
 box(1.436,2.728,1.028,.116,.159,.033,warm)
 # Counter, cabinets, chair and lamps visible through the clear leaves.
 box(-.308,.565,.373,2.581,.97,.55,wood,Color("825035"))
 box(-.308,1.079,.371,2.69,.062,.676,finish)
 for i in 6:
  box(-1.375+i*.41,.562,.654,.382,.847,.035,wood,Color("ad744b"))
 box(.464,1.345,.353,.437,.289,.055,steel)
 box(.464,1.17,.353,.049,.153,.053,steel)
 box(.464,1.123,.352,.248,.021,.162,steel)
 box(.532,.672,-.368,.446,.09,.442,steel)
 box(.532,.941,-.592,.429,.534,.066,steel)
 box(.532,.364,-.368,.069,.621,.071,steel)
 for x in [-.71,.72]:box(x,2.43,.133,.821,.034,.132,warm)
 box(-.616,3.082,-.296,.89,.395,.443,finish)
 for j in 8:box(-.616,2.96+j*.035,-.068,.734,.014,.018,steel)
 print("TW660 Planty base ",JSON.stringify([origin.x,origin.y,origin.z,YAW]))
 preload("res://v660/planty_stop.gd").new().build(self)

static func inspect(world,space,d):
 var obj=d.get_node("Lot_"+ID)
 var origin0=obj.global_position-Vector3.UP*1.345
 var checks=[]
 var ground=preload("res://v660/promenade.gd")
 var q=PhysicsRayQueryParameters3D.new()
 q.collision_mask=1
 for point in [[0.,.892,0.,1.,1.62],[0.,-.892,0.,-1.,1.62],[1.736,0.,1.,0.,.78],[-1.736,0.,-1.,0.,.78]]:
  var norm=obj.global_basis*Vector3(point[2],0.,point[3])
  var axis=norm.cross(Vector3.UP)
  var center=origin0+obj.global_basis*Vector3(point[0],0.,point[1])
  var casts=[]
  for j in range(-8,9):
   var a=center+axis*point[4]*j/8.
   for y in [.29,1.41,2.35]:
    var u=a+Vector3.UP*y
    q.from=u+norm*.47
    q.to=u-norm*.08
    var hit=space.intersect_ray(q)
    casts.append([str(world.get_path_to(hit.collider)),hit.position.distance_to(u),hit.normal.dot(norm)] if hit else null)
  checks.append(casts)
 var entries=[]
 for i in [-1,0,1]:
  var ground_y=[]
  var obstacles=[]
  for offset in [.27,.64,1.01,1.38,1.75]:
   var a=origin0+obj.global_basis*Vector3(1.736+offset,0.,.28+i*.32)
   a.y=ground.floor_sample(d,a)
   q.from=a+Vector3.UP*.43
   q.to=a-Vector3.UP*.43
   var hit=space.intersect_ray(q)
   ground_y.append([hit.position.y,hit.normal.y] if hit else null)
  for y in [.35,1.65]:
   q.from=origin0+obj.global_basis*Vector3(3.52,y,.28+i*.32)
   q.to=origin0+obj.global_basis*Vector3(1.92,y,.28+i*.32)
   var hit=space.intersect_ray(q)
   obstacles.append(str(world.get_path_to(hit.collider)) if hit else "")
  entries.append([ground_y,obstacles])
 print("TW660 Planty checks ",JSON.stringify([checks,entries]))
