extends RefCounted

# PL.PZGiK LoD2, ID-1263-289CB8DD-E191-049C-E053-CC2BA8C00B14.
# Survey XYZ (north inverted), before translating the 199.04 m datum.
const RIM=[
 Vector3(-539.97,217.92,96.83), Vector3(-530.01,217.48,95.44),
 Vector3(-528.82,217.44,103.98),Vector3(-527.81,217.41,111.27),
 Vector3(-527.83,217.48,153.41),Vector3(-537.78,217.91,153.57),
 Vector3(-537.86,217.85,110.74),Vector3(-538.85,217.88,104.26)]
const CURB=[
 Vector3(-535.87,217.80,134.36), Vector3(-531.31,217.60,133.91),
 Vector3(-531.71,217.61,129.90), Vector3(-536.27,217.81,130.35)]
const UPPER=[219.43,219.10,219.18,219.51]
const STUCCO=Color("ece1c7")
const ZINC=Color("777f80")
const IVORY=Color("ebecdc")
const SNOW=Color("d9e3eb")
const GEOMETRY=preload("res://v660/models.gd")

static func build(d):
 envelope(d)
 shared_wall(d,d.height(-533.62,116.19))

static func envelope(d):
 var grade=d.height(-533.62,116.19)
 var offset=Vector3.UP*(grade-199.04)
 var geometry=GEOMETRY.new()
 geometry.group="E191_Envelope"
 var facade=geometry.layer(1)
 var top=geometry.layer(6)
 var wall=[]
 var base=[]
 var roof=[]
 for pt in RIM:wall.append(pt+offset)
 for i in 4:
  base.append(CURB[i]+offset)
  roof.append(Vector3(CURB[i].x,UPPER[i],CURB[i].z)+offset)
 for i in 8:
  var a=wall[i]
  var b=wall[(i+1)%8]
  var normal=Vector3.UP.cross(b-a).normalized()
  # The north yard descends into the open passage at no. 32.
  # Extend just its footings. Keep the datum and the E190 party wall.
  var low_a=grade-.681 if i in [0,1,2,7] else grade
  var low_b=grade-.681 if (i+1)%8 in [0,1,2,7] else grade
  facade.quad(Vector3(a.x,low_a,a.z),Vector3(b.x,low_b,b.z),b,a,normal,STUCCO)
 for i in 4:
  var j=(i+1)%4
  var normal=Vector3.UP.cross(base[i]-base[j]).normalized()
  facade.quad(base[i],base[j],roof[j],roof[i],normal,ZINC)
 # The two short north sections follow the bend in the plan. The four
 # trapezoids in the long section leave the penthouse opening uncovered.
 top.quad(wall[0],wall[1],wall[2],wall[7],Vector3.UP,SNOW)
 top.quad(wall[7],wall[2],wall[3],wall[6],Vector3.UP,SNOW)
 top.quad(wall[6],wall[3],base[2],base[3],Vector3.UP,SNOW)
 top.quad(wall[3],wall[4],base[1],base[2],Vector3.UP,SNOW)
 top.quad(wall[4],wall[5],base[0],base[1],Vector3.UP,SNOW)
 top.quad(wall[5],wall[6],base[3],base[0],Vector3.UP,SNOW)
 top.quad(roof[0],roof[1],roof[2],roof[3],Vector3.UP,SNOW)
 var mesh=geometry.bake()["E191_Envelope"]
 var body=StaticBody3D.new()
 body.name="E191_Solid"
 var shape=CollisionShape3D.new()
 shape.shape=mesh.create_trimesh_shape()
 shape.shape.backface_collision=true
 body.add_child(shape)
 d.add_child(body)
 var exterior=MeshInstance3D.new()
 exterior.name="E191_Envelope"
 exterior.mesh=mesh
 d.add_child(exterior)
 var trim=GEOMETRY.new()
 trim.group="E191_Reveals"
 for i in 8:
  var a=wall[i]
  var b=wall[(i+1)%8]
  var delta=Vector3(b.x-a.x,0.,b.z-a.z)
  var axis=delta.normalized()
  var front=Vector3.UP.cross(axis)
  var frame=Basis(-axis,Vector3.UP,front)
  var width=delta.length()
  trim.tube(a,b,.074,ZINC,2,8,true)
  var long_side=i in [3,5]
  # Survey_E191 owns both long elevations. The roof survey includes
  # the top of the parapet, not a sixth occupied floor.
  if long_side or i==4:continue
  var count=3
  for storey in 5:
   var line=a+Vector3.UP*(grade+2.564+storey*3.431-a.y)
   var run=width-1.947 if i==7 else width
   var trim_y=line+axis*run*.5+front*.098-Vector3.UP*1.382
   trim.box(trim_y,Vector3(run,.103,.179),STUCCO.darkened(.17),1,0.,frame)
   for k in count:
    if i==7 and k==2:continue # buried in the east return of DF78
    var center=line+axis*width*(k+.5)/count
    var w=1.453 if long_side else 1.213
    trim.box(center+front*.086,Vector3(w+.221,1.843,.163),IVORY,1,0.,frame)
    trim.box(center+front*.177,Vector3(w,1.689,.093),Color("384551"),2,0.,frame)
    trim.box(center+front*.253,Vector3(.048,1.684,.057),IVORY,1,0.,frame)
    trim.box(center+front*.254+Vector3.UP*.514,Vector3(w,.044,.063),IVORY,1,0.,frame)
    trim.box(center+front*.224-Vector3.UP*.902,Vector3(w+.266,.091,.381),ZINC,2,0.,frame)
 var details=MeshInstance3D.new()
 details.mesh=trim.bake()["E191_Reveals"]
 details.name="E191_Reveals"
 d.add_child(details)
 print("TW_E191 grade=",grade," top=",roof[3].y," faces=",mesh.get_faces().size()/3)


