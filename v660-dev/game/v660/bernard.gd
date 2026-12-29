extends RefCounted
# Skwer ks. kapitana Piotra Gajdy. The axes of paths 924960085 and
# 924960095 define the plaza, the bronze relief has a separate OSM fix.
const Ground=preload("res://v660/promenade.gd")
const YAW=.339
var d
var axis=Basis(Vector3.UP,YAW)
var origin=Vector3(352.466,0.,-17.229)
var limestone
var granite
var bronze
var verde
var steel
var oak
var light
var brick
var soil
var stalks=[]
var water
var after
func pos(x,y,z):
 return origin+axis*Vector3(x,y,z)
func grade(x,z):
 return Ground.floor_sample(d,pos(x,0.,z))
func block(x,y,z,w,h,depth,m,tilt=0.):
 d.box(pos(x,y,z),Vector3(w,h,depth),m,YAW,Color.WHITE,0.,tilt)
func stop(x,y,z,w,h,depth):
 var body=d.barrier(pos(x,y,z),Vector3(w,h,depth))
 body.rotation.y=YAW
 body.name="Gajda"
func lamp(x,z):
 var y=grade(x,z)
 block(x,y+.122,z,.254,.258,.254,granite)
 block(x,y+1.79,z,.139,3.55,.139,steel)
 block(x,y+3.772,z,.227,1.083,.227,light)
 block(x,y+4.361,z,.233,.097,.233,steel)
 stop(x,y+2.,z,.205,4.,.205)
 var glow=OmniLight3D.new()
 d.add_child(glow)
 glow.position=pos(x,y+3.298,z)
 glow.light_color=Color("ffdfaa")
 glow.light_energy=3.411
 glow.omni_range=8.
 glow.distance_fade_enabled=true
 glow.distance_fade_begin=36.
func model():
 var x=-3.934
 var z=10.334
 var y=grade(x,z)
 block(x,y+.068,z,2.214,.442,1.547,granite)
 block(x,y+.421,z,1.574,.476,1.162,limestone)
 block(x,y+.706,z,2.087,.122,1.489,limestone)
 block(x,y+.792,z,2.,.064,1.4,bronze)
 stop(x,y+.409,z,2.073,.883,1.424)
 for side in [-1,1]:
  block(x+.984*side,y+.837,z,.014,.028,1.398,verde)
  block(x,y+.837,z+side*.687,1.994,.028,.018,verde)
 var outlines=JSON.parse_string(FileAccess.get_file_as_string("res://v660/parcels.json"))
 var count=0
 for row in outlines:
  var minp=Vector2(1.,1.)
  var maxp=-minp
  for corner in row[1]:
   var p=Vector2((corner[0]-200.)*.00462,(corner[1]+96.)*.00462)
   minp=minp.min(p)
   maxp=maxp.max(p)
  if minp.x<-.939 or minp.y<-.586 or maxp.x>.939 or maxp.y>.559:continue
  var mid=(minp+maxp)*.5
  var size=(maxp-minp)*.695
  var h=clampf(float(row[3])*.00386,.023,.163)
  if size.x<.006 or size.y<.006:continue
  block(x+mid.x,y+.824+h*.5,z+mid.y,size.x,h,size.y,bronze)
  block(x+mid.x,y+.832+h,z+mid.y,size.x*.684,.018,size.y*.86,verde)
  if row[0] in ["D719","D7D1"]:
   block(x+mid.x,y+.871+h,z+mid.y,.028,.117,.028,bronze)
   block(x+mid.x,y+.94+h,z+mid.y,.015,.062,.015,verde)
  count+=1
 for i in 16:
  for j in 3:
   if (i*3+j)%5 in [1,2]:continue
   block(x-.916+.018*i,y+.829,z+.612+.019*j,.009,.012,.008,verde)
 var title=Label3D.new()
 title.text="TARNÓW    •    STARE MIASTO"
 title.font_size=64
 title.pixel_size=.00071
 title.outline_size=0
 title.modulate=Color("dbbe82")
 title.visibility_range_end=14.
 d.add_child(title)
 title.transform=Transform3D(axis*Basis(Vector3.RIGHT,-PI*.5),pos(x+.246,y+.827,z+.628))
 print("TW660 Gajda model ",count," footprints at ",pos(x,y,z))
