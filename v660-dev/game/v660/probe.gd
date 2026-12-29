extends Node
var a
func run(env):
 a=env
 process_mode=PROCESS_MODE_ALWAYS
 var tree=get_tree()
 for i in 12:await tree.process_frame
 var world=a.city.get_parent()
 if "--expanded" in OS.get_cmdline_user_args():
  var ext=load("res://v660/district.gd").new()
  if not ext:
   tree.quit(1)
   return
  world.add_child(ext)
  ext.setup(a)
  for i in 6:await tree.physics_frame
 if "--road-layer" in OS.get_cmdline_user_args():
  var anchors=[[-488.,260.],[-488.,266.],[-489.,253.],[-495.,257.],[-485.,255.],[-489.,270.],[-488.,234.],[-488.,238.],[-490.,247.],[-780.,516.]]
  for x in range(46,64):
   for j in [-1,0,1]:anchors.append([x,-191.22+(x-47.84)*.375+j])
  var file=FileAccess.open(OS.get_executable_path().get_base_dir()+"/layers.jsonl",FileAccess.WRITE)
  for n in world.find_children("*","MeshInstance3D",true,false):
   if not n.mesh or not n.is_visible_in_tree():continue
   var bounds=n.global_transform*n.get_aabb()
   var rect=Rect2(Vector2(bounds.position.x,bounds.position.z),Vector2(bounds.size.x,bounds.size.z))
   var candidates=anchors.filter(func(pt):return rect.has_point(Vector2(pt[0],pt[1])))
   if not candidates:continue
   for i in n.mesh.get_surface_count():
    var m=n.get_active_material(i)
    var arrays=n.mesh.surface_get_arrays(i)
    var points=arrays[Mesh.ARRAY_VERTEX]
    var indices=arrays[Mesh.ARRAY_INDEX]
    if indices==null or indices.is_empty():indices=PackedInt32Array(range(points.size()))
    for j in range(0,indices.size(),3):
     var p=n.global_transform*points[indices[j]]
     var q=n.global_transform*points[indices[j+1]]
     var r=n.global_transform*points[indices[j+2]]
     for pt in candidates:
      var hit=Geometry3D.segment_intersects_triangle(Vector3(pt[0],6.,pt[1]),Vector3(pt[0],-16.,pt[1]),p,q,r)
      if hit==null:continue
      var style=m.resource_name if m else "NULL"
      if m is ShaderMaterial:style+=" shader "+m.shader.resource_path
      if m is StandardMaterial3D:style+=" std "+str(m.albedo_color)
      var tint=arrays[Mesh.ARRAY_COLOR]
      if tint!=null:style+=" "+str(tint[indices[j]])
      file.store_line(JSON.stringify([pt,hit.y,str(world.get_path_to(n)),i,style]))
  file.close()
 if "--silhouettes" in OS.get_cmdline_user_args():
  var walls=FileAccess.open(OS.get_executable_path().get_base_dir()+"/silhouettes.jsonl",FileAccess.WRITE)
  for n in world.get_node("City").find_children("Survey backdrop*","MeshInstance3D",true,false):
   if not n.mesh:continue
   for i in n.mesh.get_surface_count():
    var arrays=n.mesh.surface_get_arrays(i)
    var pts=arrays[Mesh.ARRAY_VERTEX]
    var ix=arrays[Mesh.ARRAY_INDEX]
    if ix==null or ix.is_empty():ix=PackedInt32Array(range(pts.size()))
    var faces=[]
    for j in range(0,ix.size(),3):
     var p=n.global_transform*pts[ix[j]]
     var q=n.global_transform*pts[ix[j+1]]
     var r=n.global_transform*pts[ix[j+2]]
     var normal=(q-p).cross(r-p).normalized()
     if absf(normal.y)>.025:continue
     var pair=[p,q]
     if (q-r).length_squared()>(pair[1]-pair[0]).length_squared():pair=[q,r]
     if (p-r).length_squared()>(pair[1]-pair[0]).length_squared():pair=[p,r]
     faces.append([snappedf(pair[0].x,.001),snappedf(pair[0].z,.001),snappedf(pair[1].x,.001),snappedf(pair[1].z,.001)])
    walls.store_line(JSON.stringify([n.name,faces]))
  walls.close()
 if "--facets" in OS.get_cmdline_user_args():
  var walls=FileAccess.open(OS.get_executable_path().get_base_dir()+"/facets.jsonl",FileAccess.WRITE)
  for n in world.find_children("*","MeshInstance3D",true,false):
   var key=str(world.get_path_to(n))
   if not n.mesh or not n.is_visible_in_tree() or not (key.begins_with("City/") or key.begins_with("Rynek/") or key.begins_with("Walowa/") or key.begins_with("Krakowska/wall650_") or key.begins_with("Krakowska/render650_")):continue
   if "ground" in key or "tree" in key:continue
   var b=n.global_transform*n.get_aabb()
   if b.size.y<1.6 or b.size.x>155 or b.size.z>155:continue
   for i in n.mesh.get_surface_count():
    var arrays=n.mesh.surface_get_arrays(i)
    var pts=arrays[Mesh.ARRAY_VERTEX]
    var ix=arrays[Mesh.ARRAY_INDEX]
    var m=n.mesh.surface_get_material(i)
    var code=m.resource_name if m else "unknown"
    if ix==null or ix.is_empty():ix=PackedInt32Array(range(pts.size()))
    var faces=[]
    for j in range(0,ix.size(),3):
     var p=n.global_transform*pts[ix[j]]
     var q=n.global_transform*pts[ix[j+1]]
     var r=n.global_transform*pts[ix[j+2]]
     var normal=(q-p).cross(r-p).normalized()
     if absf(normal.y)>.025:continue
     var area=(q-p).cross(r-p).length()*.5
     if area<.24:continue
     var verts=[]
     for v in [p,q,r]:verts.append([snappedf(v.x,.001),snappedf(v.z,.001),snappedf(v.y,.001)])
     faces.append(verts)
    if faces.size():walls.store_line(JSON.stringify([key,code,faces]))
  walls.close()
 if "--inspect" in OS.get_cmdline_user_args():
  if "--expanded" in OS.get_cmdline_user_args():await check_hotel()
  world.get_node("Interface").choose_start(false)
  for i in 12:await tree.physics_frame
  preload("res://v660/inspect.gd").run(env,OS.get_executable_path().get_base_dir())
  tree.quit()
  return
 var ui=world.get_node("Interface")
 var path=OS.get_executable_path().get_base_dir()
 var f=FileAccess.open(path+"/scene.tsv",FileAccess.WRITE)
 for n in world.find_children("*","",true,false):
  var row=[world.get_path_to(n),n.get_class(),n.is_visible_in_tree() if n is Node3D or n is CanvasItem else ""]
  if n is MeshInstance3D and n.mesh:
   var b=n.global_transform*n.get_aabb()
   row.append_array([b.position.x,b.position.y,b.position.z,b.size.x,b.size.y,b.size.z])
   for i in n.mesh.get_surface_count():
    var m=n.get_active_material(i)
    row.append(m.resource_name if m else "null")
  elif n is Control:
   row.append_array([n.global_position,n.size,n.text if n is Button or n is Label else ""])
  elif n is Node3D:row.append(n.global_position)
  f.store_line("\t".join(row))
 f.close()
 var terrain=FileAccess.open(path+"/terrain.bin",FileAccess.WRITE)
 var space=a.get_world_3d().direct_space_state
 var q=PhysicsRayQueryParameters3D.create(Vector3.ZERO,Vector3.DOWN,1,[a.walker.get_rid()])
 var wide="--wide" in OS.get_cmdline_user_args()
 if wide:
  var omit=[a.walker.get_rid(),world.get_node("WalkBoundary").get_rid()]
  for body in world.get_node("Krakowska").get_children():
   if body is StaticBody3D and body.get_child_count()==21 and body.get_child(0).position.is_equal_approx(Vector3(-78.,-8.,92.5)):omit.append(body.get_rid())
  q.exclude=omit
 for z in (range(-450,690) if wide else range(-260,191)):
  var row=PackedFloat32Array()
  for x in (range(-880,560) if wide else range(-100,461)):
   q.from=Vector3(x,16,z)
   q.to=Vector3(x,-18,z)
   var hit=space.intersect_ray(q)
   row.append(hit.position.y if hit and hit.normal.y>.65 else -99.0)
  terrain.store_buffer(row.to_byte_array())
 terrain.close()
 var state=FileAccess.open(path+"/probe.txt",FileAccess.WRITE)
 for n in [a.walker,a.city,ui,a.city.settings]:
  state.store_line(str(n.get_script().get_script_method_list().map(func(p):return p.name)))
  state.store_line(str(n.get_script().get_script_property_list().map(func(p):return p.name)))
 state.store_line(str(a.city.settings.values))
 state.store_line(str(DisplayServer.window_get_mode()," ",RenderingServer.get_video_adapter_name()," ",RenderingServer.get_current_rendering_method()," ",get_viewport().size))
 state.close()
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png(path+"/menu.png")
 ui.choose_start(false)
 for i in 10:await tree.physics_frame
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png(path+"/spawn.png")
 tree.quit()

