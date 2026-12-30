extends Node
var a
var tree
var ext
var m
var root
var out
var report
var player
var fails := 0
var local_side := 0.

func run(env):
	a=env
	process_mode=PROCESS_MODE_ALWAYS
	tree=get_tree()
	for i in 12:await tree.process_frame
	root=a.city.get_parent()
	player=a.walker
	out=OS.get_executable_path().get_base_dir()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--results="): out=out.path_join(arg.trim_prefix("--results="))
	report=FileAccess.open(out.path_join("routes.jsonl"),FileAccess.WRITE)
	var tasks=JSON.parse_string(FileAccess.get_file_as_string("res://v660/pilot.json"))
	if tasks[0][0]=="MENU":
		await _menu(tasks)
	else:
		ext=load("res://v660/district.gd").new()
		root.add_child(ext)
		ext.setup(a)
		for i in 6:await tree.physics_frame
		root.get_node("Interface").choose_start(false)
		for i in 6:await tree.physics_frame
		for row in tasks:
			if row[0]=="PARK":await _parking()
			else:await _route(row)
	report.close()
	tree.quit(int(fails>0))

func _menu(tasks):
	var hub=preload("res://v660/start.gd").new()
	root.add_child(hub)
	await hub.run(a)
	for i in 9:await tree.process_frame
	for row in tasks:
		var id:int=row[3]
		var mode:int={"walk":0,"car":1,"board":2}[row[2]]
		var problem:=""
		if not hub.ui.start_menu_open or not hub.ui.overlay.visible:
			hub.ui.start_menu_open=true
			hub.ui.overlay.show()
			tree.paused=true
			hub.menu()
			for i in 2:await tree.process_frame
		hub.places.select(id)
		hub.buttons[mode].pressed.emit()
		var launch:Button
		for widget in hub.ui.panel.get_children():
			if widget is Button and not widget is OptionButton:launch=widget
		if not launch or not launch.is_visible_in_tree() or launch.disabled:problem="NO_BUTTON"
		else:launch.pressed.emit()
		for i in 25:await tree.physics_frame
		var rider=hub.ride
		var snap=rider.telemetry()
		var pos:Vector3=player.global_position
		var entry=hub.PLACES[id]
		var mismatch=0.
		if mode!=1 and id>=2:mismatch=Vector2(pos.x,pos.z).distance_to(Vector2(entry[1],entry[3]))
		if problem=="":
			if tree.paused or hub.busy or hub.ui.overlay.visible:problem="MENU"
			elif rider.mode!=mode or not rider.active:problem="MODE"
			elif not snap.grounded:problem="GROUND"
			elif mismatch>1.5:problem="POSITION"
			elif not pos.is_finite() or pos.y< -26.:problem="OUT_OF_WORLD"
			elif mode and get_viewport().get_camera_3d()!=rider.camera:problem="CAMERA"
			elif mode==0 and get_viewport().get_camera_3d()==rider.camera:problem="CAMERA"
			elif rider.recoveries:problem="RECOVERY"
			elif a.city.settings.values.quality!=2:problem="QUALITY"
		if problem!="":fails+=1
		var rec={"id":"MENU%02d"%id,"street":row[1],"mode":row[2],"status":"PASS" if problem=="" else "FAIL","issue":problem,
			"actor":snap,"furthest_m":mismatch,"length_m":1.5,"quality":a.city.settings.values.quality}
		report.store_line(JSON.stringify(rec))
		report.flush()
		print("MENU ",rec)

func _parking():
	var fleet=preload("res://v660/start.gd").PARK.duplicate(true)
	var problems:=[]
	for place in fleet:
		var y=a.city.floor_at(Vector3(place[0],place[1],place[2]),place[1],6.)
		if is_finite(y):place[1]=y
	m=load("res://v660/mobility.gd").new()
	root.add_child(m)
	m.setup(a,fleet)
	m.start(0)
	for i in 6:await tree.physics_frame
	var f=FileAccess.open(out.path_join("parking.jsonl"),FileAccess.WRITE)
	for index in fleet.size():
		var car=m.cars[index]
		var origin:Vector3=car.global_position
		var yaw:float=car.rotation.y
		var dims:Vector3=preload("res://v660/models.gd").dimensions(int(car.get_meta("model")))
		var doors:=[]
		for side in [-1,1]:
			var q:Vector3=car.to_global(Vector3(side*(dims.x*.5+.7),0.,-.25))
			var h=m._floor(q,car,.48,.58)
			if not h.is_empty() and m._standing_space(h.position):
				doors.append(h.position)
		var edges=[]
		for axle in [-1.9,0.,1.9]:
			var profile=[]
			for j in range(-120,121):
				var h=m._floor(origin+car.global_basis.z*axle+car.global_basis.x*(float(j)*.1),car,.7,.7)
				var col:String="" if h.is_empty() else str(h.collider.name)
				if profile.is_empty() or profile[-1][1]!=col:profile.append([float(j)*.1,col])
			edges.append(profile)
		var contacts=m._wheels(car)
		var tag=""
		if not contacts.hit.is_empty():tag=str(contacts.hit.collider.get_path())
		var clear=0.
		var old=m.body
		m.body=car
		var t:Transform3D=car.global_transform
		while clear<25. and m._pose_clear(t):
			clear+=.3
			t.origin=origin-t.basis.z*clear
			var h=m._floor(t.origin,car,.7,.7)
			if h.is_empty():break
			t.origin.y=h.position.y
		m.body=old
		var issue=""
		if doors.is_empty():issue="NO_DOOR"
		elif clear<3.:issue="OBSTACLE"
		elif contacts.n!=4:issue="NO_SUPPORT"
		var summary={"index":index,"position":str(origin),"yaw":yaw,"edges":edges,"doors":doors.size(),"clearance":clear,"wheels":contacts.n,"ground":tag,"issue":issue}
		if issue!="":problems.append(str(index," ",issue))
		print("PARK ",summary)
		f.store_line(JSON.stringify(summary))
		f.flush()
	f.close()
	if not problems.is_empty():fails+=1
	report.store_line(JSON.stringify({"id":"PARK","mode":"car","status":"PASS" if problems.is_empty() else "FAIL","issue":str(problems),"furthest_m":0.,"length_m":0.,"trace":"parking.jsonl"}))

func _release():
	for action in ["forward","backward","left","right","jump","sprint"]:
		Input.action_release(action)

# Choose a clear track near the mapped street axis. Sample collision
# volumes only. Position changes remain the responsibility of the driver.
func _city_traffic(actor:CharacterBody3D,radius:=16.,vehicles_only:=false) -> bool:
	var q:=PhysicsShapeQueryParameters3D.new()
	var shape:=SphereShape3D.new()
	shape.radius=radius
	q.shape=shape
	q.transform=actor.global_transform
	q.collision_mask=2
	var hits=actor.get_world_3d().direct_space_state.intersect_shape(q,32 if vehicles_only else 1)
	if not vehicles_only:return not hits.is_empty()
	for hit in hits:
		for part in hit.collider.get_children():
			if part is CollisionShape3D and part.shape is BoxShape3D:return true
	return false

func _oncoming(actor:CharacterBody3D,axis:Vector2,joining:=false,range_m:=32.,endpoint:=Vector2.INF) -> bool:
	var q:=PhysicsShapeQueryParameters3D.new()
	var shape:=SphereShape3D.new()
	shape.radius=range_m
	q.shape=shape
	q.transform=actor.global_transform
	q.collision_mask=2
	for hit in actor.get_world_3d().direct_space_state.intersect_shape(q,36):
		var other:Node3D=hit.collider
		var displacement:=other.global_position-actor.global_position
		var distance:=Vector2(displacement.x,displacement.z)
		if axis.dot(distance)<-3. or absf(distance.cross(axis))>7. or absf(displacement.y)>1.65:continue
		# Compare the intended route with the incoming traffic, even
		# when stationary with the player camera turned to one side.
		# A vehicle on an oblique crossing can reach the same endpoint
		# without being aligned head-on with the driving direction.
		if Vector3(axis.x,0.,axis.y).dot(other.global_basis.z)>(-.11 if joining else -.50):continue
		if endpoint.is_finite():
			# A queue farther down a cross street should only block the
			# last turn if its approach actually intersects the exit.
			var tail:=Vector2(other.global_position.x,other.global_position.z)-endpoint
			var approach:=Vector2(other.global_basis.z.x,other.global_basis.z.z).normalized()
			if axis.dot(tail)>1.6 and tail.length()>3.7 and (approach.dot(tail)>0. or absf(approach.cross(tail))>2.65):
				continue
		if range_m<32. and "--trace-crossers" in OS.get_cmdline_user_args():print("RELEASE_LOOK ",actor.global_position," relative ",distance," station ",axis.dot(distance)," track ",distance.cross(axis)," approach ",other.name)
		for part in other.get_children():
			if part is CollisionShape3D and part.shape is BoxShape3D:return true
	return false

func _cross_traffic(actor:CharacterBody3D,axis:Vector2,endpoint:Vector2) -> bool:
	# A junction can be crossed almost at a right angle, so the usual
	# head-on test misses side traffic. Give way before leaving the
	# shoulder, and release the brake as soon as the rear clears.
	for manager in m.traffic_priority.controllers:
		for car in manager.vehicles:
			var node:Node3D=car.node
			if not is_instance_valid(node) or not node.is_visible_in_tree() or absf(node.global_position.y-actor.global_position.y)>1.65:continue
			var delta:=endpoint-Vector2(node.global_position.x,node.global_position.z)
			if delta.length_squared()>21.*21.:continue
			var heading:=Vector2(node.global_basis.z.x,node.global_basis.z.z).normalized()
			if absf(heading.dot(axis))>.68 or absf(heading.cross(delta))>2.42:continue
			var distance:=heading.dot(delta)
			if distance> -3.1 and distance<3.1+minf(16.,maxf(0.,car.speed)*2.6):return true
	return false

func _shared_merge(actor:CharacterBody3D,axis:Vector2,endpoint:Vector2) -> bool:
	# Two signed shared streets can join at an acute angle. A car
	# approaching on a feeder turns through the junction, so looking
	# only along its present heading underestimates the conflict zone.
	var end3:=Vector3(endpoint.x,actor.global_position.y,endpoint.y)
	for manager in m.traffic_priority.controllers:
		var track:Curve3D=manager.path
		if not track or manager.vehicles.is_empty():continue
		var station:=track.get_closest_offset(end3)
		var crossing:=track.sample_baked(station)
		if absf(crossing.y-end3.y)>1.65 or Vector2(crossing.x,crossing.z).distance_to(endpoint)>1.62:continue
		var v:=track.sample_baked(station+.94)-track.sample_baked(station-.94)
		# Stay out of the junction while an oncoming or crossing vehicle
		# occupies it. A vehicle following us is already yielding.
		# A street following this same lane in reverse requires a side
		# pass, not a stop on the opposing centreline.
		var alignment:=axis.dot(Vector2(v.x,v.z).normalized())
		if alignment>.65 or alignment<-.83:continue
		for car in manager.vehicles:
			var node:Node3D=car.node
			if not is_instance_valid(node) or not node.is_visible_in_tree() or node.global_position.distance_squared_to(end3)>24.*24.:continue
			var distance:=station-track.get_closest_offset(node.global_position)
			if distance> -3.4 and distance<3.4+minf(19.,maxf(0.,car.speed)*2.87):return true
	return false

func _nearby_people(actor:CharacterBody3D,aim:Vector2,row:Array,tick:int):
	for person in a.city.people.actors:
		if not is_instance_valid(person) or not person.is_visible_in_tree() or person.seat_mix>.1:continue
		var point:Vector3=person.global_position
		if point.distance_squared_to(actor.global_position)>16.:continue
		var line:=point+Vector3.UP*.89
		var exits:=[]
		for s in [-1.,1.]:
			var hit=m._ray(line,line+actor.global_basis.x*float(s)*2.5,m.board,1)
			exits.append(2.5 if hit.is_empty() else line.distance_to(hit.position))
		print("CROWD ",row[0]," ",row[2]," ",tick," at ",actor.global_position," toward ",aim," npc ",person.name," ",point," goal ",person.escape_goal," remaining ",person.escape_time," free ",exits)

