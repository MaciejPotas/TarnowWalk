extends RefCounted

# Wekslarska 19. The long side is reconstructed from the view over the garden.
# Keep the original survey corner. The last threshold and upper storey are estimates.
const NEXT=Vector3(383.51,0.,-101.65)
const SIDE=[2.702,5.596,7.711,10.197]
const START=Vector3(389.32,0.,-114.85)
const END=Vector3(380.99,0.,-113.15)
const BANDS=[[4.078,.103,.208],[7.636,.124,.259],[7.744,.092,.183],[11.414,.108,.188],[15.011,.168,.228],[15.128,.074,.336]]
const CENTERS=[1.436,4.245,6.949]
var d
var origin=START
var axis=START.direction_to(END)
var normal=axis.cross(Vector3.UP)
var yaw=atan2(-axis.z,axis.x)
var span=START.distance_to(END)
var pink
var chalk
var lintel
var metal
var trim
var brown
var windows=[]
var plaster=preload("res://v660/models.gd").new()
var weather=RandomNumberGenerator.new()

func at(x,y,z):
 return origin+axis*x+Vector3.UP*y+normal*z

func box(x,y,z,w,h,t,mat,roll=0.):
 d.box(at(x,y,z),Vector3(w,h,t),mat,yaw,Color.WHITE,0.,roll)

func arch(x):
 var r=.705
 var spring=6.559
 var previous=at(x+r,spring,.295)
 for j in range(1,49):
  var a=PI*j/48.
  var pt=at(x+r*cos(a),spring+r*sin(a),.295)
  var tint=Color("f9efdc")
  plaster.layer(0).quad(previous,pt,at(x+r*cos(a),spring-.011,.295),Vector3(previous.x,spring-.011,previous.z),normal,tint)
  plaster.layer(0).quad(previous,previous-normal*.154,pt-normal*.154,pt,axis*cos(a)+Vector3.UP*sin(a),tint)
  previous=pt
 for j in 21:
  var a=PI*(j+.5)/21.
  box(x+.794*cos(a),spring+.794*sin(a),.196,.115,.182,.093,pink if j%3 else lintel,a-PI*.5)

func window(i,x,k):
 var y=[5.581,9.491,13.305][k]
 var h=[1.946,2.088,1.951][k]
 var w=1.293 if k==0 else 1.174
 var inset=y-h*.5
 windows.append([k,i,x,y,w,h])
 if d.measuring:d.survey_bays.append(["DC36",2 if origin==START else 3,k,i,false,at(x,y,0.).x,at(x,y,0.).z,y,w,h])
 box(x,y,.173,w+.19,h+.14,.12,chalk if k==0 else lintel)
 box(x,y,.244,w+.012,h+.009,.064,brown)
 box(x,y,.283,w-.154,h-.127,.041,d.panes[0])
 for dx in [-1,1]:
  box(x+dx*(w*.5-.026),y,.299,.077,h+.062,.075,brown)
  box(x,y+dx*(h*.5-.027),.304,w,.074,.067,brown)
 box(x,y+h*.223,.327,w,.119,.073,brown)
 box(x,y-h*.139,.336,.069,h*.724,.067,brown)
 box(x,inset-.086,.27,w+.309,.148,.346,chalk if k==0 else trim)
 box(x,inset-.012,.299,w+.241,.04,.418,metal)
 if k==0:
  arch(x)
 else:
  box(x,y+h*.5+.09,.212,w+.259,.105,.132,lintel)
  for j in 7:
   box(x+weather.randf_range(-.52,.52),inset-weather.randf_range(.15,.295),.116,.028,weather.randf_range(.029,.149),.009,lintel)

func corner_lamp():
 var frame=preload("res://v660/models.gd").new()
 var ink=Color("2b292a")
 var root=at(span-.314,7.067,.207)
 var arm=(normal+axis*.675).normalized()
 var across=arm.cross(Vector3.UP)
 var end=root+arm*.91
 box(span-.314,6.872,.185,.127,.586,.172,metal)
 frame.tube(root,end,.033,ink,1)
 frame.tube(root-Vector3.UP*.362,end-arm*.093,.021,ink,1)
 frame.ring(root+arm*.236-Vector3.UP*.105,across,.102,.018,ink,1,16)
 frame.tube(end-Vector3.UP*.131,end+Vector3.UP*.215,.047,ink,1)
 frame.tube(end+Vector3.UP*.183,end+Vector3.UP*.233,.177,ink,1,6)
 frame.tube(end+Vector3.UP*.226,end+Vector3.UP*.598,.147,Color("f7dfb0"),0,6)
 frame.tube(end+Vector3.UP*.594,end+Vector3.UP*.635,.237,ink,1,6)
 for i in 6:
  var dir=arm*cos(i*TAU/6.)+across*sin(i*TAU/6.)
  frame.tube(end+Vector3.UP*.2+dir*.145,end+Vector3.UP*.601+dir*.209,.017,ink,1,5)
 for j in 8:frame.tube(end+Vector3.UP*(.63+j*.022),end+Vector3.UP*(.652+j*.022),.218-j*.025,ink,1,6)
 frame.tube(end+Vector3.UP*.775,end+Vector3.UP*.916,.029,ink,1)
 for mesh in frame.bake().values():
  if mesh.get_surface_count():preload("res://v660/models.gd")._add(d,"shell",mesh,74.)

