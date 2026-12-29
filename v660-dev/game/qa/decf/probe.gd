extends Node

const PARTS = ["roof650_9","wall650_1690","wall650_1691"]

func snapshot(world):
 var data = {}
 for part in PARTS:
  var n = world.get_node("Krakowska/"+part)
  data[part] = n.global_transform*n.mesh.get_faces()
  for c in n.find_children("*","CollisionShape3D",true,false):
   if c.shape is ConcavePolygonShape3D:
    data[str(world.get_path_to(c))] = c.global_transform*c.shape.get_faces()
 return data

func coordinates(p):
 return [p.x,p.y,p.z]

func run(env):
 process_mode = PROCESS_MODE_ALWAYS
 if DisplayServer.get_name()!="headless":
  get_tree().quit(2)
  return
 var path = OS.get_environment("DECF_TEST_OUT")
 var world = env.city.get_parent()
 var before = snapshot(world)
 var hub = preload("res://v660/start.gd").new()
 hub.name = "Explore"
 env.add_child(hub)
 await hub.run(env)
 for i in 12: await get_tree().process_frame
 world.get_node("Interface").choose_start(false)
 for i in 12: await get_tree().physics_frame
 var after = snapshot(world)
 var report = {"batches":{}, "hits":[], "ground":hub.ext.height(-699.88,417.03)}
 for key in before:
  var old = before[key]
  var current = after[key]
  if old.size()!=current.size():
   push_error("Geometry length changed "+key)
   continue
  var changes = []
  for i in range(0,old.size(),3):
   if old[i]==current[i] and old[i+1]==current[i+1] and old[i+2]==current[i+2]: continue
   var tri = []
   for j in 3: tri.append([coordinates(old[i+j]),coordinates(current[i+j])])
   changes.append(tri)
  report.batches[key] = {"vertices":old.size(),"changed":changes}
 var space = env.get_world_3d().direct_space_state
 var query = PhysicsRayQueryParameters3D.create(Vector3.ZERO,Vector3.DOWN,1,[env.walker.get_rid()])
 var raw = JSON.parse_string(FileAccess.get_file_as_string("res://v660/parcels.json"))
 var lot = raw.filter(func(x):return x[0]=="DECF")[0]
 var corners = []
 for row in lot[1]: corners.append(Vector3(row[0],0.,row[1]))
 for i in 4:
  var a = corners[i]
  var b = corners[(i+1)%4]
  var normal = Vector3.UP.cross(b-a).normalized()
  for fraction in [.18,.5,.82]:
   var p = a.lerp(b,fraction)
   var m = p+Vector3.UP*(report.ground+5.25)
   for kind in ["roof","wall"]:
    if kind=="roof":
     var inset = p.lerp(Vector3(-699.88,0.,417.03),.36)
     query.from = inset
     query.to = inset+Vector3.DOWN*10.
    else:
     query.from = m+normal*.38
     query.to = m-normal*.32
    var hit = space.intersect_ray(query)
    var fields = {"edge":i,"u":fraction,"surface":kind,"from":coordinates(query.from)}
    if hit:
     fields.body = str(world.get_path_to(hit.collider))
     fields.point = coordinates(hit.position)
    report.hits.append(fields)
 var file = FileAccess.open(path+"/geometry.json",FileAccess.WRITE)
 file.store_line(JSON.stringify(report))
 file.close()
 preload("res://v660/inspect.gd").run(env,path)
 print("DECF_TEST_COMPLETE")
 get_tree().quit()
