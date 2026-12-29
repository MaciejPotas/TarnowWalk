extends RefCounted

# GUGiK LoD2, kr650.json, ID-1263-289CB8DD-DECF-049C-E053-CC2BA8C00B14.
# Survey Z is relative to 199.59 m. The original exporter lowered this roof
# by 1.42 m and set the base below the terrain used by this district.
const CORNERS = [
 Vector3(-704.54, 205.43, 415.68), Vector3(-699.65, 205.61, 412.19),
 Vector3(-695.32, 205.67, 418.33), Vector3(-700., 205.49, 421.91)]
const BASE = 199.59
const OLD_FLOOR = -13.132939
const PIECES = {"roof650_9":2, "wall650_1690":2, "wall650_1691":6}

# Two corners also belong to DECE. Match the old eave in all three axes
# before moving a vertex. The taller party wall has different Y values.
static func adjusted(p,grade):
 if p.y < -8.73 or p.y > -8.45: return p
 for corner in CORNERS:
  var old = corner + Vector3.UP*(OLD_FLOOR-BASE-1.42)
  if p.distance_to(old) < .003:
   return Vector3(p.x, grade+corner.y-BASE, p.z)
 return p

static func build(d,world):
 var grade = d.height(-699.88,417.03)
 var replacements = []
 var shapes = []
 var roof_faces = PackedVector3Array()
 for part in PIECES:
  var node = world.get_node("Krakowska/"+part)
  var mesh = ArrayMesh.new()
  var count = 0
  var tf = node.global_transform
  var inv = tf.affine_inverse()
  for i in node.mesh.get_surface_count():
   var arrays = node.mesh.surface_get_arrays(i)
   var points = arrays[Mesh.ARRAY_VERTEX]
   var indices = arrays[Mesh.ARRAY_INDEX]
   if indices==null or indices.is_empty(): indices=PackedInt32Array(range(points.size()))
   var moved = {}
   for j in points.size():
    var p = tf*points[j]
    var q = adjusted(p,grade)
    if p == q: continue
    points[j] = inv*q
    moved[j] = true
   for j in range(0,indices.size(),3):
    if not (indices[j] in moved or indices[j+1] in moved or indices[j+2] in moved): continue
    count += 1
    if part=="roof650_9":
     for k in 3: roof_faces.append(tf*points[indices[j+k]])
   arrays[Mesh.ARRAY_VERTEX] = points
   mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
   mesh.surface_set_material(i,node.mesh.surface_get_material(i))
  if count != PIECES[part]:
   push_error("Unexpected DECF surface count in "+part+": "+str(count))
   return
  replacements.append([node,mesh])
  for collider in node.find_children("*","CollisionShape3D",true,false):
   if not collider.shape is ConcavePolygonShape3D: continue
   var faces = collider.shape.get_faces()
   var local = collider.global_transform.affine_inverse()
   var changed = false
   for j in faces.size():
    var p = collider.global_transform*faces[j]
    var q = adjusted(p,grade)
    if p == q: continue
    changed = true
    faces[j] = local*q
   if changed:
    var copy = collider.shape.duplicate()
    copy.set_faces(faces)
    shapes.append([collider,copy])
    if part=="roof650_9": roof_faces.clear()
 for entry in replacements: entry[0].mesh = entry[1]
 for entry in shapes: entry[0].shape = entry[1]
 if not roof_faces.is_empty():
  var cap = StaticBody3D.new()
  cap.name = "DECF_Roof"
  var collision = CollisionShape3D.new()
  collision.shape = ConcavePolygonShape3D.new()
  collision.shape.set_faces(roof_faces)
  collision.shape.backface_collision = true
  cap.add_child(collision)
  d.add_child(cap)
 fascia(d,grade)
 print("TW_DECF grade=",grade," height=",CORNERS[2].y-BASE," mesh_parts=",replacements.size()," collision_parts=",shapes.size())

