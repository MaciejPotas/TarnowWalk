extends RefCounted

# West gable and rear wing, viewed from the former synagogue square.
const WALL=[Vector3(353.62,0.,-184.66),Vector3(353.39,0.,-183.08),
 Vector3(353.14,0.,-181.33),Vector3(352.37,0.,-176.02),Vector3(352.39,0.,-170.61),
 Vector3(352.39,0.,-170.36),Vector3(353.16,0.,-162.86),Vector3(352.86,0.,-162.8),
 Vector3(353.04,0.,-161.93),Vector3(353.38,0.,-162.),Vector3(355.66,0.,-150.33)]
const EDGES=[16,17,18,0,1,2,3,4,5,6]
const BIRDS=[.69,2.644,3.994,6.12,8.28,12.129,13.691,15.31]
const METAL=Color("483a31")
const PATH=[Vector3(344.556,0.,-174.817),Vector3(349.927,0.,-155.995),Vector3(350.648,0.,-146.676)]
const RIDGE=2.211
var d
var craft
var rng=RandomNumberGenerator.new()
var a
var ax
var n
var yaw
var width
var bone
var mortar
var grey
var iron
var stone
var brick
var vents=[]

func p(x,y,z):
 return a+ax*x+Vector3.UP*y+n*z

func box(x,y,z,w,h,t,mat):
 d.box(p(x,y,z),Vector3(w,h,t),mat,yaw)

func edge(i):
 a=WALL[i]
 ax=a.direction_to(WALL[i+1])
 n=ax.cross(Vector3.UP)
 yaw=atan2(-ax.z,ax.x)
 width=a.distance_to(WALL[i+1])

func port(level,y,w,h):
 var x=RIDGE
 var point=p(x,y,0.)
 vents.append([6,level,x,y,w,h])
 if d.measuring:d.survey_bays.append(["E090",6,level,0,false,point.x,point.z,y,w,h])
 box(x,y,.228,w+.12,h+.149,.163,mortar)
 box(x,y,.292,w+.04,h+.068,.163,iron)
 if level==2:return
 box(x,y,.378,w-.114,h-.084,.056,d.panes[0])
 for s in [-1,1]:
  box(x+s*(w*.5-.041),y,.426,.074,h,.052,brick)
  box(x,y+s*(h*.5-.038),.426,w,.067,.053,brick)
 box(x,y,.434,.057,h,.061,brick)
 box(x,y+h*.223,.436,w,.078,.073,brick)
 box(x,y-h*.5-.025,.334,w+.176,.095,.346,iron)

# Simple original folded wing silhouettes on the plaster.
func bird(x,y,size,tilt,tone):
 var forward=ax*cos(tilt)+Vector3.UP*sin(tilt)
 var up=Vector3.UP*cos(tilt)-ax*sin(tilt)
 var base=p(x,y,.203)
 var layer=craft.layer(1)
 for side in [-1,1]:
  var o=base+n*.003*side
  var wing=up*size*side
  var elbow=o+wing*.282-forward*size*.074
  var end=o+wing*.578-forward*size*.377
  var back=elbow-forward*size*.169-wing*.029
  layer.quad(o+forward*size*.061,elbow,back,o-forward*size*.126,n,tone)
  layer.quad(elbow,end,end-wing*.083,back,n,tone.darkened(.092))
  for j in 4:
   var tip=end.lerp(back,j*.178)-forward*size*(.093-j*.013)
   layer.quad(tip,tip+forward*size*.154,tip+forward*size*.169-wing*.053,tip-wing*.024,n,tone)
 var head=base+n*.009+forward*size*.237
 layer.quad(head,base+up*size*.066+n*.009,base-forward*size*.359+n*.009,base-up*size*.068+n*.009,n,tone)

