extends RefCounted

# Dom Florencki and the narrow passage alongside Zydowska 18.
const FRONT=Vector3(370.77,0.,-153.73)
const TURN=Vector3(371.27,0.,-149.08)
const JAMB=Vector3(370.97,0.,-148.99)
const SOUTH=Vector3(371.52,0.,-146.61)
const WEST=Vector3(363.75,0.,-151.19)
const CORNER=Vector3(368.79,0.,-151.65)
const INNER=Vector3(367.22,0.,-170.45)
const NORTH=Vector3(371.35,0.,-156.31)
const STEP=Vector3(370.72,0.,-154.59)
var d
var axis
var face
var base
var yaw
var width
var lot
var edge
var plaster
var ivory
var lime
var dark
var oak
var iron
var bronze
var stone
var chestnut
var glow
var craft=preload("res://v660/models.gd").new()
var bays=[]
var doors=[]
var arcades=[]
const INK=Color("302823")
const BONE=Color("e9ddbd")
const TILE=Color("aa5032")

func orient(key,i,a,b):
 lot=key
 edge=i
 base=a
 axis=a.direction_to(b)
 face=axis.cross(Vector3.UP)
 yaw=atan2(-axis.z,axis.x)
 width=a.distance_to(b)

func pt(x,y,z):
 return base+axis*x+Vector3.UP*y+face*z

func box(x,y,z,w,h,t,mat,roll=0.):
 d.box(pt(x,y,z),Vector3(w,h,t),mat,yaw,Color.WHITE,0.,roll)

func grade(x,z=.43):
 return preload("res://v660/promenade.gd").floor_sample(d,pt(x,0.,z))

func quad(a,b,c,e,n,color):
 craft.layer(1).quad(a,b,c,e,n,color)

func bay(level,index,x,y,w,h,door=false):
 var p=pt(x,y,0.)
 bays.append([lot,edge,level,index,x,y,w,h,door])
 if d.measuring:d.survey_bays.append([lot,edge,level,index,door,p.x,p.z,y,w,h])
 if door:
  doors.append([lot,edge,p.x,p.z,y-h*.5])
  if not d.entrance_points.has(lot):d.entrance_points[lot]=[]
  d.entrance_points[lot].append([p,face,axis,h])
  if d.measuring:d.survey_doors.append([lot,p,face,axis,h,w,edge,index])

func wall(top,mat):
 box(width*.5,(top+1.91)*.5,.057,width+.015,top-1.91,.083,mat)
 for a in [[.346,.157,.171],[.224,.106,.227],[.104,.137,.359]]:
  box(width*.5,top-a[0],.073+a[2]*.5,width+.113,a[1],a[2],plaster)
 box(width*.5,top-.037,.428,width+.182,.109,.138,iron)

func frame(x,y,z,w,h,mat,t=.054):
 for s in [-1,1]:
  box(x+s*(w-t)*.5,y,z,t,h,.059,mat)
  box(x,y+s*(h-t)*.5,z,w,t,.059,mat)

func grille(x,y,z,w,h):
 frame(x,y,z,w,h,iron,.033)
 var cols=4
 var rows=maxi(3,roundi(h/.278))
 for i in cols:
  for j in rows:
   var p=pt(x+(i-1.5)*w/cols,y+(j-(rows-1)*.5)*h/rows,z)
   for a in [-1,1]:
    for b in [-1,1]:
     craft.tube(p+axis*a*w/(2.*cols),p+Vector3.UP*b*h/(2.*rows),.012,INK,1,5,false)
 for k in [-1,1]:
  for s in [-1,1]:box(x+k*w*.454,y+s*h*.416,z-.115,.043,.058,.253,iron)

