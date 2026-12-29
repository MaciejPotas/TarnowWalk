extends SceneTree
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 5: await process_frame
 var world=current_scene
 world.get_node("Interface").choose_start(false)
 for i in 8:await physics_frame
 var where=OS.get_environment("DUMP")
 var data=FileAccess.open(where+"/mesh.bin",FileAccess.WRITE)
 var rows=[]
 for n in world.find_children("*","MeshInstance3D",true,false):
  if not n.mesh or not n.is_visible_in_tree():continue
  var box=n.global_transform*n.get_aabb()
  if not box.intersects(AABB(Vector3(-344,-12,-60),Vector3(393,38,304))):continue
  if n.get_parent().name not in ["City","Krakowska","K63","Walowa"]:continue
  for j in n.mesh.get_surface_count():
   var m=n.mesh.surface_get_material(j)
   var a=n.mesh.surface_get_arrays(j)
   var v:PackedVector3Array=n.global_transform*a[0]
   var c=Color.WHITE
   var tex=""
   if m is BaseMaterial3D:
    c=m.albedo_color
    if m.albedo_texture:
     tex=m.albedo_texture.resource_path.get_file()+".png"
     if tex==".png":tex="signs.png"
     if not FileAccess.file_exists(where+"/"+tex):
      var img=m.albedo_texture.get_image()
      if img:
       if img.is_compressed():img.decompress()
       img.save_png(where+"/"+tex)
   var r=[str(world.get_path_to(n)),j,m.resource_name if m else "",c.to_html(),tex,[]]
   for ar in [v,a[3],a[4],a[Mesh.ARRAY_INDEX]]:
    var buf=ar.to_byte_array() if ar!=null else PackedByteArray()
    r[5].append(buf.size())
    data.store_buffer(buf)
   rows.append(r)
 data.close()
 var f=FileAccess.open(where+"/mesh.json",FileAccess.WRITE)
 f.store_string(JSON.stringify(rows));f.close()
 print(rows.size())
 quit()