func fountain():
 var water=Node3D.new()
 water.name="FountainJets"
 d.add_child(water)
 water.visible=not d.winter
 d.summer_fountains.append(water)
 var jets=ShaderMaterial.new()
 jets.shader=preload("res://v660/jets.gdshader")
 var mesh=CylinderMesh.new()
 mesh.top_radius=.027
 mesh.bottom_radius=.017
 mesh.height=1.
 mesh.radial_segments=7
 mesh.rings=18
 mesh.material=jets
 var multi=MultiMesh.new()
 multi.transform_format=MultiMesh.TRANSFORM_3D
 multi.mesh=mesh
 multi.instance_count=25
 var jet=MultiMeshInstance3D.new()
 jet.multimesh=multi
 jet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 jet.custom_aabb=AABB(Vector3(-3.2,-.12,-3.2),Vector3(6.4,3.5,6.4))
 water.add_child(jet)
 jet.transform=Transform3D(axis,pos(-3.717,1.752,4.527))
 for j in 5:
  for i in 5:
   var u=(i-2)*1.194
   var v=(j-2)*1.194
   var x=-3.717+u
   var z=4.527+v
   var y=grade(x,z)
   block(x,y-.009,z,.296,.037,.296,steel)
   block(x,y+.012,z,.184,.011,.184,bronze)
   block(x,y+.019,z,.064,.006,.064,steel)
   multi.set_instance_transform(j*5+i,Transform3D(Basis.IDENTITY,Vector3(u,y-1.752,v)))
func wall():
 # North curtain and terracotta coping. Leave the eastern stair landing open.
 for i in 72:
  var x=-6.472+(i+.5)*.291
  var top=8.084
  var render=limestone if i<23 else brick
  block(x,(top+3.46)*.5,-15.682,.295,top-3.46,.546,render)
  block(x,top+.047,-15.682,.302,.163,.743,brick)
  block(x,top+.142,-15.682,.289,.067,.799,after)
  if i%12==6:
   var y=grade(x,-15.147)
   block(x,y+.087,-15.146,.421,.124,.223,steel)
   block(x,y+.161,-15.146,.38,.034,.206,light)
   var up=SpotLight3D.new()
   d.add_child(up)
   up.position=pos(x,y+.22,-15.127)
   up.look_at(pos(x,7.89,-15.458))
   up.light_color=Color("ffd8a1")
   up.spot_range=6.
   up.spot_angle=26.
   up.light_energy=6.
   up.distance_fade_enabled=true
   up.distance_fade_begin=30.
   d.night_lights.append([up,6.])
 stop(4.004,6.,-15.69,20.952,5.,.53)
 for row in 34:
  block(7.347,4.217+.114*row,-15.401,14.18,.012,.017,granite)
  for j in 32:
   block(.379+.435*j+.216*(row%2),4.268+.114*row,-15.399,.011,.106,.017,granite)
   var face=.385+.435*j+.216*(row%2)
   d.box(pos(face+.21,4.267+.114*row,-15.4),Vector3(.417,.097,.022),brick,YAW,Color.WHITE.darkened(.07+.22*absf(sin(row*25.39+j*73.395))))
 # Pergola and ashlar planters against the western party wall.
 for i in 8:
  var z=2.031+1.251*i
  var y=grade(-8.689,z)
  block(-8.689,(y+4.792)*.5,z,.124,4.792-y,.146,oak)
  block(-9.079,4.84,z,1.473,.151,.146,oak)
  stop(-8.689,(y+4.792)*.5,z,.124,4.792-y,.146)
 for x in [-9.524,-8.715]:block(x,4.726,6.39,.133,.188,9.023,oak)
