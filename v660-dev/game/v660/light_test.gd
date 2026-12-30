extends Node
var cam
func shot(id,pos,aim,lens=54.):
 cam.global_position=pos
 cam.look_at(aim)
 cam.fov=lens
 for j in 6:await get_tree().process_frame
 await RenderingServer.frame_post_draw
 var img=get_viewport().get_texture().get_image()
 img.save_jpg(OS.get_executable_path().get_base_dir()+"/"+id+".jpg",.95)
 print("SHOT ",id)
func run(h):
 process_mode=PROCESS_MODE_ALWAYS
 await h.begin(3,0)
 for k in 45:await get_tree().physics_frame
 var a=h.a
 var m=h.ride
 var lane=m.traffic_priority.controllers[0]
 print("CLIMATE ",a.city.settings.values," ",a.sun.rotation_degrees," ",a.sun.light_energy)
 var active=null
 for v in lane.vehicles:
  if v.node.has_node("CityBus"):active=v
  print("SERVICE ",v.s," ",v.node.has_node("CityBus")," ",v.blocker.get_child(0).shape.size)
 if not active:
  push_error("No test bus")
  get_tree().quit(1)
  return
 var p=a.walker.global_position
 print("WALK ",p," ",a.walker.get_node("Avatar").visible)
 if DisplayServer.get_name()=="headless":
  var bus=active.node.get_node("CityBus")
  var start=active.s
  var opened=false
  var left=false
  var errors=[]
  if not a.golden or absf(a.sun.rotation_degrees.x+12.5)>.01:errors.append("default light")
  a.toggle_gold()
  if a.golden or a.dark<.6:errors.append("twilight")
  a.toggle_gold()
  if not a.golden or absf(a.dark-.34)>.001:errors.append("warm light")
  for i in 1700:
   await get_tree().physics_frame
   if not is_instance_valid(bus):break
   if bus.opened>.95 and active.speed<.01:opened=true
   if opened and bus.opened==0. and active.speed>1.:left=true
   if bus.opened>.04 and active.speed>.1:errors.append("moving doors")
   if i%120==0:print("BUS_TEST ",i," ",active.s," ",active.speed," ",bus.stop_time," ",bus.opened," ",bus.travel)
  if not opened or not left or active.s-start<60.:errors.append("service")
  if not m.walking_outfit or not m.walking_outfit.joints.Head.has_node("Ribbing"):errors.append("outfit")
  if active.blocker.get_child(0).shape.size.z<7.3:errors.append("bus collision")
  if m.traffic_priority._limit(active.node,1.13,3.68,m.player,.31,.31,Vector3.ZERO)==0.:errors.append("false stop")
  var old=a.walker.global_transform
  a.walker.global_position=active.node.to_global(Vector3(0,0,4.35))
  if m.traffic_priority._limit(active.node,1.13,3.68,m.player,.31,.31,Vector3.ZERO)!=0.:errors.append("braking")
  a.walker.global_transform=old
  var ride=m.rider
  ride.winter(false)
  if ride.winter_parts[0].visible:errors.append("summer")
  ride.winter(true)
  if not ride.winter_parts[0].visible:errors.append("winter")
  if not a.city.has_node("KrakowskaStop"):errors.append("stop sign")
  print("GOLDEN_TEST ",start," ",active.s," doors=",opened," depart=",left," errors=",errors)
  get_tree().quit(0 if errors.is_empty() else 1)
  return
 get_tree().paused=true
 h.ui.hide()
 cam=Camera3D.new()
 add_child(cam)
 cam.make_current()
 var v=active.node
 await shot("street",v.to_global(Vector3(-5.3,1.56,9.3)),v.global_position+Vector3.UP*1.35)
 var stop=a.city.get_node_or_null("KrakowskaStop")
 if stop:await shot("stop",stop.global_position+Vector3(-3.2,1.57,-1.34),stop.global_position+Vector3.UP*1.76,47.)
 await shot("rear",v.to_global(Vector3(5.,1.6,-9.6)),v.global_position+Vector3.UP*1.35)
 await shot("square",Vector3(18.,2.8,-23.),Vector3(34.,7.,-4.))
 await shot("west",Vector3(32.,2.2,-16.),Vector3(-10.,9.,8.))
 await shot("avenue",Vector3(-11.,1.55,3.41),Vector3(-68.,10.,39.),41.)
 a.toggle_gold()
 await shot("blue",Vector3(32.,2.2,-16.),Vector3(-10.,9.,8.))
 a.toggle_gold()
 await shot("classic",m.cars[4].to_global(Vector3(-3.41,1.54,-4.68)),m.cars[4].global_position+Vector3.UP*.96,41.)
 await shot("auto",m.cars[0].to_global(Vector3(-3.,1.15,-3.9)),m.cars[0].global_position+Vector3.UP*.82,42.)
 var avatar=a.walker.get_node("Avatar")
 avatar.show()
 await shot("player",avatar.to_global(Vector3(.99,1.43,2.4)),p+Vector3.UP*.94,47.)
 await shot("face",avatar.to_global(Vector3(.38,1.68,-1.34)),p+Vector3.UP*1.48,34.)
 for person in a.city.people.actors:
  if person.is_visible_in_tree() and person.global_position.distance_to(p)<60:
   await shot("portrait",person.to_global(Vector3(.68,1.44,2.45)),person.global_position+Vector3.UP*1.15,41.)
   break
 get_tree().quit()