func entrance():
 var x=SIDE[-1]
 var p=at(x,0.,0.)
 var y=preload("res://v660/promenade.gd").floor_sample(d,p+normal*.511)
 var h=6.519-y
 p.y=y+h*.5
 if not d.entrance_points.has("DC36"):d.entrance_points["DC36"]=[]
 d.entrance_points["DC36"].append([p,normal,axis,h])
 if d.measuring:
  d.survey_doors.append(["DC36",p,normal,axis,h,1.386,3,3])
  d.survey_bays.append(["DC36",3,0,3,true,p.x,p.z,y+h*.5,1.386,h])
 box(x,y+h*.5,.151,1.653,h+.205,.11,chalk)
 box(x,y+h*.5,.214,1.412,h,.088,brown)
 for sign_ in [-1,1]:
  var a=x+sign_*.333
  box(a,y+.699,.275,.565,1.108,.036,metal)
  box(a,y+.699,.302,.479,1.011,.036,brown)
  box(a,(6.366+y+1.371)*.5,.271,.537,6.366-y-1.371,.044,d.panes[0])
  box(a,6.078,.298,.566,.041,.046,brown)
 box(x-.094,y+1.067,.335,.043,.249,.082,metal)
 box(x,y+.019,.192,1.466,.078,.432,lintel)
 var copper=d.material("54776e",.567,.314)
 for j in 24:
  var a=PI*(j+.5)/24.
  box(x+.968*cos(a),6.539+.968*sin(a),.779,.138,.043,1.313,copper,a-PI*.5)
  box(x+.968*cos(a),6.539+.968*sin(a),1.454,.138,.067,.051,metal,a-PI*.5)
 for sign_ in [-1,1]:
  box(x+sign_*.966,6.056,.145,.116,.294,.131,metal)
  for y1 in [5.957,6.149]:box(x+sign_*.966,y1,.215,.041,.039,.037,brown)
  box(x+sign_*.966,6.521,.794,.063,.071,1.382,metal)
  d.box(at(x+sign_*.966,6.281,.664),Vector3(.048,.046,1.084),metal,yaw,Color.WHITE,-.439,0.)
 return y

func side_wall():
 origin=END
 axis=END.direction_to(NEXT)
 normal=axis.cross(Vector3.UP)
 yaw=atan2(-axis.z,axis.x)
 span=END.distance_to(NEXT)
 box(span*.5-.053,5.017,.097,span+.106,5.32,.031,pink)
 box(span*.5-.053,9.523,.092,span+.106,3.719,.036,trim)
 box(span*.5-.053,13.297,.091,span+.106,3.827,.038,d.material("d5cbc0",.94))
 box(span*.5-.074,3.433,.129,span+.148,1.308,.061,d.material("b57461",.887))
 for band in BANDS:
  var extension=.119+band[2]
  var sections=[[-extension,span]]
  if band[0]<5.:sections=[[-extension,SIDE[3]-.827],[SIDE[3]+.827,span]]
  for bounds in sections:
   box((bounds[0]+bounds[1])*.5,band[0],.118+band[2]*.5,bounds[1]-bounds[0],band[1],band[2],chalk)
 for i in 17:
  var y=4.359+.407*i
  for bounds in [[-.128,1.807],[3.58,4.717],[6.47,6.854],[8.572,9.214],[11.197,span]]:
   if y<7.319 or y>7.736:
    box((bounds[0]+bounds[1])*.5,y,.122,bounds[1]-bounds[0],.025,.018,lintel)
 for x in [11.488]:
  box(x,5.773,.119,.024,3.447,.014,lintel)
  box(x,9.544,.116,.022,3.55,.013,lintel)
 for k in 3:
  for i in SIDE.size():
   if k==0 and i==3:continue
   window(i,SIDE[i],k)
 var y0=entrance()
 if "--spot660" in OS.get_cmdline_user_args() or d.measuring:
  print("TW_19_SIDE ",JSON.stringify([windows.slice(5),SIDE[3],y0,span]))

