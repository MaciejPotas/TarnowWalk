extends RefCounted

# Fixtures are shared meshes. Their placement is measured against the actual
# road surface, including its crossfall, rather than a fixed world plane.
const G=preload("res://v660/models.gd")
const Ground=preload("res://v660/promenade.gd")
const IRON=Color("343937")
const RUST=Color("725340")
const RIM=Color("636765")
const WOOD=Color("965735")
const OAK=Color("ae7748")
const VOID=Color("171a19")
const BRASS=Color("a49264")
var d
var m=G.new()
var parts
func cover():
 m.group="Sewer"
 m.tube(Vector3.DOWN*.056,Vector3.UP*.004,.356,RIM,2,36)
 m.tube(Vector3.ZERO,Vector3.UP*.008,.331,VOID,1,36)
 m.tube(Vector3.ZERO,Vector3.UP*.012,.312,IRON,2,36)
 for r in [.302,.246,.125,.082]:m.ring(Vector3.UP*.014,Vector3.UP,r,.007,RIM,2,32)
 for j in 28:
  var basis=Basis(Vector3.UP,TAU*j/28.)
  for i in [0,1,2]:
   var p=basis*Vector3(0.,.016,.158+.048*i)
   m.box(p,Vector3(.022,.008,.035),RIM if j%5!=0 else RUST,2,0.,basis)
 for side in [-1,1]:
  m.box(Vector3(side*.276,.017,0.),Vector3(.033,.011,.077),VOID)
  m.tube(Vector3(side*.053,.012,.0),Vector3(side*.053,.021,0.),.013,BRASS,2,8)
 m.group="Drain"
 m.box(Vector3.DOWN*.019,Vector3(.714,.062,.413),IRON,2,.014)
 m.box(Vector3.UP*.014,Vector3(.63,.012,.34),VOID)
 for i in 12:
  m.box(Vector3((i-5.5)*.052,.021,0.),Vector3(.025,.025,.351),RIM if i%4!=3 else RUST,2)
 m.box(Vector3.UP*.03,Vector3(.683,.012,.019),IRON,2)
func furniture():
 m.group="Bench"
 for s in [-1,1]:
  var x=s*.743
  var a=Vector3(x,.396,.211)
  var b=Vector3(x,.396,-.229)
  m.tube(a,b,.039,IRON,2)
  m.tube(b,Vector3(x,.882,-.359),.027,IRON,2)
  m.tube(Vector3(x,.389,-.175),Vector3(x,-.151,-.213),.036,IRON,2)
  m.tube(Vector3(x,.389,.166),Vector3(x,-.151,.221),.036,IRON,2)
  m.tube(Vector3(x,.39,.148),Vector3(x,.623,.111),.023,IRON,2)
  m.tube(Vector3(x,.623,.111),Vector3(x,.623,-.282),.023,IRON,2)
  m.ring(Vector3(x,.234,0.),Vector3.RIGHT,.15,.014,IRON,2,16)
  for side in [-1,1]:
   m.box(Vector3(x,.026,.204*side),Vector3(.14,.059,.139),RIM,2,.014)
 m.tube(Vector3(-.74,.281,-.012),Vector3(.74,.281,-.012),.027,IRON,2)
 for i in 6:
  var z=(i-2.5)*.081
  m.box(Vector3(0.,.459,z),Vector3(1.848,.054,.071),WOOD.lerp(OAK,i*.167),1,.009)
  for s in [-1,1]:m.tube(Vector3(s*.743,.484,z),Vector3(s*.743,.491,z),.009,RIM,2)
 for i in 4:
  var p=Vector3(0.,.561+.092*i,-.229-.024*i)
  m.box(p,Vector3(1.843,.081,.051),OAK.lerp(WOOD,i*.27),1,.009,Basis(Vector3.RIGHT,-.253))
  for s in [-1,1]:
   m.tube(p+Vector3(.744*s,0.,.014),p+Vector3(.744*s,0.,.034),.011,RIM,2)
 m.group="Bin"
 m.tube(Vector3.DOWN*.12,Vector3.UP*.29,.066,IRON,2)
 m.tube(Vector3.UP*.014,Vector3.UP*.039,.172,RIM,2,18)
 m.tube(Vector3.UP*.145,Vector3.UP*.691,.183,IRON,2,24)
 m.tube(Vector3.UP*.687,Vector3.UP*.696,.166,VOID,1,24)
 for i in 20:
  var basis=Basis(Vector3.UP,TAU*i/20.)
  m.box(basis*Vector3(0.,.429,.184),Vector3(.049,.532,.021),WOOD if i%3==0 else OAK,1,0.,basis)
 for y in [.196,.662,.712]:
  m.ring(Vector3.UP*y,Vector3.UP,.196,.016,IRON,2,28)
 for s in [-1,1]:
  m.tube(Vector3(.192*s,.656,0.),Vector3(.192*s,.884,0.),.016,IRON,2)
 m.tube(Vector3.UP*.878,Vector3.UP*.907,.228,IRON,2,24)
 m.ring(Vector3.UP*.902,Vector3.UP,.211,.009,RIM,2)
