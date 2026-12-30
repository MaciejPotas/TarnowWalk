extends RefCounted

# Headless endurance check. Stage only at the start of each route.
# All subsequent motion goes through the normal player/ride input handlers.
const MODELS=preload("res://v660/models.gd")
var qa
var life
var ride
var player
var records=[]
var jumps=[]

# Read approaching pavement lips on the two wheel tracks. Use the same
# space-bar action as a player. Never change ride position or suspension.
var release_tick=0
func ollie():
 if Engine.get_physics_frames()<release_tick:return
 keys("jump",0.)
 if not ride.grounded or ride.speed<1.1:return
 var board=ride.body
 var distance=clampf(ride.speed*.24,.41,1.08)
 var steps=ceili(distance/.12)
 for sign0 in [-1.,1.]:
  var ahead=board.global_position+board.global_basis.x*sign0*.091-board.global_basis.z*.183
  var floor0=ride._floor(ahead,board,.32,.5)
  if floor0.is_empty():continue
  for i in range(1,steps+1):
   var next=ride._floor(ahead-board.global_basis.z*distance*i/steps,board,.32,.5)
   if next.is_empty():continue
   if next.position.y-floor0.position.y>.026:
    keys("jump",1.)
    release_tick=Engine.get_physics_frames()+4
    jumps.append([board.global_position.x,board.global_position.z,ride.speed,str(next.collider.name)])
    return
   floor0=next

func flat(p):
 return Vector3(p.x,0.,p.z)

var stops=[]
var settled=0
var waits=[]

func at(x,z):
 return Vector3(x,0.,z)

func add_turn(path,via,end):
 var start=path.get_point_position(path.point_count-1)
 for k in range(1,21):
  var t=k/20.
  path.add_point(start.lerp(via,t).lerp(via.lerp(end,t),t))

func link(path,begin,end,dir):
 var a=life.at_node(begin)
 var b=life.at_node(end)
 var n=ceili(absf(a-b)/.74)
 for k in n+1:
  var s=lerpf(a,b,k/float(n))
  var p=life.station.sample_baked(s)
  var offset=lerpf(1.46,1.66,smoothstep(607.,617.,-p.x))+1.41*life.third_lane(p.x)
  # Use the middle of the one-way approach from Nowy Świat.
  if dir>0:offset*=smoothstep(22.,38.,s)
  path.add_point(flat(p+life.normal(s)*dir*offset))

func drive_route(direction):
 var path=Curve3D.new()
 var bars=[]
 if direction==1:
  link(path,0,73,1.)
  bars.append(at(-351.6,25.24))
  bars.append(at(-438.45,54.85))
  # The 80–82 arm is inbound only. Follow the short link along
  # Szujskiego around this block, then return to the railway crossing.
  path.add_point(at(-1598.1,-166.5))
  add_turn(path,at(-1601.9,-169.1),at(-1602.5,-179.8))
  for p in [[-1604.7,-198.8],[-1607.6,-222.],[-1609.8,-239.],[-1610.7,-248.1]]:
   path.add_point(at(p[0],p[1]))
  bars.append(at(-1610.7,-248.1))
  add_turn(path,at(-1612.4,-259.1),at(-1620.2,-258.4))
  for p in [[-1629.2,-257.2],[-1636.8,-256.2],[-1648.,-254.6],[-1659.3,-252.5],[-1671.6,-250.6],
    [-1693.9,-247.8],[-1715.9,-245.8],[-1738.5,-243.8],[-1751.3,-242.8],[-1763.1,-242.7],
    [-1772.1,-243.4],[-1782.4,-244.3],[-1790.8,-245.7],[-1796.7,-247.3],[-1804.2,-247.9],
    [-1815.6,-251.1],[-1830.9,-255.],[-1842.5,-257.6],[-1859.1,-261.5],[-1863.,-262.4]]:
   path.add_point(at(p[0],p[1]))
 else:
  # Merge south of the painted gore, using the single inbound lane.
  for p in [[-1863.,-256.2],[-1848.8,-252.8],[-1831.7,-248.7],[-1819.1,-245.7],[-1807.,-243.2],
    [-1797.5,-241.3],[-1786.9,-238.1],[-1778.,-235.9],[-1771.8,-234.2],[-1763.5,-231.5],[-1751.,-228.6]]:
   path.add_point(at(p[0],p[1]))
  link(path,79,7,-1.)
  bars.append(at(-445.05,62.05))
  bars.append(at(-356.13,33.02))
  # The first block to Nowy Świat is one-way. Exit onto Sowińskiego.
  path.add_point(at(-212.13,49.12))
  add_turn(path,at(-203.19,53.79),at(-203.93,44.75))
  path.add_point(at(-204.27,39.37))
 stops=[]
 waits=[]
 settled=0
 for bar in bars:stops.append(path.get_closest_offset(bar))
 return path