func window(level,i,x,y,w,h,guard=false):
 bay(level,i,x,y,w,h)
 box(x,y,.118,w+.129,h+.127,.079,stone)
 box(x,y,.158,w+.066,h+.059,.058,dark)
 box(x,y,.205,w-.073,h-.076,.041,d.panes[0])
 frame(x,y,.233,w,h,oak)
 box(x,y,.247,.067,h,.058,oak)
 for s in [-1,1]:box(x,y+s*h/6.,.247,w,.052,.044,oak)
 box(x,y-h*.5-.045,.221,w+.144,.073,.244,iron)
 if lot=="DD16" and level==1 and edge in [3,5]:
  for s in [-1,1]:box(x+s*(w*.5+.048),y,.202,.101,h+.139,.223,plaster)
  box(x,y+h*.5+.059,.199,w+.196,.131,.223,plaster)
 if guard:grille(x,y,.369,w+.126,h+.118)

func label(text_,x,y,z,size,color):
 var word=Label3D.new()
 word.text=text_
 word.font_size=96
 word.pixel_size=size/96.
 word.outline_size=0
 word.modulate=color
 word.position=pt(x,y,z)
 word.rotation.y=yaw
 word.double_sided=false
 word.visibility_range_end=73.
 d.add_child(word)

func door(x,top,w,transom=false):
 var y=grade(x)
 var h=top-y
 var m=(top+y)*.5
 bay(0,0,x,m,w,h,true)
 box(x,m,.119,w+.138,h+.091,.096,stone)
 box(x,m,.18,w+.046,h,.067,dark)
 frame(x,m,.219,w,h,oak,.076)
 box(x,m,.226,w-.128,h-.128,.056,chestnut)
 if transom:
  for i in range(-3,4):box(x+i*.116,m,.268,.017,h-.19,.021,oak)
  box(x,top+.318,.15,w*.779,.459,.099,dark)
  box(x,top+.318,.215,w*.705,.391,.047,d.panes[0])
  frame(x,top+.318,.25,w*.779,.459,oak)
 else:
  var y1=top-.616
  box(x,y1,.274,.228,.228,.031,dark,PI*.25)
  box(x,y1,.297,.156,.156,.027,d.panes[0],PI*.25)
  for s in [-1,1]:box(x+.158*s,y1-.19,.299,.041,.469,.04,oak,-PI*.25*s)
 for t in [.181,.302]:box(x,y+t,.266,w-.137,.052,.042,oak)
 box(x-w*.29,y+1.148,.302,.058,.228,.049,bronze)
 box(x-w*.253,y+1.203,.35,.137,.036,.087,bronze)

func lantern(x,y):
 box(x,y,.169,.208,.387,.124,iron)
 var p=pt(x,y,.178)
 var end=pt(x,y+.338,.953)
 craft.tube(p,end,.027,INK,1,8)
 craft.tube(pt(x,y-.15,.17),pt(x,y+.246,.939),.019,INK,1,8)
 for i in 3:
  var center=p.lerp(end,.246+.215*i)+Vector3.UP*.074
  craft.ring(center,axis,.099,.015,INK,1,14)
 box(x,y+.29,.939,.121,.186,.121,iron)
 box(x,y+.604,.943,.223,.384,.223,glow)
 for s in [-1,1]:
  for k in [-1,1]:
   craft.tube(pt(x+s*.107,y+.402,.943+k*.107),pt(x+s*.167,y+.811,.943+k*.167),.016,INK,1,6)
  box(x,y+.601+s*.208,.943,.318+.064*s,.055,.318+.064*s,iron)
 for i in 6:box(x,y+.851+i*.031,.943,.455-i*.068,.034,.455-i*.068,iron)

# A filled spandrel with a curved soffit. The cross-street span is open below.
func segment(x,y,w,rise,top,z0,z1,col,round_arc=false):
 var a=x-w*.5
 var low=y
 for i in range(1,21):
  var t=PI*i/20.
  var b=x-cos(t)*w*.5
  var h=y+rise*(sin(t) if round_arc else pow(sin(t),2.))
  for z in [z0,z1]:
   quad(pt(a,low,z),pt(b,h,z),pt(b,top,z),pt(a,top,z),face if z==z1 else -face,col)
  quad(pt(a,low,z0),pt(b,h,z0),pt(b,h,z1),pt(a,low,z1),Vector3.DOWN,col.darkened(.36))
  low=h
  a=b

