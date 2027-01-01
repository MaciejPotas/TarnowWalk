extends Node3D
# Reuse CityLife actors, their gait, vehicle solver and the winter wardrobe.
# Only the route, pavement itineraries and local yield checks live here.
const WALK=preload("res://v660/promenade.gd")
const PATH="res://v660/moscickiego/roads.json"
var d
var hub
var street
var people
var residents
var lanes=[]
var walkers=[]
var held=[]
var station=Curve3D.new()
var roads
var next_scan=0.
var brakes=0
var crossed=0
var serial=0
var near=false

func setup(scene,controller=null):
 name="MoscickiegoLife"
 d=scene
 hub=controller
 d.add_child(self)
 street=hub.a.street if hub else preload("res://k63/street.gd").new()
 people=hub.a.city.people if hub else load("res://citylife/pedestrians.gd").new()
 roads=JSON.parse_string(FileAccess.get_file_as_string(PATH))
 residents=JSON.parse_string(FileAccess.get_file_as_string("res://citylife/residents.json"))
 for p in roads.axis:station.add_point(Vector3(p[0],0.,p[1]))
 for i in 2:
  var direction=1 if i==0 else -1
  # The eastern and western one-way links are outside this shared stretch.
  var lane=load("res://citylife/traffic.gd").new()
  lane.local_lane=true
  lane.seq=i*3+1
  add_child(lane)
  lane.people=people
  if hub:lane.world=hub.a.city
  lane.path=Curve3D.new()
  var begin=at_node(8) if i==0 else at_node(80)
  var end=at_node(80) if i==0 else at_node(8)
  var count=ceili(absf(end-begin)/1.8)
  for k in count+1:
   var s=lerpf(begin,end,k/float(count))
   var p=station.sample_baked(s)
   p+=normal(s)*direction*lerpf(1.46,1.66,smoothstep(607.,617.,-p.x))
   p+=normal(s)*direction*1.41*third_lane(p.x)
   lane.path.add_point(floor_at(p))
  lanes.append(lane)
  if hub:hub.ride.traffic_priority.controllers.append(lane)
 for k in range(25,int(station.get_baked_length())-6,43):
  var side=1 if serial%2 else -1
  var s=k+6.*sin(k*.231)
  var low=maxf(20.,s-54.)
  var high=minf(station.get_baked_length()-4.,s+63.)
  traveler("walk",s,side,low,high)
 for row in roads.features:
  if row[2]!="bus_stop":continue
  var p=Vector3(row[1][0],0.,row[1][1])
  var s=station.get_closest_offset(p)
  traveler("wait",s,1 if (p-station.sample_baked(s)).dot(normal(s))>0. else -1,s,s)
  walkers[-1].position=floor_at(p+direction_at(s)*1.44-normal(s)*walkers[-1].side*.61)
  if row[0]=="4958532749":walkers[-1].position=floor_at(Vector3(-891.72,0.,88.635))
  if row[0]=="T44":walkers[-1].position=floor_at(Vector3(-1012.61,0.,57.959))
 for index in [15,22,29,42,48,63,73]:
  var s=at_node(index)
  traveler("cross",s,1,-6.84 if index==42 else -4.58,9.12 if index==42 else 4.58)
  walkers[-1].progress=walkers[-1].low
  walkers[-1].dir=1.
  walkers[-1].position=target(walkers[-1],walkers[-1].progress)
  walkers[-1].pause=3.+index%9
 set_physics_process(hub!=null)

func _exit_tree():
 if not hub and is_instance_valid(people):people.free()

func at_node(i):
 return station.get_closest_offset(station.get_point_position(i))

func direction_at(s):
 var length0=station.get_baked_length()
 return station.sample_baked(maxf(0.,s-2.)).direction_to(station.sample_baked(minf(length0,s+2.)))

func normal(s):
 return direction_at(s).cross(Vector3.UP)

func floor_at(p):
 p.y=WALK.floor_sample(d,p)
 return p

func traveler(role,s,side,low,high):
 var state={"role":role,"s":s,"dir":1. if serial%4<2 else -1.,"side":side,"low":low,"high":high,
  "id":serial,"speed":1.07+.053*((serial*7)%9),"progress":s,"pause":0.,"actor":null,"position":station.sample_baked(s)}
 walkers.append(state)
 serial+=1
 state.drift=.32*state.dir
 if role=="walk":state.position=target(state,s)

static func third_lane(x):
 return minf(smoothstep(759.,778.,-x),smoothstep(-827.,-815.,x))

func target(w,value):
 if w.role=="wait":return w.position
 if w.role=="cross":return floor_at(station.sample_baked(w.s)+normal(w.s)*value)
 var p=station.sample_baked(value)
 return floor_at(footway(p,normal(value),w.side,w.drift))

