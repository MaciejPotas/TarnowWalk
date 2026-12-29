extends SceneTree
func _initialize():call_deferred("run")
func local(x,y,z):
 var u=Vector3(-23.42,0,13.38).normalized()
 return Vector3(-99.05163,y,62.12864)+u*x+u.cross(Vector3.UP)*z
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 5: await process_frame
 current_scene.get_node("Interface").choose_start(false)
 for i in 9:await physics_frame
 var sp=current_scene.get_world_3d().direct_space_state
 for z in [2.,1.,.6,0.,-.5,-1.,-2.,-3.,-4.,-5.,-6.,-7.,-8.,-9.,-10.,-11.,-12.,-12.65,-13.,-14.,-16.]:
  var row=[]
  for x in [-1.,0.,1.]:
   var hit=sp.intersect_ray(PhysicsRayQueryParameters3D.create(local(x,0,z),local(x,-8,z)))
   row.append(snappedf(hit.position.y,.001) if hit else -99)
  print(z," ",row)
 quit()
