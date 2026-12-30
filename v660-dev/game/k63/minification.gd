extends RefCounted

# These base images have no mip chain in the pinned PCK. Avoid a GPU readback
# of every other building's large, already imported texture at startup.
const EXTRA=[
 "res://world/district_wall_c4a072_144.jpg",
 "res://world/district_dc47_relief_2012_ccbysa.jpg",
 "res://world/district_district653_ochre_brick_146.jpg",
 "res://world/district_roof_7b6054_147.jpg",
 "res://world/district_dc48_grass653.jpg",
 "res://world/district_wall_d3c6b2_126.jpg",
 "res://world/district_window_sand_127.jpg",
 "res://world/district_display_128.jpg",
 "res://world/district_window_silver_129.jpg",
 "res://world/district_roof_8b5749_130.jpg",
 "res://world/district_wall_e5d8c6_133.jpg",
 "res://world/district_roof_736b62_134.jpg",
 "res://world/m4_patinate653.jpg",
 "res://world/ns3_tiles.png",
]
const SLOTS=[
 BaseMaterial3D.TEXTURE_ALBEDO, BaseMaterial3D.TEXTURE_NORMAL,
 BaseMaterial3D.TEXTURE_ROUGHNESS, BaseMaterial3D.TEXTURE_DETAIL_ALBEDO,
 BaseMaterial3D.TEXTURE_DETAIL_NORMAL, BaseMaterial3D.TEXTURE_DETAIL_MASK,
 BaseMaterial3D.TEXTURE_AMBIENT_OCCLUSION, BaseMaterial3D.TEXTURE_HEIGHTMAP
]
var cache={}
var mapped=0

func filter_material(mat):
 if not mat is StandardMaterial3D:return
 for slot in SLOTS:
  var tex=mat.get_texture(slot)
  if not tex:continue
  var path=tex.resource_path
  if not (path.begins_with("res://citylife/photo/") or path in EXTRA):continue
  if not cache.has(path):
   var image=tex.get_image()
   if not image or image.is_empty() or image.has_mipmaps():continue
   if image.is_compressed() and image.decompress()!=OK:continue
   var normal=slot==BaseMaterial3D.TEXTURE_NORMAL or slot==BaseMaterial3D.TEXTURE_DETAIL_NORMAL
   if image.generate_mipmaps(normal)!=OK:continue
   var filtered=ImageTexture.create_from_image(image)
   filtered.resource_name=path.get_file()
   cache[path]=filtered
  mat.set_texture(slot,cache[path])
  mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
  mapped+=1

func prepare(world,profile,loader=null):
 var seen={}
 for mesh in world.find_children("*","MeshInstance3D",true,false):
  if loader and loader.budget_spent():await loader.stage(32,"Szczegóły materiałów")
  if not mesh.mesh:continue
  for i in mesh.mesh.get_surface_count():
   var mat=mesh.get_active_material(i)
   if mat is StandardMaterial3D and not seen.has(mat):
    seen[mat]=true
    filter_material(mat)
 # Seasonal overrides can temporarily hide the actual photographic materials.
 for rec in profile.records:
  if loader and loader.budget_spent():await loader.stage(32,"Materiały zimowe")
  var mat=profile.material(rec[2])
  if not seen.has(mat):
   seen[mat]=true
   filter_material(mat)
