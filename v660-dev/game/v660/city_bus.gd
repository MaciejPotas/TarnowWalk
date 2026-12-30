extends Node3D
# Midibus for the short, tight CityLife lanes. Local +Z points forward.
const G=preload("res://v660/models.gd")
const STOP_AT=129.
const SIZE=Vector3(2.26,2.89,7.36)
const CREAM=Color("f3e5bf")
const RUBY=Color("aa2924")
const SEAL=Color("24252a")
const BRASS=Color("d4a449")
const PANEL=Color("34383a")
const S=[-1.,1.]
static var meshes={}
var rolling=[]
var doors=[]
var brake_lights
var travel=0.
var previous=0.
var yaw=0.
var steering=0.
var opened=0.
var stop_time=0.
var passed=false
var braking=false

static func stop_sign(city,path):
 if not path or path.get_baked_length()<STOP_AT+5.:return
 var p=path.sample_baked(STOP_AT+3.)
 var ahead=(path.sample_baked(STOP_AT+4.)-p).normalized()
 var foot=p+ahead.cross(Vector3.UP)*3.36
 var y=city.floor_at(foot,foot.y,1.2)
 if not is_finite(y):return
 var g=G.new()
 g.tube(Vector3.DOWN*.13,Vector3.UP*2.83,.036,G.ALLOY,2,12)
 g.box(Vector3(0,2.46,0),Vector3(.545,.716,.065),Color("245485"),0,.032)
 for s in S:
  g.box(Vector3(0,2.515,.037*s),Vector3(.466,.482,.017),CREAM)
  g.box(Vector3(0,2.499,.049*s),Vector3(.382,.14,.012),SEAL)
  for j in 4:g.box(Vector3((j-1.5)*.084,2.525,.06*s),Vector3(.073,.057,.013),CREAM)
  for x in [-.12,.12]:g.tube(Vector3(x,2.427,.046*s),Vector3(x,2.427,.065*s),.039,SEAL,1,12)
 g.box(Vector3(0,1.41,0),Vector3(.322,.504,.107),PANEL,1,.028)
 g.box(Vector3(0,1.41,.057),Vector3(.292,.472,.018),CREAM)
 for i in 12:
  g.box(Vector3(0,1.235+i*.032,.069),Vector3(.251,.007,.006),RUBY if i%4==3 else PANEL)
 var node=G._add(city,"KrakowskaStop",g.bake().shell,108.)
 node.global_position=Vector3(foot.x,y,foot.z)
 node.global_basis=Basis.looking_at(ahead,Vector3.UP)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON

