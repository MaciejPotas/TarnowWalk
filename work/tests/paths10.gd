extends SceneTree
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 5: await process_frame
 current_scene.get_node("Interface").choose_start(false)
 for i in 9:await physics_frame
 var sp=current_scene.get_world_3d().direct_space_state
 var a=Vector3(-116.228,0,115.712)
 var u=Vector3(31.302,0,-17.58).normalized()
 var n=u.cross(Vector3.UP)
 var owners={}
 for x in range(-9,11):
  var row=""
  for z in range(-34,-11):
   var p=a+x*u+z*n
   var hit=sp.intersect_ray(PhysicsRayQueryParameters3D.create(p,p-Vector3.UP*9))
   if hit.is_empty():
    row+="?"
    continue
   if not owners.has(hit.collider):
    var shape=hit.collider.shape_owner_get_owner(hit.collider.shape_find_owner(hit.shape))
    owners[hit.collider]=str(owners.size())
    print(owners[hit.collider]," ",shape.get_path()," ",shape.shape.get_class()," ",shape.shape.get_faces().size() if shape.shape is ConcavePolygonShape3D else 0," h=",hit.position.y-p.x*.0282857)
   row+=owners[hit.collider]
  print(x," ",row)
 quit()
