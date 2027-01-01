extends RefCounted

# Measured shells only. No invented shop names, window counts or roof pitches.
# The scene already contains the bishop's palace in its imported panorama.
const DATA="res://v660/moscickiego/shells.json"
const WALK=preload("res://v660/promenade.gd")

static func build(d,targets=[],loader=null):
 var shells=JSON.parse_string(FileAccess.get_file_as_string(DATA))
 var annex=preload("res://v660/moscickiego/annex.gd")
 if targets.is_empty() or annex.KEY in targets:shells[annex.KEY]=annex.record(d)
 var residence=preload("res://v660/moscickiego/house31b.gd")
 if targets.is_empty() or residence.KEY in targets:shells[residence.KEY]=residence.new().record(d)
 var pavilion=preload("res://v660/moscickiego/wilsona2.gd")
 if targets.is_empty() or pavilion.KEY in targets:shells[pavilion.KEY]=pavilion.new().record(d,shells[pavilion.KEY])
 var wilson=preload("res://v660/moscickiego/wilsona1.gd")
 if targets.is_empty() or wilson.KEY in targets:shells[wilson.KEY]=wilson.new().record(d)
 var shop47=preload("res://v660/moscickiego/house47.gd")
 if targets.is_empty() or shop47.KEY in targets:shells[shop47.KEY]=shop47.new().record(d)
 var shop45=preload("res://v660/moscickiego/house45.gd")
 if targets.is_empty() or shop45.KEY in targets:shells[shop45.KEY]=shop45.new().record(d)
 var north=preload("res://v660/moscickiego/house43.gd")
 if targets.is_empty() or north.KEY in targets:shells[north.KEY]=north.new().record(d)
 var cottage=preload("res://v660/moscickiego/house41.gd")
 if targets.is_empty() or cottage.KEY in targets:shells[cottage.KEY]=cottage.new().record(d)
 var flats=preload("res://v660/moscickiego/pulaskiego30.gd")
 if targets.is_empty() or flats.KEY in targets:shells[flats.KEY]=flats.new().record(d)
 var corner=preload("res://v660/moscickiego/pulaskiego31.gd")
 if targets.is_empty() or corner.KEY in targets:shells[corner.KEY]=corner.new().record(d,shells[corner.KEY])
 var facade=preload("res://v660/moscickiego/house35.gd")
 if targets.is_empty() or facade.KEY in targets:shells[facade.KEY]=facade.new().record(d,shells[facade.KEY])
 var garage=preload("res://v660/moscickiego/garage120.gd")
 if targets.is_empty() or garage.KEY in targets:shells[garage.KEY]=garage.new().record(d)
 var plaster=d.material("c7bcaa",.83)
 plaster.normal_enabled=true
 plaster.normal_texture=d.plaster.normal_texture
 plaster.normal_scale=d.plaster.normal_scale
 plaster.uv1_triplanar=true
 plaster.uv1_scale=d.plaster.uv1_scale
 var roof=d.roof_material("795344")
 var built=[]
 for key in shells:
  if targets.is_empty():
   if key=="D6AD":continue
  elif key not in targets:continue
  if d.has_node("Lot_"+key):
   push_error("Repeated survey ID "+key)
   continue
  if loader and loader.budget_spent():await loader.stage(65,"Zabudowa Mościckiego")
  var record=shells[key]
  var mesh=ArrayMesh.new()
  var walls=surface(mesh,record,false,d.material("c9c6d0",.86) if key==facade.KEY else plaster,d)
  var finish=roof
  if key in [cottage.KEY,shop45.KEY]:finish=d.roof_material("a14739")
  if key==wilson.KEY:finish=d.roof_material("424043")
  if key==shop47.KEY:
   finish=d.roof_material("a7a5a4")
   finish.set_shader_parameter("standing_seam",true)
  if key==corner.KEY:
   finish=d.roof_material("79504a")
   finish.set_shader_parameter("standing_seam",true)
  if key in [residence.KEY,facade.KEY]:
   finish=d.roof_material("676869")
   finish.set_shader_parameter("standing_seam",true)
  if key in [annex.KEY,garage.KEY,flats.KEY,north.KEY,pavilion.KEY]:
   finish=d.roof_material("676066")
   finish.set_shader_parameter("profiled",false)
  var slopes=surface(mesh,record,true,finish,d)
  if walls.is_empty() or slopes.is_empty():
   push_error("Incomplete survey "+key)
   continue
  var body=StaticBody3D.new()
  body.name="Lot_"+key
  var visual=MeshInstance3D.new()
  visual.mesh=mesh
  visual.name="Envelope"
  visual.visibility_range_end=530.
  visual.visibility_range_end_margin=36.
  var solid=CollisionShape3D.new()
  solid.shape=ConcavePolygonShape3D.new()
  solid.shape.set_faces(walls)
  solid.shape.backface_collision=true
  body.add_child(solid)
  body.add_child(visual)
  d.add_child(body)
  built.append(key)
 print("TW_MOS shells ",JSON.stringify(built))
 return built

static func surface(mesh,record,roof,material,d):
 var vertices=PackedVector3Array()
 var normals=PackedVector3Array()
 for face in record[1]:
  if (face[0]=="Roof")!=roof:continue
  var ring=PackedVector3Array()
  for p in face[1]:
   var v=Vector3(p[0],p[2],p[1])
   if not roof and absf(v.y-record[0])<.01:
    v.y=minf(v.y-1.6,WALK.floor_sample(d,v)-.45)
   ring.append(v)
  var normal=Vector3.ZERO
  for i in ring.size():normal+=(ring[i-1]-ring[0]).cross(ring[i]-ring[0])
  if normal.length_squared()<.000001:continue
  # The XZ mapping turns the GML north coordinate into negative Z.
  normal=normal.normalized()
  if roof and normal.y<0.:normal=-normal
  var axis=normal.abs().max_axis_index()
  var plane=PackedVector2Array()
  for v in ring:plane.append(Vector2(v[(axis+1)%3],v[(axis+2)%3]))
  var indices=Geometry2D.triangulate_polygon(plane)
  if indices.is_empty():
   push_error("Missing surface at "+str(ring[0]))
   continue
  for j in range(0,indices.size(),3):
   var u=ring[indices[j]]
   var v=ring[indices[j+1]]
   var w=ring[indices[j+2]]
   vertices.append(u)
   if (v-u).cross(w-u).dot(normal)>0.:
    vertices.append(w)
    vertices.append(v)
   else:
    vertices.append(v)
    vertices.append(w)
   for k in 3:normals.append(normal)
 if not vertices.is_empty():
  var arrays=[]
  arrays.resize(Mesh.ARRAY_MAX)
  arrays[Mesh.ARRAY_VERTEX]=vertices
  arrays[Mesh.ARRAY_NORMAL]=normals
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  mesh.surface_set_material(mesh.get_surface_count()-1,material)
 return vertices
