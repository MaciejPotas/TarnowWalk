extends SceneTree
var fails=0
func check(ok,label):
 print("PASS " if ok else "FAIL ",label)
 if not ok:fails+=1
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 6:await process_frame
 current_scene.get_node("Interface").choose_start(false)
 var c=current_scene.get_node("CityLife")
 for k in ["traffic","people","weather","season"]:c.settings.change(k,2)
 c.settings.change("time",3)
 c.apply(true)
 for i in 110:await physics_frame
 var a=c.environment
 check(current_scene.find_children("TW_Twigs","MeshInstance3D",true,false).size()>10,"branched linden crowns")
 var hats=c.find_children("TW_head","BoneAttachment3D",true,false)
 var cars=c.find_children("TW_chassis","BoneAttachment3D",true,false)
 print("Hats ",hats.size()," cars ",cars.size()," lamps ",a.lamps.size()," snow ",a.snow_surfaces.size())
 check(hats.size()>0,"walkers dressed")
 check(cars.size()>0,"vehicles detailed")
 check(a.dark>.65 and a.flakes.emitting and a.flakes.draw_pass_1 is QuadMesh,"winter night and billboard flakes")
 check(a.lamps.any(func(l):return l.visible and l.light_energy>1.),"lit street lamps")
 for h in hats:check(h.visible and h.get_child_count()>=2 and h.position.y>1.0,"head joint follows actor")
 for car in cars:check(car.get_child_count()==7 and car.get_parent().get_node("TW_axle_front").get_child_count()==10,"mirrors and wheels")
 c.settings.change("season",0)
 c.apply(true)
 for i in 60:await physics_frame
 var summer=c.find_children("TW_head","BoneAttachment3D",true,false)
 check(summer.size()>0 and summer.all(func(n):return not n.visible),"summer removes hats")
 check(not a.flakes.emitting,"summer stops snowfall")
 quit(0 if fails==0 else 1)
