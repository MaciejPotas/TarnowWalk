extends SceneTree
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 5: await process_frame
 current_scene.get_node("Interface").choose_start(false)
 for i in 9:await physics_frame
 var sp=current_scene.get_world_3d().direct_space_state
 var out=FileAccess.open(OS.get_environment("OUT"),FileAccess.WRITE)
 var ids=[]
 for kind in [2,4]:
  var a=Vector3(-.485,0,6.202) if kind==2 else Vector3(-41.315,0,29.772)
  var u=Vector3(-40.83,0,23.57).normalized() if kind==2 else Vector3(-18.10,0,10.19).normalized()
  var normal=u.cross(Vector3.UP)
  var cx=22.94 if kind==2 else 10.385
  for x in [cx-.8,cx,cx+.8]:
   for z in [1.1,.3,-.25,-.6,-1.2,-2.4,-3.15,-3.9]:
    var pos=a+u*x+normal*z
    var ray=sp.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*.316,pos-4*Vector3.UP))
    var wall=sp.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*.316,pos+Vector3.UP*.316-normal*8))
    if wall:
     var shape=wall.collider.shape_owner_get_owner(wall.collider.shape_find_owner(wall.shape))
     if not shape in ids:
      ids.append(shape)
      print(shape.get_path()," ",shape.shape.get_class())
      if shape.shape is ConcavePolygonShape3D and wall.collider.name=="District walls":
       var points=shape.global_transform*shape.shape.get_faces()
       out.store_buffer(points.to_byte_array())
       print("wall points ",points.size())
    if x==cx:print(kind," ",x," ",z," ground ",ray.position.y if ray else -99," ",ray.collider.name if ray else ''," wall ",z-pos.distance_to(wall.position) if wall else -99," ",wall.collider.name if wall else '')
 out.close()
 quit()
