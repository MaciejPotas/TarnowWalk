extends RefCounted

# CityLife advances its own vehicles along +Z and uses a separate solver
# for its walkers. Also account for the occupied volume of the playable
# cars, including the last car left at the kerb, and a mounted skateboard.
const Models=preload("res://v660/models.gd")
const Traffic=preload("res://v660/traffic660.gd")
const Bus=preload("res://v660/city_bus.gd")
var controllers:Array=[]
var service={}

func assign_service(manager,m):
	# A service replaces one scheduled vehicle, never adds another actor.
	# Choose at entry only (or before first display), with a clear footprint.
	var line=controllers.find(manager)
	if line<0 or line>3:return
	if not service.has(manager):service[manager]={"next":0,"bus":null,"first":true}
	var state=service[manager]
	var running=is_instance_valid(state.bus)
	for car in manager.vehicles:
		if not is_instance_valid(car.node) or car.node.has_meta("assigned") or not car.node.is_visible_in_tree():continue
		car.node.set_meta("assigned",true)
		if state.next>0:
			state.next-=1
			continue
		if running or (not state.first and car.s>12.):continue
		var safe=true
		var frame=car.node.global_transform.affine_inverse()
		for other in manager.vehicles:
			if car.node!=other.node and absf(car.s-other.s)<8.:safe=false
		for other in m.cars+[m.player,m.board]:
			if not other.visible:continue
			var d=frame*other.global_position
			if absf(d.y)<2. and absf(d.z)<6.6 and absf(d.x)<2.37:safe=false
		for person in m.environment.city.people.actors:
			if not is_instance_valid(person) or not person.is_visible_in_tree():continue
			var d=frame*person.global_position
			if absf(d.y)<2. and absf(d.z)<4.4 and absf(d.x)<1.55:safe=false
		if not safe:continue
		var shape=car.blocker.get_child(0)
		if not shape is CollisionShape3D or not shape.shape is BoxShape3D:continue
		shape.shape=shape.shape.duplicate()
		shape.shape.size=Bus.SIZE
		shape.position.y=Bus.SIZE.y*.5+.04
		var bus=Bus.new()
		bus.name="CityBus"
		car.node.add_child(bus)
		bus.mount(["1   CENTRUM","2   DWORZEC","2   DWORZEC","2   CENTRUM"][line])
		bus.previous=car.s
		car.skeleton.hide()
		for lamp in car.front+car.rear:lamp.layers=0
		car.beam.position.z=3.72
		state.bus=bus
		state.next=1 if line==0 else 0
		state.first=false
		if m._car_ao:
			var shade=Decal.new()
			shade.texture_albedo=m._car_ao
			shade.size=Vector3(3.35,.49,9.015)
			shade.normal_fade=.68
			shade.distance_fade_enabled=true
			shade.distance_fade_begin=42.
			shade.distance_fade_length=18.
			bus.add_child(shade)
		break

func transit_limit(manager,car,bus,m):
	var dt=m.get_physics_process_delta_time()
	if bus:
		var shadow=car.node.get_node_or_null("TW_Contact")
		if shadow:shadow.scale=Vector3(3.12,1.,9.26)
		bus.animate(car,dt)
	var limit=INF
	for other in manager.vehicles:
		if other.s<=car.s or not is_instance_valid(other.node):continue
		var lead=other.node.get_node_or_null("CityBus")
		if not bus and not lead:continue
		var gap=other.s-car.s-1.42
		gap-=3.68 if bus else Traffic.LENGTHS[car.index]*.5
		gap-=3.68 if lead else Traffic.LENGTHS[other.index]*.5
		limit=minf(limit,sqrt(maxf(0.,gap*5.2)))
	if not bus:return limit
	for person in m.environment.city.people.actors:
		if not is_instance_valid(person) or not person.is_visible_in_tree():continue
		var q=car.node.to_local(person.global_position)
		if absf(q.y)<2. and q.z>0. and absf(q.x)<1.53:
			limit=minf(limit,sqrt(maxf(0.,q.z-4.58)*5.2))
	var stop=Bus.STOP_AT if not manager.local_lane else manager.path.get_baked_length()*.54
	var left=stop-car.s
	if not bus.passed:
		if left<-.5:bus.passed=true
		elif left<.08:
			bus.stop_time=4.2
			bus.passed=true
		elif left<15.:limit=minf(limit,sqrt(3.45*left))
	if bus.stop_time>0.:
		bus.stop_time=maxf(0.,bus.stop_time-dt)
		limit=0.
	bus.braking=limit<car.speed
	return limit
var holds:Dictionary={}
var interventions:=0
var stops:=0
var delayed_entries:=0
var scheduler
var deferred_lanes:Array=[]

func connect_city(city):
	scheduler=city.traffic
	for node in city.get_children():
		var script=node.get_script()
		if script!=null and script.resource_path=="res://citylife/traffic.gd":
			controllers.append(node)
	if not controllers.is_empty() and not controllers[0].local_lane:
		Bus.stop_sign(city,controllers[0].path)