func relief():
 # Original pen-line skyline for the west wall, composed from local roof types.
 block(-9.556,7.524,7.211,.488,11.967,12.531,limestone)
 for r in 3:
  var count=14+3*r
  for i in count:
   var z=2.579+9.54*(i+.5)/count
   var y=6.779+.418*r+.031*i
   var h=.252+.061*((i*13+r*7)%7)
   var x=-9.294+.014*(2-r)
   var w=8.94/count
   if i==count/2 and r==2:h=2.071
   if i==4 and r==2:h=1.695
   if i==16 and r==2:h=1.803
   for side in [-1,1]:
    block(x,y+h*.5,z+side*w*.5,.014,h,.018,bronze)
    var rise=.277 if h<1.46 else 1.063
    d.box(pos(x,y+h+rise*.5,z+side*w*.25),Vector3(.013,sqrt(rise*rise+w*w*.25),.018),bronze,YAW,Color.WHITE,-side*atan(w*.5/rise))
    block(x,y+h*.619,z+side*w*.199,.017,.103,.057,bronze)
   block(x,y+h,z,.012,.021,w,bronze)
   block(x,y,z,.014,.026,w,bronze)
 # Low masonry gable under the sloped coping.
 for j in 87:
  var offset=(j-43)*.144
  var h=3.538-absf(offset)*.558
  block(-9.553,13.48+h*.5,7.211+offset,.491,h+.054,.145,limestone)
 for side in [-1,1]:
  d.box(pos(-9.529,15.309,7.211+side*3.191),Vector3(.699,.184,7.358),after,YAW,Color.WHITE,side*.509)
 for j in 50:
  var a=TAU*j/50.
  d.box(pos(-9.263,6.389+.479*sin(a),11.544+.479*cos(a)),Vector3(.021,.028,.075),bronze,YAW,Color.WHITE,-a-PI*.5)
  if j%2==0:
   d.box(pos(-9.262,6.389+.359*sin(a),11.544+.359*cos(a)),Vector3(.024,.024,.122),bronze,YAW,Color.WHITE,-a)
 for j in 113:
  var z=2.761+.073*j
  for k in 2:
   var y=6.273+.031*z+sin(z*1.387)*.163+.122*k
   d.box(pos(-9.248,y,z),Vector3(.015,.018,.081),bronze,YAW,Color.WHITE,-.031-.226*cos(z*1.387))
func build(parent):
 d=parent
 limestone=d.material("d7cdb5",.84)
 granite=d.material("897f73",.79)
 bronze=d.material("836238",.431,.65)
 verde=d.material("527368",.54,.386)
 steel=d.material("3f4749",.62,.421)
 oak=d.material("b58252",.745)
 brick=d.material("aa6450",.89)
 after=d.roof_material("9d4334")
 light=d.material("ffedcc",.27)
 light.emission_enabled=true
 light.emission=Color("ffeacb")
 d.street_glass.append([light,4.43,light.albedo_color])
 for spot in [[-8.56,-.96],[-8.673,9.39],[1.098,1.418],[1.29,10.26]]:
  lamp(spot[0],spot[1])
 soil=d.material("664f3f",.941)
 water=d.material("458d85",.202,.258)
 for shade in ["535a36","8d8d56","5d6746"]:stalks.append(d.material(shade,.91))
 terraces()
 model()
 fountain()
 wall()
 relief()
 garden()
 spillway()

func bed(x,z,w,depth,sit=false):
 var y=grade(x,z)
 var edge=.367
 for i in [-1,1]:
  block(x,y-.092,z+i*(depth-.084)*.5,w,.919,.104,granite)
  block(x+i*(w-.086)*.5,y-.093,z,.105,.919,depth-.11,granite)
  block(x,y+edge,z+i*(depth-.104)*.5,w,.078,.152,limestone)
  block(x+i*(w-.104)*.5,y+edge,z,.152,.078,depth-.172,limestone)
 stop(x,y+.135,z,w,.662,depth)
 block(x,y+.225,z,w-.151,.153,depth-.145,soil)
 for i in ceili(w*6.):
  var q=(float(i)+.5)/ceili(w*6.)
  for j in ceili(depth*6.):
   var k=(float(j)+.5)/ceili(depth*6.)
   var h=.231+.147*sin(i*1.38+q*7.+j*3.1)+.181*cos(2.31*j-.69*i)*cos(j+.13*i)
   h=maxf(h,.11)
   if sit and j>=ceili(depth*6.)-4:continue
   var xp=x+(w-.311)*(q-.5)
   var zp=z+(depth-.33)*(k-.5)
   for blade in 4:
    var angle=blade*2.39+q*6.37+j
    d.box(pos(xp+cos(angle)*.053,y+.303+h*.5,zp+sin(angle)*.071),Vector3(.021+.017*q,h+.061,.012),stalks[(j+i*2+blade)%3],YAW+angle,Color.WHITE,.21*sin(angle+i),-.324-.119*sin(j))
 if sit:
  for i in 6:
   block(x,y+.447,z+depth*.5-.056-i*.094,w-.046,.087,.081,oak)
  for s in [-1,1]:
   block(x+s*(w*.5-.137),y+.504,z+depth*.5-.28,.047,.056,.587,steel)
