extends RefCounted

# Mościckiego 8. GUGiK kr650.json, ID-1263-289CB8DD-D760-049C-E053-CC2BA8C00B14.
# The original mesh uses a 205.99 m datum and a 1.6 m foundation.
# Use all three coordinates because E0D4 shares the two eastern corners.
const DATUM=-8.6859
const VERTICES=[
 [-254.27,43.87,[-10.2859,-5.5459]],[-255.49,46.98,[-10.2859,-5.4559]],
 [-254.91,45.50,[-4.8359]],[-251.34,45.06,[-10.2859,-5.5359,2.8441]],
 [-249.37,40.14,[-10.2859,.8941]],[-221.94,50.93,[-10.2859,-1.4459,.9141]],
 [-218.61,64.82,[-10.2859,-1.5359]],[-221.67,65.72,[-10.2859,-2.4659]],
 [-226.27,67.04,[-10.2859,-3.8659]],[-227.05,64.07,[-10.2859,-3.8659,.8341]],
 [-254.65,53.25,[-10.2859,.8141]],[-252.63,48.25,[-10.2859,-5.5659,2.7941]],
 [-251.88,46.62,[-4.8659,3.4541]],[-224.43,57.41,[-2.6359,3.4641]]]
const PARTS={"roof650_3":14,"wall650_599":20,"wall650_600":4,"wall650_699":11}

static func belongs(p):
 if p.x< -255.51 or p.x> -218.59 or p.z<40.12 or p.z>67.06:return false
 for point in VERTICES:
  if absf(p.x-point[0])>.003 or absf(p.z-point[1])>.003:continue
  for y in point[2]:
   if absf(p.y-y)<.003:return true
 return false

static func rebase(d):
 var grade=preload("res://v660/promenade.gd").floor_sample(d,Vector3(-253.30,0.,45.83))
 var lift=grade-DATUM
 var meshes=[]
 var shapes=[]
 var report={}
 var corners={}
 for part in PARTS:
  var node=d.get_parent().get_node("Krakowska/"+part)
  var mesh=ArrayMesh.new()
  var tf=node.global_transform
  var move=tf.basis.inverse()*Vector3.UP*lift
  var total=0
  for i in node.mesh.get_surface_count():
   var arrays=node.mesh.surface_get_arrays(i)
   var points=arrays[Mesh.ARRAY_VERTEX]
   var indices=arrays[Mesh.ARRAY_INDEX]
   if indices==null or indices.is_empty():indices=PackedInt32Array(range(points.size()))
   var match_ids={}
   for j in points.size():
    var p=tf*points[j]
    if not belongs(p):continue
    corners[Vector3i((p*100.).round())]=true
    match_ids[j]=true
    points[j]+=move
   for k in range(0,indices.size(),3):
    var changed=0
    for j in 3:
     if match_ids.has(indices[k+j]):changed+=1
    if changed==0:continue
    if changed!=3:
     push_error("D760 shared vertex "+part)
     return 0.
    total+=1
   arrays[Mesh.ARRAY_VERTEX]=points
   mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
   mesh.surface_set_material(i,node.mesh.surface_get_material(i))
  if total!=PARTS[part]:
   push_error("D760 mesh count "+part+" "+str(total))
   return 0.
  meshes.append([node,mesh])
  var collisions=0
  for collider in node.find_children("*","CollisionShape3D",true,false):
   if not collider.shape is ConcavePolygonShape3D:continue
   var faces=collider.shape.get_faces()
   var offset=collider.global_basis.inverse()*Vector3.UP*lift
   var changed=0
   for k in range(0,faces.size(),3):
    var n=0
    for j in 3:
     if belongs(collider.to_global(faces[k+j])):n+=1
    if n==0:continue
    if n!=3:
     push_error("D760 mixed collision "+part)
     return 0.
    for j in 3:faces[k+j]+=offset
    changed+=1
   if changed>0:
    var copy=collider.shape.duplicate()
    copy.set_faces(faces)
    shapes.append([collider,copy])
    collisions+=changed
  if part.begins_with("wall") and collisions!=total:
   push_error("D760 mismatch "+part+" "+str(collisions))
   return 0.
  report[part]=[total,collisions]
 for pair in meshes:pair[0].mesh=pair[1]
 for pair in shapes:pair[0].shape=pair[1]
 print("TW660 D760 datum ",JSON.stringify([grade,lift,corners.size(),report]))
 return lift

static func entry(d,center,axis,front,yaw,h):
 # Retain the existing door axes and rise. Trim on both sides of the reveal.
 for side in [-1,1]:
  var pier=center+axis*side*.916
  d.box(pier+Vector3.UP*(h*.5)+front*.183,Vector3(.171,h+.156,.296),d.trim,yaw)
  d.box(pier+Vector3.UP*.172+front*.21,Vector3(.231,.413,.363),d.metal,yaw)
  d.box(pier+Vector3.UP*(h-.066)+front*.252,Vector3(.246,.149,.369),d.trim,yaw)
  d.box(center+axis*side*.36+Vector3.UP*(h*.689)+front*.355,Vector3(.504,.692,.057),d.panes[0],yaw)
  for j in [-1,1]:
   d.box(center+axis*side*.36+Vector3.UP*(h*.689+j*.126)+front*.391,Vector3(.509,.024,.031),d.metal,yaw)
 d.box(center+Vector3.UP*(h+.278)+front*.369,Vector3(2.224,.1,.821),d.metal,yaw)
 d.box(center+Vector3.UP*(h+.213)+front*.563,Vector3(.728,.034,.113),d.lit,yaw)

static func short_walls(d):
 var grade=preload("res://v660/promenade.gd").floor_sample(d,Vector3(-253.30,0.,45.83))
 var metal=d.material("5f615e",.38,.49)
 for row in [[-252.63,48.25,-255.49,46.98],[-255.49,46.98,-254.27,43.87],[-254.27,43.87,-251.34,45.06]]:
  var a=Vector3(row[0],grade,row[1])
  var b=Vector3(row[2],grade,row[3])
  var axis=(b-a).normalized()
  var front=Vector3(axis.z,0.,-axis.x)
  var mid=(a+b)*.5
  var yaw=atan2(-axis.z,axis.x)
  d.box(mid+front*.047-Vector3.UP*.023,Vector3(a.distance_to(b),.877,.113),metal,yaw)
  d.box(mid+front*.081+Vector3.UP*.433,Vector3(a.distance_to(b),.064,.176),d.trim,yaw)
  if row[0]==-255.49:continue
  d.box(mid+front*.069+Vector3.UP*3.104,Vector3(a.distance_to(b),.118,.241),metal,yaw)
  d.box(mid+front*.069+Vector3.UP*1.847,Vector3(1.295,1.428,.184),d.trim,yaw)
  d.box(mid+front*.173+Vector3.UP*1.847,Vector3(1.068,1.245,.085),d.panes[0],yaw)
  for k in [-1,0,1]:
   d.box(mid+front*.23+Vector3.UP*1.847+axis*k*.329,Vector3(.034,1.242,.046),metal,yaw)
  d.box(mid+front*.228+Vector3.UP*2.013,Vector3(1.055,.046,.049),metal,yaw)
  d.box(mid+front*.151+Vector3.UP*1.143,Vector3(1.398,.082,.384),d.trim,yaw)