func corbels():
 for k in 7:
  var x=.557+k*.611
  arcades.append(x)
  segment(x,6.259,.354,.267,6.898,.079,.369,BONE,true)
 for j in 8:
  var x=.2515+.611*j
  box(x,6.579,.227,.261,.642,.286,plaster)
  for k in 4:box(x,6.127+.037*k,.18+k*.014,.186+.021*k,.038,.16+.038*k,plaster)
 box(2.389,6.912,.243,4.514,.067,.375,ivory)
 box(2.389,6.999,.286,4.539,.099,.445,plaster)
 for i in 4:
  var x=1.006+i*.922
  box(x-.022,7.908,.153,.032,.031,.127,iron)
  label("PTTK"[i],x,7.787,.219,.966,INK)

func dormer(x,y,z):
 var origin=pt(x,y,z)
 var ridge=origin+Vector3.UP*1.621
 box(x,y+.537,z-.767,1.278,1.151,1.514,oak)
 quad(origin-axis*.724+Vector3.UP*1.087,ridge,origin+axis*.724+Vector3.UP*1.087,origin-axis*.724+Vector3.UP*1.087,face,INK)
 box(x,y-.141,z-.461,1.278,.332,.907,oak)
 for s in [-1,1]:
  var side=origin+axis*.736*s+Vector3.UP*1.083
  var crown=ridge-Vector3.UP*.024
  var drop=face*1.982
  quad(side+face*.159,crown+face*.159,crown-drop,side-drop,Vector3.UP+axis*s,TILE.darkened(.34))
  var u=side+face*.159
  var v=crown+face*.159
  var under=Vector3.DOWN*.063
  quad(u+under,v+under,crown-drop+under,side-drop+under,Vector3.DOWN,INK)
  quad(u,v,v+under,u+under,face,INK)
  quad(u,u+under,side-drop+under,side-drop,axis*s,INK)
  craft.tube(u,v,.054,INK,1,6)
  craft.tube(side+face*.159,side-drop,.037,INK,1,6)
  box(x+s*.553,y+.549,z+.056,.111,1.106,.102,oak)
 box(x,y+.53,z+.019,.914,.846,.082,d.panes[0])
 frame(x,y+.53,z+.081,.969,.914,oak,.059)
 grille(x,y+.53,z+.136,.93,.86)
 box(x,y+.044,z+.094,1.178,.083,.237,iron)

# Follow the survey crease over No.20 and the triangular hip over No.18.
# Each course has a narrow shadow at the lower edge. Use local, seeded colours.
func tiles(left,right,high_left,high_right,rows,seed_value):
 var rng=RandomNumberGenerator.new()
 rng.seed=seed_value
 var normal=(right-left).cross(high_left-left).normalized()
 if normal.y<0.:normal=-normal
 quad(left,right,high_right,high_left,normal,Color("683725"))
 for j in rows:
  var f=float(j)/rows
  var g=float(j+1)/rows
  var a=left.lerp(high_left,f)
  var b=right.lerp(high_right,f)
  var c=right.lerp(high_right,g)
  var e=left.lerp(high_left,g)
  var count=maxi(1,roundi(a.distance_to(b)/.223))
  for i in count:
   var u=float(i)/count
   var v=float(i+1)/count
   var p=a.lerp(b,u)+normal*.034
   var q=a.lerp(b,v)+normal*.034
   var h=e.lerp(c,u)+normal*.015
   var k=e.lerp(c,v)+normal*.015
   var shade=TILE.lerp(Color("683925"),rng.randf_range(.04,.66))
   quad(p,q,k,h,normal,shade)
   quad(p,q,q-normal*.031,p-normal*.031,face,shade.darkened(.32))
   quad(p,h,h-normal*.013,p-normal*.027,-axis,shade.darkened(.25))

