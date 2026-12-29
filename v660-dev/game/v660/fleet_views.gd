extends RefCounted

# Regression cameras are attached to production vehicle roots.
# No teleporting vehicles or substituting meshes for captures.
var rig:Camera3D
var qa
var ride
var walker

func follow(actor:Node3D,p:Vector3,q:Vector3,fov:float,id:String):
 if rig.get_parent()!=actor:
  if rig.get_parent():rig.get_parent().remove_child(rig)
  actor.add_child(rig)
 rig.position=p
 rig.look_at(actor.to_global(q))
 rig.fov=fov
 rig.reset_physics_interpolation()
 rig.make_current()
 await qa.shot("fleet/"+id)

func climate(season):
 var a=qa.hub.a
 var v=a.city.settings.values
 v.time=1
 v.season=season
 v.weather=0
 a.quick_dusk=false
 a.seasonal(v)
 a.update_light(.1,v,qa.get_viewport().get_camera_3d(),true)
 await qa.tick(9)
 qa.check("fleet_climate_"+str(season),ride.snow==(season==2))

func run(controller):
 qa=controller
 ride=qa.hub.ride
 DirAccess.make_dir_recursive_absolute(qa.dir+"/fleet")
 for j in 12:await qa.t.process_frame
 await qa.hub.begin(7,0)
 await qa.tick(8)
 qa.check("fleet_display",DisplayServer.window_get_mode()==3 and qa.hub.ui.config.get_value("display","quality")==2 and qa.hub.a.city.settings.values.quality==2)
 walker=qa.hub.a.walker
 rig=Camera3D.new()
 rig.near=.023
 rig.far=1600.
 qa.add_child(rig)
 await climate(2)
 for i in 8:
  var parked=ride.cars[i]
  var tag="car%d_"%i
  var model=parked.get_child(0)
  var side=1. if i in [1,2,7] else -1.
  qa.check(tag+"snow",model.get_node("shell/snow").is_visible_in_tree() and model.get_meta("index")==i)
  await follow(parked,Vector3(side*3.92,2.741,-4.76),Vector3(0.,.782,0.),37.,tag+"snow")
  await follow(parked,Vector3(-side*2.39,3.951,-4.19),Vector3(0.,.79,0.),48.,tag+"snow_2")
 await climate(0)
 for i in 8:
  var parked=ride.cars[i]
  var tag="car%d_"%i
  ride.start(0)
  var side=1. if i in [1,2,7] else -1.
  var door_side=-1.634 if i==3 else 1.634
  walker.restart_at(parked.to_global(Vector3(door_side,.075,0.)),parked.rotation.y,.0)
  walker.reset_physics_interpolation()
  await qa.tick(4)
  var model=parked.get_child(0)
  var start_pos=parked.global_position
  qa.check(tag+"summer",not model.get_node("shell/snow").is_visible_in_tree())
  var mid=Vector3(0.,.98 if i==7 else .777,0.)
  await follow(parked,Vector3(3.9 if i==7 else -3.9,2.411,-4.61),mid,43. if i==7 else 38.,tag+"front")
  if i!=3:
   await follow(parked,Vector3(side*4.85,1.688,.012),mid,43.,tag+"side")
   await follow(parked,Vector3(-side*4.048,1.64,.182),mid,49.,tag+"side_2")
   await follow(parked,Vector3(side*3.862,2.221,4.939),mid,39.,tag+"rear")
   await follow(parked,Vector3(-side*3.326,1.84,4.782),mid,42.,tag+"rear_2")
  rig.clear_current()
  ride.start(1)
  await qa.tick(3)
  qa.check(tag+"mode",ride.mode==1 and ride.body==parked)
  if ride.mode!=1 or ride.body!=parked:continue
  var ax=model.get_node("Axle0")
  var neutral=ax.basis
  ride.command(KEY_L)
  Input.action_press("forward")
  await qa.tick(15)
  await follow(parked,Vector3(-2.532 if i==0 else 3.911,1.391,-4.681),mid,42. if i==7 else 36.,tag+"lights")
  var eye=preload("res://v660/models.gd").cockpit(i)
  await follow(parked,eye+Vector3(-1.18,.014,-.482),eye+Vector3(.0,-.116,-.126),34.,tag+"pilot")
  qa.check(tag+"driving",model.get_node("shell/Motorist/Face").is_visible_in_tree() and ride.speed>.25)
  await qa.tick(5)
  await follow(parked,Vector3(1.896,.516,ax.position.z+.125),Vector3(-ax.position.x,.328,ax.position.z),54.,tag+"wheel")
  qa.check(tag+"spinning",not ax.basis.is_equal_approx(neutral))
  var old=ax.basis
  await qa.tick(4)
  await qa.shot("fleet/"+tag+"wheel_b")
  qa.check(tag+"motion",not ax.basis.is_equal_approx(old) and absf(ride.speed)>.3)
  ride.camera.make_current()
  ride.command(KEY_C)
  await qa.tick(8)
  await qa.shot("fleet/"+tag+"driver")
  qa.check(tag+"cockpit",ride.cockpit and ride.lights and not model.get_node("shell/Motorist/Face").visible)
  ride.command(KEY_C)
  if i==3:
   # The occupied adjacent bay and kiosk hide both sides when parked.
   # Advance under throttle until the whole quarter panel is in the open.
   for n in 64:
    if parked.global_position.distance_to(start_pos)>7.1:break
    await qa.tick(1)
   Input.action_release("forward")
   await follow(parked,Vector3(4.85,1.56,.012),mid,42.,tag+"side")
   await follow(parked,Vector3(-4.42,1.99,.022),mid,45.,tag+"side_2")
   await follow(parked,Vector3(-3.59,2.14,4.947),mid,39.,tag+"rear")
   await follow(parked,Vector3(3.094,1.47,4.833),mid,42.,tag+"rear_2")
  Input.action_release("forward")
  Input.action_press("backward")
  await qa.tick(4)
  await follow(parked,Vector3(3.48 if i==7 else -3.3,1.412,4.84),mid,38.,tag+"brake")
  Input.action_release("backward")
  await qa.tick(2)
  qa.check(tag+"distance",start_pos.distance_to(parked.global_position)>.42)
  ride.camera.make_current()
 await qa.hub.begin(3,2)
 await qa.tick(6)
 qa.check("skate_mode",ride.mode==2)
 if ride.mode==2:
  var actor=ride.board
  var start=actor.global_position
  Input.action_press("forward")
  await qa.tick(15)
  await follow(actor,Vector3(1.111,.233,-.397),Vector3(0.,.128,0.),34.,"skate_roll")
  var axle=actor.get_child(0).get_node("Axle0")
  var before=axle.basis
  await qa.tick(2)
  await qa.shot("fleet/skate_roll_b")
  qa.check("board_rolling",not before.is_equal_approx(axle.basis) and ride.speed>.24)
  Input.action_press("jump")
  await qa.tick(7)
  Input.action_release("jump")
  await follow(actor,Vector3(2.54,.581,-.734),Vector3(0.,.782,0.),52.,"skate_air")
  qa.check("skate_ollie",not ride.grounded)
  await follow(actor,Vector3(.754,-.185,.071),Vector3(.0,.072,.0),42.,"skate_trucks")
  Input.action_release("forward")
  await qa.tick(44)
  await follow(actor,Vector3(-2.51,.737,1.26),Vector3(0.,.811,0.),51.,"skate_land")
  qa.check("skate_travel",start.distance_to(actor.global_position)>.35 and ride.grounded)
  ride.camera.make_current()
  ride.command(KEY_B)
  await qa.tick(5)
  qa.check("skate_dismount",ride.mode==0)
 rig.queue_free()
 qa.log.close()
 print("QA_FLEET ",qa.bad)
 qa.t.quit(1 if qa.bad else 0)

