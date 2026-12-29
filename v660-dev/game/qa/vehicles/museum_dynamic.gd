# Supplemental cameras independent of the street-facing view manifest.
func run(controller):
 process_mode=PROCESS_MODE_ALWAYS
 hub=controller
 t=get_tree()
 dir=OS.get_executable_path().get_base_dir()+"/captures"
 DirAccess.make_dir_recursive_absolute(dir)
 log=FileAccess.open(dir+"/telemetry.jsonl",FileAccess.WRITE)
 for i in 12:await t.process_frame
 await hub.begin(4,0)
 await tick(8)
 hub.ui.hide()
 hub.ride.active=false
 hub.a.walker.hide()
 var rig=Camera3D.new()
 rig.near=.04
 rig.far=1600.
 add_child(rig)
 rig.make_current()

 var seen=0
 for sk in t.root.find_children("Skeleton3D","Skeleton3D",true,false):
  if sk.find_bone("axle_front")<0 or sk.get_child_count()==0:continue
  if not sk.get_child(0) is MeshInstance3D:continue
  var model=sk.get_child(0)
  var axle=sk.get_bone_global_rest(sk.find_bone("axle_front"))
  print("AI_BASE ",sk.get_path()," ",model.mesh.get_aabb()," ",axle.origin," ",sk.global_position," ",sk.get_parent().transform)
  var node=sk.get_parent()
  for n in 3:
   var parts=node.find_children("*","CollisionShape3D",true,false)
   if not parts.is_empty() and parts[0].shape is BoxShape3D:
    print("AI_BOX ",node.get_path()," ",parts[0].shape.size," ",parts[0].transform)
    break
   node=node.get_parent()
  seen+=1
  if seen>=7:break
 var views=[
  [225.338,9.274,-158.517,229.833,11.967,-139.167,67.],
  [227.11,9.138,-145.724,229.195,9.871,-139.278,71.],
  [224.712,9.128,-145.268,235.014,11.186,-141.941,68.],
  [230.367,9.024,-143.378,229.367,9.551,-139.661,73.],
  [225.31, 8.611, -148.56, 234.46, 12.981, -150.003, 65.0],
  [227.83, 8.421, -155.12, 234.73, 11.186, -160.43, 66.0],
  [226.15, 8.751, -173.01, 234.11, 12.62, -170.52, 68.0],
  [232.85, 8.731, -177.62, 234.14, 13.191, -170.622, 76.0],
  [221.185,9.137,-147.441,218.094,12.432,-133.922,71.],
  [224.827,9.136,-142.331,218.784,10.912,-133.932,74.],
  [217.779,9.274,-138.674,219.446,9.728,-134.167,72.],
  [219.112,9.062,-140.948,213.612,10.473,-136.464,76.],
  [222.996,9.358,-148.354,218.474,10.443,-134.002,83.],
  [217.317,9.141,-145.956,210.463,11.286,-139.866,73.],
  [219.663,9.021,-144.128,197.926,13.787,-152.666,73.],
  [225.013,9.146,-151.979,211.392,12.277,-170.212,76.],
  [225.133,9.147,-147.618,224.369,13.342,-173.693,71.],
  [223.34, 9.722, -151.532, 239.08, 13.33, -147.925, 83.0],
  [231.118,20.722,-165.623,229.893,10.269,-139.654,62.],
  [209.531,28.723,-161.477,222.624,12.685,-142.518,82.],
  [221.712,9.362,-176.568,222.96,10.713,-168.42,72.],
  [222.938,9.194,-171.468,229.255,11.307,-139.591,63.],
  [223.116,9.055,-166.566,222.87,10.546,-171.92,75.],
  [225.662,9.307,-151.573,217.757,11.719,-160.191,69.],
  [225.217,9.156,-150.412,227.87,12.184,-179.445,59.],
  [232.338,9.288,-174.131,227.023,11.415,-176.909,79.],
  [222.241,9.384,-173.333,238.425,15.466,-179.879,73.],
  [214.041,9.471,-173.491,222.223,11.771,-167.081,77.],
  [218.448, 30.581, -161.374, 237.257, 16.002, -154.821, 65.0],
  [223.763,9.239,-165.387,225.628,10.695,-169.236,68.]] 
 for i in views.size():
  var r=views[i]
  rig.global_position=Vector3(r[0],r[1]+(2.069 if i not in [18,19,28] else 0.),r[2])
  rig.look_at(Vector3(r[3],r[4],r[5]))
  rig.fov=r[6]
  rig.reset_physics_interpolation()
  await shot("museum_%02d"%i)
 var count=0
 for ai in t.root.find_children("Traffic660","Node3D",true,false):
  if not ai.is_visible_in_tree() or count>2:continue
  var before=ai.total
  var turn=ai.wheels[0].basis
  var active=ai.vehicle.is_visible_in_tree() and not ai.get_parent().get_child(0).visible
  var bounds=ai.vehicle.scale*preload("res://v660/models.gd").dimensions(ai.get_meta("type"))
  var shapes=ai.get_parent().get_parent().get_parent().find_children("*","CollisionShape3D",true,false)
  var fits=false
  for shape in shapes:
   if not shape.shape is BoxShape3D:continue
   var delta=shape.shape.size-bounds
   if absf(delta.x)<.001 and absf(delta.z)<.001:fits=true
  if not fits or not active:bad+=1
  print("AI_VERIFY ",ai.get_path()," ",ai.get_meta("type")," ",ai.total," bounds_ok=",fits," visible=",active)
  rig.global_position=ai.global_position+ai.global_basis*Vector3(3.783,1.751,5.473)
  rig.look_at(ai.global_position+Vector3.UP*.727)
  rig.reset_physics_interpolation()
  rig.fov=52.
  await shot("traffic_%02d"%count)
  var rotates=not ai.wheels[0].basis.is_equal_approx(turn)
  var moved=absf(ai.total-before)>.01
  print("AI_ROTATION ",count," wheel=",rotates," travel=",ai.total-before)
  if moved and not rotates:bad+=1
  count+=1
 log.close()
 t.quit(1 if bad else 0)
