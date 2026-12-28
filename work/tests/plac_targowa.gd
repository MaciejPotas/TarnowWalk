extends SceneTree
var failures=0
func check(ok,msg):
 print("PASS " if ok else "FAIL ",msg)
 if not ok:failures+=1
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 12:await process_frame
 var a=current_scene.get_node("CityLife").environment
 a.study.prepare(a)
 a.study.apply_stage(a,true)
 var c=a.detail.frames
 print(c.mullions," ",c.lintels)
 check(c.fitted!=null,"twelve oak frames")
 if not c.fitted:quit(1);return
 var glass=c.original.surface_get_arrays(12)[0]
 var facade=c.node.get_active_material(1)
 a.study.apply_stage(a,false)
 var previous=c.node.get_active_material(10)
 for j in 2:
  a.study.apply_stage(a,true)
  check(c.node.mesh==c.fitted and c.node.get_active_material(10)==c.finish,"joinery enabled")
  check(c.node.get_active_material(1)==facade,"facade retained")
  check(c.node.mesh.surface_get_arrays(12)[0]==glass,"glass retained")
  var p=c.TARGOWA.affine_inverse()*c.node.global_transform*c.node.mesh.surface_get_arrays(10)[0]
  var continuous=true
  for v in p:
   var y=v.y-(12.22 if v.y>11. else 7.104)
   if y>2.36 and y<3.048:continuous=false
  check(continuous,"continuous top lights")
  a.study.apply_stage(a,false)
  check(c.node.mesh==c.original and c.node.get_active_material(10)==previous,"F9 restores frame")
 quit(1 if failures else 0)
