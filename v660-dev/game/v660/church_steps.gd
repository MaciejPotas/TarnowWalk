extends RefCounted

# Keep the landing, pavement and 390 mm horizontal pitch fixed. The street
# varies by ~51 mm across the entrance. At each tread centre the existing
# ramp gives y = -12.421316 + d / 4 (measured in five independent lanes).
const OLD = [-12.630, -12.495, -12.360, -12.225]
const NEW = [-12.421, -12.324, -12.226, -12.129]

static func rebuild(root):
 var flight = root.get_node_or_null("Krakowska/stairs650_8")
 if not flight or not flight.mesh is ArrayMesh:
  push_error("DF82 staircase not found")
  return
 var mesh = flight.mesh
 var replacement = ArrayMesh.new()
 var tf = flight.global_transform
 var inv = tf.affine_inverse()
 var seen = [0,0,0,0]
 for i in mesh.get_surface_count():
  var arrays = mesh.surface_get_arrays(i)
  var pts = arrays[Mesh.ARRAY_VERTEX]
  for j in pts.size():
   var p = tf*pts[j]
   # This mesh also holds the side plinths and other flights along
   # Krakowska. Keep all geometry outside the central staircase intact.
   var rel = p-Vector3(-609.1835,0.,366.35725)
   var cross_street = rel.dot(Vector3(.808,0.,-.589))
   var approach = rel.dot(Vector3(-.589,0.,-.808))
   if absf(cross_street)>4.45 or approach < -.22 or approach>1.39:continue
   if absf(p.y+12.970)<.001:continue
   var matched = false
   for k in OLD.size():
    if absf(p.y-OLD[k])>.001:continue
    seen[k]+=1
    p.y = NEW[k]
    pts[j] = inv*p
    matched = true
    break
   if not matched:
    push_error("Unexpected DF82 stair level "+str(p))
    return
  arrays[Mesh.ARRAY_VERTEX] = pts
  replacement.add_surface_from_arrays(mesh.surface_get_primitive_type(i),arrays)
  replacement.surface_set_material(i,mesh.surface_get_material(i))
  replacement.surface_set_name(i,mesh.surface_get_name(i))
 if seen.has(0):
  push_error("Incomplete DF82 stair profile")
  return
 flight.mesh = replacement
 print("TW660 DF82 levels ",seen)
