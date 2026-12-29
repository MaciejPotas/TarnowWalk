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
 var shop=a.detail.shop
 check(FileAccess.get_file_as_string("res://override.cfg").contains(a.study.BUILD_ID),"Survey ID matches the packed overlay configuration")
 a.study.bank_start(a)
 for i in 24:await physics_frame
 var start=shop.HOTEL.affine_inverse()*walker.global_position
 check(absf(start.z-7.044)<.02 and absf(start.x+shop.AXIS)<.02 and walker.is_on_floor(),"Bank start")
 Input.action_press("forward")
 var air=0
 for i in 181:
  a.study.route_input(walker,i,true)
  await physics_frame
  if not walker.is_on_floor():air+=1
 Input.action_release("forward")
 var end=shop.HOTEL.affine_inverse()*walker.global_position
 print("Entry ",start," to ",end," airborne ",air)
 check(air==0,"Walker remains grounded")
 check(absf(end.x+shop.AXIS)<.035 and end.z<.736 and end.z>.01,"Walker approaches between rails")
 check(absf(end.y-shop.LANDING)<.018,"Walker stops on top landing")
 check(shop.hotel.get_active_material(23)==shop.masked,"Historic ironwork replaces the disconnected bars")
 shop.enable(false)
 check(shop.hotel.get_surface_override_material(23)==shop.iron_saved,"F9 restores original balcony")
 quit(1 if fails else 0)