func finish(i,station):
 edge(i)
 var top=[14.374,14.401,14.486,14.306,14.091,14.165,16.257,16.253,16.781,11.701][i]
 var span=width+.056
 box(width*.5,(top+2.34)*.5,.098,span,top-2.34,.116,bone)
 box(width*.5,4.264,.128,span+.012,3.267,.079,grey)
 if i<6:
  box(width*.5,top-.264,.171,span,.232,.264,mortar)
  box(width*.5,top-.12,.269,span,.079,.364,stone)
  craft.tube(p(-.04,top,.385),p(width+.04,top,.385),.092,METAL,1,8)
 if i<6 or i==9:
  for j in int(width*11.):
   var x=rng.randf_range(.017,width-.017)
   var y=rng.randf_range(3.41,8.984)
   var u=minf(minf(x+.007,width-x+.007),rng.randf_range(.041,.248))
   var v=rng.randf_range(.024,.218)
   var shade=Color("ad9f8c").lerp(Color("bfb49e"),rng.randf())
   var z=.1695+.0001*j
   craft.layer(1).quad(p(x-u,y,z),p(x-.16*u,y+v,z),p(x+u,y+.27*v,z),p(x+.76*u,y-v,z),n,shade)
  for j in BIRDS.size():
   var dx=BIRDS[j]-station
   if dx>0. and dx<width:
    bird(dx,[5.88,6.258,5.336,6.684,8.492,5.836,7.879,6.481][j],.877+.374*(j%3),.832*j,Color("524f49") if j in [1,5] else Color("edece5"))
 if i==5:
  craft.tube(p(.057,3.544,.264),p(.057,14.105,.264),.068,METAL,1,10)
  for x in [2.019,4.528,6.833]:
   for y in [6.275,9.994]:box(x,y,.304,.473,.187,.417,mortar)
  box(5.048,11.037,.216,5.038,.117,.211,mortar)
 if i==9:
  var left=p(0.,16.846,.143)
  var peak=p(RIDGE,18.375,.143)
  var right=p(width,11.71,.143)
  var layer=craft.layer(1)
  layer.quad(p(0.,11.667,.143),left,peak,right,n,Color("c6b8a4"))
  craft.tube(left,peak,.094,METAL,1,8)
  craft.tube(peak,right,.086,METAL,1,8)
  for x in [.653,3.676,5.471]:
   for y in [6.275,9.994]:box(x,y,.329,.559,.169,.496,mortar)
  box(7.891,6.272,.214,7.884,.123,.216,mortar)
  box(7.981,11.036,.218,7.632,.121,.189,mortar)
  for j in 4:box(.613+j*.237,10.85-j*.133,.309,.338,.158,.467,mortar)
  for x in [3.676,5.471]:
   for step in 13:
    var dx=rng.randf_range(-.55,.55)
    var y=rng.randf_range(6.373,8.981)
    var z=.178+step*.0004
    var stain=Color("917c68").lerp(Color("bbae9b"),rng.randf())
    layer.quad(p(x+dx,y,z),p(x+dx-.101,9.997,z),p(x+dx+.056,9.997,z),p(x+dx+.034,y+.228,z),n,stain)
   craft.tube(p(x,8.696,.15),p(x,9.982,.534),.103,Color("584c3f"),1,6)
   box(x,9.906,.383,.634,.067,.522,iron)
  port(0,8.574,1.091,1.943)
  port(1,12.048,1.117,1.893)
  port(2,14.525,.411,.719)

