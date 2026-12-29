extends Node

const AREA = AABB(Vector3(-541.,-13.15,94.),Vector3(14.5,26.,61.))
var output
var entries = []

func scan(name_in_scene,mesh,tf,local_bounds):
 if not (tf*local_bounds).intersects(AREA): return
 var pts = tf*mesh.get_faces()
 var selected = PackedVector3Array()
 for i in range(0,pts.size(),3):
  var box = AABB(pts[i],Vector3.ZERO).expand(pts[i+1]).expand(pts[i+2])
  if not box.intersects(AREA): continue
  for j in 3: selected.append(pts[i+j])
 if not selected.is_empty():
  entries.append([name_in_scene,selected.size()/3])
  output.store_buffer(selected.to_byte_array())

func run(env):
 process_mode = PROCESS_MODE_ALWAYS
 if DisplayServer.get_name()!="headless":
  get_tree().quit(2)
  return
 var path = OS.get_environment("E191_OUT")
 var world = env.city.get_parent()
 var hub = preload("res://v660/start.gd").new()
 hub.name = "Explore"
 env.add_child(hub)
 await hub.run(env)
 for i in 12: await get_tree().process_frame
 world.get_node("Interface").choose_start(false)
 for i in 12: await get_tree().physics_frame
 output = FileAccess.open(path+"/faces.bin",FileAccess.WRITE)
 for node in world.find_children("*","MeshInstance3D",true,false):
  if not node.mesh or not node.is_visible_in_tree():continue
  scan(str(world.get_path_to(node)),node.mesh,node.global_transform,node.get_aabb())
 for node in world.find_children("*","MultiMeshInstance3D",true,false):
  var mm=node.multimesh
  if not mm or not mm.mesh or not node.is_visible_in_tree() or not (node.global_transform*node.get_aabb()).intersects(AREA):continue
  var amount=mm.instance_count if mm.visible_instance_count==-1 else mm.visible_instance_count
  for i in amount:
   scan(str(world.get_path_to(node)),mm.mesh,node.global_transform*mm.get_instance_transform(i),mm.mesh.get_aabb())
 output.close()
 var space=env.get_world_3d().direct_space_state
 var query=PhysicsRayQueryParameters3D.create(Vector3.ZERO,Vector3.DOWN,1,[env.walker.get_rid()])
 var plan=JSON.parse_string(FileAccess.get_file_as_string(path+"/source.json"))
 var rays=[]
 var owned=[]
 var solid=world.get_node_or_null("OldTownEast/E191_Solid")
 for line in plan.rays:
  query.from=Vector3(line[0],line[1],line[2])
  query.to=Vector3(line[3],line[4],line[5])
  var skip=[env.walker.get_rid()]
  query.exclude=skip
  var hit=space.intersect_ray(query)
  rays.append([str(world.get_path_to(hit.collider)),hit.position.x,hit.position.y,hit.position.z] if hit else [])
  # Keep the original first-contact trace. Independently test the solid
  # even on faces sharing an existing collider or party wall.
  if solid:
   while hit and hit.collider!=solid:
    skip.append(hit.collider.get_rid())
    query.exclude=skip
    hit=space.intersect_ray(query)
  owned.append([str(world.get_path_to(hit.collider)),hit.position.x,hit.position.y,hit.position.z] if hit and hit.collider==solid else [])
 var grades=[]
 for point in plan.points: grades.append(hub.ext.height(point[0],point[1]))
 var log=FileAccess.open(path+"/scene.json",FileAccess.WRITE)
 log.store_line(JSON.stringify({"entries":entries,"grades":grades,"rays":rays,"owned":owned}))
 log.close()
 print("QA_E191_COMPLETE ",entries.size()," ",rays.size())
 get_tree().quit()
