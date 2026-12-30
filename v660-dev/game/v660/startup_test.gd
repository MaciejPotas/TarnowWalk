extends Node

# --qa-startup. One process, all starts, the real Menu and Mobility code.
var hub
var t
var output
var rendered
var bad=[]
var results=[]

func verify(ok,label):
 if not ok:
  bad.append(label)
  print("TW_START FAIL ",label)

func wait_physics(n):
 for i in n:await t.physics_frame

func snapshot():
 var people={}
 var cars={}
 for person in hub.a.city.people.actors:
  if is_instance_valid(person):people[person.get_instance_id()]=person.global_position
 for group in hub.ride.traffic_priority.controllers:
  for car in group.vehicles:
   if is_instance_valid(car.node):cars[car.node.get_instance_id()]=car.node.global_position
 return [people,cars]

func moved(before,after):
 var n=0
 for id in before:
  if after.has(id) and before[id].distance_to(after[id])>.025:n+=1
 return n

func frame(label):
 if not rendered:return
 await RenderingServer.frame_post_draw
 var photo=get_viewport().get_texture().get_image()
 verify(photo.save_jpg(output.path_join(label+".jpg"),.89)==OK,"save "+label)

func run(controller):
 process_mode=PROCESS_MODE_ALWAYS
 hub=controller
 t=get_tree()
 output=OS.get_executable_path().get_base_dir().path_join("Startup")
 DirAccess.make_dir_recursive_absolute(output)
 rendered=DisplayServer.get_name()!="headless"
 await wait_physics(20)
 verify(is_instance_valid(hub.preview),"preview")
 if not bad.is_empty():
  t.quit(1)
  return
 var player=hub.a.walker
 var anchor=player.global_transform
 var actors=snapshot()
 var camera=hub.preview.camera
 var pose=camera.global_transform
 var elapsed=hub.a.elapsed
 var district=hub.ext.get_instance_id()
 # Failure to load the district can leave menu navigation working.
 var flags=OS.get_cmdline_user_args()
 if not rendered and "--historic" in flags and "--inspect" in flags:
  for point in hub.WALOWA_EAST:
   verify(hub.on_walowa(Vector2(point[0],point[1])),"Wałowa "+str(point))
  for point in [Vector2(312.,-141.),Vector2(364.961,-186.642),Vector2(433.04,-125.31)]:
   verify(not hub.on_walowa(point),"off Wałowa "+str(point))
  var entrances=hub.ext.entrance_points.get("DB74",[])
  verify(entrances.filter(func(row):return row[1].z<-.8).size()==2,"DB74 front doors")
 await frame("menu-before")
 Input.action_press("forward")
 await wait_physics(84)
 Input.action_release("forward")
 await frame("menu-after")
 verify(anchor==player.global_transform and not hub.ride.active,"player lock")
 verify(camera.current and pose!=camera.global_transform,"camera")
 verify(hub.a.elapsed>elapsed,"city clock")
 verify(hub.a.flakes.emitting and hub.a.flakes.visible,"snow emitter")
 var after=snapshot()
 var people=moved(actors[0],after[0])
 var cars=moved(actors[1],after[1])
 print("TW_START visible simulation ",people,"/",actors[0].size()," pedestrians ",cars,"/",actors[1].size()," cars")
 verify(people>0,"walking")
 verify(cars>0,"traffic")
 var nodes=Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
 var corridor="--mos-check" in flags
 var tour=[4,8,19,17,0,4]
 if corridor:
  tour.append_array([25,26,27])
  if not rendered:preload("res://v660/moscickiego/route_test.gd").sample(self)
  if not rendered and "--mos-access" in flags:
   hub.ride._ground_fleet()
   verify(preload("res://v660/moscickiego/parking.gd").fleet(hub.ride),"Sow fleet")
   preload("res://v660/inspect.gd").check_thresholds(hub.ext.get_parent(),hub.ext.get_world_3d().direct_space_state,hub.ext)
  if not rendered and "--mos-departures" in flags:
   await preload("res://v660/moscickiego/tour.gd").new().depart(self)
   t.quit(0 if bad.is_empty() else 1)
   return
  if not rendered and "--mos-tour" in flags:
   await preload("res://v660/moscickiego/tour.gd").new().run(self)
   t.quit(0 if bad.is_empty() else 1)
   return
 for index in tour:
  for row in hub.places.GROUPS.size():
   if index in hub.places.GROUPS[row][1]:
    hub.places.area.select(row)
    hub.places.area.item_selected.emit(row)
    break
  var choice=hub.places.street.get_item_index(index)
  hub.places.street.select(choice)
  hub.places.street.item_selected.emit(choice)
  verify(hub.places.selected==index,"menu mapping "+str(index))
  var tween=hub.preview.transition
  await tween.finished
  verify(hub.preview.shown==index and camera.current,"preview "+str(index))
  verify(hub.ext.get_instance_id()==district,"same district "+str(index))
  if index in [4,8,19,25,26,27] and rendered:
   await frame("preview-%02d"%index)
   if corridor:preload("res://v660/moscickiego/route_test.gd").metrics(index)
 print("TW_START node counts ",nodes," ",Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
 var starts=hub.PLACES.size()
 # The full physics matrix belongs to headless. Keep the rendered pass
 # focused on visible effects while still exercising all transport modes.
 for how in [0,2,1]:
  for index in range(starts):
   if rendered and index!=[4,3,8][how] and not (corridor and index==[25,27,26][how]):continue
   var dest=hub.PLACES[index] if index>=2 else preload("res://v660/promenade_menu.gd").LEGACY[index]
   var start_ms=Time.get_ticks_msec()
   hub.places.select(index)
   hub.choose(how)
   await hub.launch()
   await wait_physics(16)
   var position=player.global_position if hub.ride.mode==0 else hub.ride.body.global_position
   var gap=Vector2(position.x,position.z).distance_to(Vector2(dest[1],dest[3]))
   var ok=hub.ride.mode==how and hub.ride.active and not t.paused and not hub.ui.start_menu_open
   if how==0:ok=ok and player.is_on_floor() and gap<1.5
   elif how==2:ok=ok and gap<1.5
   else:ok=ok and hub.ride.body in hub.ride.cars
   if index>=25:ok=ok and gap<16. and hub.near_moscickiego(position)
   if corridor and not rendered and index>=25 and how==1:
    var support=hub.ride._wheels(hub.ride.body)
    verify(support.n==4 and not support.kerb and absf(support.camber)<.03,"Mościckiego parked "+str(index))
    print("TW_MOS parked ",index," ",hub.ride.body.global_position," ",support.heights," ",support.camber," ",support.kerb," ",support.hit.get("collider"))
   if corridor and not rendered and index==26 and how==0:
    var life=hub.ext.get_node("MoscickiegoLife")
    var crossings=life.crossed
    var snapshots={}
    var traffic={}
    for w in life.walkers:
     if w.actor and w.role=="walk":snapshots[w.id]=w.position
    for lane in life.lanes:
     for v in lane.vehicles:traffic[v.node]=v.s
    await wait_physics(1620)
    var directions={}
    var driving=0
    var transit=0
    for w in life.walkers:
     if w.actor and w.role=="wait":transit+=1
     if w.actor and snapshots.has(w.id) and snapshots[w.id].distance_to(w.position)>2.:
      directions[signi(int(w.dir))]=true
    for lane in life.lanes:
     if lane.vehicles.any(func(v):return traffic.has(v.node) and v.s-traffic[v.node]>5.):driving+=1
    print("TW_MOS integrated ",directions.size()," ",driving," ",transit," ",life.crossed-crossings," ",life.brakes)
    verify(driving==2 and transit>=1 and directions.size()==2 and life.crossed>crossings,"Mościckiego simulation")
   verify(ok,"%s %d distance %.2f"%[dest[0],how,gap])
   results.append({"name":dest[0],"index":index,"mode":how,"ok":ok,"distance":gap,"ms":Time.get_ticks_msec()-start_ms})
   if rendered:await frame("mos-%02d-mode-%d"%[index,how] if index>=25 else "mode-%d"%how)
 var summary={"renderer":DisplayServer.get_name(),"pedestrians_moved":people,"cars_moved":cars,"starts":results,"errors":bad}
 var stream=FileAccess.open(output.path_join("startup-"+DisplayServer.get_name()+".json"),FileAccess.WRITE)
 stream.store_string(JSON.stringify(summary,"  "))
 stream.close()
 print("TW_START END ",results.size()," failures ",bad)
 t.quit(0 if bad.is_empty() else 1)
