extends RefCounted

# Street-side stretch of OSM way 909984879. The two pedestrian passages
# follow nodes 8449237937 and 8449237939. Heights and coping are approximate.
const PATH=[[360.43,-180.51],[362.222,-179.188],[368.939,-173.874],[372.264,-166.592],[374.566,-160.551]]
const GATES=[1,3]
const HALF=.947
const BED=Vector2(382.18,-183.61)
const RADIUS=2.79
var d
var brick
var tile
var coping
var iron
var stone
var earth
var axis
var normal
var yaw
var origin

func build(district):
 d=district
 brick=ShaderMaterial.new()
 brick.shader=preload("res://v660/masonry.gdshader")
 brick.set_shader_parameter("powder",d.a.detail.fields.powder)
 brick.set_shader_parameter("weathered_front",true)
 tile=d.roof_material("a05535")
 coping=d.material("a55036",.76)
 iron=d.material("323132",.51,.49)
 stone=d.material("ad9782",.89)
 earth=d.roof_material("504139")
 for i in range(1,PATH.size()):
  var a=Vector2(PATH[i-1][0],PATH[i-1][1])
  var b=Vector2(PATH[i][0],PATH[i][1])
  var delta=b-a
  var length=delta.length()
  yaw=atan2(-delta.y,delta.x)
  axis=Basis(Vector3.UP,yaw).x
  normal=Basis(Vector3.UP,yaw).z
  origin=Vector3(a.x,0.,a.y)
  var lo=HALF if i-1 in GATES else -.079
  var hi=length-HALF if i in GATES else length+.079
  var top=6.47 if i<=2 else 6.218
  span(lo,hi,top)
  if i in GATES:passage(length,top)
 bed()
 bench(Vector2(387.27,-175.67),-.355)
 bench(Vector2(391.49,-177.24),-.355)

func pos(x,y,z):
 return origin+axis*x+Vector3.UP*y+normal*z

func box(x,y,z,w,h,depth,m,tilt=0.):
 d.box(pos(x,y,z),Vector3(w,h,depth),m,yaw,Color.WHITE,tilt)

func cap(x,w,top):
 for s in [-1,1]:
  box(x,top+.128,s*.241,w,.092,.592,tile,s*.432)
  box(x,top+.007,s*.49,w,.063,.078,coping)
 box(x,top+.265,0.,w,.103,.155,coping)

func span(lo,hi,top):
 var width=hi-lo
 var x=(lo+hi)*.5
 var floor_y=2.19
 var center=(floor_y+top)*.5
 box(x,center,0.,width,top-floor_y,.788,brick)
 box(x,top-.154,0.,width,.21,.866,brick)
 box(x,top-.037,0.,width,.073,.907,coping)
 box(x,2.764,0.,width,1.142,.869,brick)
 var wall=d.barrier(pos(x,center,0.),Vector3(width,top-floor_y,.788))
 wall.rotation.y=yaw
 wall.set_meta("square_obstacle","wall")
 cap(x,width+.017,top)

func passage(x,top):
 var foot=pos(x,0.,0.)
 var spring=d.height(foot.x,foot.z)+2.23
 # Real opening below the lintel. Neither collision nor a plinth spans the path.
 for j in 17:
  var offset=(j-8)*2.*HALF/17.
  var rise=.433*sqrt(maxf(0.,1.-pow(offset/HALF,2.)))
  var low=spring+rise
  box(x+offset,(low+top)*.5,0.,2.*HALF/17.+.001,top-low,.79,brick)
  for s in [-1,1]:
   d.box(pos(x+offset,low+.087,s*.419),Vector3(.108,.214,.114),coping,yaw,Color.WHITE,0.,-.48*offset)
 for s in [-1,1]:
  box(x+s*(HALF+.109),(spring+2.35)*.5,0.,.236,spring-2.35,.914,brick)
  box(x+s*(HALF+.109),spring-.016,0.,.298,.095,.973,stone)
 cap(x,2.*HALF+.061,top)

func bed():
 # Bed and brick edging follow the slight slope across the snowy square.
 var center=Vector3(BED.x,d.height(BED.x,BED.y),BED.y)
 var ring=MeshInstance3D.new()
 var disk=CylinderMesh.new()
 disk.top_radius=RADIUS-.069
 disk.bottom_radius=RADIUS-.069
 disk.height=.329
 disk.radial_segments=72
 ring.mesh=disk
 ring.material_override=earth
 ring.position=center-Vector3.UP*.038
 ring.visibility_range_end=120.
 d.add_child(ring)
 var bed_body=StaticBody3D.new()
 var collider=CollisionShape3D.new()
 var cylinder=CylinderShape3D.new()
 cylinder.radius=RADIUS+.082
 cylinder.height=.33
 collider.shape=cylinder
 d.add_child(bed_body)
 bed_body.add_child(collider)
 bed_body.position=center+Vector3.UP*.024
 bed_body.set_meta("square_obstacle","bed")
 for j in 96:
  var angle=j*TAU/96.
  var edge=center+Basis(Vector3.UP,angle).z*RADIUS
  edge.y=center.y+.026
  d.box(edge,Vector3(.172,.332,.189),coping,angle,Color.WHITE.darkened(.033*(j%4)))