static func fascia(d,grade):
 # Retain the old storefront, lettering and horizontal string course.
 # Continue the cladding above them and cap only the three exposed edges.
 var wood = d.material("ac7948",.86)
 var trim = d.material("514941",.56,.36)
 for i in [0,1,3]:
  var a = CORNERS[i]+Vector3.UP*(grade-BASE)
  var b = CORNERS[(i+1)%4]+Vector3.UP*(grade-BASE)
  var span = Vector3(b.x-a.x,0.,b.z-a.z)
  var axis = span.normalized()
  var out = Vector3.UP.cross(axis)
  var yaw = atan2(-axis.z,axis.x)
  var width = span.length()
  var count = ceili(width/.199)
  for j in count:
   var p = a.lerp(b,(j+.5)/count)
   var height = p.y-(-8.76)
   d.box(p-Vector3.UP*(height*.5+.054)+out*.114,Vector3(width/count+.002,height,.257),wood,yaw)
   d.box(p-Vector3.UP*(height*.5+.054)+out*.282,Vector3(.089,height,.098),wood,yaw,Color("d4b68f"))
  d.box((a+b)*.5+out*.152-Vector3.UP*.065,Vector3(width+.12,.139,.454),trim,yaw,Color.WHITE,0.,atan2(b.y-a.y,width))
 # Two-leaf door in the existing opening on the exposed western wall.
 var axis=Vector3(4.54,0.,6.23).normalized()
 var normal=Vector3(-axis.z,0.,axis.x)
 var yaw=atan2(-axis.z,axis.x)
 var pivot=Vector3(-704.54,grade,415.68)+axis*1.711+normal*.354
 # Level the full landing above both edges of the falling pavement.
 var bottom=grade
 for k in range(-4,5):
  for reach in [.0,.241,.494,.673,.864]:
   var at=pivot+axis*k*.21+normal*reach
   var h=d.height(at.x,at.z)
   bottom=minf(bottom,h)
   pivot.y=maxf(pivot.y,h+.127)
 var bed=pivot.y-bottom+.445
 d.box(pivot-Vector3.UP*bed*.5+normal*.163,Vector3(1.666,bed,.631),trim,yaw)
 var apron=pivot+normal*.659-Vector3.UP*.065
 d.box(apron,Vector3(1.748,.187,.412),trim,yaw)
 d.barrier(apron,Vector3(1.748,.187,.412)).rotation.y=yaw
 d.barrier(pivot+Vector3.UP*.048+normal*.163,Vector3(1.669,.117,.636)).rotation.y=yaw
 var frame=d.material("5f4130",.69)
 var bronze=d.material("bc9457",.38,.67)
 d.box(pivot+Vector3.UP*1.372,Vector3(1.386,2.77,.144),trim,yaw)
 for side in [-1,1]:
  var pos=pivot+axis*(side*.326)
  d.box(pos+Vector3.UP*1.323+normal*.096,Vector3(.644,2.643,.104),frame,yaw)
  d.box(pos+Vector3.UP*1.915+normal*.152,Vector3(.482,1.173,.047),d.panes[int(side>0)],yaw)
  d.box(pos+Vector3.UP*.672+normal*.152,Vector3(.469,.979,.063),wood,yaw)
  for j in 6:d.box(pos+Vector3.UP*.669+normal*.204+axis*((j-2.5)*.069),Vector3(.054,.911,.037),frame,yaw)
  d.box(pos+Vector3.UP*1.183+normal*.238-axis*(.196*side),Vector3(.047,.432,.084),bronze,yaw)
 d.box(pivot+Vector3.UP*.048+normal*.163,Vector3(1.669,.117,.636),trim,yaw)
 d.box(pivot+Vector3.UP*2.91+normal*.241,Vector3(1.762,.083,.792),trim,yaw)
 d.box(pivot+Vector3.UP*2.84+normal*.399,Vector3(.623,.049,.112),d.lit,yaw)
 var light=OmniLight3D.new()
 light.position=pivot+Vector3.UP*2.723+normal*.79
 light.light_color=Color("fdd6a1")
 light.light_energy=1.51
 light.omni_range=3.618
 light.distance_fade_enabled=true
 light.distance_fade_begin=22.
 light.distance_fade_length=11.
 d.add_child(light)
 d.barrier(pivot+Vector3.UP*1.372+normal*.083,Vector3(1.468,2.797,.334)).rotation.y=yaw
