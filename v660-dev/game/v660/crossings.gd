extends RefCounted

# Galvanised posts and a rolled edge behind the retroreflective face.
# The symbols share a single planar texture, including all small stripes.
const SILVER=Color("aaaead")
const GREY=Color("646563")
const BLACK=Color("171917")
const CENTER=2.744
const SIZE=.794
static func build(m):
 m.group="ZebraPost"
 m.tube(Vector3.DOWN*.16,Vector3.UP*3.021,.037,SILVER,2,16)
 m.tube(Vector3.DOWN*.11,Vector3.UP*.096,.071,GREY,2,16)
 m.ring(Vector3.UP*.092,Vector3.UP,.055,.014,SILVER,2,18)
 m.tube(Vector3.UP*3.014,Vector3.UP*3.037,.041,GREY,2,16)
 var centre=Vector3(0.,CENTER,.084)
 m.box(centre,Vector3(SIZE,SIZE,.026),SILVER,2,.011)
 for y in [CENTER-.243,CENTER+.245]:
  m.ring(Vector3.UP*y,Vector3.UP,.039,.008,GREY,2,16)
  m.box(Vector3(0.,y,.055),Vector3(.746,.028,.032),GREY,2,.004)
  for s in [-1,1]:
   m.tube(Vector3(.068*s,y,.028),Vector3(.068*s,y,.057),.013,SILVER,2,6)
 m.group="ZebraBracket"
 m.box(centre,Vector3(SIZE,SIZE,.026),SILVER,2,.011)
 for y in [CENTER-.243,CENTER+.245]:
  m.box(Vector3(0.,y,.055),Vector3(.746,.028,.032),GREY,2,.004)
static func panel():
 var rect=QuadMesh.new()
 rect.size=Vector2.ONE*(SIZE-.011)
 var film=ShaderMaterial.new()
 film.shader=preload("res://v660/crossing.gdshader")
 rect.material=film
 return rect
static func install(f):
 var signs=JSON.parse_string(FileAccess.get_file_as_string("res://v660/signs.json"))
 var face=panel()
 for row in signs:
  var p=Vector3(row[2],0.,row[3])
  p.y=preload("res://v660/promenade.gd").floor_sample(f.d,p)
  var bracket=row.size()>5
  var post=f.spawn("ZebraBracket" if bracket else "ZebraPost",p,row[4])
  if bracket:
   var reach=row[5]+.062
   var wall=f.d.material("848780",.61,.46)
   for y in [CENTER-.243,CENTER+.245]:
    f.d.box(post.transform*Vector3(reach*.5,y,.007),Vector3(reach+.094,.044,.058),wall,row[4])
   f.d.box(post.transform*Vector3(reach-.146,CENTER,.007),Vector3(.112,.76,.121),wall,row[4])
  else:
   var body=StaticBody3D.new()
   var col=CollisionShape3D.new()
   col.shape=CylinderShape3D.new()
   col.shape.height=2.98
   col.shape.radius=.055
   col.position.y=1.437
   body.add_child(col)
   post.add_child(body)
  post.name="D6_"+row[0]+("_a" if row[1]>0 else "_b")
  var front=MeshInstance3D.new()
  front.mesh=face
  front.position=Vector3(0.,CENTER,.0988)
  front.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  front.visibility_range_end=60.
  post.add_child(front)
  print("TW660 SIGN ",post.name," ",p)
