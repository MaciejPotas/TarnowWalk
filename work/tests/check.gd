extends SceneTree
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 5: await process_frame
 current_scene.get_node("Interface").choose_start(false)
 for i in 5: await physics_frame
 for cs in current_scene.get_node("WalkBoundary").get_children():
  var a=cs.global_transform*Vector3(cs.shape.size.x*.5,0,0)
  var b=cs.global_transform*Vector3(-cs.shape.size.x*.5,0,0)
  if min(a.x,b.x)<-67 and max(a.x,b.x)>-115 and max(a.z,b.z)>31 and min(a.z,b.z)<85:print(cs.get_index()," ",a," ",b)
 var city=current_scene.get_node("CityLife")
 for n in city.environment.window_nodes[0].find_children("*","MeshInstance3D",true,false):
  var box=n.global_transform*n.get_aabb()
  if not box.intersects(AABB(Vector3(-89,-5,9),Vector3(76,15,51))):continue
  var ar=n.mesh.surface_get_arrays(0)
  print(n.get_path()," ",box," ",ar[0].size()," ",ar[Mesh.ARRAY_INDEX].size() if ar[Mesh.ARRAY_INDEX] else -1)
 quit()