func _rider_obstructed(actor:CharacterBody3D) -> bool:
	# Leave the pedestrian a moment to move away after noticing the
	# rider. Turning on the rear truck too early blocks their sidestep.
	var stopping:float=.50+maxf(0.,m.speed)*.12+m.speed*m.speed/6.
	for person in a.city.people.actors:
		if not is_instance_valid(person) or not person.is_visible_in_tree() or person.seat_mix>.1:continue
		var delta:Vector3=actor.to_local(person.global_position)
		if absf(delta.y)>.75 or absf(delta.x)>.36+person.radius:continue
		if delta.z<-.1 and -delta.z<stopping+person.radius:return true
	return false

func _parked_ahead(actor:CharacterBody3D) -> bool:
	for parked in m.cars:
		if parked==actor:continue
		var d:=actor.to_local(parked.global_position)
		if d.z<0. and d.z>-12.5 and absf(d.y)<1.65 and absf(d.x)<2.35:return true
	return false

func _parked_on_lane(path:Curve2D,offset:float,lane:float,actor:CharacterBody3D) -> bool:
	# A parked car just outside the original straight-ahead probe can
	# still be centred on a proposed lane change. Look beyond the near
	# corner before starting to turn, while there is room to stay clear.
	for parked in m.cars:
		if parked==actor or absf(parked.global_position.y-actor.global_position.y)>1.65:continue
		if parked.global_position.distance_squared_to(actor.global_position)>16.*16.:continue
		var point:=Vector2(parked.global_position.x,parked.global_position.z)
		var station:=path.get_closest_offset(point)
		if station<offset-2. or station>offset+15.:continue
		var tangent:Vector2=(path.sample_baked(station+.2)-path.sample_baked(station-.2)).normalized()
		var across:Vector2=Vector2(-tangent.y,tangent.x)
		var side:=across.dot(point-path.sample_baked(station))
		if absf(side-lane)<1.86 and absf(side)>1.85:return true
	return false

# Sample neighbouring walkers over the last four physics steps. A straight
# cast alone misses people entering the swept side of the car on a bend.
var _nearby:={}
var _approach_frame:=-20
var _hold_for_crosser:=false

func _side_approach(actor:CharacterBody3D,speed:float) -> bool:
	var frame:=int(Engine.get_physics_frames())
	if "--trace-crossers" in OS.get_cmdline_user_args():
		for person in a.city.people.get_children():
			if not is_instance_valid(person) or not person is Node3D:continue
			for volume in person.get_children():
				if volume is StaticBody3D:
					var centre:=actor.to_local(volume.global_position)
					var server:Transform3D=PhysicsServer3D.body_get_state(volume.get_rid(),PhysicsServer3D.BODY_STATE_TRANSFORM)
					if centre.length_squared()>64. and server.origin.distance_squared_to(actor.global_position)>64.:continue
					print("SIDE_NPC ",frame," player ",actor.global_position," person ",person.name," rel ",centre," position ",person.global_position," vp ",volume.global_position," server ",server.origin," layer ",volume.collision_layer," tracked ",a.city.people.actors.has(person)," visible ",person.is_visible_in_tree())
	if frame-_approach_frame<4:return _hold_for_crosser
	var elapsed:=float(frame-_approach_frame)/float(Engine.physics_ticks_per_second)
	_approach_frame=frame
	var before:=_nearby
	_nearby={}
	var hazard:=false
	var hull:Vector3=preload("res://v660/models.gd").dimensions(m.car_model)*.5
	var curve:float=tan(m.steering)/preload("res://v660/models.gd").wheelbase(m.car_model)
	var seconds:float=clampf(.20+absf(speed)/5.4,.36,1.16)
	for person in a.city.people.actors:
		if not is_instance_valid(person):continue
		var point:Vector3=person.global_position
		var rel:=actor.to_local(point)
		if absf(rel.x)<6. and absf(rel.z)<10. and absf(rel.y)<2. and "--trace-crossers" in OS.get_cmdline_user_args():
			print("ENCOUNTER ",frame," player ",actor.global_position," person ",person.name," rel ",rel," position ",point," goal ",person.escape_goal," remaining ",person.escape_time," seat ",person.seat_mix," visible ",person.is_visible_in_tree())
		if not person.is_visible_in_tree() or person.seat_mix>.1:continue
		if absf(rel.x)>4.4 or absf(rel.y)>1.38 or rel.z>hull.z+.3 or rel.z< -11.:continue
		var key:int=person.get_instance_id()
		_nearby[key]=point
		if not before.has(key) or elapsed>.14:continue
		var motion:Vector3=actor.global_basis.inverse()*((point-before[key])/elapsed)
		if motion.length_squared()>12.25:continue
		for fraction in [.18,.43,.70,1.0]:
			var dt:=float(fraction)*seconds
			var distance:=maxf(0.,speed)*dt
			var angle:=curve*distance
			var shift:=Vector3(-.5*angle*distance,0.,-distance)
			var predicted:Vector3=(rel+motion*dt-shift).rotated(Vector3.UP,-angle)
			if absf(predicted.x)>hull.x+float(person.radius)+.115 or absf(predicted.z)>hull.z+float(person.radius)+.12:continue
			if absf(predicted.x)>=absf(rel.x)-.04 and rel.z> -hull.z-.10:continue
			if speed<.68 and absf(predicted.x)>=absf(rel.x)-.025:continue
			hazard=true
			if not _hold_for_crosser:print("SIDE_APPROACH ",frame," player ",actor.global_position," person ",person.name," rel ",rel," local_mps ",motion," after ",dt," projected ",predicted)
			break
	_hold_for_crosser=hazard
	return hazard

func _turn_clearance(actor:CharacterBody3D,velocity:float) -> bool:
	# The body swings across the tangent when steering off the shoulder.
	# Sample the centre and yaw of the moving front over the stopping
	# arc, also leaving room for the interval between steering updates.
	if velocity<1.6 or absf(m.steering)<.065:return true
	var query:=PhysicsShapeQueryParameters3D.new()
	var hull:=actor.get_child(1) as CollisionShape3D
	query.shape=hull.shape
	query.collision_mask=2
	var space:=actor.get_world_3d().direct_space_state
	var wheelbase:float=preload("res://v660/models.gd").wheelbase(m.car_model)
	var curvature:float=tan(m.steering)/wheelbase
	var distance:float=.36+.14*velocity+velocity*velocity/9.7
	query.margin=.084
	for fraction in [.23,.48,.74,1.]:
		var alpha:float=curvature*distance*fraction
		var shift:=Vector3((cos(alpha)-1.)/curvature,0.,-sin(alpha)/curvature)
		query.transform=actor.global_transform*Transform3D(Basis(Vector3.UP,alpha),shift)*hull.transform
		if not space.intersect_shape(query,1).is_empty():return false
	return true

func _brake_distance(actor:CharacterBody3D,velocity:float) -> bool:
	# A stopped driver still needs clear space before accelerating.
	# Avoid repeated creeping into the same pedestrian at low speed.
	var q:=PhysicsShapeQueryParameters3D.new()
	var hull=actor.get_child(1)
	q.shape=hull.shape
	q.transform=hull.global_transform
	q.collision_mask=2
	q.motion=-actor.global_basis.z*(1.15+velocity*velocity/5.4)
	var fractions:=actor.get_world_3d().direct_space_state.cast_motion(q)
	return fractions[0]<.999

func _back_off_clear(actor:CharacterBody3D,amount:float) -> bool:
	# The road behind the passing bay must be clear of both CityLife
	# actors and fixed props. Repeat this sweep during the maneuver.
	var q:=PhysicsShapeQueryParameters3D.new()
	q.shape=actor.get_child(1).shape
	q.transform=actor.get_child(1).global_transform
	q.collision_mask=7
	q.exclude=[actor.get_rid(),player.get_rid()]
	q.motion=actor.global_basis.z*(amount+.32)
	return actor.get_world_3d().direct_space_state.cast_motion(q)[0]>.999

func _local_clear_lane(path:Curve2D,level:float) -> float:
	# Ask the actual auxiliary carriageways which side is occupied. These
	# single-direction lanes can run on either side of the mapped centre.
	# During the reverse stress test "right" may be the busy lane.
	var count:=0
	var sum:=0.
	var length:=path.get_baked_length()
	if length<18.:return 0.
	for i in 9:
		var s:float=(float(i)+.5)*length/9.
		var p:=path.sample_baked(s)
		var heading:Vector2=(path.sample_baked(s+.5)-p).normalized()
		for controller in m.traffic_priority.controllers:
			if not controller.local_lane:continue
			var track:Curve3D=controller.path
			if not track:continue
			var station:=track.get_closest_offset(Vector3(p.x,level,p.y))
			if station<.1 or station>track.get_baked_length()-.1:continue
			var near:=track.sample_baked(station)
			if absf(near.y-level)>5.:continue
			var dv:=Vector2(near.x,near.z)-p
			if dv.length()>2.7:continue
			var tan:=track.sample_baked(station+.08)-track.sample_baked(station-.08)
			if absf(heading.dot(Vector2(tan.x,tan.z).normalized()))<.91:continue
			count+=1
			sum+=heading.cross(dv)
			break
	if count<6 or absf(sum)<float(count)*.56:return 0.
	return -signf(sum)

# A row of thin bollards can fit entirely between two station checks.
# Consider the continuous strip under the rail of posts when scoring
# parallel pedestrian lanes. Crossings remain open at right angles.
func _rail(path:Curve2D, offset:float) -> Vector2:
	const Posts=preload("res://v660/motion_bollards.gd")
	var p:=path.sample_baked(offset)
	if absf(p.x)>48. or absf(p.y)>32.:return Vector2.ZERO
	var axis:Vector2=(path.sample_baked(offset+1.)-p).normalized()
	var b:=Vector2(Posts.EDGE_B.x,Posts.EDGE_B.z)
	var first:=Vector2(Posts.EDGE_A.x,Posts.EDGE_A.z)
	var last:=Vector2(Posts.EDGE_C.x,Posts.EDGE_C.z)
	var direction:=(b-first).normalized() if p.x<b.x else (last-b).normalized()
	var inward:=Vector2(-direction.y,direction.x)
	var alignment:=axis.dot(direction)
	if absf(alignment)<.962:return Vector2.ZERO
	var end:=Vector2(Posts.BIN_TO.x,Posts.BIN_TO.z)
	var along:=minf(7.5,path.get_baked_length()-offset)
	if minf(p.x,p.x+axis.x*along)>end.x+2.01 or maxf(p.x,p.x+axis.x*along)<first.x-1.6:return Vector2.ZERO
	var lateral:=(b-p).dot(inward)+.31
	if absf(lateral)>1.36:return Vector2.ZERO
	var side:=signf(alignment)
	# If the bin stands beside a frontage, pass on the kerb side
	# until there is room to return to the inner paving.
	var outer:=p.distance_to(end)<9.2 or (p+axis*along).distance_to(end)<6.8
	return Vector2(side*lateral,side*(-1.7 if outer else .9))

