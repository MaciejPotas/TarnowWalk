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
  if scope!="" and (scope not in ["mosjoin","moslife"] or row[0]!="4958532749"):continue
  var p=ground(d,row[1][0],row[1][1])
  m.group="Stop_"+row[0]
  var yaw=.02 if p.x> -1000 else .46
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
  d.barrier(p+Vector3.UP*1.35,Vector3(.16,2.7,.18))
 if scope=="" or scope=="moswest":crossing(d,m)
 var meshes=m.bake()
 for group in meshes:
  var node=GEO._add(d,group,meshes[group],155.)
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON

# PKP 115 at OSM node 2047671006. The 1435 mm running faces are
# shaded in the same pass as the roadway. The barriers stay raised.
static func crossing(d,m):
 m.group="PKP_115"
 for s in [-1.,1.]:
  # Leave a clear path along ways 1020116967 and 527082558.
  var base=ground(d,-1831.83+5.1*s,-257.77 if s>0. else -245.49)
  m.box(base+Vector3.UP*.5,Vector3(.52,1.14,.44),Color("747779"),2,.038)
  m.box(base+Vector3.UP*.97,Vector3(.59,.22,.52),RED,1,.028)
  var pivot=base+Vector3.UP*1.04
  var dir=Vector3(.018*s,.994,-.109*s)
  for i in 12:
   m.tube(pivot+dir*i*.414,pivot+dir*(i+1)*.414,.054,RED if i%2 else ENAMEL,1,12)
  d.barrier(base+Vector3.UP*.65,Vector3(.55,1.3,.52))
  var mast=ground(d,base.x+s*1.31,base.z+s*.18)
  m.tube(mast,mast+Vector3.UP*2.91,.068,INOX,2,12)
  var head=mast+Vector3.UP*2.31
  m.box(head,Vector3(.135,.441,.85),BLACK,1,.055)
  for k in [-1.,1.]:
   var a=head+Vector3(0.,0.,k*.204)
   m.tube(a,a+Vector3.RIGHT*.109*s,.152,Color("621c20"),1,18)
   var rot=Basis(Vector3.RIGHT,.432*k)
   m.box(mast+Vector3.UP*3.02,Vector3(.074,.141,1.43),ENAMEL,1,.009,rot)
   for side in [-1.,1.]:
    m.box(mast+Vector3.UP*3.02+rot.z*side*.576,Vector3(.081,.144,.261),RED,1,.004,rot)
  d.barrier(mast+Vector3.UP*1.11,Vector3(.16,2.22,.16))
