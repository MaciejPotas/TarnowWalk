extends RefCounted

# OSM 906074649, southern edge of crossing 115 002 017. Dimensions
# above the footprint are estimates from the north-facing camera position.
const GEO=preload("res://v660/models.gd")
const WALK=preload("res://v660/promenade.gd")
const KEY="osm-906074649"
const IRON=Color("343134")
const STEEL=Color("797e87")
const LIGHT=Color("b8bcc1")
const PLASTER=Color("edd079")
const FELT=Color("3b3836")
const RED=Color("b22025")
const WHITE=Color("eae8db")
var m=GEO.new()
var origin:Vector3
var rot:Basis
var d

func point(x,y,z):
 return origin+rot*Vector3(x,y,z)

func box(x,y,z,w,h,depth,tone,kind=1,bevel=0.):
 m.box(point(x,y,z),Vector3(w,h,depth),tone,kind,bevel,rot)

func hut(scene):
 d=scene
 m.group=KEY
 rot=Basis(Vector3.UP,PI-.118)
 origin=Vector3(-1828.64,0.,-241.131)
 origin.y=WALK.floor_sample(d,point(-.637,0.,.21))
 var hit=d.barrier(point(0.,1.02,-1.408),Vector3(2.62,2.966,2.82))
 hit.name="Lot_"+KEY
 hit.basis=rot
 box(0.,1.06,-1.41,2.62,2.918,2.82,PLASTER)
 box(0.,-.18,-1.41,2.651,.436,2.848,Color("968366"))
 box(0.,2.505,-1.41,3.126,.115,3.244,IRON)
 # Stepped courses on four sloping felt surfaces, short ridge running N-S.
 for j in 9:
  var f=j/9.
  var g=(j+1)/9.
  var corners=[]
  for t in [f,g]:
   var z=1.621-1.556*t
   var x=1.556*(1.-t)
   var y=2.558+.825*t
   corners.append([point(-x,y,-1.41+z),point(x,y,-1.41+z),point(x,y,-1.41-z),point(-x,y,-1.41-z)])
  for i in 4:
   var a=corners[0][i-1]
   var b=corners[0][i]
   var c=corners[1][i]
   var e=corners[1][i-1]
   m.layer(1).quad(a,b,c,e,Vector3.UP,FELT.lightened(.018*(j%2)))
   if j and j%2==0:m.tube(a,b,.012,IRON,1,6)
   m.tube(a,e,.018,IRON,1,8)
 for s in [-1.,1.]:
  m.tube(point(-1.543,2.511,-1.41+1.6*s),point(1.543,2.511,-1.41+1.6*s),.052,IRON,2,12)
 m.tube(point(1.245,-.12,.071),point(1.245,2.298,.071),.048,IRON,2,12)
 m.tube(point(1.245,2.298,.071),point(1.448,2.52,.194),.049,IRON,2,12)
 for y in [.31,1.87]:m.ring(point(1.245,y,.071),rot.y,.052,.009,STEEL,2,12)
 var x=-.649
 box(x,1.008,.026,1.082,2.109,.079,IRON)
 box(x,1.013,.071,.977,2.012,.082,LIGHT,1,.021)
 for i in 12:
  box(x-.404+fmod(.241*i,.805),.052+fmod(.073*i,.177),.113,.036+i*.003,.019,.005,Color("999b96"))
 for i in 4:
  box(x-.236+i*.04,1.617+i*.005,.114,.039,.092-.014*i,.006,Color("d4d0b9"))
 box(x,2.087,.085,1.126,.084,.162,LIGHT,2,.01)
 box(x,2.264,.115,.294,.086,.129,WHITE,1,.032)
 for y in [.251,1.048,1.773]:
  box(x-.443,y,.126,.112,.066,.049,IRON,2)
  m.tube(point(x-.495,y-.071,.145),point(x-.495,y+.071,.145),.023,LIGHT,2,8)
 box(x+.341,.877,.132,.068,.224,.036,IRON,2)
 box(x+.292,.959,.171,.172,.037,.048,LIGHT,2,.009)
 box(x+.179,1.248,.122,.138,.189,.013,Color("cec5aa"))
 for i in 5:box(x+.181,1.287-i*.023,.131,.098,.008,.01,IRON,2)
 for j in 9:box(.625+(j-4)*.123,1.451,.087,.018,1.526,.019,IRON,2)
 for j in 4:
  for shift in [-.038,.038]:box(.625,.805+j*.43+shift,.103,1.131,.018,.02,IRON,2)
 for s in [-1.,1.]:
  for y in [.78,2.133]:box(.626+s*.457,y,.054,.043,.045,.111,IRON,2)
 var door=d.barrier(point(x,1.027,.1),Vector3(1.,2.05,.094))
 door.name="MOS_Entry_"+KEY
 door.basis=rot
 d.entrance_points[KEY]=[[point(x,1.027,.147),rot.z,rot.x,2.05]]
 var mesh=GEO._add(d,"MOS_"+KEY,m.bake()[KEY],185.)
 mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 mesh.reparent(hit,true)
 mesh.name="Envelope"
 print("TW_MOS hut ",origin," ",mesh.mesh.get_surface_count())