func lamp():
 m.group="Lantern"
 for band in [[-.24,.26,.139],[.26,.34,.116],[.34,.86,.084],[.86,4.7,.062],[4.67,4.75,.109],[4.75,4.86,.091]]:
  m.tube(Vector3.UP*band[0],Vector3.UP*band[1],band[2],IRON,2,12)
 for y in [.36,.81,.9,4.41,4.74]:
  m.ring(Vector3.UP*y,Vector3.UP,.088,.014,RIM,2,12)
 m.tube(Vector3.UP*4.793,Vector3(0.,5.334,.735),.027,IRON,2)
 m.tube(Vector3.UP*4.285,Vector3(0.,5.296,.735),.019,IRON,2)
 m.ring(Vector3(0.,4.887,.274),Vector3.RIGHT,.151,.021,IRON,2,18)
 m.tube(Vector3(0.,5.337,.723),Vector3(0.,5.362,1.336),.041,IRON,2)
 m.tube(Vector3(0.,5.366,1.214),Vector3(0.,5.05,1.214),.044,IRON,2)
 m.tube(Vector3(0.,5.041,1.214),Vector3(0.,5.164,1.214),.267,IRON,2,16)
 m.tube(Vector3(0.,4.876,1.214),Vector3(0.,5.039,1.214),.193,Color("ffd49b"),4,16)
func spawn(key,p,yaw,collide=null):
 var fixture=G._add(d,key,parts[key],94. if key=="Lantern" else 61.)
 fixture.position=p
 fixture.rotation.y=yaw
 fixture.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 if collide!=null:
  var body=d.barrier(p+Vector3.UP*collide.y*.483,collide)
  body.rotation.y=yaw
  body.name="Street_"+key
 return fixture
func build(parent):
 d=parent
 cover()
 furniture()
 lamp()
 var crossings=preload("res://v660/crossings.gd")
 crossings.build(m)
 parts=m.bake()
 crossings.install(self)
 # Separate the fixture material from headlights, which use the same mesh builder.
 var lantern=parts["Lantern"]
 for surface in lantern.get_surface_count():
  var material=lantern.surface_get_material(surface)
  if material is StandardMaterial3D and material.emission_enabled:
   var copy=material.duplicate()
   d.street_glass.append([copy,copy.emission_energy_multiplier,copy.albedo_color])
   lantern.surface_set_material(surface,copy)
 var ways=JSON.parse_string(FileAccess.get_file_as_string("res://v660/ways.json"))
 var rings=JSON.parse_string(FileAccess.get_file_as_string("res://v660/parcels.json"))
 var sampler=preload("res://v660/axes.gd")
 for key in ["P1","P2","P3","P5","P6","P7","P9","P10"]:
  var walk=key=="P9" or key=="P10"
  var points=[]
  var length=0.
  for q in ways[key][2]:
   var p=Vector3(q[0],0.,q[1])
   if points.size():length+=points[-1].distance_to(p)
   points.append(p)
  for j in range(10,ceili(length)-5,23):
   var c=sampler.along(points,j)
   var axis=(sampler.along(points,j+.5)-sampler.along(points,j-.5)).normalized()
   var front=Vector3(-axis.z,0.,axis.x)
   var side=1. if j%2==0 else -1.
   var yaw=atan2(-axis.z,axis.x)
   if walk:
    if j<30 or j%2==0:continue
    var back=-front*signf(axis.x)
    var bench=c+back*2.554
    bench.y=Ground.floor_sample(d,bench)
    var bin=bench+axis*1.447
    bin.y=Ground.floor_sample(d,bin)
    var heading=atan2(-back.x,-back.z)
    var seat=spawn("Bench",bench,heading,Vector3(1.84,.85,.58))
    var seat_axis=seat.transform.basis.x
    var grade=Ground.floor_sample(d,bench+.743*seat_axis)-Ground.floor_sample(d,bench-.743*seat_axis)
    seat.rotation.z=atan(grade/1.486)
    var gap=0.
    for leg in [-1,1]:
     for foot in [-.213,.221]:
      var bottom=seat.transform*Vector3(.743*leg,0.,foot)
      gap=maxf(gap,absf(bottom.y-Ground.floor_sample(d,bottom)))
    print("TW660 SEAT ",key," ",j," feet_error_m=",gap," faces_water=",seat.transform.basis.z.dot(-back)," position=",bench)
    spawn("Bin",bin,yaw,Vector3(.39,.91,.39))
    continue
   for which in ["Sewer","Drain"]:
    var pt=c+front*side*(.42 if which=="Sewer" else 2.874)
    pt.y=Ground.floor_sample(d,pt)+.006
    var rise=Ground.floor_sample(d,pt+axis*.35)-Ground.floor_sample(d,pt-axis*.35)
    var fall=Ground.floor_sample(d,pt-front*.21)-Ground.floor_sample(d,pt+front*.21)
    var fixture=spawn(which,pt,yaw)
    fixture.rotation=Vector3(atan(fall/.42),yaw,atan(rise/.7))
   var spot=c+front*side*3.911
   var valid=true
   for parcel in rings:
    var outline=parcel[1]
    if absf(outline[0][0]-spot.x)>76. or absf(outline[0][1]-spot.z)>76.:continue
    for i in outline.size():
     var a=Vector2(outline[i-1][0],outline[i-1][1])
     var b=Vector2(outline[i][0],outline[i][1])
     var q=Vector2(spot.x,spot.z)
     if Geometry2D.get_closest_point_to_segment(q,a,b).distance_to(q)<1.36:valid=false
   if not valid:continue
   var cell=3*((roundi(spot.z)-d.Z)*d.W+roundi(spot.x)-d.X)
   if d.data[cell+1]>-.18 or d.data[cell+2]<0.:continue
   spot.y=Ground.floor_sample(d,spot)
   var lamp_node=spawn("Lantern",spot,atan2(-front.x*side,-front.z*side),Vector3(.21,4.794,.21))
   var halo=OmniLight3D.new()
   halo.position=Vector3(0.,4.747,1.215)
   halo.light_energy=4.525
   halo.light_color=Color("ffd19c")
   halo.omni_range=11.4
   halo.distance_fade_enabled=true
   halo.distance_fade_begin=48.
   lamp_node.add_child(halo)