func cover20():
 var a=pt(.803,11.798,.027)
 var b=pt(4.683,11.467,.032)
 var c=pt(7.153,11.229,.045)
 var e=pt(.598,13.062,-1.272)
 var k=pt(6.69,12.536,-1.614)
 var mid=pt(.716,12.37,-.687)
 var ridge=pt(5.949,15.702,-4.258)
 var left=pt(-.505,13.794,-1.763)
 var shoulder=pt(-1.489,14.944,-2.623)
 var peak=pt(-1.071,15.584,-3.233)
 var joint=pt(6.951,11.887,-.733)
 tiles(a,c,mid,joint,4,320)
 tiles(mid,joint,e,k,5,321)
 tiles(e,k,left.lerp(shoulder,.33),k.lerp(ridge,.33),5,322)
 tiles(left.lerp(shoulder,.33),k.lerp(ridge,.33),shoulder,ridge,11,323)
 tiles(shoulder,ridge,peak,ridge,4,324)
 var ledge=pt(-2.207,13.583,-.71)
 var apron=pt(-.861,13.29,-.042)
 var turn=pt(-.001,13.408,0.)
 var bend=pt(.352,13.449,-.002)
 var foot=pt(-.251,13.793,-.569)
 var hip=pt(-.373,13.903,-.743)
 var knee=pt(-2.025,13.899,-1.092)
 var tip=pt(-1.231,14.894,-1.56)
 tiles(apron,turn,ledge,ledge,4,325)
 tiles(turn,bend,ledge,ledge,4,326)
 tiles(ledge,bend,foot,foot,3,327)
 tiles(ledge,foot,knee,hip,3,328)
 tiles(knee,hip,tip,tip,7,329)
 tiles(tip,hip,shoulder,shoulder,6,330)
 tiles(hip,left,shoulder,shoulder,7,331)
 tiles(foot,bend,hip,left,4,332)
 tiles(bend,pt(.834,13.104,0.),left,left,7,333)
 tiles(left,pt(.834,13.104,0.),e,e,4,334)
 quad(apron,turn,turn-Vector3.UP*.254,apron-Vector3.UP*.213,face,BONE)
 quad(ledge,apron,apron-Vector3.UP*.21,ledge-Vector3.UP*.367,face,BONE)
 craft.tube(apron,ledge,.056,INK,1,7)
 craft.tube(apron,turn,.057,INK,1,7)
 var clip=pt(.834,13.068,0.)
 quad(pt(-.023,11.286,.034),pt(.843,11.297,.034),clip,pt(-.021,13.388,.034),face,BONE)
 quad(clip,a,mid,e,axis,BONE)
 quad(clip,e,left,clip,axis,BONE)
 quad(pt(-.003,13.39,.043),pt(.843,13.106,.043),pt(.843,12.834,.043),pt(-.003,12.834,.043),face,BONE)
 quad(a,b,b-Vector3.UP*.427,a-Vector3.UP*.477,face,BONE)
 quad(b,c,c-Vector3.UP*.277,b-Vector3.UP*.338,face,BONE)
 quad(pt(4.684,11.469,.039),pt(4.734,11.229,.315),pt(7.157,11.229,.032),pt(4.684,11.469,.039),Vector3.UP,TILE)
 for point in [[a,b],[b,c]]:craft.tube(point[0],point[1],.062,INK,1,7)
 box(.423,12.973,.049,.866,.169,.103,plaster)
 box(.339,13.245,-.161,1.036,.19,.347,plaster)

func cover18():
 var a=Vector3(363.7499,11.343,-151.1912)
 var b=Vector3(368.5894,11.352,-151.6301)
 var top=Vector3(363.3296,14.363,-154.7001)
 var c=Vector3(368.7889,11.225,-151.6501)
 tiles(a,b,top,top,16,318)
 quad(a,b,b-Vector3.UP*.392,a-Vector3.UP*.392,face,BONE)
 quad(b,c,c-Vector3.UP*.293,b-Vector3.UP*.391,face,BONE)
 craft.tube(a,c,.066,Color("4b6a61"),1,9)

