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

func path_for(mode,side,direction):
 var path=Curve3D.new()
 var lane=life.lanes[0 if direction>0 else 1].path
 var source=lane if mode==1 else life.station
 var length0=source.get_baked_length()
 var n=ceili(length0/.75)
 for k in n+1:
  var s=length0*(float(n-k if direction<0 and mode!=1 else k)/n)
  var p=flat(source.sample_baked(s))
  if mode!=1:p=life.footway(p,life.normal(s),side)
  path.add_point(p)
 return path

func yaw(delta):
 return atan2(-delta.x,-delta.z)

func keys(action,strength):
 if strength>.001:Input.action_press(action,minf(strength,1.))
 else:Input.action_release(action)

func control(mode,p,curve,s):
 var reach=[.9,5.4,2.4][mode]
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
 if mode==2:
  if p.x> -208.:wanted=2.1
  ollie()
 keys("forward",(wanted-ride.speed)*1.5)
 keys("backward",(ride.speed-wanted-.7)*.4)

func travel(mode,side,direction):
 var path=path_for(mode,side,direction)
 var length0=path.get_baked_length()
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
 print("TW_MOS tour ",JSON.stringify(row))
 qa.verify(reason=="end" and row.recoveries==0 and row.contacts==0,"tour %d %d %d"%[mode,side,direction])
 row.samples=samples
 row.takeoffs=jumps
 row.events=events
 records.append(row)
 var out=FileAccess.open(qa.output.path_join("mos-tour.json"),FileAccess.WRITE)
 out.store_string(JSON.stringify(records))
 out.close()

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
 for mode in ([2] if board_only else [2,0,1]):
  for direction in [1,-1]:
   for side in ([-1,1] if mode==0 else [direction if mode==2 else 0]):
    await travel(mode,side,direction)
 settings.people=old[0]
 settings.traffic=old[1]
 print("TW_MOS tours ",records.size()," failures ",qa.bad)
