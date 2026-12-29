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
 var source=load("res://v660/east.gd")
 if not source or not source.can_instantiate():
  t.quit(1)
  return
 for r in source.EAST:
  var a=Transform3D(Basis(Vector3.UP,r[4]),Vector3(r[0],r[1],r[2]))
  var L=r[3]
  var dist=16.853
  for j in 6:
   var p=[[.5,1.633,dist,63.],[-.335,1.55,dist*.897,69.],[1.39,1.707,dist*.76,77.],[.54,1.532,dist*.488,54.],[.275,8.588,dist*.777,67.],[.701,1.59,6.51,57.]][j]
   rig.global_position=a*Vector3(L*p[0],p[1],p[2])
   var target=a*Vector3(L*.5,7.297 if j<5 else 1.94,.0)
   rig.look_at(target)
   rig.fov=p[3]
   rig.reset_physics_interpolation()
   await shot(str(r[5])+"-"+["front","left","right","detail","control","portal"][j])
 var more=[
  [[250.,9.2,-90.],[285.,13.7,-98.],64.],
  [[258.3,9.12,-127.],[285.,10.4,-103.7],69.],
  [[272.126,8.979,-135.791],[268.4,11.4,-137.4],79.],
  [[247.,24.12,-89.12],[280.,14.4,-100.],57.],
  [[268.071,9.026,-109.19],[289.,10.257,-80.39],69.],
  [[284.316,7.712,-68.674],[282.,8.,-93.],62.]]
 for i in more.size():
  var p=more[i]
  rig.global_position=Vector3(p[0][0],p[0][1],p[0][2])
  rig.look_at(Vector3(p[1][0],p[1][1],p[1][2]))
  rig.fov=p[2]
  rig.reset_physics_interpolation()
  await shot("east_%d"%i)
 var kr=hub.ext.get_parent().get_node("Krakowska")
 var ray=Vector3(-523.68,16.,266.724)
 for node in kr.get_children():
  if not(node is MeshInstance3D):continue
  var bounds=node.global_transform*node.get_aabb()
  if not bounds.intersects_ray(ray,Vector3.DOWN):continue
  print("ROAD_PROBE ",node.name," ",bounds," ",node.get_active_material(0))
 log.close()
 t.quit(1 if bad else 0)