func terraces():
 for spec in [[-4.18,-13.213,2.77,.692],[-4.363,-6.463,2.518,.742],[.975,-9.484,1.688,.726],[6.084,-6.041,2.535,1.116],[6.33,-2.092,2.41,1.258],[1.493,-1.741,1.346,1.264],[-3.974,12.763,4.031,1.132]]:
  bed(spec[0],spec[1],spec[2],spec[3],true)
 for spec in [[2.615,2.51,2.246,3.575],[3.17,6.775,3.426,2.341],[-4.291,-2.321,3.423,2.233],[4.023,11.,3.366,2.166]]:
  bed(spec[0],spec[1],spec[2],spec[3])
 # A shallow cascade between the return flights, with flush crossovers.
 for i in 5:
  var z=-11.891+i*1.751
  var x=4.189-.206*i
  if i==2:continue
  var y=grade(x,z)
  var w=2.634 if i==4 else 1.493
  var depth=1.179
  block(x,y-.056,z,w,.643,depth,granite)
  block(x,y+.273,z,w-.128,.088,depth-.16,steel)
  block(x,y+.341,z-depth*.409,w-.131,.08,.063,bronze)
  for side in [-1,1]:
   block(x+side*(w*.5-.048),y+.338,z,.129,.21,depth,limestone)
  stop(x,y+.12,z,w,.594,depth)
 # The two main stair flights are shallow enough for the continuous
 # underlying walkable mesh. Each nosing is set from both surveyed ends.
 for spec in [[-7.42,11.488,9,2.226],[-.117,11.525,9,2.353],[-7.642,-10.93,15,1.916],[2.104,-12.886,6,1.431],[-2.028,-10.227,5,1.736]]:
  var x=spec[0]
  var w=spec[3]
  var subdivisions=ceili(w/.49)
  for j in spec[2]:
   var z=spec[1]+.332*j
   for k in subdivisions:
    var u=x+w*((k+.5)/subdivisions-.5)
    var y=grade(u,z-.147)
    block(u,y-.128,z,w/subdivisions+.008,.291,.335,limestone)
    block(u,y+.011,z+.132,w/subdivisions+.008,.022,.042,granite)

