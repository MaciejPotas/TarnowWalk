extends RefCounted

# Snapshot only the inspected meshes in world coordinates during --inspect.
# Surface names and indices let the offline audit trace a hit to its material.
const SITES=["OldTownEast/Rynek_02","OldTownEast/MarketWing_DD51/Survey","Rynek/Rynek 04","Rynek/Rynek 05","Rynek/Rynek 02","Rynek/Town Hall D7D1",
 "approaches/A602 Plac Kazimierza Wielkiego 2","approaches/A609 Rynek 4",
 "approaches/Passage vaults piers and glazed gallery","approaches/A944 Rynek 2","approaches/A608 Rynek 5"]
const CELLS=["695","795","796","797","798","1591","596","597"]

static func write(world,path):
 var output=FileAccess.open(path+"/surfaces.bin",FileAccess.WRITE)
 if not output:
  push_error("Could not write surface survey")
  return
 var names=SITES.duplicate()
 for site in ["Zydowska_3_DDB2","Zydowska_5_DDE6","DH_Swit_DE03/EastDrive","Burek_Stragany","Burek_Kratownica"]:
  names.append("OldTownEast/"+site)
 names.append("OldTownEast/Lot_osm-913610792/Envelope")
 names.append("OldTownEast/Rynek05Floor")
 for drum in ["StoneDrum","BrickDrum"]:names.append("OldTownEast/Lot_osm-910126414/"+drum)
 for site in preload("res://v660/pavilion_pair.gd").KEYS:
  names.append("OldTownEast/Lot_"+site+"/Envelope")
 var yard=AABB(Vector3(149.,5.72,-64.7),Vector3(39.,1.24,15.2))
 for mesh in world.find_children("*","MeshInstance3D",true,false):
  if not mesh.mesh or not mesh.is_visible_in_tree():continue
  var bounds=mesh.global_transform*mesh.get_aabb()
  if not bounds.intersects(yard) or minf(bounds.size.x,bounds.size.z)<1.1:continue
  var id=str(world.get_path_to(mesh))
  if id in names or not (id.begins_with("approaches/") or id.begins_with("Rynek/") or id.begins_with("OldTownEast/") or id.begins_with("City/")):continue
  if bounds.size.y<14. or "ground" in id.to_lower() or "stones" in id.to_lower():names.append(id)
 for cell in CELLS:
  for kind in ["wall","render"]:names.append("Krakowska/"+kind+"650_"+cell)
 var surfaces=[]
 for name0 in names:
  var node=world.get_node_or_null(name0)
  if not node is MeshInstance3D or not node.is_visible_in_tree():continue
  if not (node.mesh is ArrayMesh or node.mesh is CylinderMesh):continue
  # With the dummy renderer a PrimitiveMesh can expose zero server
  # surfaces. Request the actual procedural array directly in that case.
  var cylinder=node.mesh is CylinderMesh
  for index in (1 if cylinder else node.mesh.get_surface_count()):
   if not cylinder and node.mesh.surface_get_primitive_type(index)!=Mesh.PRIMITIVE_TRIANGLES:continue
   var arrays=node.mesh.get_mesh_arrays() if cylinder else node.mesh.surface_get_arrays(index)
   var points=node.global_transform*arrays[Mesh.ARRAY_VERTEX]
   var ids=arrays[Mesh.ARRAY_INDEX]
   if ids==null or ids.is_empty():ids=PackedInt32Array(range(points.size()))
   var material=node.material_override if cylinder else node.get_active_material(index)
   surfaces.append([name0,index,str(material.resource_name) if material else "",points.size(),ids.size()])
   output.store_buffer(points.to_byte_array())
   output.store_buffer(ids.to_byte_array())
 output.close()
 var manifest=FileAccess.open(path+"/surfaces.json",FileAccess.WRITE)
 manifest.store_string(JSON.stringify(surfaces))
 manifest.close()
 print("TW660 geometry cache ",JSON.stringify([surfaces.size(),FileAccess.get_sha256(path+"/surfaces.bin"),FileAccess.get_sha256(path+"/surfaces.json")]))
