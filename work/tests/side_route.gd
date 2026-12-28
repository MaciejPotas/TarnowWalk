extends SceneTree
var fails=0
func check(ok,msg):
 print("PASS " if ok else "FAIL ",msg)
 if not ok:fails+=1
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 6:await process_frame
 var a=current_scene.get_node("CityLife").environment
 var walker=a.walker
 await a.study.launch_walk(a)
 var street=a.detail.corner.STREET.orthonormalized().affine_inverse()
 a.study.side_start(a)
 for i in 24:await physics_frame
 var start=street*walker.global_position
 check(absf(start.x-.86)<.06 and absf(start.z-3.28)<.06 and walker.is_on_floor(),"Sidewalk start")
 Input.action_press("right")
 var air=0
 var nearest=INF
 var farthest=-INF
 for i in 181:
  a.study.side_input(walker,i)
  await physics_frame
  if not walker.is_on_floor():air+=1
  var foot=street*walker.global_position
  nearest=minf(nearest,foot.z)
  farthest=maxf(farthest,foot.z)
 Input.action_release("right")
 var finish=street*walker.global_position
 print("Batorego ",start," to ",finish," airborne ",air," range ",nearest," ",farthest)
 check(air==0,"Walker remains grounded")
 check(finish.x>7.7 and finish.x<9.0,"Walker crosses the door and reaches the right hand windows")
 check(nearest>2.8 and farthest<4.2,"Walker stays on the strip by the building")
 quit(1 if fails else 0)