static func ground(scene,p):
 p.y=WALK.floor_sample(scene,p)
 return p

static func gates(scene,geo):
 geo.group="PKP_115"
 # Estimated utility span visible on the southern verge.
 var ends=[]
 for s in [-1.,1.]:
  var foot=ground(scene,Vector3(-1831.83+s*7.83,0.,-241.98+s*1.95))
  var head=foot+Vector3.UP*7.412
  geo.tube(foot-Vector3.UP*.23,head,.116,Color("969589"),1,10)
  geo.box(head-Vector3.UP*.27,Vector3(.095,.088,1.118),IRON)
  scene.barrier(foot+Vector3.UP*3.71,Vector3(.231,7.42,.231))
  ends.append(head)
 for side in [-1.,1.]:
  var prev=ends[0]+Vector3(0.,-.18,.391*side)
  for j in range(1,17):
   var t=j/16.
   var q=ends[0].lerp(ends[1],t)+Vector3(0.,-.18-1.42*t*(1.-t),.391*side)
   geo.tube(prev,q,.016,IRON,1,6)
   prev=q
 # Both southern mechanisms are visible in the 2021 photograph.
 # The northern pair is estimated from the OSM half-barrier tag.
 for side in [-1.,1.]:
  for end in [-1.,1.]:
   var x=-1831.83+side*5.36-end*.89
   if side>0. and end>0.:x+=.85
   var z=-252.551+end*8.98+side*1.35
   var base=ground(scene,Vector3(x,0.,z))
   geo.box(base+Vector3.UP*.117,Vector3(.651,.353,.619),IRON,2,.033)
   geo.box(base+Vector3.UP*.626,Vector3(.491,.826,.535),STEEL,2,.046)
   geo.box(base+Vector3.UP*.628+Vector3.FORWARD*.267,Vector3(.386,.678,.025),LIGHT,2,.013)
   geo.box(base+Vector3.UP*.903+Vector3.FORWARD*.285,Vector3(.181,.059,.022),IRON)
   var pivot=base+Vector3.UP*.56
   geo.tube(pivot-Vector3.RIGHT*.415,pivot+Vector3.RIGHT*.415,.076,IRON,2,12)
   for sign0 in [-1.,1.]:
    var pin=pivot+Vector3.RIGHT*.365*sign0
    geo.tube(pin-Vector3.FORWARD*.085,pin+Vector3.FORWARD*.085,.113,STEEL,2,12)
    geo.tube(pin-Vector3.FORWARD*.093,pin+Vector3.FORWARD*.093,.057,IRON,2,6)
    for j in 16:
     var a=pivot+Vector3(sign0*.365*(1.-j/16.),j*.342,0.)
     var b=pivot+Vector3(sign0*.365*(1.-(j+1)/16.),(j+1)*.342,0.)
     geo.tube(a,b,.039,RED if j%2 else WHITE,1,10)
     if j==3 or j==10:geo.tube(a,a-Vector3.RIGHT*sign0*.73*(1.-j/16.),.014,LIGHT,2,8)
   for j in 5:
    geo.tube(pivot+Vector3.UP*(5.472+j*.37),pivot+Vector3.UP*(5.472+(j+1)*.37),.038,RED if j%2 else WHITE,1,10)
   scene.barrier(base+Vector3.UP*.64,Vector3(.735,1.382,.53))
   if side!= -end:continue
   var mast=ground(scene,base+Vector3(side*.982,0.,side*.24))
   for j in 7:geo.tube(mast+Vector3.UP*j*.346,mast+Vector3.UP*(j+1)*.346,.063,RED if j%2==0 else WHITE,2,12)
   for k in [-1.,1.]:
    var a=mast+Vector3(0.,2.344,k*.203)
    geo.tube(a-Vector3.RIGHT*.122*side,a+Vector3.RIGHT*.221*side,.201,IRON,2,16)
    geo.tube(a+Vector3.RIGHT*.222*side,a+Vector3.RIGHT*.233*side,.145,Color("5d1518"),1,18)
   scene.barrier(mast+Vector3.UP*1.18,Vector3(.164,2.36,.174))