func build(scene):
 d=scene
 weather.seed=1936
 pink=d.material("a06a56",.955)
 chalk=d.material("f9efdc",.885)
 lintel=d.material("886a57",.963)
 metal=d.material("4e5053",.543,.376)
 trim=d.material("d7b8ab",.926)
 brown=d.material("392b28",.803)
 box((span+.112)*.5,5.017,.097,span+.112,5.32,.031,pink)
 box((span+.112)*.5,9.523,.092,span+.112,3.719,.036,trim)
 box((span+.112)*.5,13.297,.091,span+.112,3.827,.038,d.material("d5cbc0",.94))
 box((span+.159)*.5,3.433,.129,span+.159,1.308,.061,d.material("b57461",.887))
 for band in BANDS:
  var extension=.119+band[2]
  box((span+extension)*.5,band[0],.118+band[2]*.5,span+extension,band[1],band[2],chalk)
 for i in 17:
  var y=4.359+.407*i
  if y<7.319:
   for bounds in [[0.,.603],[2.273,3.409],[5.081,6.116],[7.785,span]]:
    box((bounds[0]+bounds[1])*.5,y,.122,bounds[1]-bounds[0],.026,.018,lintel)
  elif y>7.736:
   for s in [-1,1]:
    box(span*(.5+.295*s),y,.119,span*.407,.018,.019,lintel)
 for x in [1.971,6.505]:
  box(x,13.562,.117,.037,.262,.022,metal)
  box(x,13.562,.128,.269,.037,.023,metal)
 for j in 101:
  var x=weather.randf_range(.137,span-.139)
  var y=weather.randf_range(3.47,4.011) if j%2 else weather.randf_range(7.833,8.073)
  var shade=Color.WHITE.darkened(weather.randf_range(.001,.115))
  var depth=.1595 if j%2 else .11
  d.box(at(x,y,depth+.002+.00067*(j%3)),Vector3(weather.randf_range(.012,.097),weather.randf_range(.021,.116),.009),trim if j%2 else pink,yaw,shade,0.,weather.randf_range(-.387,.35))
 for i in CENTERS.size():window(i,CENTERS[i],0)
 for k in [1,2]:window(0,CENTERS[1],k)
 box(.14,9.262,.341,.11,11.816,.113,metal)
 box(.14,4.219,.345,.149,1.742,.158,brown)
 for k in 6:box(.14,4.186+k*1.912,.27,.189,.067,.312,metal)
 if "--spot660" in OS.get_cmdline_user_args() or d.measuring:
  print("TW_19_BAYS ",JSON.stringify(windows))

 corner_lamp()
 side_wall()
 for mesh in plaster.bake().values():
  if mesh.get_surface_count():preload("res://v660/models.gd")._add(d,"shell",mesh,105.)

static func probes(space):
 var along=START.direction_to(END)
 var face=along.cross(Vector3.UP)
 var points=[]
 for x in CENTERS:
  var p=START+along*x
  var q=p+Vector3.UP*5.31
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(q+face*.931,q-face*.147,1))
  if not hit or hit.collider.name!="Lot_DC36" or hit.position.distance_to(q)>.002:return false
  var sidewalk=p+face*.751
  var support=space.intersect_ray(PhysicsRayQueryParameters3D.create(sidewalk+Vector3.UP*5.916,sidewalk+Vector3.UP*1.22,1))
  if not support or support.position.y>3.9:return false
  points.append([x,hit.position.distance_to(q),support.position.y])
 print("TW_19_WALK ",JSON.stringify(points))
 var q=PhysicsShapeQueryParameters3D.new()
 var capsule=CapsuleShape3D.new()
 capsule.radius=.348
 capsule.height=1.77
 q.shape=capsule
 q.collision_mask=1
 var records=[]
 along=END.direction_to(NEXT)
 face=along.cross(Vector3.UP)
 for x in SIDE:
  var p=END+along*x
  var h=p+Vector3.UP*5.31
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(h+face*.931,h-face*.147,1))
  if not hit or hit.collider.name!="Lot_DC36" or hit.position.distance_to(h)>.002:return false
  var samples=[]
  for dist in [.546,.988,1.392]:
   var start=p+face*dist
   var support=space.intersect_ray(PhysicsRayQueryParameters3D.create(start+Vector3.UP*5.916,start+Vector3.UP*1.22,1))
   if not support:return false
   q.transform=Transform3D(Basis.IDENTITY,support.position+Vector3.UP*.963)
   if not space.intersect_shape(q,1).is_empty():return false
   samples.append(support.position.y)
  records.append([x,hit.position.distance_to(h),samples])
 print("TW_19_APPROACH ",JSON.stringify(records))
 return true
