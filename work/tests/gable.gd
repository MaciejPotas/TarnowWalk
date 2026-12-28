extends SceneTree
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 5: await process_frame
 current_scene.get_node("Interface").choose_start(false)
 for i in 10:await physics_frame
 var sp=current_scene.get_world_3d().direct_space_state
 var a=Vector3(-110.715,0,68.792)
 var u=Vector3(5.92,0,11.39).normalized()
 var n=u.cross(Vector3.UP)
 var slots=current_scene.get_node("CityLife").environment.window_nodes[0].find_child("Krakowska 8 1291",true,false)
 var v=slots.global_transform*slots.mesh.surface_get_arrays(0)[0]
 var idx=slots.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX]
 var cnt=0
 for i in range(0,idx.size(),3):
  var q=(v[idx[i]]+v[idx[i+1]]+v[idx[i+2]])/3.-a
  if q.dot(n)>-.22 and q.dot(u)>0 and q.dot(u)<12.85:cnt+=1
 print("gable room triangles ",cnt)
 for x in [0.,2.,4.,6.,8.,10.,12.83]:
  for z in [.4,2.,4.]:
   var p=a+u*x+n*z
   var hit=sp.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*2,p-Vector3.UP*8))
   print(x," ",z," ",hit.get("position")," ",hit.collider.name if hit else "missing")
 for v2 in [Vector2(-116.421,76.216),Vector2(-117.734,74.004),Vector2(-115.365,72.551),Vector2(-114.050,74.819),Vector2(-115.89,74.39)]:
  var p=Vector3(v2.x,0,v2.y)
  var hit=sp.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*4,p-Vector3.UP*8))
  print("kiosk ",hit.get("position")," ",hit.collider.name if hit else "missing")
 quit()
