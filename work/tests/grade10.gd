extends SceneTree
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 5: await process_frame
 current_scene.get_node("Interface").choose_start(false)
 for i in 9:await physics_frame
 var sp=current_scene.get_world_3d().direct_space_state
 var a=Vector3(-116.535,0,115.767)
 var u=Vector3(31.94,0,-17.41).normalized()
 var n=u.cross(Vector3.UP)
 for x in [-17.,-12.,-8.,-3.,0.,3.,5.,8.,12.,16.]:
  var p=a+x*u
  var row=[]
  for z in [1.,2.,3.,5.,9.,-12.6,-14.,-19.,-25.,-32.]:
   var q=p+n*z
   var hit=sp.intersect_ray(PhysicsRayQueryParameters3D.create(q+Vector3.UP*.1,q-Vector3.UP*9))
   row.append(snappedf(hit.position.y,.001) if hit else -99)
  var wall=sp.intersect_ray(PhysicsRayQueryParameters3D.create(p+n*3-Vector3.UP*2,p-n*2-Vector3.UP*2))
  print(x," ",row," wall ",wall.get("position")," ",wall.collider.name if wall else "none")
 for cs in current_scene.get_node("WalkBoundary").get_children():
  var c=cs.global_transform*Vector3(cs.shape.size.x*.5,0,0)
  var d=cs.global_transform*Vector3(-cs.shape.size.x*.5,0,0)
  if min(c.x,d.x)<-90 and max(c.x,d.x)>-155 and max(c.z,d.z)>63 and min(c.z,d.z)<140:print(cs.get_index()," ",c," ",d)
 quit()