func _corridor(path:Curve2D, offset:float, current:float, road:bool,arrival:=false) -> float:
	var best:float=-INF
	var result:=0.
	var narrow:bool=m.mode!=1
	var ref=player if m.mode==0 else m.body
	var exclude=m.board if narrow else m.body
	# Keep right where traffic is active, unless the measured clearance
	# of another lane is better. Leave the starting point unchanged.
	var prefer:=0.
	if road and narrow and _city_traffic(ref):
		prefer=2.65 if _city_traffic(ref,25.,true) else 1.7
	# A heavy vehicle on an offset traffic spline can occupy the
	# centre of the adjacent lane. Leave room for both mirrors.
	# At the final junction, leave another ten metres to reach the
	# shoulder and straighten the car before an oncoming queue arrives.
	if not narrow and _city_traffic(ref,42. if path.get_baked_length()-offset<24. else 32.,true):prefer=2.78
	# Avoid a sudden lane change across a junction if an oncoming car
	# has only just come into sight beyond it. Keep the centre line
	# when the remaining approach is shorter than one full lane change
	# and the furthest reachable stopping conflict is still clear.
	if not narrow and prefer>2.65 and absf(current)<.7 and path.get_baked_length()-offset<7.8 and not _city_traffic(ref,25.,true):
		prefer=0.
	if local_side!=0.:
		prefer=local_side*(2.45 if not narrow else 2.16)
	if not narrow and absf(current)>1.7 and _parked_ahead(ref):prefer=0.
	if not narrow and absf(prefer)>1.7 and _parked_on_lane(path,offset,prefer,ref):prefer=0.
	var rail:=_rail(path,offset) if narrow and not road else Vector2.ZERO
	if rail.y!=0.:
		prefer=rail.y
		# Once alongside a line of bollards stay on the same side.
		# A brief obstruction in the preferred lane is not an invitation
		# to slalom between closely spaced cast-iron posts.
		if absf(current)>=.85 and current*rail.x>0. and absf(rail.x-current)>.38:prefer=signf(current)*1.7
	var clearance:=PhysicsShapeQueryParameters3D.new()
	if not narrow:
		var shell:=BoxShape3D.new()
		shell.size=ref.get_child(1).shape.size+Vector3(.58,0.,.26)
		clearance.shape=shell
		clearance.collision_mask=7
		clearance.exclude=[player.get_rid(),ref.get_rid()]
	for lane in [0.,-.9,.9,-1.25,1.25,-1.7,1.7,-2.16,2.16,2.45,2.78,-2.45]:
		if lane==-2.45 and (prefer>=0. or narrow):continue
		if narrow and lane>2.2 and (prefer<2.5 or lane>2.5 or m.mode==2):continue
		# A short shift can clip a parked car even when the requested
		# shoulder has been ruled out. On the centre line, reject those
		# intermediate targets before scoring progress toward a moving gap.
		if not narrow and prefer==0. and absf(current)<.7 and lane!=0.:
			if _parked_on_lane(path,offset,lane,ref):continue
		var reward:float=-absf(lane-prefer)*(.89 if prefer!=0. else .4)-absf(lane-current)*.25
		if rail.y!=0. and absf(rail.x-float(lane))<.64:reward-=12.
		# Do not dive into the oncoming lane to pass a moving vehicle.
		# Wait for right-of-way while braking on the normal driver input.
		if not narrow and prefer*lane<0.:reward-=4.
		if narrow and not road and absf(current)>=.85 and absf(current-float(lane))>.37 and path.get_baked_length()-offset>2.65:
			# The centre can look clear beyond a bin even while the rider
			# or walker would cut straight across its near corner. Check
			# the diagonal before leaving the chosen passing side.
			var ahead:Vector2=path.sample_baked(offset+(1.1 if m.mode==0 else 2.2))
			var axis:Vector2=(ahead-path.sample_baked(offset)).normalized()
			var point:=ahead+Vector2(-axis.y,axis.x)*float(lane)
			var diagonal:Vector3=Vector3(point.x,ref.global_position.y,point.y)-ref.global_position
			if ref.test_move(ref.global_transform.translated(Vector3.UP*.175),diagonal,null,.006):reward-=5.
		if not narrow and absf(float(lane)-current)>.28:
			# Check the actual diagonal across lanes as well as each
			# individual future pose. A clear adjacent lane may have a
			# bollard between it and the driver's present position.
			var ahead:Vector2=path.sample_baked(minf(offset+3.45,path.get_baked_length()))
			var tangent:Vector2=(ahead-path.sample_baked(offset)).normalized()
			var dest:=ahead+Vector2(-tangent.y,tangent.x)*float(lane)
			var change:Vector3=Vector3(dest.x,ref.global_position.y,dest.y)-ref.global_position
			clearance.transform=ref.get_child(1).global_transform
			clearance.motion=change
			var arc=ref.get_world_3d().direct_space_state.cast_motion(clearance)
			if arc[0]<.999:reward-=7.
			clearance.motion=Vector3.ZERO
		var height:float=ref.global_position.y
		for i in 12:
			# The nose lies ahead of the driver. Look ahead to the last
			# planned centre location, never into a wall beyond the curb.
			var end_margin:=.1 if narrow else minf(.82,path.get_baked_length()*.058)
			if arrival:end_margin=preload("res://v660/models.gd").dimensions(m.car_model).z*.5+.19
			var dist:=minf(offset+(.35+i*.51 if narrow else 1.+i*.84),path.get_baked_length()-end_margin)
			var q:=path.sample_baked(dist)
			var t:Vector2=(path.sample_baked(dist+.1)-q).normalized()
			q+=Vector2(-t.y,t.x)*float(lane)
			var pos:=Vector3(q.x,height,q.y)
			var floor_hit=m._floor(pos,exclude,.43 if narrow else 1.5,1.5)
			if floor_hit.is_empty():break
			pos.y=floor_hit.position.y
			if narrow:
				if pos.y-height>.26 or not m._standing_space(pos,exclude):break
				if m.mode==2 and not road and absf(float(lane))>.78 and i==0 and absf(current-float(lane))>.37:
					# A lower strip beside a footpath can look clear while
					# the rider would have to climb the kerb again to return.
					# Check the drop in both directions before changing side.
					if absf(pos.y-height)>.122:reward-=4.
				# Reserve shoulder room while pushing and landing against
				# the edge of a frontage. A line right next to a wall can
				# fit the capsule yet prevent steering through an ollie.
				if m.mode==2 and i%3==0:
					var margin:=Vector3(-t.y,0.,t.x)*.31
					if not m._board_clear(pos+margin) or not m._board_clear(pos-margin):
						reward-=.46
				height=pos.y
			else:
				var heading:=atan2(-t.x,-t.y)
				var transform:=Transform3D(Basis(Vector3.UP,heading),pos)
				clearance.transform=transform*ref.get_child(1).transform
				var hit=ref.get_world_3d().direct_space_state.intersect_shape(clearance,1)
				if not hit.is_empty():
					# A roadside group can occupy a proposed passing bay.
					# Assess occupied space before entering that lane.
					if hit[0].collider.collision_layer & 2:break
					# A crest or steep camber can intersect the unpitched
					# planning box. Check the real chassis with four measured
					# wheel heights before steering into an adjacent lane.
					if not _park_free(pos,heading,ref):break
					reward-=.24
				height=pos.y
			reward+=1.
		if reward>best:
			result=lane
			best=reward
		if best>=11.4 and (narrow or prefer==0. or absf(result-prefer)<.09):break
	return result

# Some surveyed footpaths return to a point already visited at the
# start. When closest_offset jumps to a distant branch, project onto
# the local segment instead. An actor still has to travel the full way.
func _progress(path:Curve2D, point:Vector2, previous:float) -> float:
	var offset:=path.get_closest_offset(point)
	if absf(offset-previous)<1.5:return offset
	var best:=INF
	for i in range(-25,26):
		var t:=clampf(previous+i*.05,0.,path.get_baked_length())
		var dist:=point.distance_squared_to(path.sample_baked(t))
		if dist<best:
			best=dist
			offset=t
	return offset

# Search from the actual rider position when a post or trunk leaves
# no straight line to the desired lane. The test only supplies input.
func _vehicle_clearance(actor:CharacterBody3D,heading:Vector2,aim:Vector2) -> Vector2:
	# The walker can be touching the bumper. A diagonal turn still pushes
	# into it. Measure the actual face and step back before turning sideways.
	var p:=actor.global_position
	var origin:=p+Vector3.UP*.74
	var approach:Vector2=(aim-Vector2(p.x,p.z)).normalized()
	var ray:=PhysicsRayQueryParameters3D.create(origin,origin+Vector3(approach.x,0.,approach.y)*.64,2)
	ray.exclude=[actor.get_rid()]
	var hit=actor.get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty() or absf(hit.normal.y)>.2:return Vector2.ZERO
	# Any solid face on the live traffic layer needs real clearance,
	# regardless of which node owns the shape in a streamed vehicle.
	var away:=Vector2(hit.normal.x,hit.normal.z).normalized()
	if away.dot(heading)>-.55:return Vector2.ZERO
	var back:=Vector3(away.x,0.,away.y)*.56
	var ground:Dictionary=m._floor(p+back,m.board,.24,.31)
	if ground.is_empty() or absf(ground.position.y-p.y)>.15 or not m._standing_space(ground.position,m.board):return Vector2.ZERO
	# The capsule is already in contact. Sweep from the prospective
	# standing point towards the bumper, stopping before that contact.
	var retreat_pose:=actor.global_transform.translated(back+Vector3.UP*.09)
	if actor.test_move(retreat_pose,-back*.82,null,.002):return Vector2.ZERO
	return Vector2(back.x,back.z)

func _passing_point(actor:CharacterBody3D,path:Curve2D,station:float,heading:Vector2,old_lane:float) -> Dictionary:
	# A stationary group or a broad planter can cover several points
	# along a sidewalk. Check the entire sidestep and the path beyond
	# it before committing to a side. Never step through a collision.
	var start:=actor.global_position
	var origin:=Vector2(start.x,start.z)
	var right:=Vector2(-heading.y,heading.x)
	var best:={}
	var reward:=-INF
	for lane in [1.32,-1.32,1.81,-1.81,2.38,-2.38]:
		var aim:=path.sample_baked(station)+right*float(lane)
		if aim.distance_to(origin)<.44 or aim.distance_to(origin)>2.79:continue
		for advance in [.55,.11,-.39]:
			var target:=aim+heading*float(advance)
			var travel:=target-origin
			var motion:=Vector3(travel.x,0.,travel.y)
			var raised:=actor.global_transform.translated(Vector3.UP*.105)
			if actor.test_move(raised,motion,null,.002):continue
			var y:=start.y
			var steps:=0
			for j in 12:
				var p:=origin.lerp(target,float(j+1)*.2) if j<5 else target+heading*(float(j)-4.)*.338
				var hit=m._floor(Vector3(p.x,y,p.y),m.board,.31,.36)
				if hit.is_empty() or absf(hit.position.y-y)>.18 or not m._standing_space(hit.position,m.board):break
				y=hit.position.y
				steps+=1
			var score:float=steps+.84*advance-.18*travel.length()+(.4 if old_lane*float(lane)>0. else 0.)
			if steps>=8 and score>reward:
				reward=score
				best={"target":target,"lane":lane}
	return best

func _skate_detour(path:Curve2D,here:Vector3,target:Vector2) -> Vector2:
	var origin:=Vector2(here.x,here.z)
	var forward:=(target-origin).normalized()
	var best:=-INF
	var choice:=origin
	for angle in [0.,.69,-.69,1.08,-1.08,1.42,-1.42,1.72,-1.72,2.1,-2.1,2.57,-2.57]:
		var dir:=forward.rotated(angle)
		var point:=origin+dir*1.04
		var deviation:=path.get_closest_point(point).distance_to(point)
		if deviation>2.65:continue
		var score:float= -absf(angle)-.38*deviation
		if score<=best:continue
		# A centre ray can miss a corner already touching the side of
		# the rider. Test the same swept capsule used by the controller.
		var motion:=Vector3(dir.x,0.,dir.y)*.45
		# A horizontal sweep at axle height hits the grade itself
		# on a steep crossfall. Probe shoulder clearance, then require
		# full wheel and capsule clearance on each measured surface.
		if m.body.test_move(m.body.global_transform.translated(Vector3.UP*.13),motion,null,.002):continue
		var clear:=true
		for distance in [.32,.66,1.03]:
			var q:Vector2=origin+dir*distance
			var h=m._floor(Vector3(q.x,here.y,q.y),m.body,.33,.41)
			if h.is_empty() or not m._board_clear(h.position):
				clear=false
				break
		if clear:
			if angle==0.:return origin
			best=score
			choice=point
	return choice

