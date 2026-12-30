extends RefCounted

# A few horizon tiles are registered several metres above or below the
# pavement. Remove only complete triangles belonging to their original GML
# faces. Shared party walls survive through the replacement survey mesh.
static func coord(v):
 return Vector2i(roundi(v.x*100.),roundi(v.z*100.))

static func trim(d,rows):
 var survey={}
 for row in rows:
  var key=row[0][0]
  for face in row[1]:
   for vertex in face[1]:
    var point=Vector2i(roundi(vertex[0]*100.),roundi(vertex[1]*100.))
    if not survey.has(point):survey[point]={}
    survey[point][key]=true
 var removed={}
 var world=d.get_parent()
 for node in world.get_node("City").find_children("Survey backdrop*","MeshInstance3D",true,false):
  if not node.mesh or not node.is_visible_in_tree():continue
  var rebuilt=ArrayMesh.new()
  var changed=false
  for i in node.mesh.get_surface_count():
   var arrays=node.mesh.surface_get_arrays(i)
   var points=arrays[Mesh.ARRAY_VERTEX]
   var indices=arrays[Mesh.ARRAY_INDEX]
   if indices==null or indices.is_empty():indices=PackedInt32Array(range(points.size()))
   var keep=PackedInt32Array()
   for k in range(0,indices.size(),3):
    var a=coord(node.global_transform*points[indices[k]])
    var exclude=false
    if survey.has(a):
     var b=coord(node.global_transform*points[indices[k+1]])
     var c=coord(node.global_transform*points[indices[k+2]])
     for key in survey[a]:
      if survey.get(b,{}).has(key) and survey.get(c,{}).has(key):
       removed[key]=removed.get(key,0)+1
       exclude=true
       changed=true
       break
    # The original backing at DAC2 still crosses the recess even when
    # the survey shell is cut. Preserve the roof and the adjacent facades.
    if not exclude and node.name=="Survey backdrop 3 3" and a.x in [29754,29890,30134]:
     var gate=preload("res://v660/gold_portal.gd")
     var b_gate=node.global_transform*points[indices[k+1]]
     var c_gate=node.global_transform*points[indices[k+2]]
     if gate.legacy_face(node.global_transform*points[indices[k]],b_gate,c_gate):
      changed=true
      exclude=true
      removed["DAC2"]=removed.get("DAC2",0)+1
    # The standalone survey shell includes the gabled end triangles.
    # Require all three points inside the isolated E7C8 footprint.
    if not exclude and abs(a.x-32758)<426 and abs(a.y+17761)<414:
     exclude=true
     for corner in 3:
      var local=preload("res://v660/bima.gd")
      var pt=(node.global_transform*points[indices[k+corner]]-local.ORIGIN).rotated(Vector3.UP,-local.YAW)
      if absf(pt.x)>3.84 or absf(pt.z)>3.74:
       exclude=false
       break
     if exclude:
      changed=true
      removed["E7C8"]=removed.get("E7C8",0)+1
    if not exclude:
     keep.append(indices[k])
     keep.append(indices[k+1])
     keep.append(indices[k+2])
   # Keep the original material registration, including the slot of a
   # retired surface. Its zero-area index has no rasterized coverage.
   if not keep.size():keep=PackedInt32Array([0,0,0])
   arrays[Mesh.ARRAY_INDEX]=keep
   rebuilt.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
   rebuilt.surface_set_material(rebuilt.get_surface_count()-1,node.get_active_material(i))
  if not changed:continue
  if rebuilt.get_surface_count():node.mesh=rebuilt
  else:node.hide()
 print("TW660 survey tile replacement ",removed)
