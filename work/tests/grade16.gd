extends SceneTree
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 5: await process_frame
 current_scene.get_node("Interface").choose_start(false)
 for i in 9:await physics_frame
 var sp=current_scene.get_world_3d().direct_space_state
 var room=current_scene.get_node("CityLife").environment.window_nodes[0].find_child("Krakowska 16 128D",true,false)
 print("room ",room)
 var ps=[Vector3(-188.94,0,115.77),Vector3(-215.84,0,131.37),Vector3(-156.19,0,120.27),Vector3(-165.56,0,100.14)]
 for pair in [[0,1],[2,3]]:
  var a=ps[pair[0]]
  var u=(ps[pair[1]]-a).normalized()
  var n=u.cross(Vector3.UP)
  var L=a.distance_to(ps[pair[1]])
  if room:
   var arr=room.mesh.surface_get_arrays(0)
   var v=room.global_transform*arr[0]
   var ids=arr[Mesh.ARRAY_INDEX]
   var centers=[]
   for j in range(0,ids.size(),3):
    var d=(v[ids[j]]+v[ids[j+1]]+v[ids[j+2]])/3.-a
    if absf(d.dot(n))<.8 and d.dot(u)>0 and d.dot(u)<L:
     centers.append(Vector3(d.dot(u),d.y,d.dot(n)).snapped(Vector3(.01,.01,.01)))
   print("rooms ",pair," ",centers)
  for i in 23:
   var p=a+u*(L*i/22.)
   var h=[]
   for z in [-1.,0.,.55,1.,1.5,2.1]:
    var q=p+n*z
    var g=sp.intersect_ray(PhysicsRayQueryParameters3D.create(q-Vector3.UP*2,q-Vector3.UP*9))
    h.append(snappedf(g.position.y,.001) if g else -99)
   print(pair," ",i," ",h)
 quit()