# A moving CityLife vehicle or pedestrian may temporarily occupy a mapped
# intersection. Before placing a vehicle in a live carriageway, wait up to
# twelve seconds for a gap in both crossing traffic and the oncoming queue.
# A walker needs only the space of the capsule. Obstacles remain enabled
# throughout the drive, including departure.
func _park_free(p:Vector3,yaw:float,driven:CharacterBody3D=null,blockers=null) -> bool:
	var size:=preload("res://v660/models.gd").dimensions(0)
	var volume:=BoxShape3D.new()
	volume.size=size-Vector3(0.,.26,0.)
	var q:=PhysicsShapeQueryParameters3D.new()
	q.shape=volume
	# Match the controller's chassis pitch and roll from the four
	# tyre contacts. Testing a horizontal hull on a slope can make a
	# clear road look blocked by its own high corner.
	var track:=size.x-.234
	var spacing:=preload("res://v660/models.gd").wheelbase(0)
	var basis:=Basis(Vector3.UP,yaw)
	var heights:=PackedFloat32Array()
	for axle in [-.5,.5]:
		for side in [-.5,.5]:
			var contact:=p+basis*Vector3(track*float(side),0.,spacing*float(axle))
			var floor_y=a.city.floor_at(contact,p.y,.36)
			if not is_finite(floor_y):return false
			heights.append(floor_y)
	var pitch:=clampf(atan2((heights[0]+heights[1]-heights[2]-heights[3])*.5,spacing),-.42,.42)
	var roll:=clampf(atan2((heights[1]+heights[3]-heights[0]-heights[2])*.5,track),-.33,.33)
	var center:=Vector3(p.x,(heights[0]+heights[1]+heights[2]+heights[3])*.25,p.z)
	q.transform=Transform3D(basis*Basis.from_euler(Vector3(pitch,0.,roll)),center+Vector3.UP*(.225+volume.size.y*.5))
	q.exclude=[player.get_rid()]
	q.collision_mask=7
	if driven:
		q.exclude=[player.get_rid(),driven.get_rid()]
		q.collision_mask=5
		volume.size+=Vector3(.108,0.,.047)
	var hits=player.get_world_3d().direct_space_state.intersect_shape(q,8 if blockers!=null else 1)
	if blockers!=null:
		for hit in hits:
			var body=hit.collider
			blockers.append([str(body.get_path()),body.collision_layer,a.city.is_ancestor_of(body),body.global_position])
	return hits.is_empty()

func _start_occupied(p:Vector3,yaw:float,mode:int,first_stride:=false) -> bool:
	var q:=PhysicsShapeQueryParameters3D.new()
	var volume:=BoxShape3D.new()
	volume.size=preload("res://v660/models.gd").dimensions(0) if mode==1 else Vector3(.9,1.76,.9)
	q.shape=volume
	q.transform=Transform3D(Basis(Vector3.UP,yaw),p+Vector3.UP*(.12+volume.size.y*.5))
	q.exclude=[player.get_rid()]
	q.collision_mask=2
	var space=player.get_world_3d().direct_space_state
	for hit in space.intersect_shape(q,8):
		if a.city.is_ancestor_of(hit.collider):return true
	if first_stride and mode==0:
		# A forward stride beside a moving bumper needs enough room
		# for the capsule and its braking distance, not just its centre.
		volume.size=Vector3(.80,1.34,1.24)
		q.transform=Transform3D(Basis(Vector3.UP,yaw),p+Vector3.UP*.86+Vector3.FORWARD.rotated(Vector3.UP,yaw)*.76)
		for hit in space.intersect_shape(q,8):
			for part in hit.collider.get_children():
				if part is CollisionShape3D and part.shape is BoxShape3D:return true
	if mode==1:
		# Wait for an oncoming vehicle to cross the junction before
		# leaving the kerb, including traffic approaching at an angle.
		var ahead:=Vector3.FORWARD.rotated(Vector3.UP,yaw)
		# Beside a parallel parking bay the driver cannot move to the
		# shoulder. Look for an incoming vehicle before committing to the
		# single-file section. Keep the usual 12 s departure deadline.
		var constrained:=false
		for place in preload("res://v660/start.gd").PARK:
			var relative:Vector3=Vector3(place[0],place[1],place[2])-p
			var forward_distance:float=relative.dot(ahead)
			if absf(relative.y)>1.65 or forward_distance<0. or forward_distance>16.:continue
			if absf(ahead.dot(Vector3.FORWARD.rotated(Vector3.UP,place[3])))<.94:continue
			var lateral:float=absf(relative.dot(Vector3.RIGHT.rotated(Vector3.UP,yaw)))
			if lateral>1.8 and lateral<3.45:
				constrained=true
				break
		if constrained:
			volume.size=Vector3(3.35,1.3,42.)
			q.transform=Transform3D(Basis(Vector3.UP,yaw),p+Vector3.UP*.96+ahead*22.)
			for near in space.intersect_shape(q,32):
				if not a.city.is_ancestor_of(near.collider) or near.collider.global_basis.z.dot(ahead)>-.7:continue
				for component in near.collider.get_children():
					if component is CollisionShape3D and component.shape is BoxShape3D:return true
		volume.size=Vector3(3.35,1.3,15.)
		q.transform=Transform3D(Basis(Vector3.UP,yaw),p+Vector3.UP*.96+ahead*8.5)
		for hit in space.intersect_shape(q,12):
			if not a.city.is_ancestor_of(hit.collider):continue
			for part in hit.collider.get_children():
				if part is CollisionShape3D and part.shape is BoxShape3D:return true
	return false

# Supplementary physical-contact observation. Never changes the result of
# the route test. The negative control uses the same real wall and a point
# 20 cm beyond it. The ray must be obstructed for that control.
func _frontage_ray(pos:Vector3,target:Vector2,radius:float,ignore:CharacterBody3D) -> Dictionary:
	var xy:=Vector2(pos.x,pos.z)
	var delta:=target-xy
	var d:=delta.length()
	if d<.001:return {}
	var axis:=Vector3(delta.x,0.,delta.y).normalized()
	var chest:=pos+Vector3.UP*.94
	var hit=m._ray(chest,chest+axis*maxf(radius+.08,d+.05),ignore)
	if hit.is_empty() or not hit.collider is StaticBody3D or absf(hit.normal.y)>.05:return {}
	var face:=Vector2(hit.position.x,hit.position.z)
	var range_to_wall:=xy.distance_to(face)
	var physical:=absf(range_to_wall-radius)<=.01
	var accessible:=d<=radius and d<=range_to_wall
	return {"target":[target.x,target.y],"wall":[face.x,face.y],"owner":str(hit.collider.get_path()),
		"radius":radius,"distance":d,"target_to_wall":range_to_wall-d,"wall_distance":range_to_wall,
		"physical":physical,"accessible":accessible,"contact":physical and accessible}

func _frontage(pos:Vector3,target:Vector2,mode:int,measured:float,length:float) -> Dictionary:
	var radius:=.31 if mode==0 else .265
	var ignore=m.board if mode==0 else m.body
	var actual:=_frontage_ray(pos,target,radius,ignore)
	if actual.is_empty():return {}
	var xy:=Vector2(pos.x,pos.z)
	var wall:=Vector2(actual.wall[0],actual.wall[1])
	var control:=_frontage_ray(pos,wall+xy.direction_to(wall)*.20,radius,ignore)
	var rejected:bool=not control.is_empty() and not control.contact and control.owner==actual.owner and absf(control.target_to_wall+.20)<.002
	return {"observed":actual,"negative_control":control,"control_rejected":rejected,
		"candidate":actual.contact and rejected and measured>=length*.90,"assessment":"UNREVIEWED"}

# Physical stop at a surveyed building, never used for ordinary roads,
# pedestrians or passage entrances. A colliding vehicle cannot qualify.
func _bridge_stop(stop:Dictionary,car:CharacterBody3D) -> Dictionary:
	# Measure the real deck and both rails. This is a pedestrian crossing,
	# so neither the departing rear nor arriving nose can enter the deck.
	var target:=Vector2(stop.map_position[0],stop.map_position[1])
	var here:=car.global_position
	var center:=Vector2(here.x,here.z)
	var delta:=target-center
	var fwd:=Vector2(car.global_basis.z.x,car.global_basis.z.z)*(1. if stop.departure else -1.)
	var right:=Vector2(fwd.y,-fwd.x)
	var half:=preload("res://v660/models.gd").dimensions(m.car_model)*.5
	var ahead:=Vector3(target.x,here.y+.60,target.y+1.4)
	var deck=m._ray(ahead,ahead-Vector3.UP,car,1)
	if deck.is_empty() or str(deck.collider.name)!="Kladka":return {}
	var rails:=[]
	for signum in [-1.,1.]:
		var edge=m._ray(ahead,ahead+Vector3.RIGHT*signum*1.6,car,1)
		if edge.is_empty() or absf(edge.normal.x)<.99:return {}
		rails.append(edge.position.x)
	var leading:=center+fwd*half.z
	var margin:float=target.y-leading.y-absf(right.y)*half.x
	var nose:=delta.dot(fwd)-half.z
	var collision_free:bool=m._pose_clear(car.global_transform)
	var stopped:bool=absf(m.speed)<.04 and m.grounded
	var passes:bool=absf(rails[1]-rails[0]-2.037)<.01 and absf(delta.dot(right))<.12 and nose>.05 and nose<.39 and margin>.01 and collision_free and stopped and m.collisions==0
	return {"marker":stop,"owner":str(deck.collider.get_path()),"center":[here.x,here.z],"center_gap_m":delta.length(),
		"axis":[fwd.x,fwd.y],"rails_x":rails,"deck_y":deck.position.y,"half_size":[half.x,half.z],
		"overlap":not collision_free,"bumper_delta_m":nose,"clearance_m":margin,
		"speed":m.speed,"grounded":m.grounded,"collisions":m.collisions,"verified":passes}

func _bumper_stop(stop:Dictionary,car:CharacterBody3D) -> Dictionary:
	if stop.owner=="Kladka":return _bridge_stop(stop,car)
	var target:=Vector2(stop.map_position[0],stop.map_position[1])
	var here:=car.global_position
	var dest:=Vector3(target.x,here.y+.65,target.y)
	var origin:=here+Vector3.UP*.65
	var axis:=(dest-origin).normalized()
	var hit=m._ray(origin,dest+axis*.4,car,1)
	if hit.is_empty() or str(hit.collider.name)!=stop.owner or absf(hit.normal.y)>.03:return {}
	var fwd:Vector3=car.global_basis.z*(1. if stop.departure else -1.)
	var right:=car.global_basis.x
	var half:=preload("res://v660/models.gd").dimensions(m.car_model)*.5
	var side:=absf(right.dot(dest-origin))
	var front:=fwd.dot(dest-origin)-half.z
	var normal:Vector3=hit.normal
	var plane:float=(origin-hit.position).dot(normal)
	var clearance:=plane-half.z*absf(normal.dot(fwd))-half.x*absf(normal.dot(right))
	var discrepancy:float=dest.distance_to(hit.position)
	var collision_free:bool=m._pose_clear(car.global_transform)
	var stopped:bool=absf(m.speed)<.04 and m.grounded
	var passes:bool=side<half.x-.08 and absf(front)<.39 and discrepancy<.12 and clearance>.012 and clearance<.32 and collision_free and stopped and m.collisions==0
	return {"marker":stop,"owner":str(hit.collider.get_path()),"center":[here.x,here.z],"center_gap_m":dest.distance_to(origin),
		"axis":[fwd.x,fwd.z],"normal":[normal.x,normal.z],"wall":[hit.position.x,hit.position.z],
		"half_size":[half.x,half.z],"overlap":not collision_free,"bumper_delta_m":front,
		"clearance_m":clearance,"wall_to_target_m":discrepancy,"side_m":side,"speed":m.speed,"grounded":m.grounded,
		"collisions":m.collisions,"verified":passes}