static func footway(p,n,side,drift=0.):
 var width=lerpf(4.05,4.52,smoothstep(605.,619.,-p.x))
 width=lerpf(width,6.57 if side<0 else 7.72,smoothstep(1760.,1804.,-p.x))
 width+=1.33*third_lane(p.x)
 if side>0:
  # Footway 1078553384 follows the house side of the tree strip.
  # At no. 21 the pavement centre lies 1.3 to 1.75 m off the facade.
  var frontage=minf(smoothstep(450.,457.,-p.x),smoothstep(-487.,-478.,p.x))
  width=lerpf(width,6.18,frontage)
  drift*=1.-.44*frontage
  # Public footway 971763573 runs behind stop 01 and its boarding apron.
  var strip_weight=minf(smoothstep(612.,631.,-p.x),smoothstep(-827.,-813.,p.x))
  width-=.55*minf(smoothstep(208.,214.,-p.x),smoothstep(-235.,-229.,p.x))
  width=lerpf(width,9.08,strip_weight)
  width=lerpf(width,7.63,minf(smoothstep(819.,835.,-p.x),smoothstep(-937.,-918.,p.x)))
 else:
  # Retained centre geometry includes a parallel parking bay and raised kerb.
  width=lerpf(width,5.08,minf(smoothstep(182.,199.,-p.x),smoothstep(-272.,-259.,p.x)))
  width-=.48*minf(smoothstep(243.,248.,-p.x),smoothstep(-256.,-252.,p.x))
  # Keep both walking directions between the parking strip and
  # the end of the projecting D760 frontage by Sowinskiego.
  var parking=minf(smoothstep(208.,215.,-p.x),smoothstep(-249.,-243.,p.x))
  width=lerpf(width,4.81,parking)
  drift*=1.-.72*parking
  # D-6 post beside the western corner of the junction.
  width-=.48*minf(smoothstep(352.,356.,-p.x),smoothstep(-363.,-359.,p.x))
  width=lerpf(width,6.73,minf(smoothstep(1537.,1549.,-p.x),smoothstep(-1582.,-1569.,p.x)))
  width=lerpf(width,6.53,minf(smoothstep(752.,776.,-p.x),smoothstep(-822.,-803.,p.x)))
  width=lerpf(width,9.43,minf(smoothstep(869.,881.,-p.x),smoothstep(-919.,-901.,p.x)))
 if side>0:
  width+=.53*minf(smoothstep(865.,870.,-p.x),smoothstep(-879.,-873.,p.x))
  width=lerpf(width,10.48,minf(smoothstep(966.,998.,-p.x),smoothstep(-1052.,-1033.,p.x)))
 var out=p+n*(width*side+drift)
 var bend=smoothstep(-337.,-322.,p.x)*smoothstep(291.,304.,-p.x)
 if bend>0.:
  var curb=14.05+maxf(0.,-out.x-309.)*.091 if side>0 else 21.713-.1555*(out.x+304.25)
  out.z=lerpf(out.z,curb-drift*.81,bend)
 return out

func spawn(w,season):
 var person=load("res://citylife/person.gd").new()
 person.name="Pedestrian_"+str(w.id)
 add_child(person)
 person.enable_body()
 person.global_position=w.position
 person.phase=fmod(w.id*1.72,TAU)
 person.cruise=w.speed
 w.actor=person
 person.outfit(residents[season*48+(w.id*17+2)%48])
 var previous=street.serial
 street.serial=w.id+17
 street.dress(person.skeleton)
 street.serial=previous
 street.contact(person,person.skeleton,false)
 for item in person.skeleton.get_meta("coat_nodes"):item.visible=season==2
 var direction=direction_at(w.s)*w.dir if w.role=="walk" else -normal(w.s)*w.side
 if w.role=="cross":direction=normal(w.s)*w.dir
 person.rotation.y=atan2(direction.x,direction.z)
 person.reset_physics_interpolation()

func scan(camera,settings):
 var eye=camera.global_position
 var season=int(settings.season)
 for w in walkers:
  var distance=w.position.distance_squared_to(eye)
  var enabled=settings.people>0 and settings.people_pct>0
  if w.actor and (not enabled or distance>128.*128. or w.actor.season!=season):
   w.actor.queue_free()
   w.actor=null
  if not w.actor and enabled and distance<(96.*96. if hub else 29.*29.):
   if w.role=="walk" and settings.people_pct<35 and w.id%3==0:continue
   spawn(w,season)

func incoming(w):
 for lane in lanes:
  for v in lane.vehicles:
   if not v.node.visible:continue
   var q=v.node.to_local(station.sample_baked(w.s)+Vector3.UP*w.position.y)
   if q.z> -3. and q.z<maxf(10.,v.speed*3.2+3.) and absf(q.x)<4.:return true
 if hub and hub.ride.mode==1 and absf(hub.ride.speed)>.15:
  var car=hub.ride.body
  var q=car.to_local(floor_at(station.sample_baked(w.s)))
  if -q.z*signf(hub.ride.speed)>0. and absf(q.x)<4.:
   return absf(q.z)<maxf(10.,absf(hub.ride.speed)*3.2+3.)
 return false