func approach(s,wanted):
 if stops.is_empty():return wanted
 var remain=stops[0]-s-MODELS.dimensions(ride.car_model).z*.5
 if remain<.95:
  keys("jump",1.)
  if absf(ride.speed)<.025:settled+=1
  else:settled=0
  if settled>=60:
   waits.append([stops.pop_front(),remain,settled,ride.speed,ride.body.global_position.x,ride.body.global_position.z])
   keys("jump",0.)
   settled=0
  return 0.
 return minf(wanted,sqrt(maxf(0.,3.9*(remain-.83))))

func path_for(mode,side,direction):
 if mode==1:return drive_route(direction)
 var path=Curve3D.new()
 var source=life.station
 var length0=source.get_baked_length()
 var n=ceili(length0/.75)
 for k in n+1:
  var s=length0*(float(n-k if direction<0 else k)/n)
  var p=flat(source.sample_baked(s))
  path.add_point(life.footway(p,life.normal(s),side))
 return path

func yaw(delta):
 return atan2(-delta.x,-delta.z)

func keys(action,strength):
 if strength>.001:Input.action_press(action,minf(strength,1.))
 else:Input.action_release(action)

func control(mode,p,curve,s):
 var reach=[.9,5.4,2.4][mode]
 var bend=mode==1 and (p.x< -1872. or (p.x< -1581. and p.x> -1630.) or p.x> -225.)
 if bend:reach=3.61
 var target=curve.sample_baked(minf(curve.get_baked_length(),s+reach))
 var vec=target-p
 if not mode:
  player.rig.rotation.y=yaw(vec)
  keys("forward",1.)
  return
 var error=angle_difference(ride.body.rotation.y,yaw(vec))
 var curvature=2.*sin(error)/maxf(.6,vec.length())
 var steer=curvature/.66
 if mode==1:
  steer=atan(curvature*MODELS.wheelbase(ride.car_model))*(1.+ride.speed*ride.speed*.006)/.61
 keys("left",steer)
 keys("right",-steer)
 var wanted=5.8 if mode==1 else 4.2
 if mode==1:wanted=approach(s,3.04 if bend else wanted)
 if mode==2:
  if p.x> -208.:wanted=2.1
  ollie()
 keys("forward",(wanted-ride.speed)*1.5)
 keys("backward",(ride.speed-wanted-.7)*.4)

func travel(mode,side,direction):
 var path=path_for(mode,side,direction)
 var origin=life.floor_at(path.sample_baked(0.))
 var angle=yaw(path.sample_baked(1.)-flat(origin))
 ride.start(0)
 player.restart_at(origin+Vector3.UP*.055,angle,.08)
 player.reset_physics_interpolation()
 await qa.wait_physics(8)
 if mode==1:
  var car=ride.cars[0]
  car.global_position=origin
  car.rotation.y=angle
  car.reset_physics_interpolation()
  ride._enter(car)
 else:ride.start(mode)
 await qa.wait_physics(8)
 await follow(path,origin,mode,side,direction)

func follow(path,origin,mode,side,direction,index=0):
 var length0=path.get_baked_length()
 var body=player if not mode else ride.body
 var s=0.
 var mark=0.
 var high=0.
 var last=0
 var ticks=0
 var reason="timeout"
 var samples=[]
 jumps=[]
 var events=[]
 var contacts=ride.collisions
 var recoveries=ride.recoveries
 print("TW_MOS begin ",mode," ",side," ",direction," origin ",origin," length ",length0)
 while ticks<90000:
  if ride.mode!=mode or not ride.active or not is_instance_valid(body):
   reason="mode"
   break
  if ride.collisions>contacts+events.size() and events.size()<40:
   events.append([ticks,s,body.global_position,ride.last_hit,ride.last_impact])
  var p=flat(body.global_position)
  var a=path.sample_baked(maxf(0.,s-.28))
  var b=path.sample_baked(minf(length0,s+.28))
  s=clampf(s+clampf((p-path.sample_baked(s)).dot(a.direction_to(b)),-.25,.25),0.,length0)
  var gap=p.distance_to(path.sample_baked(s))
  high=maxf(high,gap)
  if ticks%60==0:
   samples.append([ticks,s,body.global_position.x,body.global_position.y,body.global_position.z,gap])
   if ticks%6000==0:
    print("TW_MOS progress ",ticks," ",s," ",body.global_position)
    var log_file=FileAccess.open(qa.output.path_join("mos-progress.json"),FileAccess.WRITE)
    log_file.store_string(JSON.stringify([mode,side,direction,ticks,s,body.global_position]))
    log_file.close()
  if s>mark+.4:
   mark=s
   last=ticks
  if ticks-last>360 or gap>1.45 or absf(life.floor_at(p).y-body.global_position.y)>.65:
   reason="blocked" if ticks-last>360 else "departure"
   break
  if s>=length0-.25 and p.distance_to(path.sample_baked(length0))<.55:
   reason="end"
   break
  control(mode,p,path,s)
  await qa.t.physics_frame
  ticks+=1
 for key in ["forward","backward","left","right","jump"]:Input.action_release(key)
 var hits=[]
 if body:
  for i in body.get_slide_collision_count():
   var hit=body.get_slide_collision(i)
   if hit.get_collider():hits.append(str(hit.get_collider().get_path()))
 var row={"mode":mode,"side":side,"direction":direction,"reason":reason,"max_gap":high,
  "jumps":jumps.size(),"ticks":ticks,"distance":s,"length":length0,"hits":hits,"contacts":ride.collisions-contacts,
  "recoveries":ride.recoveries-recoveries,"end":ride.telemetry()}
 if mode==1:
  row.stops=waits
  qa.verify(stops.is_empty() and waits.all(func(stop):return stop[1]>.05 and stop[1]<1.05),"car stop "+str(direction))
 if index:row.start=index
 print("TW_MOS departure " if index else "TW_MOS tour ",JSON.stringify(row))
 qa.verify(reason=="end" and row.recoveries==0 and row.contacts==0,"tour %d %d %d"%[mode,side,direction])
 row.samples=samples
 row.takeoffs=jumps
 row.events=events
 records.append(row)
 var out=FileAccess.open(qa.output.path_join("mos-departures.json" if index else "mos-tour.json"),FileAccess.WRITE)
 out.store_string(JSON.stringify(records))
 out.close()