func hip():
 # Replace the visible grey surface on the rear slope with clay tiles.
 var base=[Vector3(353.61,14.416,-184.6),Vector3(352.37,14.63,-175.64),Vector3(352.39,14.168,-170.61),Vector3(352.85,14.255,-165.86),Vector3(353.16,16.337,-162.86)]
 var high=[Vector3(355.63,17.625,-180.35),Vector3(354.69,17.415,-175.49),Vector3(354.494,16.834,-171.302),Vector3(354.31,16.155,-167.3),Vector3(354.73,16.268,-163.12)]
 var layer=craft.layer(1)
 for j in 4:
  var edge_a=base[j]
  var edge_b=base[j+1]
  var apron=Vector3(-.171,-.241,.013)
  layer.quad(edge_a+Vector3.UP*.021,edge_b+Vector3.UP*.021,edge_b+apron,edge_a+apron,Vector3.LEFT,METAL)
  craft.tube(edge_a,edge_b,.051,METAL,1,7)
  var rows=[18,16,12,10][j]
  var columns=[32,21,19,17][j]
  for k in rows:
   var left=base[j].lerp(high[j],float(k)/rows)
   var right=base[j+1].lerp(high[j+1],float(k)/rows)
   var next=base[j].lerp(high[j],float(k+1)/rows)
   var end=base[j+1].lerp(high[j+1],float(k+1)/rows)
   for col in columns:
    var s=float(col)/columns
    var t=float(col+1)/columns
    var lift=Vector3.UP*.021
    var shade=Color("7d3929").lerp(Color("b76b4a"),rng.randf_range(.0,.667))
    layer.quad(left.lerp(right,s)+lift,left.lerp(right,t)+lift,next.lerp(end,t),next.lerp(end,s),Vector3.UP,shade)
   craft.tube(left,right,.026,Color("723c2c"),1,5,false)
  craft.tube(high[j],high[j+1],.104,Color("8b4029"),1,8)
 edge(5)
 layer.quad(p(4.254,14.129,.15),p(width,16.32,.15),p(width,14.051,.15),p(4.254,14.129,.15),n,Color("bdae98"))
 edge(7)
 layer.quad(p(0.,16.223,.15),p(width,16.863,.15),p(width,16.223,.15),p(0.,16.223,.15),n,Color("bdae98"))
 var peak=Vector3(353.7997,18.403,-159.83)
 var tail=Vector3(359.4,18.395,-160.4)
 var start=Vector3(353.039,16.917,-161.931)
 layer.quad(high[4],tail,Vector3(362.19,15.984,-164.26),high[4],Vector3.UP,Color("90432d"))
 layer.quad(start,peak,tail,high[4],Vector3.UP,Color("984730"))
 layer.quad(start,high[4],base[4],Vector3(352.854,16.338,-162.79),Vector3.UP,Color("954530"))
 for k in 13:
  var t=k/13.
  craft.tube(high[4].lerp(tail,t),Vector3(362.19,15.984,-164.26).lerp(tail,t),.029,Color("723c2c"),1,6,false)
  craft.tube(start.lerp(peak,t),high[4].lerp(tail,t),.044,Color("793a2d"),1,6,false)
 craft.tube(start,Vector3(352.854,16.338,-162.79),.077,METAL,1,7)
 d.box(Vector3(353.808,15.886,-178.427),Vector3(1.116,3.47,1.841),bone,.143)
 d.box(Vector3(353.808,17.608,-178.427),Vector3(1.282,.187,1.951),mortar,.143)