func bench(point,angle):
 origin=Vector3(point.x,d.height(point.x,point.y),point.y)
 yaw=angle
 axis=Basis(Vector3.UP,yaw).x
 normal=Basis(Vector3.UP,yaw).z
 var wood=d.material("73442c",.69)
 for side in [-1,1]:
  box(.819*side,.174,0.,.169,.485,.581,stone)
  box(.819*side,.595,.213,.069,.613,.061,iron)
 for i in 5:box(0.,.438,i*.107-.214,2.341,.069,.093,wood)
 for i in 3:box(0.,.604+.123*i,.165,2.341,.106,.056,wood)
 var body=d.barrier(pos(0.,.287,0.),Vector3(2.321,.589,.53))
 body.rotation.y=angle
 body.set_meta("square_obstacle","seat")
 var back=d.barrier(pos(0.,.739,.176),Vector3(2.341,.34,.076))
 back.rotation.y=angle
 back.set_meta("square_obstacle","back")

# Wałowa 47. Preserve the survey roof, no speculative doors or windows.
# The wall carries an original illustration. The planting is approximate.
static func gable(town,mid,lateral,outward,width,angle,low,high):
 preload("res://v660/square_gable.gd").build(town,mid,lateral,outward,width,angle,low,high)
 var curb=town.material("937662",.88)
 var bed_width=width-.83
 var ground=town.height(mid.x,mid.z)
 town.box(mid+outward*.783+Vector3.UP*(ground+.047),Vector3(bed_width,.406,1.345),curb,angle)
 town.box(mid+outward*.824+Vector3.UP*(ground+.262),Vector3(bed_width-.069,.053,1.241),town.material("493c2e",.94),angle)
 var barrier=town.barrier(mid+outward*.781+Vector3.UP*(ground+1.052),Vector3(bed_width,2.351,1.332))
 barrier.rotation.y=angle
 barrier.name="E093_Planting"
 # A single batch of upright, overlapping sprays. No dependence on global RNG.
 var count=19
 var sprays=11
 var clump=SphereMesh.new()
 clump.radius=1.
 clump.height=2.
 clump.radial_segments=9
 clump.rings=5
 var leaves=StandardMaterial3D.new()
 leaves.vertex_color_use_as_albedo=true
 leaves.vertex_color_is_srgb=true
 leaves.albedo_color=Color("929c84")
 leaves.roughness=.94
 clump.material=leaves
 var batch=MultiMesh.new()
 batch.transform_format=MultiMesh.TRANSFORM_3D
 batch.use_colors=true
 batch.mesh=clump
 batch.instance_count=count*sprays
 var bush_rng=RandomNumberGenerator.new()
 bush_rng.seed=470093
 for i in count:
  var h=bush_rng.randf_range(2.12,2.739)
  var base_pos=lateral*((i+.5)/count-.5)*bed_width+outward*bush_rng.randf_range(-.058,.058)
  var green=Color("244332").lerp(Color("595934"),bush_rng.randf())
  if i==3:green=Color("55362c")
  for j in sprays:
   var rotation=TAU*j/5.+i*.339
   var side=Vector3(cos(rotation),0.,sin(rotation))
   var upper=j>5
   var radius=.356 if j==0 else (.147 if upper else .193)
   var extent=h*(.5 if j==0 else (.291 if upper else .331))
   var center=base_pos+Vector3.UP*(h*(.474 if j==0 else (.63 if upper else .307)))
   var tilt=Basis.IDENTITY
   if j>0:
    center+=side*(.142 if upper else .247)
    tilt=Basis(Vector3.UP.cross(side),bush_rng.randf_range(.025,.121))
   var shape=tilt*Basis.from_scale(Vector3(radius,extent,radius))
   batch.set_instance_transform(i*sprays+j,Transform3D(shape,center))
   batch.set_instance_color(i*sprays+j,green.lightened(bush_rng.randf_range(.0,.046)))
 var hedge=MultiMeshInstance3D.new()
 hedge.name="E093_Hedge"
 hedge.multimesh=batch
 hedge.position=mid+outward*.785+Vector3.UP*(ground+.266)
 hedge.visibility_range_end=156.
 town.add_child(hedge)

 # Clipped front row. Overlapping crowns share one draw call and the bed collider.
 var cut=MultiMesh.new()
 cut.transform_format=MultiMesh.TRANSFORM_3D
 cut.use_colors=true
 cut.mesh=clump
 cut.instance_count=95
 for j in cut.instance_count:
  var h=bush_rng.randf_range(.273,.319)
  var p=lateral*((j+.5)/cut.instance_count-.5)*(bed_width-.204)
  p+=Vector3.UP*(h-.034)+outward*bush_rng.randf_range(-.019,.019)
  cut.set_instance_transform(j,Transform3D(Basis(Vector3.UP,angle).scaled_local(Vector3(.223,h,.197)),p))
  cut.set_instance_color(j,Color("4a762a").lerp(Color("61813b"),bush_rng.randf()))
 var border=MultiMeshInstance3D.new()
 border.name="E093_FrontRow"
 border.multimesh=cut
 border.position=mid+outward*1.217+Vector3.UP*(ground+.266)
 border.visibility_range_end=121.
 town.add_child(border)