func depart(report):
 qa=report
 life=qa.hub.ext.get_node("MoscickiegoLife")
 ride=qa.hub.ride
 player=qa.hub.a.walker
 var settings=qa.hub.a.city.settings.values
 var old=[settings.people,settings.traffic]
 settings.people=0
 settings.traffic=0
 # Select each of the nine combinations in the actual game. Do not
 # move or align the player, parked car or board after launch.
 for mode in [0,2,1]:
  for index in [25,26,27]:
   qa.hub.places.select(index)
   qa.hub.choose(mode)
   await qa.hub.launch()
   await qa.wait_physics(18)
   if ride.mode!=mode:
    qa.verify(false,"launch "+str([mode,index]))
    continue
   var origin=player.global_position if mode==0 else ride.body.global_position
   var path=Curve3D.new()
   path.add_point(flat(origin))
   if mode==1:
    var support=ride._wheels(ride.body)
    qa.verify(support.n==4 and not support.kerb and absf(support.camber)<.03,"parking "+str(index))
    if index==25:
     add_turn(path,at(-221.86,47.91),at(-217.4,46.94))
     path.add_point(at(-212.13,49.12))
     add_turn(path,at(-203.19,53.79),at(-203.93,44.75))
     path.add_point(at(-204.27,39.37))
    elif index==26:
     add_turn(path,at(-903.,84.86),at(-899.,83.84))
     path.add_point(at(-891.,82.67))
     path.add_point(at(-880.,82.7))
    else:
     path.add_point(at(-1890.43,-260.55))
     add_turn(path,at(-1889.42,-264.72),at(-1883.8,-263.24))
     path.add_point(at(-1871.3,-260.24))
     path.add_point(at(-1863.,-258.25))
   elif index==25:
    path.add_point(at(-225.,48.51))
    path.add_point(at(-242.,42.14))
   elif index==26:
    path.add_point(at(-894.4,87.64))
    path.add_point(at(-888.,87.62))
    path.add_point(at(-882.,88.14))
   else:
    path.add_point(at(-1869.3,-255.19))
    path.add_point(at(-1858.38,-252.19))
   await follow(path,origin,mode,0,1,index)
 settings.people=old[0]
 settings.traffic=old[1]
 print("TW_MOS departures ",records.size()," failures ",qa.bad)

func run(report):
 qa=report
 life=qa.hub.ext.get_node("MoscickiegoLife")
 ride=qa.hub.ride
 player=qa.hub.a.walker
 # Separate geometry endurance from the traffic-on start matrix.
 var settings=qa.hub.a.city.settings.values
 var old=[settings.people,settings.traffic]
 settings.people=0
 settings.traffic=0
 qa.hub.places.select(25)
 qa.hub.choose(0)
 await qa.hub.launch()
 await qa.wait_physics(48)
 var board_only="--mos-board" in OS.get_cmdline_user_args()
 var cars_only="--mos-cars" in OS.get_cmdline_user_args()
 for mode in ([2] if board_only else ([1] if cars_only else [1,2,0])):
  for direction in [1,-1]:
   for side in ([-1,1] if mode==0 else [direction if mode==2 else 0]):
    await travel(mode,side,direction)
  if mode==1 and not qa.bad.is_empty():break
 settings.people=old[0]
 settings.traffic=old[1]
 print("TW_MOS tours ",records.size()," failures ",qa.bad)