func signpost():
 var site=Vector3(347.333,0.,-174.921)
 var origin=site+Vector3.UP*preload("res://v660/promenade.gd").floor_sample(d,site)
 var post=origin+Vector3.UP*2.868
 d.barrier(origin+Vector3.UP*1.381,Vector3(.144,2.973,.144)).name="SkwerPost"
 craft.tube(origin-Vector3.UP*.049,post,.058,METAL,1,10)
 for y in [.238,1.552,2.644]:craft.ring(origin+Vector3.UP*y,Vector3.UP,.061,.014,METAL,1,14)
 var rot=-1.071
 d.box(post,Vector3(1.953,.379,.078),iron,rot)
 for flip in [0.,PI]:
  var sign_=Label3D.new()
  sign_.text="Skwer Starej Synagogi"
  sign_.position=post+Vector3(sin(rot+flip),0.,cos(rot+flip))*.047
  sign_.rotation.y=rot+flip
  sign_.font_size=112
  sign_.pixel_size=.001343
  sign_.outline_size=0
  sign_.modulate=Color("f1e8ce")
  sign_.visibility_range_end=39.
  sign_.double_sided=false
  d.add_child(sign_)
 var lamp=Vector3(347.844,0.,-171.448)
 var foot=lamp+Vector3.UP*preload("res://v660/promenade.gd").floor_sample(d,lamp)
 d.barrier(foot+Vector3.UP*1.91,Vector3(.292,4.087,.292)).name="SkwerLamp"
 for ring in [[-.067,.268,.174],[.264,.676,.13],[.671,3.911,.054],[3.91,4.053,.168]]:
  craft.tube(foot+Vector3.UP*ring[0],foot+Vector3.UP*ring[1],ring[2],METAL,1,10)
 for j in 6:
  var dir=Vector3(cos(j*TAU/6.),0.,sin(j*TAU/6.))
  craft.tube(foot+Vector3.UP*4.046+dir*.143,foot+Vector3.UP*4.583+dir*.229,.019,METAL,1,6)
 craft.tube(foot+Vector3.UP*4.05,foot+Vector3.UP*4.587,.159,Color("f6ddbc"),0,6)
 for i in 9:craft.tube(foot+Vector3.UP*(4.581+i*.022),foot+Vector3.UP*(4.607+i*.022),.271-i*.027,METAL,1,6)
 craft.tube(foot+Vector3.UP*4.762,foot+Vector3.UP*4.892,.035,METAL,1,7)
 var rock=Vector3(346.263,0.,-175.458)
 rock.y=preload("res://v660/promenade.gd").floor_sample(d,rock)
 d.barrier(rock+Vector3.UP*.13,Vector3(.746,.39,.634)).name="SkwerStone"
 var crown=rock+Vector3(.054,.443,-.026)
 var rim=[]
 for j in 11:
  var angle=j*TAU/11.
  rim.append(rock+Vector3(cos(angle)*.421,rng.randf_range(.145,.293),sin(angle)*.332)*rng.randf_range(.836,1.197))
 for j in 11:
  var u=rim[j]
  var v=rim[(j+1)%11]
  var shade=Color("827364").lerp(Color("a69581"),rng.randf())
  craft.layer(1).quad(u,v,crown,u,Vector3.UP,shade)
  craft.layer(1).quad(u,v,v-Vector3.UP*.398,u-Vector3.UP*.398,u-rock,shade.darkened(.176))
 for j in range(-2,14):
  var base=Vector3(351.261+.101*j,0.,-169.611+j*.89) if j>=0 else Vector3(351.261+.616*j,0.,-169.611+j*.466)
  base.y=preload("res://v660/promenade.gd").floor_sample(d,base)
  var h=rng.randf_range(1.387,1.843)
  craft.tube(base-Vector3.UP*.061,base+Vector3.UP*.479,.056,Color("644435"),1,6)
  for level in 6:
   var y=base+Vector3.UP*(.121+level*h*.122)
   for k in 9:
    var angle=TAU*k/9.+level*.157
    var u=Vector3(cos(angle),0.,sin(angle))
    var v=u.cross(Vector3.UP)
    var mid=y+u*(.411-level*.045)*rng.randf_range(.837,1.089)
    var tip=y+Vector3.UP*(h*.311)
    craft.layer(1).quad(mid-v*.142,tip-v*.031,tip+v*.031,mid+v*.142,u,Color("324b34").lightened(rng.randf_range(.021,.142)))

func build(scene,model):
 d=scene
 craft=model
 rng.seed=13716
 bone=d.material("c2b5a1",.963)
 mortar=d.material("8b7b68",.949)
 grey=d.material("a6a19b",.883)
 iron=d.material("42382f",.617,.236)
 stone=d.material("b2a191",.936)
 brick=d.material("6b5b4e",.743)
 var station=0.
 for i in 10:
  finish(i,station)
  station+=width
 hip()
 signpost()
 if d.measuring:print("TW_INN_WEST ",JSON.stringify([vents,station]))

static func probes(space):
 var shape=CapsuleShape3D.new()
 shape.height=1.79
 shape.radius=.348
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=shape
 q.collision_mask=1
 var lanes=[]
 for dx in [-.589,0.,.589]:
  var lane=[]
  for i in 2:
   var v=PATH[i].direction_to(PATH[i+1])
   var samples=[101,48][i]
   for j in samples:
    var at=PATH[i].lerp(PATH[i+1],float(j)/samples)+v.cross(Vector3.UP)*dx
    var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(at+Vector3.UP*6.442,at+Vector3.UP*2.273,1))
    if not hit:return false
    q.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.964)
    if not space.intersect_shape(q,1).is_empty():
     push_error("Blocked Skwer Starej Synagogi "+str(at))
     return false
    lane.append(hit.position.y)
  lanes.append(lane)
 print("TW_INN_PATH ",JSON.stringify(lanes))
 return true
