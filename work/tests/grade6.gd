extends SceneTree
func _initialize():call_deferred("run")
func local(x,y,z):return Vector3(-59.415-.87466*x-.4847*z,y,39.962+.4847*x-.87466*z)
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 5: await process_frame
 current_scene.get_node("Interface").choose_start(false)
 for i in 9:await physics_frame
 var sp=current_scene.get_world_3d().direct_space_state
 for x in [3.03,13.,14.7,15.2,15.9,16.55,17.1,18.,29.55]:
  var row=[]
  for z in [.61,.8,1.,1.22,1.48,1.75,2.,2.5]:
   var hit=sp.intersect_ray(PhysicsRayQueryParameters3D.create(local(x,2,z),local(x,-4,z)))
   row.append(snappedf(hit.position.y,.001) if hit else -99)
  var wall=sp.intersect_ray(PhysicsRayQueryParameters3D.create(local(x,.85,3),local(x,.85,-15)))
  print(x," ",row," wall ",snappedf(3-local(x,.85,3).distance_to(wall.position),.001) if wall else -99," ",wall.collider.name if wall else '')
 quit()