func _wait_off_traffic(p:Vector3,yaw:float):
	# A spot to the side of one road can fall on a second traffic
	# spline at a junction. Inspect all lanes before placing the
	# driver who is waiting for a gap in traffic.
	var tracks:=[]
	for controller in a.city.get_children():
		if controller.get_script()==null or controller.get_script().resource_path!="res://citylife/traffic.gd":continue
		if controller.path:tracks.append(controller.path)
	var query:=PhysicsShapeQueryParameters3D.new()
	var shape:=CapsuleShape3D.new()
	shape.radius=.36
	shape.height=1.86
	query.shape=shape
	query.collision_mask=7
	query.exclude=[player.get_rid()]
	for advance in [0.,4.7,-4.7,7.2,-7.2]:
		for side in [4.1,-4.1,3.8,-3.8]:
			var refuge:Vector3=p+Vector3(side,0.,-advance).rotated(Vector3.UP,yaw)
			var floor_y=a.city.floor_at(refuge,p.y,1.1)
			if not is_finite(floor_y):continue
			refuge.y=floor_y
			var unsafe:=false
			for road in tracks:
				var lane_point:Vector3=road.get_closest_point(refuge)
				if absf(lane_point.y-refuge.y)>2.1:continue
				if Vector2(refuge.x-lane_point.x,refuge.z-lane_point.z).length()<3.35:
					unsafe=true
					break
			if unsafe:continue
			query.transform=Transform3D(Basis.IDENTITY,refuge+Vector3.UP*.99)
			if not player.get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():continue
			player.restart_at(refuge+Vector3.UP*.055,yaw,0.)
			return

func _parked_crossing(actor:CharacterBody3D, path:Curve2D) -> Array:
	# Two short turns around the corners of a stationary vehicle that
	# blocks a junction. Never shorten the route or move the body here.
	var p:=actor.global_position
	var now:=Vector2(p.x,p.z)
	var endpoint:=path.sample_baked(path.get_baked_length())
	var rays:=actor.get_world_3d().direct_space_state
	var end3:=Vector3(endpoint.x,p.y+.88,endpoint.y)
	var trace:=PhysicsRayQueryParameters3D.create(p+Vector3.UP*.88,end3,2)
	trace.exclude=[actor.get_rid()]
	var wall=rays.intersect_ray(trace)
	if wall.is_empty() or not a.city.is_ancestor_of(wall.collider):return []
	var best:=[]
	var distance:=INF
	for stub in wall.collider.get_children():
		if not (stub is CollisionShape3D and stub.shape is BoxShape3D):continue
		var forward:=Vector2(stub.global_basis.z.x,stub.global_basis.z.z).normalized()
		var lateral:=Vector2(forward.y,-forward.x)
		var center:=Vector2(stub.global_position.x,stub.global_position.z)
		var size:Vector3=stub.shape.size
		var rad:=Vector2(size.x,size.z)*.5
		if absf(lateral.dot(endpoint-center))<rad.x+.315 and absf(forward.dot(endpoint-center))<rad.y+.315:continue
		var side:=signf(lateral.dot(now-center))
		for direction in [-1.,1.]:
			var edge:Vector2=center+forward*float(direction)*(rad.y+.67)
			var near:=edge+lateral*side*(rad.x+.596)
			var far:=edge-lateral*side*(rad.x+.596)
			var length:=now.distance_to(near)+near.distance_to(far)+far.distance_to(endpoint)
			if distance<=length or length>11.5:continue
			# The driver may already be within the 35 cm staging
			# radius. Step directly away from the door first.
			var turn_out:=now+lateral*side*.293
			var prev:=now
			var y:=p.y
			var clear:=true
			for turn in [turn_out,near,far,endpoint]:
				var n:=ceili(prev.distance_to(turn)*6.)
				for i in n:
					var here:=prev.lerp(turn,float(i+1)/n)
					if here.distance_to(path.get_closest_point(here))>2.91:
						clear=false
						break
					var surface=m._floor(Vector3(here.x,y,here.y),m.board,.28,.35)
					if surface.is_empty() or absf(surface.position.y-y)>.18 or not m._standing_space(surface.position,m.board):
						clear=false
						break
					y=surface.position.y
				if not clear:break
				prev=turn
			print("FOOT_TEST ",now," around ",stub.global_position," to ",near," via ",far," on ",endpoint," clear=",clear)
			if clear:
				distance=length
				best=[turn_out,near,far,endpoint]
	return best

# On a mapped flight, a horizontal shoulder probe can run into the second
# riser before it sees the first landing. Only keep the line when the
# next tread and the rider's clearance are both measured.
func _up_tread(actor:CharacterBody3D,here:Vector3,axis:Vector2) -> bool:
	var forward:=Vector3(axis.x,0.,axis.y)
	if forward.length_squared()<.95:return false
	if not m._ray(here+Vector3.UP*.78,here+Vector3.UP*.78+forward*.84,actor,7).is_empty():return false
	for distance in [.23,.37,.53,.69]:
		var contact:Dictionary=m._floor(here+forward*distance,actor,.32,.19)
		if contact.is_empty():return false
		var height:float=contact.position.y-here.y
		if height>.24 or height<-.12:return false
		if height>.026 and m._board_clear(contact.position+Vector3.UP*.035):
			return true
	return false

func _step_line(actor:CharacterBody3D,here:Vector3,axis:Vector2) -> bool:
	# Continue straight across the short landing between successive
	# flights. A sloping clearance test must not treat a stair as a bin.
	var forward:=Vector3(axis.x,0.,axis.y)
	if forward.length_squared()<.95:return false
	var last:=here
	for i in 6:
		var over:=here+forward*(.28*(i+1))
		over.y=last.y
		var tread:Dictionary=m._floor(over,actor,.32,.28)
		if tread.is_empty() or absf(tread.position.y-last.y)>.24:return false
		if not m._board_clear(tread.position+Vector3.UP*.075):return false
		if not m._ray(last+Vector3.UP*.77,tread.position+Vector3.UP*.77,actor,7).is_empty():return false
		last=tread.position
	return true