func garden():
 # Four staked saplings on the strip to the east of the flush fountain.
 var bark=d.material("71604e",.94)
 var leaves=Node3D.new()
 d.add_child(leaves)
 leaves.visible=not d.winter
 d.summer_fountains.append(leaves)
 var leaf=d.material("79894a",.89)
 var crown=SphereMesh.new()
 crown.radius=.48
 crown.height=1.13
 crown.radial_segments=9
 crown.rings=5
 crown.material=leaf
 var rng=RandomNumberGenerator.new()
 rng.seed=924960085
 for z in [2.28,5.25,7.63,11.07]:
  var x=6.391
  var y=grade(x,z)
  for i in 11:
   var u=x+(i-5)*.11
   block(u,grade(u,z)+.016,z,.093,.106,1.176,oak)
  block(x,y+1.462,z,.085,3.027,.081,bark)
  stop(x,y+.976,z,.119,2.,.119)
  for a in range(3):
   var angle=a*TAU/3.
   block(x+.217*cos(angle),y+.824,z+.217*sin(angle),.048,1.756,.048,oak)
   d.box(pos(x+.118*cos(angle),y+1.596,z+.118*sin(angle)),Vector3(.272,.051,.041),steel,YAW-angle)
  for j in 13:
   var angle=2.39*j+z
   var h=y+1.994+j*.097
   var length=rng.randf_range(.58,1.35)
   var slant=rng.randf_range(.395,.916)
   var span=length*sin(slant)
   var base=pos(x,h,z)
   var delta=axis*Vector3(span*cos(angle),length*cos(slant),span*sin(angle))
   d.box(base+delta*.5,Vector3(.033,length,.032),bark,YAW-angle,Color.WHITE,0.,-slant)
   for s in [-1,1]:
    d.box(base+delta*.76+Vector3.UP*.156,Vector3(.016,.487,.018),bark,YAW-angle+.65*s,Color.WHITE,0.,-.344*s)
   var foliage=MeshInstance3D.new()
   foliage.mesh=crown
   leaves.add_child(foliage)
   foliage.position=base+delta
   foliage.scale=Vector3.ONE*rng.randf_range(.61,1.23)
 # Eastern stair, flanking masonry and the open landing to the old town.
 for j in 36:
  var z=-15.82+.321*j
  for i in 7:
   var x=16.36+(i-3)*.361
   var y=grade(x,z-.148)
   block(x,y-.154,z,.366,.347,.327,granite)
   block(x,y+.013,z+.12,.365,.036,.083,limestone)
  var outer=grade(17.788,z)
  block(17.788,outer+.094,z,.331,1.094,.324,brick)
  block(17.788,outer+.672,z,.395,.101,.329,limestone)
  if j%5==1:block(17.787,outer+.91,z,.045,.58,.048,steel)
  d.box(pos(17.787,outer+1.162,z),Vector3(.053,.056,.365),steel,YAW,Color.WHITE,.19)
  if j%4==0:stop(17.79,outer+.175,z+.47,.321,.913,1.287)
 for x in [14.639,17.844]:
  var y=grade(x,-15.49)
  block(x,y+2.146,-15.49,.681,4.734,.781,brick)
  block(x,y+4.519,-15.49,.84,.13,.892,limestone)
  stop(x,y+2.,-15.49,.68,4.7,.764)
 block(16.242,8.107,-15.48,3.151,.854,.715,brick)
 block(16.242,8.586,-15.48,3.381,.105,.782,after)
 for j in 13:
  var z=-13.748+j*.868
  var y=grade(14.638,z)
  block(14.638,y-.033,z,.305,.976,.873,granite)
  block(14.638,y+.453,z,.367,.082,.863,limestone)

func spillway():
 var flow=Node3D.new()
 d.add_child(flow)
 d.summer_fountains.append(flow)
 flow.visible=not d.winter
 var material=ShaderMaterial.new()
 material.shader=preload("res://v660/spillway.gdshader")
 var basin=BoxMesh.new()
 basin.material=material
 var last=Vector3.ZERO
 for index in range(-1,5):
  if index==2:continue
  var z=-11.891+index*1.751
  var x=4.189-.206*index
  var w=2.634 if index==4 else 1.493
  var y=grade(x,z)+.321
  if index==-1:
   z=-14.26
   x=4.378
   w=17.464
   y=4.81
   block(x,y-.415,z,w,.764,1.227,granite)
   block(x,y-.069,z,w-.17,.13,1.012,steel)
   for side in [-1,1]:block(x,y+.021,z+side*.584,w,.214,.123,limestone)
   stop(x,y-.171,z,w,.453,1.132)
   for k in 4:
    block(x+(k-1.5)*4.123,y+.04,z,.112,.187,.109,bronze)
  var surface=MeshInstance3D.new()
  surface.mesh=basin
  flow.add_child(surface)
  surface.transform=Transform3D(axis.scaled_local(Vector3(w-.195,.025,.989)),pos(x,y+.022,z))
  if index>=0 and index!=3:
   var start=last+Vector3(0.,0.,.48)
   var end=Vector3(x,y,-.485+z)
   var slope=end-start
   var tilt=atan2(-slope.y,slope.z)
   var center=(start+end)*.5
   var ledge=pos(center.x,center.y,center.z)
   var orient=axis*Basis(Vector3.RIGHT,tilt)
   d.box(ledge-Vector3.UP*.124,Vector3(1.134,.208,slope.length()+.059),granite,YAW,Color.WHITE,tilt)
   var spill=MeshInstance3D.new()
   spill.mesh=basin
   flow.add_child(spill)
   spill.transform=Transform3D(orient.scaled_local(Vector3(.994,.058,slope.length()+.058)),ledge)
  last=Vector3(x,y,z)