func florence():
 orient("DD16",1,NORTH,STEP)
 wall(13.22,lime)
 window(0,0,.867,4.87,.932,1.602,true)
 window(1,0,.867,8.805,.972,1.712)
 window(2,0,.867,11.632,.863,1.102,true)
 orient("DD16",2,STEP,FRONT)
 wall(13.22,lime)
 orient("DD16",3,FRONT,TURN)
 wall(11.42,plaster)
 for i in 2:
  window(0,i,1.125+i*1.428,4.797,.909,1.641,true)
  window(1,i,1.456+i*1.748,9.428,1.046,1.776)
 corbels()
 box(3.809,3.535,.157,.586,.431,.135,dark)
 box(3.809,3.288,.216,.661,.073,.279,stone)
 box(3.727,5.197,.209,.916,1.009,.095,ivory)
 frame(3.727,5.197,.267,.924,1.041,iron)
 for i in 6:box(3.744,5.529-i*.106,.268,.613-.031*i,.016,.027,stone)
 cover20()
 box(3.553,14.206,-2.496,.593,1.66,.606,stone)
 box(3.553,15.067,-2.496,.691,.131,.719,iron)
 dormer(1.835,12.167,-.453)
 dormer(5.444,11.946,-.546)
 orient("DD16",4,TURN,JAMB)
 wall(11.18,plaster)
 orient("DD16",5,JAMB,SOUTH)
 wall(11.18,plaster)
 window(1,0,1.245,9.326,1.042,1.743)
 door(1.338,6.034,1.093,true)
 box(.431,4.154,.192,.589,.743,.144,chestnut)
 frame(.431,4.154,.281,.612,.762,iron,.033)
 box(.621,4.189,.303,.042,.087,.089,bronze)
 box(2.142,6.618,.162,.312,.286,.075,ivory)
 label("20",2.142,6.62,.212,.211,INK)
 box(.533,6.183,.173,.59,.276,.098,d.material("315343",.83))
 label("PTTK",.533,6.188,.242,.123,BONE)
 lantern(1.583,7.058)
 craft.tube(pt(width-.069,3.117,.261),pt(width-.069,11.152,.261),.086,INK,1,11)
 for y in [3.653,6.77,9.949]:box(width-.069,y,.191,.206,.049,.235,iron)

func clipped_window():
 var x=2.425
 var y=5.592
 bay(0,1,x,y,1.078,1.427)
 box(x,y-.125,.157,1.118,1.214,.079,dark)
 box(x,y-.094,.218,1.026,1.119,.061,d.panes[0])
 for z in [.196,.245]:
  quad(pt(x-.556,y+.441,z),pt(x-.219,y+.723,z),pt(x+.219,y+.723,z),pt(x+.556,y+.441,z),face,INK)
 for i in 6:
  var yy=y-.603+i*.226
  box(x,yy,.291,1.108 if i<5 else .885,.026,.037,iron)
 for i in 7:
  var h=1.419-maxf(0.,absf(i-3)-1)*.142
  box(x+.172*(i-3),y-.723+h*.5,.289,.024,h,.042,iron)
 box(x,y-.754,.224,1.242,.077,.29,iron)