static func build():
 var g=G.new()
 # Continuous floor and skirt, split around the wheel wells.
 g.box(Vector3(0,.66,0),Vector3(1.81,.69,7.27),PANEL,1,.09)
 g.box(Vector3(.109,1.05,0),Vector3(2.042,.33,7.36),CREAM,0,.115)
 g.box(Vector3(-1.006,1.05,-.554),Vector3(.248,.33,6.248),CREAM,0,.088)
 for i in 3:
  var tread=Vector3(-1.10+i*.089,.382+i*.194,3.052)
  g.box(tread,Vector3(.108,.202,.956),SEAL)
  g.box(tread+Vector3(-.052,.101,0),Vector3(.03,.022,.948),BRASS)
 g.tube(Vector3(-1.006,.49,3.475),Vector3(-1.006,2.46,3.475),.021,BRASS,2)
 g.box(Vector3(0,2.66,0),Vector3(2.26,.39,7.36),CREAM,0,.154)
 g.box(Vector3(0,2.854,-.68),Vector3(1.54,.166,2.87),Color("c4bcb1"),1,.081)
 for i in 12:
  g.box(Vector3(0,2.938,-1.85+i*.068),Vector3(1.31,.012,.027),PANEL)
 for z in [1.32,2.42]:
  g.box(Vector3(0,2.862,z),Vector3(1.116,.079,.634),G.ALLOY,2,.037)
 for side in S:
  var x=side*1.087
  for panel in [[0.,3.19],[-3.115,1.077],[3.115,1.077]]:
   if side<0 and panel[0]>3.:continue
   g.box(Vector3(x,.625,panel[0]),Vector3(.085,.729,panel[1]),RUBY,0,.038)
   g.box(Vector3(x,.299,panel[0]),Vector3(.098,.086,panel[1]),SEAL,1,.026)
  for z in [-2.085,2.085]:
   for i in 18:
    var angle=PI*i/18.
    var a=Vector3(x,.414,z)+Vector3(0,sin(angle),cos(angle))*.488
    var b=Vector3(x,.414,z)+Vector3(0,sin(angle+PI/18.),cos(angle+PI/18.))*.488
    var off=Vector3(side*.041,0,0)
    g.layer(0).quad(a+off,b+off,Vector3(x,.988,b.z)+off,Vector3(x,.988,a.z)+off,Vector3.RIGHT*side,RUBY)
    g.tube(a+off,b+off,.023,SEAL,1,7,false)
  g.box(Vector3(x,1.037,-.55 if side<0 else 0.),Vector3(.104,.063,6.08 if side<0 else 7.18),RUBY,0,.017)
  g.box(Vector3(x,2.537,0),Vector3(.102,.058,7.19),RUBY,0,.019)
  for z in [-3.48,-1.44,1.34,3.44]:
   g.box(Vector3(x+side*.057,.536,z),Vector3(.025,.065,.132),G.AMBER,0,.012)
  for j in 6:
   var z=-3.+j*1.2
   g.box(Vector3(x,1.836,z-.6),Vector3(.084,1.358,.097),SEAL,1,.029)
   if side<0 and j==5:continue
   g.box(Vector3(x,1.835,z),Vector3(.026,1.292,1.131),G.DARK_GLASS,7)
   g.box(Vector3(x,2.185,z),Vector3(.052,.045,1.182),SEAL)
   g.box(Vector3(x,2.324,z+.167),Vector3(.049,.278,.047),SEAL)
   g.box(Vector3(x,1.238,z),Vector3(.081,.069,1.216),SEAL)
  for z in [-3.58,3.58]:
   g.box(Vector3(x,1.834,z),Vector3(.099,1.369,.157),RUBY,0,.046)
  # Marker lights and wrap-around bumpers.
  for end in S:
   var v=Vector3(0,.608,end*3.59)
   if side<0:
    g.box(v,Vector3(2.21,.724,.179),RUBY,0,.076)
    g.box(v+Vector3(0,-.213,end*.067),Vector3(2.238,.179,.209),SEAL,1,.054)
    g.box(v+Vector3(0,-.187,end*.177),Vector3(.51,.118,.023),CREAM)
    g.box(Vector3(0,1.838,end*3.604),Vector3(2.092,1.306,.026),G.DARK_GLASS,7)
    g.box(Vector3(0,1.841,end*3.635),Vector3(.053,1.328,.064),SEAL)
   g.box(Vector3(.952*side,2.664,end*3.677),Vector3(.114,.064,.023),G.AMBER,0,.01)
   g.box(Vector3(.801*side,.716,end*3.683),Vector3(.472,.231,.059),SEAL,1,.029)
  for j in 2:
   var lamp=Vector3((.704+j*.19)*side,.722,3.708)
   g.tube(lamp,lamp+Vector3.BACK*.029,.094,G.CHROME,2,18)
   g.tube(lamp,lamp+Vector3.BACK*.041,.075,CREAM,4,18)
   g.box(Vector3(side*(.699+j*.197),.718,-3.723),Vector3(.17,.135,.039),G.RED,5 if j==0 else 0,.016)
  g.group="brakes"
  g.box(Vector3(side*.894,.718,-3.748),Vector3(.165,.126,.024),G.RED,5,.009)
  g.group="shell"
  g.tube(Vector3(x,2.312,3.467),Vector3(x*1.213,2.285,3.627),.018,SEAL)
  g.box(Vector3(x*1.213,2.123,3.627),Vector3(.176,.355,.107),SEAL,1,.042)
  g.box(Vector3(x*1.213,2.123,3.573),Vector3(.146,.311,.024),G.ALLOY,2,.011)
  var pivot=Vector3(.488*side,1.186,3.665)
  g.tube(pivot,pivot+Vector3(.242,.364,0),.014,SEAL)
  g.tube(pivot+Vector3(.114,.097,0),pivot+Vector3(.371,.634,0),.018,SEAL)
  g.group="door"+str(int(side))
  var door=Vector3(-1.148,1.419,3.+.271*side)
  g.box(door,Vector3(.037,2.124,.535),SEAL,1,.018)
  for y in [.936,1.921]:
   g.box(Vector3(-1.173,y,door.z),Vector3(.018,.878,.426),Color("344655"),0)
  g.box(Vector3(-1.178,1.401,door.z),Vector3(.014,.108,.504),CREAM)
  g.group="shell"
 for j in 5:
  g.box(Vector3(0,.527+j*.081,3.691),Vector3(.921,.034,.029),SEAL)
 g.box(Vector3(0,2.628,3.677),Vector3(1.732,.313,.05),Color("211d1a"),1,.024)
 for j in 8:
  g.box(Vector3(0,.576+j*.045,-3.689),Vector3(1.012,.025,.02),SEAL)
 for i in 3:
  g.box(Vector3(-1.131,.663,-.865+i*.637),Vector3(.012,.566,.574),RUBY,0,.005)
 for j in 9:
  g.box(Vector3(1.139,.694,-2.841-j*.068),Vector3(.018,.343,.026),SEAL)
 g.group="inside"
 for z in [-2.85,-1.91,-.97,-.03,.91,1.85]:
  g.box(Vector3(0,2.445,z),Vector3(1.47,.038,.068),CREAM,4)
  for s in S:
   g.tube(Vector3(.384*s,1.146,z),Vector3(.384*s,2.445,z),.018,BRASS,2)
   g.box(Vector3(.695*s,1.392,z),Vector3(.542,.57,.139),Color("4b615c"),1,.067)
 for person in [[.62,2.898],[-.63,1.267],[.63,-.671],[-.69,-1.59],[.64,-2.523]]:
  var p=Vector3(person[0],1.825,person[1])
  var coat=Color("293643") if p.x>0 else Color("944131")
  g.box(p+Vector3(0,-.383,0),Vector3(.424,.532,.283),coat,1,.109)
  g.box(p,Vector3(.19,.254,.217),Color("bc8663"),1,.09)
  g.box(p+Vector3(0,.089,-.018),Vector3(.207,.146,.231),SEAL,1,.071)
  for s in S:
   g.tube(p+Vector3(.191*s,-.239,0),p+Vector3(.17*s,-.434,.274),.072,coat)
 g.box(Vector3(.584,1.321,3.372),Vector3(.96,.382,.378),PANEL,1,.083)
 g.ring(Vector3(.62,1.497,3.211),Vector3(0,.73,-.68).normalized(),.198,.016,SEAL)
 g.set_type(7)
 g.radius=.419
 g.wheels()
 return g.bake()

