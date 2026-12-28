# Test-only cameras track moving production bodies. Car spawns are the shipped
# menu parking placements. Driver never changes vehicle transforms directly.
var ride
var rig:Camera3D
func follow(actor:Node3D,p:Vector3,q:Vector3,fov:float,id:String):
 if rig.get_parent():rig.get_parent().remove_child(rig)
 actor.add_child(rig)
 rig.position=p
 rig.look_at(actor.to_global(q))
 rig.fov=fov
 rig.make_current()
 await shot(id)

func run(controller):
 process_mode=PROCESS_MODE_ALWAYS
 hub=controller
 t=get_tree()
 ride=hub.ride
 dir=OS.get_executable_path().get_base_dir()+"/captures"
 DirAccess.make_dir_recursive_absolute(dir)
 log=FileAccess.open(dir+"/telemetry.jsonl",FileAccess.WRITE)
 for i in 12:await t.process_frame
 rig=Camera3D.new()
 rig.near=.023
 rig.far=1600.
 add_child(rig)
 await hub.begin(7,0)
 await tick(8)
 await shot("swit-cars")
 var origin=hub.a.walker
 for i in 8:
  var parked=ride.cars[i]
  var tag="car%d_"%i
  ride.start(0)
  # Place the walker beside its initial parking bay, then use the same
  # nearest-car selection as a launch from the menu.
  # Use an unobstructed door. The second western stall now abuts the
  # passenger side of #3, where nearest-car interaction selects #8.
  var door_side=-1.634 if i==3 else 1.634
  origin.restart_at(parked.to_global(Vector3(door_side,.075,0.)),parked.rotation.y,.0)
  origin.reset_physics_interpolation()
  await tick(4)
  var start_pos=parked.global_position
  await follow(parked,Vector3(3.9 if i==7 else -3.9,2.411,-4.61),Vector3(0.,.779,0.),36.,tag+"parked")
  if i in [3,4,7]:await follow(parked,Vector3(-2.881 if i==3 else 3.553,9.338,-3.11),Vector3(.0,.0,-1.),61.,tag+"approach")
  if i==3:
   await follow(parked,Vector3(.0,33.,7.),Vector3(.0,.0,-24.),72.,tag+"road")
  rig.clear_current()
  ride.start(1)
  await tick(3)
  check(tag+"mode",ride.mode==1 and ride.body==parked)
  if ride.mode!=1 or ride.body!=parked:continue
  var ax=parked.get_child(0).get_node("Axle0")
  var neutral=ax.basis
  ride.command(KEY_L)
  Input.action_press("forward")
  await tick(20)
  await follow(parked,Vector3(-2.532 if i==0 else 3.911,1.391,-4.681),Vector3(0.,.696,0.),33.,tag+"lights")
  await tick(18)
  await follow(parked,Vector3(1.876,.516,ax.position.z+.125),Vector3(-ax.position.x,.328,ax.position.z),52.,tag+"wheel")
  check(tag+"spinning",not ax.basis.is_equal_approx(neutral))
  var old=ax.basis
  await tick(4)
  await shot(tag+"wheel_b")
  check(tag+"motion",not ax.basis.is_equal_approx(old) and absf(ride.speed)>.3)
  ride.camera.make_current()
  ride.command(KEY_C)
  await tick(8)
  await shot(tag+"driver")
  check(tag+"cockpit",ride.cockpit and ride.lights)
  ride.command(KEY_C)
  Input.action_release("forward")
  Input.action_press("backward")
  await tick(4)
  await follow(parked,Vector3(3.48 if i==7 else -3.3,1.412,4.84),Vector3(0.,.831,0.),36.,tag+"brake")
  Input.action_release("backward")
  await tick(2)
  check(tag+"distance",start_pos.distance_to(parked.global_position)>.42)
  if i==3:
   var before_exit=parked.global_position
   Input.action_press("forward")
   await tick(28)
   for step in 4:
    await follow(parked,Vector3(-3.354,3.682,4.914),Vector3(0.,.516,-4.),54.,tag+"exit%d"%step)
    await tick(12)
   var turn_from=parked.global_position
   Input.action_press("left",.46)
   for step in 3:
    await tick(22)
    await follow(parked,Vector3(-3.354,3.682,4.914),Vector3(0.,.516,-4.),54.,tag+"exit%d"%(step+4))
   Input.action_release("left")
   Input.action_release("forward")
   check(tag+"approach",before_exit.distance_to(parked.global_position)>11.5)
   check(tag+"turn",turn_from.distance_to(parked.global_position)>7. and absf(parked.global_position.x-turn_from.x)>1.)
  ride.camera.make_current()
 await hub.begin(3,2)
 await tick(6)
 check("skate_mode",ride.mode==2)
 if ride.mode==2:
  var actor=ride.board
  var start=actor.global_position
  Input.action_press("forward")
  await tick(15)
  await follow(actor,Vector3(1.111,.233,-.397),Vector3(0.,.128,0.),34.,"skate_roll")
  var axle=actor.get_child(0).get_node("Axle0")
  var before=axle.basis
  await tick(2)
  await shot("skate_roll_b")
  check("board_rolling",not before.is_equal_approx(axle.basis) and ride.speed>.24)
  Input.action_press("jump")
  await tick(7)
  Input.action_release("jump")
  await follow(actor,Vector3(2.54,.581,-.734),Vector3(0.,.782,0.),52.,"skate_air")
  check("skate_ollie",not ride.grounded)
  Input.action_release("forward")
  await tick(44)
  await shot("skate_land")
  check("skate_travel",start.distance_to(actor.global_position)>.35 and ride.grounded)
  ride.camera.make_current()
  ride.command(KEY_B)
  await tick(5)
  check("skate_dismount",ride.mode==0)
 await hub.begin(8,0)
 await tick(8)
 await shot("burek_spawn")
 rig.reparent(self)
 rig.make_current()
 hub.ui.hide()
 var anchor=Transform3D(Basis(Vector3.UP,.44),Vector3(182.39,-7.12,116.1))
 var rows=JSON.parse_string(FileAccess.get_file_as_string("res://v660/views.json"))
 for row in rows:
  if row[0] not in ["E3B3","E3B4","DDC3","E424","E2B5"]:continue
  var face=Vector3(row[1],0.,row[2])
  var street=Vector3(row[3],0.,row[4])
  var side=(face-street).normalized().cross(Vector3.UP)
  for j in 5:
   var p=street.lerp(face,[.0,.22,.21,.442,-.092][j])+side*[.0,-3.69,3.98,.66,1.411][j]
   if j==3 and row[0]=="E3B4":p+=side*1.419
   if j==3 and row[0]=="E2B5":p-=side*1.232
   p.y=hub.ext.height(p.x,p.z)+[1.642,1.825,1.69,1.503,2.073][j]
   rig.global_position=p
   rig.look_at(face+Vector3.UP*(p.y+.165))
   rig.fov=[64.,69.,71.,47.,55.][j]
   rig.reset_physics_interpolation()
   await shot("burek_%s_%d"%[row[0],j])
 for j in 9:
  var poses=[[-20.,1.65,.31,0.,2.2,0.],[8.,1.71,-.25,-6.,2.14,-3.],[-21.,2.31,-4.88,-9.,1.94,-6.],[21.,2.02,.0,1.,2.,.0],[-29.,3.18,-10.,-16.,1.73,-7.],[-28.,2.,10.,-19.,1.63,9.],[15.,13.,13.,.0,1.,0.],[8.,2.2,-17.5,4.,1.83,-9.],[-14.,2.,-17.,-6.,1.8,-9.]]
  var pose=poses[j]
  rig.global_position=anchor*Vector3(pose[0],pose[1],pose[2])
  rig.look_at(anchor*Vector3(pose[3],pose[4],pose[5]))
  rig.fov=65.
  rig.reset_physics_interpolation()
  await shot("burek_%d"%j)
 log.close()
 print("QA_DYNAMICS ",bad)
 t.quit(1 if bad else 0)