func eighteen():
 orient("E091",3,WEST,CORNER)
 wall(11.03,lime)
 cover18()
 box(width*.5,4.573,.097,width,4.461,.043,plaster)
 for i in 3:window(1,i,.866+i*1.631,9.027,1.007,1.632)
 clipped_window()
 door(4.036,6.324,.943)
 box(2.447,6.633,.17,.317,.289,.075,ivory)
 label("18",2.447,6.633,.217,.214,INK)
 box(3.382,6.942,.186,.886,.332,.095,chestnut)
 for i in 3:box(3.39,7.025-i*.083,.243,.693-i*.057,.018,.016,ivory)
 box(2.066,3.724,.167,.498,.352,.097,dark)
 box(4.425,6.565,.211,.429,.169,.051,iron)
 box(4.04,7.20,.221,.226,.336,.147,ivory)
 box(4.04,7.077,.304,.203,.049,.043,chestnut)
 var copper=Color("4b6a61")
 craft.tube(pt(width-.107,3.308,.248),pt(width-.107,10.762,.248),.092,copper,1,12)
 craft.tube(pt(width-.107,10.748,.248),pt(width-.107,11.009,.448),.092,copper,1,12)
 for y in [4.713,6.893,10.554]:box(width-.109,y,.197,.229,.052,.252,iron)
 orient("E091",0,CORNER,INNER)
 wall(11.03,lime)
 for i in 6:
  var x=(i+.5)*width/6.
  window(1,i,x,9.069,1.017,1.695)
  if i>0:window(0,i,x,4.981,1.028,1.525,i==1)
 door(1.766,5.864,1.097,true)
 lantern(2.612,6.712)

func bridge():
 orient("E091",0,Vector3(368.636,0.,-153.465),Vector3(370.797,0.,-153.682))
 segment(width*.5,7.049,width+.075,.311,7.993,-.26,.26,BONE)
 box(width*.5,8.013,0.,width+.23,.131,.646,iron)
 box(width*.5,8.102,0.,width+.16,.067,.574,chestnut)
 # The highest clearance is on the passage axis. Conservative collision
 # above the spring line does not introduce an invisible support below.
 var solid=StaticBody3D.new()
 solid.name="Arch18_20"
 var cap=CollisionShape3D.new()
 cap.shape=BoxShape3D.new()
 cap.shape.size=Vector3(width,.758,.519)
 cap.rotation.y=yaw
 cap.position=pt(width*.5,7.654,0.)
 solid.add_child(cap)
 d.add_child(solid)

func build(scene):
 d=scene
 plaster=d.material("e9ddbd",.94)
 ivory=d.material("f1e7d2",.89)
 lime=d.material("d8ceb6",.966)
 dark=d.material("211d1c",.784)
 oak=d.material("45322a",.71)
 iron=d.material("302823",.633,.271)
 bronze=d.material("b28145",.602,.31)
 stone=d.material("a89179",.957)
 chestnut=d.material("73392a",.77)
 glow=d.lit
 florence()
 eighteen()
 bridge()
 var node=MeshInstance3D.new()
 node.name="Florence_trim"
 node.mesh=craft.bake()["shell"]
 node.visibility_range_end=108.
 d.add_child(node)
 if "--spot660" in OS.get_cmdline_user_args() or d.measuring:
  print("TW_FLORENCE ",JSON.stringify([bays,doors,arcades]))

static func probes(space):
 var shape=CapsuleShape3D.new()
 shape.height=1.79
 shape.radius=.348
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=shape
 q.collision_mask=1
 var lanes=[]
 var clearances=[]
 var ax=CORNER.direction_to(INNER)
 var n=ax.cross(Vector3.UP)
 for dx in [-.389,0.,.389]:
  var line=[]
  for i in 75:
   var p=CORNER+ax*(i*.154-3.171)+n*(1.106+dx)
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*5.52,p+Vector3.UP*1.63,1))
   if not hit:return false
   q.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.946)
   if not space.intersect_shape(q,1).is_empty():
    push_error("Arch obstruction at "+str(p))
    return false
   line.append(hit.position.y)
   if i==33:
    var soffit=space.intersect_ray(PhysicsRayQueryParameters3D.create(hit.position+Vector3.UP*1.91,hit.position+Vector3.UP*6.,1))
    if not soffit or soffit.collider.name!="Arch18_20":return false
    clearances.append(soffit.position.y-hit.position.y)
  lanes.append(line)
 print("TW_ARCH_WALK ",JSON.stringify([lanes,clearances]))
 return true