func mount(route):
 if meshes.is_empty():meshes=build()
 for part in ["shell","inside","brakes"]:
  var node=G._add(self,part,meshes[part],46. if part=="inside" else 202.)
  if part=="brakes":brake_lights=node
 for s in S:
  var key="door"+str(int(s))
  doors.append(G._add(self,key,meshes[key],202.))
  for z in [2.085,-2.085]:
   var wheel=G._add(self,"wheel",meshes.wheel,202.)
   wheel.position=Vector3(.994*s,.419,z)
   rolling.append(wheel)
 for s in S:
  var plate=Label3D.new()
  plate.text="KTA  1986"
  plate.font_size=42
  plate.pixel_size=.0021
  plate.outline_size=0
  plate.modulate=Color("202534")
  plate.rotation.y=PI if s<0 else 0.
  plate.position=Vector3(0,.421,s*3.785)
  plate.visibility_range_end=26.
  add_child(plate)
 var label=Label3D.new()
 label.text=route
 label.font_size=52
 label.outline_size=0
 label.modulate=Color("ffcc72")
 label.pixel_size=.00387
 label.position=Vector3(0,2.628,3.708)
 label.visibility_range_end=57.
 add_child(label)
 yaw=global_rotation.y

func animate(v,dt):
 var delta=v.s-previous
 previous=v.s
 if absf(delta)<1.:travel+=delta
 var angle=wrapf(global_rotation.y-yaw,-PI,PI)
 yaw=global_rotation.y
 if delta>.001:steering=lerpf(steering,clampf(atan(angle*4.17/delta),-.48,.48),minf(1.,dt*8.))
 brake_lights.visible=braking or v.braking or v.speed<.12
 opened=move_toward(opened,1. if stop_time>.65 else 0.,dt*1.86)
 for j in 2:doors[j].position=Vector3(-.072*sin(opened*PI*.5),0,S[j]*.516*opened)
 for j in 4:
  rolling[j].basis=Basis(Vector3.UP,steering if j%2==0 else 0.)*Basis(Vector3.RIGHT,travel/.419)*Basis(Vector3.UP,PI if j<2 else 0.)