func walk(w,dt,eye,cold):
 var actor=w.actor
 if not actor:return
 var moving=false
 w.pause=maxf(0.,w.pause-dt)
 if w.role!="wait" and w.pause==0.:
  if w.role=="cross" and (w.progress==w.low or w.progress==w.high) and incoming(w):
   w.pause=.4
  else:
   var previous=w.drift
   w.drift=move_toward(w.drift,.32*w.dir,dt*.47)
   var advance=clampf(w.progress+w.dir*w.speed*dt,w.low,w.high)
   var p=target(w,advance)
   p=w.position.move_toward(p,dt*(w.speed+.47))
   p=floor_at(p)
   var step=p-w.position
   var origin=w.position+Vector3.UP*.81
   var query=PhysicsRayQueryParameters3D.create(origin,origin+step.normalized()*.58,7,[actor.blocker.get_rid()])
   var obstruction=d.get_world_3d().direct_space_state.intersect_ray(query)
   if obstruction or absf(step.y)>.21:
    w.drift=previous
    w.pause=.66
    if w.role=="walk":w.dir=-w.dir
   else:
    moving=true
    actor.rotation.y=lerp_angle(actor.rotation.y,atan2(step.x,step.z),minf(1.,dt*5.2))
    w.position=p
    actor.global_position=p
    w.progress=advance
    if advance==w.low or advance==w.high:
     w.dir=-w.dir
     w.pause=1.1
     if w.role=="cross":
      crossed+=1
      w.pause=14.+w.id%11
 actor.speed=w.speed if moving else 0.
 actor.actual_speed=actor.speed
 actor.animate(dt,eye.distance_squared_to(w.position)>29.*29.,cold)

func drive(dt,camera,amount,night):
 for item in held:
  if item[0].cruise==0.:item[0].cruise=item[1]
 held.clear()
 for lane in lanes:
  if amount>0 and lane.vehicles.is_empty():
   if hub and hub.ride.traffic_priority._entry_occupied(lane,hub.ride):continue
   for k in amount:
    var s=lane.path.get_baked_length()*(k+.41)/amount
    var p=lane.path.sample_baked(s)
    if camera.global_position.distance_squared_to(p)<10.*10.:continue
    if not hub:continue
    if hub and hub.ride.cars.any(func(car):return car.global_position.distance_squared_to(p)<29.):continue
    lane.acquire(s)
  for v in lane.vehicles:
   if not v.node.visible:continue
   for w in walkers:
    if w.role!="cross" or not w.actor or w.progress==w.low or w.progress==w.high:continue
    var q=v.node.to_local(w.position)
    if q.z<0. or q.z>maxf(16.,v.speed*v.speed/5.8+7.) or absf(q.x)>w.high+4.:continue
    # Stay behind the transverse marking even while the pedestrian is
    # approaching from the far pavement, or pausing in the crossing.
    var stop_line=(3.90 if w.high>6. else 2.73)+preload("res://v660/models.gd").dimensions(v.index).z*.5
    var cap=sqrt(maxf(0.,(q.z-stop_line)*5.8))
    if v.speed>cap:
     v.speed=cap
     v.braking=true
     brakes+=1
    if cap<.08 and v.cruise>0.:
     held.append([v,v.cruise])
     v.cruise=0.
  lane.advance(dt,amount,night,camera)
  for v in lane.vehicles:
   if v.skeleton.has_meta("detailed"):continue
   v.skeleton.set_meta("detailed",true)
   street.contact(v.node,v.skeleton,true)
   street.trim_car(v.skeleton)

func simulate(dt,camera,settings,night):
 next_scan-=dt
 if next_scan<=0.:
  next_scan=.37
  scan(camera,settings)
 var amount=0 if settings.traffic==0 or settings.traffic_pct==0 else clampi(roundi(settings.traffic_pct*.16),2,11)
 for w in walkers:walk(w,dt,camera.global_position,settings.season==2)
 drive(dt,camera,amount if hub else 1,night)

func _physics_process(dt):
 var camera=get_viewport().get_camera_3d()
 if not camera:return
 var p=camera.global_position
 if p.x> -118. or p.z>165. or p.z< -355.:
  if near:
   for lane in lanes:
    lane.hide()
    for v in lane.vehicles:v.blocker.collision_layer=0
   for w in walkers:
    if w.actor:
     w.actor.queue_free()
     w.actor=null
   near=false
  return
 if not near:
  for lane in lanes:
   lane.show()
   for v in lane.vehicles:
    if v.node.visible:v.blocker.collision_layer=2
  near=true
  next_scan=0.
 simulate(dt,camera,hub.a.city.settings.values,hub.a.dark)