func _route(row):
	_nearby.clear()
	_approach_frame=-20
	_hold_for_crosser=false
	_release()
	if is_instance_valid(m):
		m.start(0)
		m.queue_free()
		await tree.process_frame
	var mode:int={"walk":0,"car":1,"board":2}[row[2]]
	var road:bool=mode==1 or (row.size()>4 and row[4] in ["tertiary","residential","service","unclassified"])
	var path:=Curve2D.new()
	path.bake_interval=.1
	for v in row[3]:path.add_point(Vector2(v[0],v[1]))
	var length:=path.get_baked_length()
	var begin:=path.sample_baked(0.)
	var heading:=path.sample_baked(minf(length,1.))-begin
	var yaw:=atan2(-heading.x,-heading.y)
	var stop:Dictionary=row[5] if row.size()>5 else {}
	var bumper:={}
	var departing:bool=not stop.is_empty() and stop.departure
	var arriving:bool=not stop.is_empty() and not departing
	if departing:
		begin=path.sample_baked(preload("res://v660/models.gd").dimensions(0).z*.5+.24)
	var p:=Vector3(begin.x,ext.height(begin.x,begin.y),begin.y)
	if p.x<ext.X:p.y=maxf(-12.2,p.x*.0146-p.z*.0265)
	# Covered passages can have lintels 4m above the street. Seek a contact
	# matching the terrain elevation before falling back to the wider search.
	var h=a.city.floor_at(p,p.y,.58)
	if row.size()>4 and row[4]=="steps":
		# A landing is built on top of the original lawn. Cast from
		# above the full flight but below the porch canopy.
		var landing:=PhysicsRayQueryParameters3D.create(p+Vector3.UP*1.52,p-Vector3.UP*.56,1)
		var upper=player.get_world_3d().direct_space_state.intersect_ray(landing)
		if not upper.is_empty() and upper.normal.y>.65:
			h=upper.position.y
			print("STEP_HEAD ",row[0]," ",upper.collider.name," ",h)
	if not is_finite(h):h=a.city.floor_at(p,p.y,5.)
	var problem:=""
	if is_finite(h):p.y=h
	else:problem="NO_GROUND"
	var traffic_wait:=0
	var wait_limit:=720 if mode==1 else 240
	var shared_start:bool=mode==0 and row.size()>4 and row[4]=="living_street"
	while traffic_wait<wait_limit and _start_occupied(p,yaw,mode,shared_start):
		if mode==1 and traffic_wait%60==0:
			# The previous run may have left its walker in the live lane.
			# Stage the driver by the kerb while waiting to pull out.
			if traffic_wait==0:_wait_off_traffic(p,yaw)
			for c in a.city.get_children():
				if c.get_script()==null or c.get_script().resource_path!="res://citylife/traffic.gd":continue
				for v in c.vehicles:
					if v.node.global_position.distance_to(p)<24.:
						print("LANE_WAIT ",row[0]," ",traffic_wait," ",v.node.global_position," ",v.speed," ",v.s," driver ",player.global_position," cruise=",v.cruise," tag=",c.name," facing=",v.node.global_basis.z)
						if traffic_wait==0 and "--trace-crossers" in OS.get_cmdline_user_args():print("ENTRY_CAR ",v)
		await tree.physics_frame
		traffic_wait+=1
	# A marked street can meet a narrower pedestrian bridge. Find a
	# collision-free initial parking pose before creating the first car.
	# Avoid relying on physics depenetration to push the vehicle clear.
	var start_offset:=0.
	# The broad approach test is horizontal and covers layer 2. At a
	# crossing a pedestrian can still be inside the actual pitched chassis,
	# even as the last moving car leaves that broad area. Spend only the
	# remaining part of the same 12 s budget. Static obstructions still
	# require a real safe position or fail normally.
	if mode==1 and not departing:
		var wait_at_chassis:=traffic_wait
		while traffic_wait<wait_limit:
			var blockers:=[]
			if _park_free(p,yaw,null,blockers):
				if not _start_occupied(p,yaw,mode):break
			else:
				if blockers.is_empty():break
				if not blockers.any(func(block):return block[2]):
					print("PARK_BLOCKED ",row[0]," ",traffic_wait," ",blockers)
					break
				if traffic_wait==wait_at_chassis or traffic_wait%30==0:print("PARK_OCCUPIED ",row[0]," ",traffic_wait," ",blockers)
			if traffic_wait==0:_wait_off_traffic(p,yaw)
			await tree.physics_frame
			traffic_wait+=1
	# When the centre is still occupied by opposing traffic after the
	# complete wait, check the normal right-hand lane at station zero.
	# Require all four wheel contacts, no static or dynamic overlap and
	# an open departure corridor. Do not advance along the polyline.
	if mode==1 and not departing and traffic_wait>=wait_limit and _start_occupied(p,yaw,mode):
		var direction:=Vector3.FORWARD.rotated(Vector3.UP,yaw)
		for angle in [0.,.23,.29,.34]:
			# Test only legal start points, including angled departures
			# away from an occupied lane. Leave 100 mm in reserve for
			# movement while physics settles before the first sample.
			const across:=1.35
			var heading_out:float=yaw-angle
			var departure:=Vector3.FORWARD.rotated(Vector3.UP,heading_out)
			var shoulder:Vector3=p+Vector3.RIGHT.rotated(Vector3.UP,yaw)*float(across)
			var floor_y=a.city.floor_at(shoulder,p.y,.31)
			if not is_finite(floor_y):continue
			shoulder.y=floor_y
			if p.distance_to(shoulder)>=1.36 or _start_occupied(shoulder,heading_out,mode):continue
			var safe:=true
			for i in 6:
				if not _park_free(shoulder+departure*i*.6,heading_out):
					safe=false
					break
			if not safe:continue
			start_offset=p.distance_to(shoulder)
			print("FREE_LANE ",row[0]," from ",p," to ",shoulder," advance ",direction.dot(shoulder-p))
			p=shoulder
			yaw=heading_out
			break
	if mode==1 and not departing and not _park_free(p,yaw):
		var clear:=false
		for delta in [Vector2(-.18,0.),Vector2(.18,0.),Vector2(0.,.33),Vector2(-.42,0.),Vector2(.42,0.),Vector2(0.,.75)]:
			var spot:=p+Vector3(delta.x,0.,-delta.y).rotated(Vector3.UP,yaw)
			var floor_y=a.city.floor_at(spot,p.y,.35)
			if not is_finite(floor_y):continue
			spot.y=floor_y
			if _park_free(spot,yaw):
				clear=true
				start_offset=p.distance_to(spot)
				p=spot
				break
		if not clear:problem="NO_PARKING"
	m=load("res://v660/mobility.gd").new()
	root.add_child(m)
	var fleet=preload("res://v660/start.gd").PARK.duplicate(true)
	for place in fleet:
		var y=a.city.floor_at(Vector3(place[0],place[1],place[2]),place[1],6.)
		if is_finite(y):place[1]=y
	if mode==1:fleet.push_front([p.x,p.y,p.z,yaw,0])
	m.setup(a,fleet)
	# Some ways terminate at a building door. Put the initial capsule on
	# the public side rather than letting depenetration push it indoors.
	if mode!=1 and not m._standing_space(p):
		# A projecting window or plinth can take up the first 0.6 m.
		# Stay short of the end tolerance and on the first straight leg.
		for step in [.24,.46,.64,.78,.9]:
			if step>.64 and (row.size()<5 or row[4]!="footway" or step>=minf(heading.length(),length*.06)):continue
			var q:Vector3=p+Vector3.FORWARD.rotated(Vector3.UP,yaw)*step
			var contact=m._floor(q,m.board,.36,.48)
			if not contact.is_empty() and m._standing_space(contact.position):
				start_offset=Vector2(contact.position.x,contact.position.z).distance_to(begin)
				p=contact.position
				break
	# Only spawn is explicit. From here on controls operate on the live body.
	player.restart_at(p+Vector3.UP*.055,yaw,0.)
	m.start(0)
	for i in 4:await tree.physics_frame
	m.start(mode)
	for i in 5:await tree.physics_frame
	local_side=_local_clear_lane(path,p.y) if road else 0.
	if m.mode!=mode and problem=="":problem="SPAWN_MODE"
	var file:String=str(row[0],"-",row[2],".jsonl")
	var trace:=FileAccess.open(out.path_join(file),FileAccess.WRITE)
	var best:=0.
	var measured:=0.
	var last_move:=0
	var last_at:=0.
	var lateral:=0.
	var now:=Vector2(p.x,p.z)
	var previous:=now
	var lane:=0.
	if m.mode!=0:previous=Vector2(m.body.global_position.x,m.body.global_position.z)
	var ticks:=0
	var wall:=""
	var cursor:=0.
	var terminal:=""
	var loop_road:bool=mode==1 and path.get_point_position(0).distance_to(path.get_point_position(path.point_count-1))<.2
	# Prefer the outer lane on a loop in either direction. Cutting every
	# corner on the inside can miss several metres of real travel.
	var loop_side:=0.
	if loop_road:
		for j in range(1,path.point_count):
			loop_side+=path.get_point_position(j-1).cross(path.get_point_position(j))
		loop_side=-signf(loop_side)
	var detour:=Vector2.ZERO
	var detouring:=false
	var side_target:=Vector2.ZERO
	var retreat:=Vector2.INF
	var turning_from_vehicle:=false
	var pass_at:=-300
	var pass_until:=-1.
	var pass_lane:=0.
	var sidestepping:=false
	var last_jump:=-34
	var nearest_endpoint:=INF
	var still_ticks:=0
	var observing:=false
	var pivoting:=false
	var pivot_target:=Vector2.ZERO
	var pivot_from:=Vector2.ZERO
	var pivot_start:=-260
	var brake_ticks:=0
	var waiting_gap:=false
	var released_gap:=-100
	var waited_for_gap:=0
	var foot_yield:=false
	var foot_turns:=[]
	var walked_turn:=false
	var back_to:=-1.
	var bay_exit:=false
	var reversed_to:=-1.
	var backed_from_bay:=false
	var pedestrian_pause:=0
	var yielding_to_walker:=false
	var recorded_contacts:=0
	var contact_path:=""
	var bumper_start:=-1
	var stopped_samples:=[]
	var reached:=false
	var tolerance:=minf(.98,length*.065)
	var limit:=int(660.+length*95.)
	var flight:bool=mode==2 and row.size()>4 and row[4]=="steps"
	for i in limit:
		if problem!="":break
		await tree.physics_frame
		ticks=i
		var actor:CharacterBody3D=player if m.mode==0 or not is_instance_valid(m.body) else m.body
		var centre:=actor.global_position
		now=Vector2(centre.x,centre.z)
		var prior_station:=cursor
		cursor=_progress(path,now,cursor)
		var step:=now.distance_to(previous)
		measured+=step
		previous=now
		var cross:=path.sample_baked(cursor).distance_to(now)
		lateral=maxf(lateral,cross)
		best=maxf(best,cursor)
		if actor.get_slide_collision_count()>0 and is_instance_valid(actor.get_slide_collision(0).get_collider()):
			wall=str(actor.get_slide_collision(0).get_collider().name)
		if mode!=0 and m.collisions>0:wall=m.last_hit
		if mode!=0 and m.collisions>recorded_contacts:
			recorded_contacts=m.collisions
			contact_path=""
			if wall.begins_with("@StaticBody"):
				var owner_node=root.find_child(wall,true,false)
				if owner_node!=null:
					contact_path=str(owner_node.get_path())
					if owner_node.get_child_count() and owner_node.get_child(0) is CollisionShape3D:
						var shape=owner_node.get_child(0)
						if shape.shape is BoxShape3D:
							print("CONTACT_BOX ",row[0]," ",wall," ",shape.global_transform," ",shape.shape.size)
			print("CONTACT ",row[0]," ",row[2]," ",i," ",centre," ",wall," ",contact_path," ",m.last_impact)
		if "--motion-detail" in OS.get_cmdline_user_args() and mode==2:
			print("TICK ",i," ",cursor," ",centre," ",m.speed," ",m.vertical," ",m.grade," ",m.last_hit," ",m.collisions)
		if i%10==0:
			var snap:Dictionary=m.telemetry()
			snap.merge({"tick":i,"offset_m":cursor,"lateral_m":cross,"blocker":wall,"lane":lane,"local_side":local_side,"contact_path":contact_path})
			trace.store_line(JSON.stringify(snap))
		if departing and i==0:
			bumper=_bumper_stop(stop,actor)
			if not bumper.get("verified",false):
				problem="UNSAFE_DEPARTURE"
				break
		if arriving and cursor>length-2.1 and m.grounded and absf(m.speed)<.04:
			bumper=_bumper_stop(stop,actor)
			if bumper.get("verified",false) and measured>length*.95:
				_release()
				Input.action_press("jump")
				bumper.rest_frames=int(i-bumper_start+1) if bumper_start>=0 else 1
				if bumper_start<0:bumper_start=i
				stopped_samples.append([i,centre.x,centre.y,centre.z,m.speed,m.grounded,m.collisions,bumper.clearance_m])
				bumper.rest_samples=stopped_samples
				if i-bumper_start>=14:
					reached=true
					break
				continue
		bumper_start=-1
		stopped_samples.clear()
		if step>.9 or m.recoveries>0:problem="DISCONTINUITY"
		elif not centre.is_finite() or centre.y < -28.:problem="OUT_OF_WORLD"
		elif cross>3.1:problem="OFF_ROUTE"
		elif not arriving and cursor>length-tolerance and now.distance_to(path.sample_baked(length))<minf(1.3,tolerance+.15) and measured+(float(bumper.center_gap_m) if departing else 0.)>=length-tolerance-.03 and ticks>3:
			reached=true
			break
		# A footway can end exactly on the facade. Verify physical contact
		# at the designated endpoint, never ask the capsule to enter a wall.
		if mode!=1 and length-cursor<.34 and measured>=length*.90:
			var radius:=.31 if mode==0 else .265
			var door:=path.sample_baked(length)
			var delta:=door-now
			if delta.length()<=radius+.009 and measured>=length-radius-.015:
				var foot:=centre+Vector3.UP*.94
				var ignore=m.board if mode==0 else m.body
				var hit=m._ray(foot,foot+Vector3(delta.x,0.,delta.y).normalized()*(radius+.08),ignore)
				if not hit.is_empty() and hit.collider is StaticBody3D and absf(hit.normal.y)<.05 and Vector2(hit.position.x,hit.position.z).distance_to(door)<.026:
					terminal=str(hit.collider.get_path())
					reached=true
					break
		# A final bend can put the closest projected offset at the end
		# even while the rider is still approaching the mapped endpoint.
		var remaining:=now.distance_to(path.sample_baked(length))
		if length-cursor<1.5 and remaining+.14<nearest_endpoint:
			nearest_endpoint=remaining
			last_move=i
		if back_to>=0. and cursor<reversed_to-.14:
			# The one-off correction is actual longitudinal movement,
			# recorded separately from furthest forward progress.
			reversed_to=cursor
			last_move=i
		if best>last_at+.14:
			last_move=i
			last_at=best
		# Allow time for two complete stationary kickturns or a slow
		# crossing vehicle, still bounded by the overall route budget.
		if i-last_move>360:
			# Stationary street fixtures always count as an obstruction.
			# A tram or a group of pedestrians can occupy the crossing
			# for more than six seconds. Grant the longer wait only
			# with a live neighbour present, never for a wall alone.
			# The previous brake can still be active on the frame where
			# the crossing clears. Allow a push or throttle response before
			# checking a bare road. The 13 s hard limit remains unchanged.
			if i-last_move>780 or (not waiting_gap and not (back_to>=0. and prior_station-cursor>.0014) and i-released_gap>90 and not _city_traffic(actor,4.6 if road else 2.3)):problem="STUCK"
		if mode!=1 and length-cursor<.38 and measured>=length*.90 and remaining<.32:
			var spot:=_frontage_ray(centre,path.sample_baked(length),.31 if mode==0 else .265,m.board if mode==0 else m.body)
			observing=not spot.is_empty() and spot.contact
		else:observing=false
		if observing:
			_release()
			if (player.is_on_floor() if mode==0 else m.grounded) and step<.002 and absf(actor.velocity.y)<.06:
				still_ticks+=1
			else:still_ticks=0
			continue
		still_ticks=0
		var lead:=3.8 if mode==1 else (1.1 if mode==0 else 2.2)
		if mode==2 and length-cursor>1.3:
			var tangent:=path.sample_baked(cursor+.65)-path.sample_baked(cursor)
			var next:=path.sample_baked(cursor+2.6)-path.sample_baked(cursor+.65)
			if absf(tangent.angle_to(next))>.43:lead=.74
		if mode==0:
			var tangent:=path.sample_baked(cursor+.4)-path.sample_baked(cursor)
			var next:=path.sample_baked(cursor+1.50)-path.sample_baked(cursor+.4)
			if absf(tangent.angle_to(next))>.28:lead=.43
		var target:=path.sample_baked(minf(length,cursor+lead))
		var axis:Vector2=(target-path.sample_baked(cursor)).normalized()
		if mode==0 and i%10==0 and foot_turns.is_empty() and length-cursor<5.7 and (foot_yield or length-cursor>3.9) and _city_traffic(actor,24.,true):
			# Wait on the near side of a junction, before the walker
			# enters a stopped vehicle's restart envelope. Only yield
			# to traffic that is predicted to cross this endpoint.
			var conflict:=_shared_merge(actor,axis,path.sample_baked(length)) or _cross_traffic(actor,axis,path.sample_baked(length))
			if conflict!=foot_yield:print("WALK_YIELD ",row[0]," ",i," ",centre," ",conflict)
			foot_yield=conflict
			if foot_yield and i-last_move>=575:foot_yield=false
		elif mode==0 and i%10==0:foot_yield=false
		if foot_yield:
			_release()
			waited_for_gap+=1
			released_gap=i
			continue
		var climbing:bool=flight and m.grounded and _up_tread(actor,centre,axis)
		if i%10==0 and (mode!=2 or (m.grounded and not pivoting and not detouring)):
			# A shared street may cross a live motor route at its final
			# junction. Stay on the shoulder until the crossing clears.
			var mixed:bool=mode==0 and length-cursor<18. and row.size()>4 and row[4]=="living_street" and _city_traffic(actor,30.,true)
			var follow_steps:bool=flight and cross<.62 and _step_line(actor,centre,axis)
			var next_lane:=0. if follow_steps else (lane if climbing else _corridor(path,cursor,lane,road or mixed,arriving))
			# Stay in the passing bay rather than trying to squeeze
			# between an approaching vehicle and a parked one.
			# Hold until the rear of the oncoming vehicle has passed. A change
			# in the estimated route clearance must not release the brake
			# while the vehicle is still occupying our return path. Also
			# wait before merging back at the end of the measured road.
			var shoulder:float=2.30 if mode==0 else 1.7
			var merge_distance:=11.5 if mode==1 else 8.5
			if mode==1 and lane>2.65 and next_lane>2.65 and length-cursor<merge_distance:
				shoulder=2.42
			var shoulder_chosen:bool=lane>1.8 or (local_side<0. and lane< -1.8)
			var merging:bool=shoulder_chosen and cross>shoulder and ((mode==1 and (absf(next_lane)<1.8 or next_lane*lane<0. or _parked_ahead(actor))) or length-cursor<merge_distance)
			var had_gap_brake:=waiting_gap
			# From the right-hand lane the normal 32 m lookahead can include
			# a stopped queue on a parallel approach. Once past the first
			# vehicle, assess the intersecting lane at city stopping distance.
			var sight:=18. if mode==1 and start_offset>1.3 and waited_for_gap>120 and cursor>6. and absf(m.speed)<.04 and length-cursor>14. else 32.
			# On short shared streets, a distant queue beyond the next
			# junction can keep the shoulder occupied indefinitely. Once
			# stopped, retain the city sight distance plus both approaches
			# to the actual junction, including traffic turning into it.
			var short_merge:bool=mode==1 and row.size()>4 and row[4]=="living_street" and length-cursor<merge_distance and waited_for_gap>120 and (waiting_gap or merging)
			if short_merge:sight=18.
			waiting_gap=(road or mixed) and (waiting_gap or merging) and _oncoming(actor,axis,mode==1 and length-cursor<merge_distance,sight,path.sample_baked(length) if short_merge else Vector2.INF)
			if short_merge and not waiting_gap:
				var junction:=path.sample_baked(length)
				waiting_gap=_cross_traffic(actor,axis,junction) or _shared_merge(actor,axis,junction)
				if had_gap_brake and not waiting_gap:print("SHORT_MERGE ",row[0]," ",i," ",centre)
			if mode==2 and road and length-cursor<5.4 and (had_gap_brake or length-cursor>3.):
				waiting_gap=waiting_gap or _cross_traffic(actor,axis,path.sample_baked(length))
			if mode==2 and length-cursor<8.8 and row.size()>4 and row[4]=="living_street" and (had_gap_brake or length-cursor>3.):
				waiting_gap=waiting_gap or _shared_merge(actor,axis,path.sample_baked(length))
				if waiting_gap!=had_gap_brake:print("SHARED_MERGE ",row[0]," ",i," ",centre," ",waiting_gap)
			if had_gap_brake and not waiting_gap:released_gap=i
			if not waiting_gap:lane=next_lane
		if mode==1 and not arriving and not waiting_gap and not backed_from_bay and released_gap>=0 and i-released_gap<165 and absf(m.speed)<.04 and length-cursor<2.8 and cross>1.8:
			# From a standstill shortly before the end of the road, the
			# minimum turning radius may exceed the remaining longitudinal
			# room. Reverse in a straight line first, then steer into the gap.
			var shift:=minf(3.43,4.27-(length-cursor))
			var toward_end:Vector2=path.sample_baked(length)-now
			var facing:=Vector2(-actor.global_basis.z.x,-actor.global_basis.z.z)
			if absf(facing.angle_to(toward_end))<.32 and not actor.test_move(actor.global_transform,Vector3(toward_end.x,0.,toward_end.y),null,.003):
				# After turning into the gap the car may already point at
				# the goal. Reversing here drives it back across the kerb.
				bay_exit=true
				backed_from_bay=true
				print("BAY_ALIGNED ",row[0]," ",i," ",centre)
			elif _back_off_clear(actor,shift):
				back_to=cursor-shift
				reversed_to=cursor
				backed_from_bay=true
				print("BAY_REVERSE ",row[0]," ",i," ",centre," ",shift)
			else:
				# The rear overhang can still be alongside a passing car
				# when its nose has already cleared the merge.
				if i%30==0:print("BAY_OCCUPIED ",row[0]," ",i," ",centre," ",shift)
				_release()
				Input.action_press("jump")
				continue
		if back_to>=0.:
			_release()
			var shift_left:=cursor-back_to
			var rear:=Vector2(actor.global_basis.z.x,actor.global_basis.z.z)
			var preview:Vector2=now+rear*(.12+m.speed*m.speed/5.)
			var margin:float=preview.distance_to(path.sample_baked(_progress(path,preview,cursor)))
			if waiting_gap or shift_left<=.11 or margin>=3.0 or not _back_off_clear(actor,minf(.38,shift_left)):
				Input.action_press("jump")
				if absf(m.speed)<.03:
					back_to=-1.
					print("BAY_BRAKED ",row[0]," ",i," ",centre)
			elif m.speed> -1.03:Input.action_press("backward")
			continue
		if waiting_gap:
			waited_for_gap+=1
			_release()
			if mode==1:
				Input.action_press("jump")
				# Keep the front wheels following the bend as speed drops.
				# Releasing steering while braking sends the car tangentially
				# out of the bay on the outside of a tight radius.
				if cross>2.48 and absf(lane)>2.35 and m.speed>.4:
					var bay_target:Vector2=target+Vector2(-axis.y,axis.x)*signf(lane)*2.49
					var toward:Vector2=bay_target-now
					var steer_error:=angle_difference(actor.rotation.y,atan2(-toward.x,-toward.y))
					if absf(steer_error)>.02:
						Input.action_press("left" if steer_error>0. else "right",minf(.65,absf(steer_error)*2.))
			elif mode==2:Input.action_press("backward")
			continue
		var track:=0. if bay_exit else lane
		if mode==1 and absf(track)>2.65 and cross>2.48:
			track=signf(track)*lerpf(2.78,2.38,smoothstep(2.48,2.95,cross))
		# A constant kerb offset pinches the inside of a bend. Preview
		# the incoming and outgoing tangents before winding on steering.
		var inner_bend:=0.
		if mode==1 and absf(lane)>1.4 and length>4. and cursor>1.:
			var prior:Vector2=path.sample_baked(cursor)-path.sample_baked(maxf(0.,cursor-3.))
			var future:Vector2=path.sample_baked(minf(length,cursor+8.))-path.sample_baked(minf(length-.8,cursor+6.))
			inner_bend=smoothstep(.22,.58,prior.angle_to(future)*signf(lane))
			track=lerpf(lane,signf(lane)*1.32,inner_bend)
		if loop_road and lane==0.:track=.93*loop_side
		# With 2.8 m of lateral travel and a 2.24 m wheelbase, winding
		# off the steering over 6 m can overshoot the final junction.
		var align_distance:=9. if local_side!=0. or (mode==1 and absf(lane)>=2.16) else 6.
		var centering:=smoothstep(.55,align_distance,length-cursor)
		var late_bay:bool=mode==1 and lane>2.65 and centering<1. and cross<2.42 and _oncoming(actor,axis,false,44.)
		if late_bay:
			# The same horizon as lane selection avoids a sudden switch
			# from centering to a full-width dodge at the stop line.
			centering=1.
		target+=Vector2(-axis.y,axis.x)*track*centering
		if mode!=1 and not road and length-cursor>3.1 and not climbing:
			var jam:=i-last_move
			# Keep the signed detour through both pivots. A rider may take
			# two seconds to yield to someone crossing the same opening.
			var pass_budget:=290 if mode==2 and m.avoidance_requests>0 else 180
			var front_blocked:bool=shared_start and i==0 and traffic_wait>=wait_limit and _start_occupied(centre,yaw,mode,true)
			if (jam>=58 or front_blocked) and i-pass_at>pass_budget and i%8==0 and (mode==0 or ((m.avoidance_requests>0 or m.collisions>0) and m.grounded)):
				var bypass:=_passing_point(actor,path,cursor,axis,lane)
				var away:=_vehicle_clearance(actor,axis,path.sample_baked(cursor+1.5)) if mode==0 else Vector2.ZERO
				if mode==2 and not bypass.is_empty() and m.avoidance_requests>0 and absf(lane)>=.85:
					var speed_side:=Vector2(actor.velocity.x,actor.velocity.z).dot(Vector2(-axis.y,axis.x))
					if speed_side*signf(lane)>.36 and float(bypass.lane)*lane<0.:
						# Continue a successful lateral movement instead
						# of turning back into the approaching pedestrian.
						bypass={}
				if not bypass.is_empty():
					pass_at=i
					pass_until=cursor+2.67
					pass_lane=bypass.lane
					side_target=bypass.target
					retreat=now+away if away!=Vector2.ZERO else Vector2.INF
					turning_from_vehicle=retreat.is_finite() or front_blocked
					if retreat.is_finite():print("WALK_BACK ",row[0]," ",i," ",now," ",retreat)
					sidestepping=true
					detouring=false
					pivoting=false
					pivot_start=-260
					print("BYPASS ",row[0]," ",row[2]," ",i," ",centre," toward ",side_target," lane ",pass_lane)
			if i-pass_at<pass_budget+24 and cursor<pass_until:
				if side_target.distance_to(now)<.27 or i-pass_at>pass_budget-45:sidestepping=false
				target=side_target if sidestepping else path.sample_baked(cursor+lead)+Vector2(-axis.y,axis.x)*pass_lane
				if retreat.is_finite():
					if now.distance_to(retreat)<.086 or i-pass_at>59:retreat=Vector2.INF
					else:target=retreat
		if mode!=1 and i%30==0 and i-last_move>35:_nearby_people(actor,target,row,i)
		if mode==2 and m.grounded and m.avoidance_requests>0 and not pivoting:
			if i%6==0:
				yielding_to_walker=_rider_obstructed(actor)
				if not yielding_to_walker:pedestrian_pause=0
			# An active escape goal is not proof the slow walker has
			# cleared the wheels. Test the actual chassis before pushing.
			if yielding_to_walker and pedestrian_pause>=120 and absf(m.speed)<.13:
				var seek:=_skate_detour(path,centre,target)
				if now.distance_to(seek)>.8:
					detour=seek
					detouring=true
				elif i-last_move<262:
					_release()
					Input.action_press("backward")
					continue
			if yielding_to_walker and pedestrian_pause<120:
				pedestrian_pause+=1
				_release()
				Input.action_press("backward")
				continue
		var tall_contact:=false
		if mode==2 and m.grounded and m.collisions>0 and i-last_move>=18 and not climbing:
			tall_contact=actor.test_move(actor.global_transform.translated(Vector3.UP*.205),-actor.global_basis.z*.38,null,.002)
			# A full rear-truck pivot through a hairpin can take up to 100
			# frames. Replanning sooner alternates left/right against a wall.
			if tall_contact and absf(m.speed)<.08 and i-pivot_start>=100 and (i-last_move-18)%36==0:
				# A pedestrian may have moved into the previous detour.
				# Stand on the rear axle, reassess, and find a clear route.
				pivot_start=-260
				pivoting=false
				detouring=false
		if mode==2 and m.grounded and not detouring and not pivoting and not climbing:
			var retry:bool=m.collisions>0 and i-last_move>=18 and (i-last_move-18)%24==0
			var approach:=false
			if i%6==0 and length-cursor>2. and absf(m.grade)<.16:
				# Check shoulder clearance early enough to go around tall
				# planters, railings and posts. Kerbs are handled below.
				var forecast:Vector2=(target-now).limit_length(.94)
				approach=actor.test_move(actor.global_transform.translated(Vector3.UP*.31),Vector3(forecast.x,0.,forecast.y),null,.002)
			if retry and not approach:
				var probe:Vector2=(target-now).limit_length(.65)
				approach=actor.test_move(actor.global_transform.translated(Vector3.UP*.31),Vector3(probe.x,0.,probe.y),null,.002)
			if approach:
				# At the edge of an arcade the elevated capsule can graze
				# the lintel even though there is a clear landing ahead.
				# Prefer a direct ollie when a low lip and a free standing
				# volume are both measured along the actual line of travel.
				var direction:Vector2=(target-now).normalized()
				for d in [.34,.56,.79,.98]:
					var over:Vector3=centre+Vector3(direction.x,0.,direction.y)*float(d)
					var lip_contact=m._floor(over,actor,.32,.44)
					if lip_contact.is_empty():continue
					var ledge:float=lip_contact.position.y-centre.y
					if ledge>.032 and ledge<.24 and m._board_clear(lip_contact.position):
						var torso:=Vector3.UP*.85
						if m._ray(centre+torso,over+torso,actor,7).is_empty():
							approach=false
							break
			if approach:
				detour=_skate_detour(path,centre,target)
				detouring=now.distance_to(detour)>.8
		if detouring:
			if now.distance_to(detour)<.41 or cross>2.76:detouring=false
			else:target=detour
		# A kickturn moves the capsule around its rear axle. Keep the
		# chosen line until the rider rolls off so small pivot motions
		# cannot alternate two different aims at the same corner.
		if mode==2 and i-pivot_start<128 and now.distance_to(pivot_from)<.33 and pivot_target.distance_to(now)>.27:
			target=pivot_target
		if mode==0 and (length-cursor<5.4 or not foot_turns.is_empty()) and not waiting_gap:
			if not walked_turn and foot_turns.is_empty() and i-last_move>80 and i%40==0 and _city_traffic(actor,4.,true):
				foot_turns=_parked_crossing(actor,path)
				if not foot_turns.is_empty():print("FOOT_CLEAR ",row[0]," ",i," ",foot_turns)
			if not foot_turns.is_empty() and now.distance_to(foot_turns[0])<.193:
				# Only actual movement through an ordered, never repeated
				# corner can count while walking around a parked vehicle.
				if foot_turns.size()<4 and foot_turns.size()>1:last_move=i
				walked_turn=true
				foot_turns.pop_front()
			if not foot_turns.is_empty():target=foot_turns[0]
		var to:=target-now
		var desired:=atan2(-to.x,-to.y)
		var current:float=actor.rotation.y if mode!=0 else player.rig.rotation.y
		var error:=angle_difference(current,desired)
		_release()
		if mode==0:
			var look:=InputEventMouseMotion.new()
			look.screen_relative=Vector2(-clampf(error,-.16,.16)/player.rig.sensitivity,0.)
			look.relative=look.screen_relative
			# Headless display drivers cannot capture the mouse. Route the
			# same screen delta to the production camera look handler.
			player.rig.look(look.screen_relative)
			if (not foot_turns.is_empty() or (turning_from_vehicle and sidestepping and i-pass_at<75)) and absf(error)>.28:continue
			Input.action_press("forward")
			if i-last_move>=27 and (i-last_move-27)%76==0 and player.is_on_floor():
				# Do not jump on top of a passing pedestrian or a vehicle.
				# Only a low static rise with clear headroom warrants jumping.
				var landing:=Vector3(to.x,0.,to.y).normalized()
				var high_probe:=actor.global_transform.translated(Vector3.UP*.43)
				if not _city_traffic(actor,1.96) and not actor.test_move(high_probe,landing*.72,null,.003):
					Input.action_press("jump")
		else:
			if absf(error)>.008:
				Input.action_press("left" if error>0. else "right",clampf(absf(error)*2.,.05,1.))
			var desired_speed:=lerpf(4.5,1.45,smoothstep(.15,.80,absf(error)))
			if inner_bend>.0:desired_speed=minf(desired_speed,lerpf(4.5,2.4,inner_bend))
			if mode==2 and length-cursor>3.:
				var turn:=path.sample_baked(minf(length,cursor+5.2))-path.sample_baked(cursor+2.6)
				if absf(axis.angle_to(turn))>.37:desired_speed=minf(desired_speed,1.8)
			if mode==2 and (absf(track)>1.6 or cross>1.55):
				desired_speed=minf(desired_speed,2.1)
			if detouring:desired_speed=minf(desired_speed,1.6)
			if late_bay:desired_speed=minf(desired_speed,1.86)
			# On winding ways a shorter line through the bends can leave
			# travel to make up. Slow down before the final turning point.
			var closing:bool=mode==2 and length-cursor<7. and cursor-measured>.83
			if closing:desired_speed=minf(desired_speed,lerpf(.88,3.8,smoothstep(.35,6.6,length-cursor)))
			# Complete a kickturn before pushing off. Near the threshold,
			# alternating brake and push would keep resetting the push.
			if pivoting and absf(error)<.17:pivoting=false
			if mode==2 and not pivoting and (absf(error)>.73 or (m.speed<.40 and absf(error)>.35)):
				pivoting=true
				pivot_target=target
				pivot_from=now
				pivot_start=i
			var kickturn:=pivoting
			# Stop backward roll before a push-off. Otherwise an ollie on a
			# sloped curb takes the rider further away from the destination.
			var stop_roll:bool=mode==2 and m.grounded and ((climbing and m.speed<-.065) or (m.speed<-.16 and m.collisions>0 and i-last_move>=22 and i-last_jump>=34))
			if kickturn or stop_roll:Input.action_press("backward")
			elif m.speed<desired_speed:Input.action_press("forward")
			elif m.speed>desired_speed+(.25 if closing else 1.):Input.action_press("backward")
			if arriving and length-cursor<8.:
				var available:float=length-cursor-preload("res://v660/models.gd").dimensions(0).z*.5-.19
				if available<.025 or m.speed>sqrt(maxf(0.,available)*4.6):
					Input.action_release("forward")
					Input.action_press("jump")
			if mode==1 and (_side_approach(actor,m.speed) or _brake_distance(actor,m.speed) or (length-cursor<11.5 and absf(lane)>2.65 and not _turn_clearance(actor,m.speed))):
				Input.action_release("forward")
				Input.action_press("jump")
				brake_ticks+=1
				if brake_ticks%120==1:
					print("BRAKE_HOLD ",row[0]," ",i," ",centre," side ",_hold_for_crosser," forward ",_brake_distance(actor,m.speed)," lane ",lane)
					for manager in m.traffic_priority.controllers:
						for entry in manager.vehicles:
							if entry.node.global_position.distance_to(centre)<15.:print("BRAKE_NEAR ",entry.node.name," ",actor.to_local(entry.node.global_position)," ",entry.speed)

			if mode==2 and m.grounded:
				var lookahead:=clampf(.30+m.speed*.17,.38,1.28)
				var ahead:Vector3=centre-actor.global_basis.z*lookahead
				var lip:=climbing
				for side in [0.,-.16,.16]:
					var rise=m._floor(ahead+actor.global_basis.x*side,actor,.49,.5)
					if not rise.is_empty() and rise.position.y-centre.y>maxf(.022,.035+tan(m.grade)*lookahead):
						lip=true
						break
				# Pulse once. Repeating action_press every tick would move
				# Godot's just-pressed frame ahead until after the collision.
				if not tall_contact and not kickturn and not stop_roll and i-last_jump>=34 and ((lip and m.speed>1. and absf(error)<.58) or (i-last_move>=22 and m.collisions>0) or (climbing and absf(error)<.33 and i-last_move>=12)):
					Input.action_press("jump")
					last_jump=i
	var frontage:={}
	if problem!="":
		var actor:CharacterBody3D=player if m.mode==0 or not is_instance_valid(m.body) else m.body
		var point:=actor.global_position
		var traffic:=PhysicsShapeQueryParameters3D.new()
		var traffic_range:=SphereShape3D.new()
		traffic_range.radius=4.5
		traffic.shape=traffic_range
		traffic.transform=actor.global_transform
		traffic.collision_mask=2
		for info in actor.get_world_3d().direct_space_state.intersect_shape(traffic,16):
			print("NEIGHBOR ",info.collider.get_path()," ",info.collider.global_position)
		if mode!=1 and mode==m.mode and problem=="STUCK" and length-best<.5:
			frontage=_frontage(point,path.sample_baked(length),mode,measured,length)
			if not frontage.is_empty():
				frontage.rest_frames=still_ticks
				frontage.candidate=frontage.candidate and still_ticks>=20
		var v:=path.sample_baked(minf(best+1.5,length))-now
		var d:=Vector3(v.x,0.,v.y).normalized()
		for j in [0.09,.20,.36,.5,.75,1.,1.5,2.,3.,5.,8.]:
			var q=PhysicsRayQueryParameters3D.create(point+Vector3.UP*j,point+Vector3.UP*j+d*2.)
			q.exclude=[actor.get_rid()]
			var hit=actor.get_world_3d().direct_space_state.intersect_ray(q)
			if not hit.is_empty():print("WALL ",j," ",hit.collider.get_path()," ",hit.position," ",hit.normal)
		for j in 17:
			var start=point+d*(j*.16)
			var q=PhysicsRayQueryParameters3D.create(start+Vector3.UP*5.,start-Vector3.UP*3.)
			q.exclude=[actor.get_rid()]
			var hit=actor.get_world_3d().direct_space_state.intersect_ray(q)
			if not hit.is_empty():print("GROUND ",j," ",hit.collider.get_path()," ",hit.position," ",hit.normal)
	_release()
	trace.close()
	if not reached and problem=="":problem="TIMEOUT"
	if problem!="":fails+=1
	var rec={"id":row[0],"street":row[1],"mode":row[2],"status":"PASS" if reached else "FAIL",
		"issue":problem,"terminal_contact":terminal,"bumper":bumper,"frontage":frontage,"last_collider":wall,"trace":file,"furthest_m":best,"length_m":length,
		"distance_m":measured,"start_offset_m":start_offset,"traffic_wait_ticks":traffic_wait,"gap_wait_ticks":waited_for_gap,
		"deferred_entries":m.traffic_priority.get("delayed_entries"),"traffic_brake_ticks":brake_ticks,"max_lateral_m":lateral,"ticks":ticks,"end":[now.x,now.y],"contacts":m.collisions,
		"quality":a.city.settings.values.quality,"renderer":RenderingServer.get_current_rendering_method()}
	report.store_line(JSON.stringify(rec))
	report.flush()
	print("STREET ",JSON.stringify(rec))
