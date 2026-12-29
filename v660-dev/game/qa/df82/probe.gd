extends Node

const AREA = AABB(Vector3(-620.,-15.,356.),Vector3(20.,7.,18.))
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
 var path = OS.get_environment("DF82_OUT")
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
 var log=FileAccess.open(path+"/scene.json",FileAccess.WRITE)
 log.store_line(JSON.stringify({"entries":entries,"ramp":measure_walk_surface(world)}))
 log.close()
 print("QA_DF82_COMPLETE ",entries.size())
 get_tree().quit()

# Read the collision ramp independently of the visible stair mesh.
func measure_walk_surface(world):
 var space=world.get_world_3d().direct_space_state
 var query=PhysicsRayQueryParameters3D.create(Vector3.ZERO,Vector3.DOWN,1)
 var start=Vector3(-609.1835,-10.,366.35725)
 var span=Vector3(7.159,0.,-5.219).normalized()
 var forward=span.cross(Vector3.DOWN)
 var profile=[]
 for lane in [-2.61,-1.,0.,1.,2.61]:
  for index in range(-10,30):
   query.from=start+span*lane+forward*(.04875*index)
   query.to=query.from-Vector3.UP*4.
   var hit=space.intersect_ray(query)
   profile.append([lane,index,hit.position.y if hit else -100.,hit.normal.y if hit else 0.,str(world.get_path_to(hit.collider)) if hit else ""])
 return profile
