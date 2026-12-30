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
 if scope in ["","moswest","mosrail"]:
  var rail=preload("res://v660/moscickiego/rail.gd")
  rail.gates(d,m)
  rail.new().hut(d)
 var meshes=m.bake()
 for group in meshes:
  var node=GEO._add(d,group,meshes[group],155.)
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
