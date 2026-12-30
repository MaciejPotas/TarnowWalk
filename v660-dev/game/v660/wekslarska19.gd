extends RefCounted

# Wekslarska 19. Only the return facing Brama Pilzneńska is documented in full.
const START=Vector3(389.32,0.,-114.85)
const END=Vector3(380.99,0.,-113.15)
const CENTERS=[1.436,4.245,6.949]
var d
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
var weather=RandomNumberGenerator.new()

func at(x,y,z):
 return START+axis*x+Vector3.UP*y+normal*z

func box(x,y,z,w,h,t,mat,roll=0.):
 d.box(at(x,y,z),Vector3(w,h,t),mat,yaw,Color.WHITE,0.,roll)

func arch(x):
 var r=.705
 var spring=6.559
 for j in 35:
  var u=(j-17)*2.*r/35.
  var h=sqrt(r*r-u*u)
  box(x+u,spring+h*.5,.221,.041,h,.148,chalk)
 for j in 21:
  var a=PI*(j+.5)/21.
  box(x+.794*cos(a),spring+.794*sin(a),.196,.115,.182,.093,pink if j%3 else lintel,a-PI*.5)

func window(i,x,k):
 var y=[5.581,9.491,13.305][k]
 var h=[1.946,2.088,1.951][k]
 var w=1.293 if k==0 else 1.174
 var inset=y-h*.5
 windows.append([k,i,x,y,w,h])
 if d.measuring:d.survey_bays.append(["DC36",2,k,i,false,at(x,y,0.).x,at(x,y,0.).z,y,w,h])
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

func build(scene):
 d=scene
 weather.seed=1936
 pink=d.material("a06a56",.955)
 chalk=d.material("f9efdc",.885)
 lintel=d.material("886a57",.963)
 metal=d.material("4e5053",.543,.376)
 trim=d.material("d7b8ab",.926)
 brown=d.material("392b28",.803)
 box(span*.5,5.017,.097,span,5.32,.031,pink)
 box(span*.5,9.523,.092,span,3.719,.036,trim)
 box(span*.5,13.297,.091,span,3.827,.038,d.material("d5cbc0",.94))
 box(span*.5,3.433,.129,span,1.308,.061,d.material("b57461",.887))
 for band in [[4.078,.103,.208],[7.636,.124,.259],[7.744,.092,.183],[11.414,.108,.188],[15.011,.168,.228],[15.128,.074,.336]]:
  box(span*.5,band[0],.118+band[2]*.5,span+.031,band[1],band[2],chalk)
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
  var shade=Color.WHITE.darkened(weather.randf_range(.001,.24))
  var depth=.1595 if j%2 else .11
  d.box(at(x,y,depth+.002+.00067*(j%3)),Vector3(weather.randf_range(.017,.167),weather.randf_range(.039,.162),.009),trim if j%2 else pink,yaw,shade,0.,weather.randf_range(-.387,.35))
 for i in CENTERS.size():window(i,CENTERS[i],0)
 for k in [1,2]:window(0,CENTERS[1],k)
 box(.14,9.262,.341,.11,11.816,.113,metal)
 box(.14,4.219,.345,.149,1.742,.158,brown)
 for k in 6:box(.14,4.186+k*1.912,.27,.189,.067,.312,metal)
 if "--spot660" in OS.get_cmdline_user_args() or d.measuring:
  print("TW_19_BAYS ",JSON.stringify(windows))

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
 return true
