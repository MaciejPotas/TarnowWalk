extends RefCounted

const GEO=preload("res://v660/models.gd")
const WALK=preload("res://v660/promenade.gd")
const INOX=Color("858b91")
const ENAMEL=Color("e5e3d8")
const RED=Color("c22222")
const BLACK=Color("282932")

static func ground(d,x,z):
 var p=Vector3(x,0.,z)
 p.y=WALK.floor_sample(d,p)
 return p

static func furniture(d,scope=""):
 var m=GEO.new()
 var data=JSON.parse_string(FileAccess.get_file_as_string("res://v660/moscickiego/roads.json"))
 for row in data.features:
  if row[2]!="bus_stop":continue
  if scope!="":
   if scope in ["mosjoin","moslife"]:
    if row[0]!="4958532749":continue
   elif scope=="mos03":
    if row[0]!="T44":continue
   else:continue
  if row[0] in ["4958532749","T44"]:
   preload("res://v660/moscickiego/shelter.gd").new().build(d,m,row[0])
  var p=ground(d,row[1][0],row[1][1])
  m.group="Stop_"+row[0]
  var yaw=.02 if p.x> -1000 else (.1225 if row[0]=="T44" else .46)
  var rot=Basis(Vector3.UP,-yaw)
  m.tube(p-Vector3.UP*.13,p+Vector3.UP*3.2,.041,INOX,2,12)
  m.box(p+Vector3.UP*2.88,Vector3(.104,.76,.62),Color("16478b"),1,.02,rot)
  m.box(p+Vector3.UP*2.925,Vector3(.116,.48,.504),ENAMEL,1,.012,rot)
  m.box(p+Vector3.UP*2.91,Vector3(.129,.154,.413),BLACK,1,.013,rot)
  for j in 5:
   m.box(p+Vector3.UP*2.943+rot.z*(j-2)*.076,Vector3(.142,.061,.061),ENAMEL,1,0.,rot)
  for side in [-1,1]:
   var c=p+Vector3.UP*2.838+rot.z*side*.125
   m.tube(c-rot.x*.079,c+rot.x*.079,.044,BLACK,1,12)
  m.box(p+Vector3.UP*1.52,Vector3(.09,.64,.41),Color("992c32"),1,.02,rot)
  m.box(p+Vector3.UP*1.52,Vector3(.095,.58,.35),ENAMEL,1,0.,rot)
  for j in 12:
   m.box(p+Vector3.UP*(1.305+j*.041),Vector3(.1,.011,.26),BLACK,1,0.,rot)
  d.barrier(p+Vector3.UP*1.35,Vector3(.16,2.7,.18)).name="StopPost_"+row[0]
 if scope in ["","mos12","mosgroup"]:
  var p=ground(d,-299.535,26.341)
  m.group="KANA_Drive"
  m.tube(p-Vector3.UP*.15,p+Vector3.UP*2.813,.041,INOX,2,12)
  var axis=Vector3(-.241,0.,-.971).normalized()
  var head=p+Vector3.UP*2.539
  m.tube(head+axis*.048,head+axis*.091,.326,RED,1,36)
  m.tube(head+axis*.092,head+axis*.097,.236,ENAMEL,1,36)
  var rot=Basis(Vector3.UP,.243)
  for y in [1.681,2.021]:
   m.box(p+Vector3.UP*y+axis*.071,Vector3(.631,.296,.052),BLACK,1,.02,rot)
   m.box(p+Vector3.UP*y+axis*.096,Vector3(.589,.257,.033),ENAMEL,1,.013,rot)
  for j in 3:m.box(p+Vector3.UP*(1.73-j*.046)+axis*.12,Vector3(.435,.012,.014),BLACK,1,0.,rot)
  m.box(p+Vector3.UP*2.+axis*.125,Vector3(.363,.067,.017),BLACK,1,0.,rot)
  for s in [-1.,1.]:
   var a=p+Vector3.UP*1.95+axis*.125+rot.x*.135*s
   m.tube(a,a+axis*.022,.041,BLACK,1,12)
  d.barrier(p+Vector3.UP*1.36,Vector3(.111,2.78,.111))
 if scope in ["","baylas","baysow"]:preload("res://v660/moscickiego/parking.gd").new().build(d,m)
 if scope in ["","mosfork"]:fork(d,m)
 if scope in ["","moswest","mosrail"]:
  var rail=preload("res://v660/moscickiego/rail.gd")
  rail.gates(d,m)
  rail.new().hut(d)
 var meshes=m.bake()
 for group in meshes:
  var node=GEO._add(d,group,meshes[group],155.)
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON

# Octagonal B-20 at the northbound stop. Metal and lettering share a
# single orientation. Each ring has a separate depth to avoid shimmer.
static func stop_sign(d,m,p,n):
 var u=Vector3(n.z,0.,-n.x)
 var center=p+Vector3.UP*2.52
 m.tube(p-Vector3.UP*.13,center+.14*Vector3.UP,.041,INOX,2,12)
 d.barrier(p+Vector3.UP*1.371,Vector3(.13,2.77,.13)).name="Fork_STOP"
 for ring in [[.443,.054,INOX],[.429,.073,ENAMEL],[.391,.087,RED]]:
  var c=center+n*ring[1]
  var vertices=[]
  for i in 8:
   var a=(i+.5)*PI*.25
   vertices.append(c+ring[0]*(cos(a)*u+sin(a)*Vector3.UP))
  for i in 8:
   m.layer(1).quad(c,vertices[i-1],vertices[i],c,n,ring[2])
   if ring[2]==INOX:m.layer(1).quad(c,vertices[i],vertices[i-1],c,-n,INOX)
 var text=Label3D.new()
 text.text="STOP"
 text.font_size=92
 text.pixel_size=.00254
 text.outline_size=0
 text.visibility_range_end=56.
 text.position=center+n*.101
 text.rotation.y=atan2(n.x,n.z)
 d.add_child(text)
static func fork(d,m):
 m.group="Szujskiego"
 stop_sign(d,m,ground(d,-1604.52,-243.66),Vector3(.095,0.,.995).normalized())
 stop_sign(d,m,ground(d,-1612.5,-180.46),Vector3(-.052,0.,-.998).normalized())
 # B-2 on the north verge of the short eastbound connection.
 var foot=ground(d,-1766.95,-236.98)
 var head=foot+Vector3.UP*2.445
 var axis=Vector3(.956,0.,.293).normalized()
 m.tube(foot-Vector3.UP*.11,head,.039,INOX,2,12)
 m.tube(head,head+axis*.084,.328,INOX,2,32)
 m.tube(head+axis*.086,head+axis*.127,.314,RED,1,32)
 m.box(head+axis*.142,Vector3(.511,.131,.026),ENAMEL,1,.005,Basis(Vector3.UP,1.273))
 d.barrier(foot+Vector3.UP*1.25,Vector3(.13,2.52,.13)).name="Fork_B2"
 # Paired raised refuge ends leave the full zebra open in the middle.
 var rot=Basis(Vector3.UP,.109)
 for side in [-1.,1.]:
  var x=-1601.14+side*2.72
  var base=ground(d,x,-254.74-side*.298)
  m.box(base+Vector3.UP*.061,Vector3(1.02,.224,2.36),Color("bcaa90"),1,.093,rot)
  m.box(base+Vector3.UP*.17,Vector3(.73,.045,2.04),Color("8b5851"),1,.02,rot)
  var pole=base-rot.z*side*.62
  m.tube(pole,pole+Vector3.UP*2.36,.043,INOX,2,12)
  var sign=pole+Vector3.UP*2.18
  var front=rot.x*side
  m.tube(sign,sign+front*.122,.318,INOX,2,24)
  m.tube(sign+front*.125,sign+front*.161,.298,Color("144989"),1,24)
  var mid=sign+front*.166
  var diag=(rot.z*side+Vector3.UP).normalized()
  m.tube(mid+diag*.19,mid-diag*.17,.031,ENAMEL,1,8)
  for off in [rot.z*side,Vector3.UP]:m.tube(mid-diag*.17,mid-diag*.17+off*.15,.028,ENAMEL,1,8)
  var lip=d.barrier(base+Vector3.UP*.074,Vector3(.99,.181,2.34))
  lip.basis=rot
  d.barrier(pole+Vector3.UP*1.18,Vector3(.14,2.36,.14))
