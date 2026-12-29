extends SceneTree
func _initialize():call_deferred("run")
func local(x,y,z):return Vector3(-.485-.86604*x-.5*z,y,6.202+.5*x-.86604*z)
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 5: await process_frame
 current_scene.get_node("Interface").choose_start(false)
 for i in 9:await physics_frame
 var sp=current_scene.get_world_3d().direct_space_state
 for x in [2.,4.57,6.,9.2,12.,13.56,15.,21.,22.,23.,24.,25.,30.,31.82,33.,35.,36.7,38.,41.,42.,43.25,44.,45.]:
  var row=[]
  for z in [.61,.8,1.,1.22,1.48,1.75,2.,2.5]:
   var hit=sp.intersect_ray(PhysicsRayQueryParameters3D.create(local(x,2,z),local(x,-4,z)))
   row.append(snappedf(hit.position.y,.001) if hit else -99)
  var wall=sp.intersect_ray(PhysicsRayQueryParameters3D.create(local(x,.85,3),local(x,.85,-15)))
  print(x," ",row," wall ",snappedf(3-local(x,.85,3).distance_to(wall.position),.001) if wall else -99," ",wall.collider.name if wall else '')
 quit()
