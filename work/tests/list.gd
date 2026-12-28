extends SceneTree
func _initialize():call_deferred("run")
func run():
 var world=load("res://world/walk.tscn").instantiate()
 root.add_child(world)
 for n in world.get_children():
  print("NODE ",n.name," ",n.get_class()," ",n.get_child_count())
 for n in world.find_children("*","MeshInstance3D",true,false):
  if not n.mesh: continue
  var box=n.global_transform*n.get_aabb()
  if not box.intersects(AABB(Vector3(-140,-7,-60),Vector3(196,33,160))):continue
  var mats=[]
  for j in n.mesh.get_surface_count():
   var m=n.mesh.surface_get_material(j)
   mats.append(m.resource_name if m else '-')
  print(n.get_path(),' ',box,' ',mats.size(),' ',str(mats).left(160))
 quit()
