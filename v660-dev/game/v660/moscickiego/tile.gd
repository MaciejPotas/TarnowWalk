extends "res://v660/zydowska.gd"

# Number 4 and number 6 share the Krakowska render, physics and room
# batches. Each lot supplies its own survey mask and expected counts.
func face_point(_p):
 return false

func cut_face(a,b,c):
 return face_point(a) and face_point(b) and face_point(c)

func room_point(p):
 return p

func move_roof(id,points,triangles,paint,pitch):
 var key={4:"E4BF",6:"E0D4"}.get(id,id)
 var bounds=AABB(Vector3(points[0][0],points[0][1],points[0][2]),Vector3.ZERO)
 for point in points:bounds=bounds.expand(Vector3(point[0],point[1],point[2]))
 bounds=bounds.grow(.004)
 var node=d.get_parent().get_node("Krakowska/roof650_3")
 var tf=f.affine_inverse()*node.global_transform
 var rest=ArrayMesh.new()
 var roof=SurfaceTool.new()
 roof.begin(Mesh.PRIMITIVE_TRIANGLES)
 var count=0
 var corners={}
 for i in node.mesh.get_surface_count():
  var arr=node.mesh.surface_get_arrays(i)
  var pts=arr[Mesh.ARRAY_VERTEX]
  var indices=arr[Mesh.ARRAY_INDEX]
  if indices==null or indices.is_empty():indices=PackedInt32Array(range(pts.size()))
  var valid={}
  for k in indices:
   if valid.has(k):continue
   var p=tf*pts[k]
   valid[k]=false
   if not bounds.has_point(p):continue
   for j in points.size():
    var a=points[j]
    if p.distance_to(Vector3(a[0],a[1],a[2]))<.003:
     valid[k]=true
     corners[j]=true
     break
  var keep=PackedInt32Array()
  for k in range(0,indices.size(),3):
   if valid[indices[k]] and valid[indices[k+1]] and valid[indices[k+2]]:
    var a=node.to_global(pts[indices[k]])
    var b=node.to_global(pts[indices[k+1]])
    var c=node.to_global(pts[indices[k+2]])
    var n=(c-a).cross(b-a).normalized()
    for p in [a,b,c]:
     roof.set_normal(n if n.y>0. else -n)
     roof.add_vertex(p)
    count+=1
   else:
    for j in 3:keep.append(indices[k+j])
  if keep.is_empty():continue
  arr[Mesh.ARRAY_INDEX]=keep
  rest.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
  rest.surface_set_material(rest.get_surface_count()-1,node.mesh.surface_get_material(i))
 print("TW_MOS roof",id," ",count," ",corners.size())
 if corners.size()!=points.size() or count!=triangles:return false
 var sheet=MeshInstance3D.new()
 sheet.mesh=roof.commit()
 sheet.name="MOS_"+key+"_Slopes"
 sheet.material_override=d.roof_material(paint)
 sheet.material_override.set_shader_parameter("standing_seam",true)
 sheet.material_override.set_shader_parameter("sheet_size",pitch)
 d.add_child(sheet)
 node.mesh=rest
 return true

func replace_tile(label,parts,expected,retain_rooms=true):
 var changes=[]
 var cuts={}
 var cut_bodies={}
 for part in parts:
  var node=d.get_parent().get_node("Krakowska/"+part)
  var local=f.affine_inverse()*node.global_transform
  var inv=local.affine_inverse()
  var replacement=ArrayMesh.new()
  var rooms=retain_rooms and part.begins_with("rooms")
  var count=0
  for i in node.mesh.get_surface_count():
   var arr=node.mesh.surface_get_arrays(i)
   var points=arr[Mesh.ARRAY_VERTEX]
   var indices=arr[Mesh.ARRAY_INDEX]
   if indices==null or indices.is_empty():indices=PackedInt32Array(range(points.size()))
   var keep=PackedInt32Array()
   var move={}
   for k in range(0,indices.size(),3):
    if cut_face(local*points[indices[k]],local*points[indices[k+1]],local*points[indices[k+2]]):
     count+=1
     if not rooms:continue
     for j in 3:move[indices[k+j]]=true
    for j in 3:keep.append(indices[k+j])
   if keep.is_empty():continue
   for k in move:points[k]=inv*room_point(local*points[k])
   arr[Mesh.ARRAY_INDEX]=keep
   arr[Mesh.ARRAY_VERTEX]=points
   replacement.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
   replacement.surface_set_material(replacement.get_surface_count()-1,node.mesh.surface_get_material(i))
  if count!=expected[parts.find(part)]:
   push_error("Unexpected facade triangle selection "+str([part,count]))
   return false
  cuts[part]=count
  changes.append([node,replacement])
  # Krakowska also creates physical trim on the old lime courses.
  if rooms:continue
  var collisions=0
  for collider in node.find_children("*","CollisionShape3D",true,false):
   if not collider.shape is ConcavePolygonShape3D:continue
   var faces=collider.shape.get_faces()
   var tf=f.affine_inverse()*collider.global_transform
   var cut=0
   for k in range(faces.size()-3,-1,-3):
    if cut_face(tf*faces[k],tf*faces[k+1],tf*faces[k+2]):
     for u in 3:faces.remove_at(k)
     cut+=1
   if cut:
    var shape=collider.shape.duplicate() if faces else null
    if shape:shape.set_faces(faces)
    changes.append([collider,shape])
    collisions+=cut
  if collisions:cut_bodies[part]=collisions
  if (part.begins_with("wall") or part.begins_with("lime") or part.begins_with("brick") or part.begins_with("m4patina")) and collisions!=count:
   push_error(label+" collision selection "+str([part,count,collisions]))
   return false
 print("TW_MOS ",label," collisions ",JSON.stringify(cut_bodies))
 print("TW_MOS ",label," replacement ",JSON.stringify(cuts))
 for edit in changes:
  if edit[0] is CollisionShape3D:edit[0].shape=edit[1]
  elif edit[1].get_surface_count():edit[0].mesh=edit[1]
  else:edit[0].hide()
 return true

func frontage_solid(x,b,t,z,w,depth,name=""):
 var body=d.barrier(pt(x,(t+b)*.5,z-depth*.5),Vector3(w,t-b,depth))
 body.basis=f.basis
 if name!="":body.name=name
 return body