# E190 meets E191 at the exact same surveyed segment. Keep the rendering
# of both lots, but only E191 owns collision above its foundation.
static func shared_wall(d,grade):
 var node=d.get_parent().get_node("Krakowska/wall650_1297")
 var start=Vector2(-527.83,153.41)
 var end=Vector2(-537.78,153.57)
 var tangent=(end-start).normalized()
 var width=start.distance_to(end)
 var count=0
 for part in node.find_children("*","CollisionShape3D",true,false):
  if not part.shape is ConcavePolygonShape3D:continue
  var tf=part.global_transform
  var inv=tf.affine_inverse()
  var old=part.shape.get_faces()
  var keep=PackedVector3Array()
  var changed=0
  for i in range(0,old.size(),3):
   var points=[tf*old[i],tf*old[i+1],tf*old[i+2]]
   var same=true
   for v in points:
    var flat=Vector2(v.x,v.z)-start
    var u=flat.dot(tangent)
    if absf(flat.cross(tangent))>.004 or u<-.004 or u>width+.004 or v.y>1.38:
     same=false
     break
   if not same:
    for j in 3:keep.append(old[i+j])
    continue
   # Clip at the actual base of E191, preserving the original winding.
   var clipped=PackedVector3Array()
   for j in 3:
    var a=points[j-1]
    var b=points[j]
    if (a.y<grade)!=(b.y<grade):
     clipped.append(inv*a.lerp(b,(grade-a.y)/(b.y-a.y)))
    if b.y<grade:clipped.append(old[i+j])
   for j in range(1,clipped.size()-1):
    keep.append_array(PackedVector3Array([clipped[0],clipped[j],clipped[j+1]]))
   changed+=1
  if changed==0:continue
  count+=changed
  if changed!=3:
   push_error("Unexpected E190 shared face count "+str(changed))
   return
  var revised=part.shape.duplicate()
  revised.set_faces(keep)
  part.shape=revised
  print("TW660 E190 shared triangles=",changed," retained=",old.size()/3-changed," foundation=",keep.size()/3-old.size()/3+changed)
 if count!=3:push_error("E190/E191 party wall not resolved")
