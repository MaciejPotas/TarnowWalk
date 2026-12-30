extends RefCounted

# Patch only the named surfaces from the 62w build. Keep all other scene resources.
static func apply(world:Node,loader=null):
 if world.has_node("K63"):return
 var folder=Node3D.new()
 folder.name="K63"
 world.add_child(folder)
 preload("res://k63/backdrop.gd").apply(world,folder)
 preload("res://k63/portals.gd").apply(world,folder)
 var plan=JSON.parse_string(FileAccess.get_file_as_string("res://k63/layout.json"))
 var data=FileAccess.open("res://k63/layout.bin",FileAccess.READ)
 for path in plan.edits:
  if loader and loader.budget_spent():await loader.stage(30,"Chodniki i przejścia")
  var target=world.get_node(path)
  var original=target.mesh
  var replacement=ArrayMesh.new()
  for i in original.get_surface_count():
   var arrays=original.surface_get_arrays(i)
   var change=plan.edits[path].get(str(i))
   if change:
    if arrays[Mesh.ARRAY_VERTEX].size()!=int(change.n) or arrays[Mesh.ARRAY_INDEX].size()!=int(change.k):
     push_error("K63 geometry mismatch "+path+" "+str(i))
     return
    if change.has("drop"):continue
    if change.has("index"):
     data.seek(int(change.index[0]))
     arrays[Mesh.ARRAY_INDEX]=data.get_buffer(int(change.index[1])).to_int32_array()
    if change.has("color"):
     data.seek(int(change.color[0]))
     arrays[Mesh.ARRAY_COLOR]=data.get_buffer(int(change.color[1])).to_color_array()
    if change.has("vertex"):
     data.seek(int(change.vertex[0]))
     var v:PackedVector3Array=data.get_buffer(int(change.vertex[1])).to_vector3_array()
     arrays[Mesh.ARRAY_VERTEX]=target.global_transform.affine_inverse()*v
   replacement.add_surface_from_arrays(original.surface_get_primitive_type(i),arrays)
   replacement.surface_set_material(replacement.get_surface_count()-1,original.surface_get_material(i))
   replacement.surface_set_name(replacement.get_surface_count()-1,original.surface_get_name(i))
  target.mesh=replacement
  if path=="Krakowska/sidewalk650_2":
   # Keep remaining faces in this block and remove the former gravel walk's collision.
   var cs=target.get_node("sidewalk650_2_col/CollisionShape3D")
   var old_shape=cs.shape
   var new_shape=replacement.create_trimesh_shape()
   if old_shape.get_faces().size()-new_shape.get_faces().size()!=432:
    push_error("Museum sidewalk collision topology mismatch")
    return
   new_shape.backface_collision=old_shape.backface_collision
   cs.shape=new_shape
 var atlas=Image.new()
 atlas.load_png_from_buffer(FileAccess.get_file_as_bytes("res://k63/signs.dat"))
 atlas.generate_mipmaps()
 var paint=ImageTexture.create_from_image(atlas)
 for batch in plan.meshes:
  if loader and loader.budget_spent():await loader.stage(30,"Pierzeje i szyldy")
  var geom=ArrayMesh.new()
  for surface in batch.layers:
   var a=[]
   a.resize(Mesh.ARRAY_MAX)
   var size=int(surface.count)
   data.seek(int(surface.start))
   a[Mesh.ARRAY_VERTEX]=data.get_buffer(size*12).to_vector3_array()
   a[Mesh.ARRAY_NORMAL]=data.get_buffer(size*12).to_vector3_array()
   a[Mesh.ARRAY_COLOR]=data.get_buffer(size*16).to_color_array()
   a[Mesh.ARRAY_TEX_UV]=data.get_buffer(size*8).to_vector2_array()
   geom.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
   var mat=StandardMaterial3D.new()
   mat.resource_name="K63 "+surface.id
   mat.vertex_color_use_as_albedo=true
   mat.vertex_color_is_srgb=true
   mat.roughness=.84
   if surface.id=="paint" or surface.id=="board":
    mat.albedo_texture=paint
    mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    mat.roughness=.48
   elif surface.id=="glass":
    mat.roughness=.21
    mat.metallic=.16
   elif surface.id=="metal":
    mat.roughness=.42
    mat.metallic=.47
   geom.surface_set_material(geom.get_surface_count()-1,mat)
  var node=MeshInstance3D.new()
  node.mesh=geom
  node.name=batch.name
  folder.add_child(node)
 for block in plan.get("solids",[]):
  var body=StaticBody3D.new()
  body.name=block.id
  folder.add_child(body)
  var shape=ConvexPolygonShape3D.new()
  var points=PackedVector3Array()
  for p in block.points:points.append(Vector3(p[0],p[1],p[2]))
  shape.points=points
  var cs=CollisionShape3D.new()
  cs.shape=shape
  body.add_child(cs)
 if plan.ramps.size()>0:
  var body=StaticBody3D.new()
  body.name="Thresholds"
  folder.add_child(body)
  for ramp in plan.ramps:
   var shape=ConvexPolygonShape3D.new()
   var points=PackedVector3Array()
   for p in ramp:points.append(Vector3(p[0],p[1],p[2]))
   shape.points=points
   var cs=CollisionShape3D.new()
   cs.shape=shape
   body.add_child(cs)
 print("K63 loaded ",plan.meshes.size()," groups / ",plan.edits.size()," adjusted meshes")