func check_hotel():
 # Replay five paths in both directions using the actual player shape and floor settings.
 var actors=[]
 var approach=Vector3(.06177,0.,.31194).normalized()
 var x0=Vector3(-726.7158,-13.252,303.22)
 var x1=Vector3(-720.6143,-13.252,302.0117)
 var starts=[]
 var results=[]
 for k in 5:
  var actor=CharacterBody3D.new()
  actor.collision_layer=0
  actor.collision_mask=a.walker.collision_mask
  actor.floor_snap_length=a.walker.floor_snap_length
  actor.floor_max_angle=a.walker.floor_max_angle
  var foot=0.
  for original in a.walker.get_children():
   if not original is CollisionShape3D or original.disabled:continue
   var part=CollisionShape3D.new()
   part.shape=original.shape
   part.transform=original.transform
   actor.add_child(part)
   var extent=part.transform*part.shape.get_debug_mesh().get_aabb()
   foot=minf(foot,extent.position.y)
  if actor.get_child_count()==0:
   push_error("Hotel traversal requires the actual player collision shape")
   return
  add_child(actor)
  var start=x0.lerp(x1,.116+k*.192)-approach*.878
  actor.global_position=start+Vector3.UP*(.023-foot)
  actors.append(actor)
  starts.append(start)
  results.append({"high":-20.,"climb":0.,"end_m":0.,"air":0,"foot":foot})
 for tick in 260:
  await get_tree().physics_frame
  for k in actors.size():
   var actor=actors[k]
   var rec=results[k]
   var distance=(actor.global_position-starts[k]).dot(approach)
   var direction=clampf((3.533 if tick<150 else 0.)-distance,-.043,.043)
   actor.velocity=approach*direction*60.-Vector3.UP*1.391
   actor.move_and_slide()
   var top=actor.global_position.y+rec.foot
   rec.high=maxf(rec.high,top)
   rec.climb=maxf(rec.climb,distance)
   if tick>3 and not actor.is_on_floor():rec.air+=1
   rec.end_m=distance
   rec.end_y=top
 for actor in actors:actor.queue_free()
 print("TW660 hotel traversal ",JSON.stringify(results))
