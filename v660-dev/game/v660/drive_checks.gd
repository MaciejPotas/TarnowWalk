extends RefCounted

# Exercise regular controls in the exported game. Record raw observations,
# leaving pass criteria to the offline reader. Only the walker is staged.
var qa
var ride
var walker
var parking=[]

func _init(controller):
 qa=controller
 ride=qa.hub.ride
 walker=qa.hub.a.walker
 for car in ride.cars:
  parking.append([car.global_transform,car.get_meta("odometer"),car.get_meta("lamps")])

func mark(label):
 var occupied=[]
 for car in ride.cars:
  var driver=car.get_child(0).get_node_or_null("shell/Motorist")
  if driver and driver.is_visible_in_tree():occupied.append(str(car.name))
 var state={"drivers":occupied,"walker":[walker.collision_layer,walker.collision_mask],
  "deck":[ride.board.collision_layer,ride.board.collision_mask,ride.board.visible],
  "rider":ride.rider.is_visible_in_tree(),"mounted_camera":ride.camera.is_current(),
  "push":ride.push_time,"braking":ride.braking,"body":str(ride.body.name) if ride.body else ""}
 if ride.mode==1:
  var model=ride.body.get_child(0)
  var shell=model.get_node("shell")
  var wheel=model.get_node("Axle1").basis.y
  state["axle"]=[wheel.x,wheel.y,wheel.z]
  state["mesh_index"]=model.get_meta("index")
  state["face"]=shell.get_node("Motorist/Face").is_visible_in_tree()
  state["lamps"]=[]
  for key in ["beam","tail","Light0","Light1","brake"]:
   state["lamps"].append(shell.get_node(key).is_visible_in_tree())
 qa.record("motion/"+label,state)

func hold(action,ticks):
 Input.action_press(action)
 await qa.tick(ticks)
 Input.action_release(action)

func stop(action):
 Input.action_press(action)
 for i in 50:
  await qa.tick(2)
  if absf(ride.speed)<.02:break
 Input.action_release(action)

func roll():
 for i in 48:
  if ride.push_time<=0.:break
  await qa.tick(1)
 mark("board/free")
 ride.command(KEY_C)
 await qa.tick(9)
 mark("board/coast")
 ride.command(KEY_C)
 await hold("left",12)
 mark("board/turn")
 await stop("backward")
 mark("board/stop")

func stage(car,side):
 ride.start(0)
 walker.restart_at(car.to_global(Vector3(side,.075,0.)),car.rotation.y+signf(side)*PI*.5,0.)
 walker.reset_physics_interpolation()
 await qa.tick(6)

func exercise():
 DirAccess.make_dir_recursive_absolute(qa.dir+"/drive")
 # Exit at speed must be rejected. Check return to the chase camera.
 ride.command(KEY_E)
 ride.command(KEY_C)
 await qa.tick(3)
 mark("auto/locked")
 await hold("left",12)
 mark("auto/left")
 await hold("right",30)
 mark("auto/right")
 await hold("backward",9)
 mark("auto/brake")
 await stop("jump")
 mark("auto/still")
 await hold("backward",30)
 mark("auto/reverse")
 await stop("jump")
 ride.command(KEY_L)
 await qa.tick(3)
 mark("auto/stop")
 ride.command(KEY_E)
 await qa.tick(6)
 mark("auto/out")
 for i in 8:
  var car=ride.cars[i]
  var prefix="car%d/"%i
  await stage(car,-1.634 if i==3 else 1.634)
  ride.command(KEY_E)
  await qa.tick(4)
  await qa.shot("drive/car%d"%i)
  mark(prefix+"enter")
  if ride.body!=car:continue
  ride.command(KEY_L)
  await hold("forward",41)
  mark(prefix+"move")
  ride.command(KEY_C)
  await hold("jump",5)
  mark(prefix+"brake")
  await stop("jump")
  ride.command(KEY_C)
  ride.command(KEY_L)
  await qa.tick(3)
  mark(prefix+"stop")
  ride.command(KEY_E)
  await qa.tick(6)
  mark(prefix+"exit")
 # Ride towards an actual parked vehicle, not an artificial test wall.
 await stage(ride.cars[0],3.1)
 ride.command(KEY_B)
 await qa.tick(5)
 mark("contact/start")
 var before=ride.collisions
 Input.action_press("forward")
 for i in 135:
  await qa.tick(1)
  if ride.collisions>before:break
 Input.action_release("forward")
 mark("contact/end")
 await stop("backward")
 ride.command(KEY_B)
 await qa.tick(6)
 mark("contact/walk")
 await qa.shot("drive/dismount")
 qa.log.flush()
 # Restore the original parking for the subsequent architectural views.
 ride.start(0)
 for i in ride.cars.size():
  var car=ride.cars[i]
  car.global_transform=parking[i][0]
  car.set_meta("odometer",parking[i][1])
  car.set_meta("lamps",parking[i][2])
 ride._ground_fleet()