func release():
	# Restore the original CityLife iteration order before re-evaluating
	# entry clearance or removing the mobility controller.
	for i in range(deferred_lanes.size()-1,-1,-1):
		var pending=deferred_lanes[i]
		var lane=pending[1]
		if is_instance_valid(scheduler) and is_instance_valid(lane) and not scheduler.lanes.has(lane):
			scheduler.lanes.insert(mini(pending[0],scheduler.lanes.size()),lane)
	deferred_lanes.clear()
	for key in holds:
		var record=holds[key]
		var car:Dictionary=record[0]
		if car.has("cruise") and car.cruise==0.:car.cruise=record[1]
	holds.clear()

func _limit(node:Node3D,width:float,length:float,other:CharacterBody3D,hx:float,hz:float,velocity:Vector3) -> float:
	var delta:=other.global_position-node.global_position
	if absf(delta.y)>2. or delta.length_squared()>35.*35.:return INF
	var ahead:=node.global_basis.z.normalized()
	var across:=node.global_basis.x.normalized()
	var distance:=delta.dot(ahead)
	if distance<0.:return INF
	var tangent:=other.global_basis.z
	var side:=other.global_basis.x
	var reach:=length+absf(tangent.dot(ahead))*hz+absf(side.dot(ahead))*hx
	var edge:=width+absf(tangent.dot(across))*hz+absf(side.dot(across))*hx
	var offset:=delta.dot(across)
	if absf(offset)>edge+.22:
		# Anticipate a turn across our path, but never block traffic on a
		# parallel street or alongside a parked car with clear separation.
		if velocity.length_squared()<.2 or absf(offset+velocity.dot(across)*.45)>edge+.10:return INF
	var gap:=distance-reach
	var closing:=maxf(0.,-velocity.dot(ahead))
	var room:=gap-1.08-closing*.66
	if room<.08:return 0.
	return sqrt(2.*3.45*room)

func _entry_occupied(manager,m) -> bool:
	# The local lane begins in public space. Do not introduce a new car
	# around a walker or a motorist who has just reached that point.
	# Already visible cars keep moving under the normal right of way.
	var path:Curve3D=manager.path
	if not path or path.get_baked_length()<1.:return false
	# The secondary controllers introduce the vehicle four metres into
	# their arc, rather than at the geometric beginning of the spline.
	var p:=path.sample_baked(4.)
	var ahead:Vector3=(path.sample_baked(5.)-p).normalized()
	var side:=Vector3(ahead.z,0.,-ahead.x)
	if m.mode!=1:
		var actor:CharacterBody3D=m.board if m.mode==2 else m.player
		var d:=actor.global_position-p
		if absf(d.y)<2. and absf(d.dot(side))<2.10 and absf(d.dot(ahead)-1.)<5.4:return true
	for car in m.cars:
		var delta:Vector3=car.global_position-p
		if absf(delta.y)>2. or delta.length_squared()>144.:continue
		var bounds:=Models.dimensions(car.get_meta("model"))
		var extents:Basis=car.global_basis
		var reach_x:=absf(extents.x.dot(side))*bounds.x*.5+absf(extents.z.dot(side))*bounds.z*.5
		var reach_z:=absf(extents.x.dot(ahead))*bounds.x*.5+absf(extents.z.dot(ahead))*bounds.z*.5
		if absf(delta.dot(side))<reach_x+1.54 and absf(delta.dot(ahead)-1.)<reach_z+4.4:return true
	return false

func tick(m):
	# Remove the previous tick's temporary cruising cap before reassessing.
	release()
	for manager in controllers:
		if not is_instance_valid(manager):continue
		assign_service(manager,m)
		if manager.local_lane and manager.vehicles.is_empty() and _entry_occupied(manager,m):
			# The local lane has no spawn cooldown when empty. Defer just
			# this empty feeder for one physics tick. Never detach an
			# occupied lane, alter the traffic setting or move an actor.
			var slot:int=scheduler.lanes.find(manager)
			if slot>=0:
				deferred_lanes.append([slot,manager])
				scheduler.lanes.remove_at(slot)
				delayed_entries+=1
		for car in manager.vehicles:
			var node:Node3D=car.node
			if not is_instance_valid(node) or not node.is_visible_in_tree() or not car.has("cruise"):continue
			var width:float=Traffic.WIDTHS[car.index]*.5
			var length:float=Traffic.LENGTHS[car.index]*.5
			var bus=node.get_node_or_null("CityBus")
			if bus:
				width=Bus.SIZE.x*.5
				length=Bus.SIZE.z*.5
			var cap:float=transit_limit(manager,car,bus,m)
			for c in m.cars:
				if c.global_position.distance_squared_to(node.global_position)>1225.:continue
				var size:=Models.dimensions(c.get_meta("model"))
				var velocity:Vector3=-c.global_basis.z*m.speed if c==m.body else Vector3.ZERO
				cap=minf(cap,_limit(node,width,length,c,size.x*.5,size.z*.5,velocity))
			if m.mode==2:
				cap=minf(cap,_limit(node,width,length,m.board,.265,.406,-m.board.global_basis.z*m.speed))
			elif m.mode==0:
				# Reserve the walker's actual capsule at a crossing, including
				# a short lateral forecast while stepping off the kerb.
				var walker:CharacterBody3D=m.player
				cap=minf(cap,_limit(node,width,length,walker,.31,.31,walker.velocity))
			if car.speed>cap:
				car.speed=cap
				car.braking=true
				interventions+=1
			if cap==0.:
				holds[node.get_instance_id()]=[car,car.cruise]
				car.cruise=0.
				stops+=1
