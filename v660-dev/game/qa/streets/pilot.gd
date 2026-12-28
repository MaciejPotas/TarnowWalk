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

func _oncoming(actor:CharacterBody3D,axis:Vector2,joining:=false) -> bool:
	var q:=PhysicsShapeQueryParameters3D.new()
	var shape:=SphereShape3D.new()
	shape.radius=32.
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
		for part in other.get_children():
			if part is CollisionShape3D and part.shape is BoxShape3D:return true
	return false

func _parked_ahead(actor:CharacterBody3D) -> bool:
	for parked in m.cars:
		if parked==actor:continue
		var d:=actor.to_local(parked.global_position)
		if d.z<0. and d.z>-12.5 and absf(d.y)<1.65 and absf(d.x)<2.35:return true
	return false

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
	if local_side!=0.:
		prefer=local_side*(2.45 if not narrow else 2.16)
	if not narrow and absf(current)>1.7 and _parked_ahead(ref):prefer=0.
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
		var reward:float=-absf(lane-prefer)*(.89 if prefer!=0. else .4)-absf(lane-current)*.25
		# Do not dive into the oncoming lane to pass a moving vehicle.
		# Wait for right-of-way while braking on the normal driver input.
		if not narrow and prefer*lane<0.:reward-=4.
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
func _park_free(p:Vector3,yaw:float,driven:CharacterBody3D=null) -> bool:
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
	return player.get_world_3d().direct_space_state.intersect_shape(q,1).is_empty()

func _start_occupied(p:Vector3,yaw:float,mode:int) -> bool:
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
	if mode==1:
		# Wait for an oncoming vehicle to cross the junction before
		# leaving the kerb, including traffic approaching at an angle.
		var ahead:=Vector3.FORWARD.rotated(Vector3.UP,yaw)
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

func _route(row):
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
	if not is_finite(h):h=a.city.floor_at(p,p.y,5.)
	var problem:=""
	if is_finite(h):p.y=h
	else:problem="NO_GROUND"
	var traffic_wait:=0
	var wait_limit:=720 if mode==1 else 240
	while traffic_wait<wait_limit and _start_occupied(p,yaw,mode):
		if mode==1 and traffic_wait%60==0:
			# The previous run may have left its walker in the live lane.
			# Stage the driver by the kerb while waiting to pull out.
			if traffic_wait==0:
				for side in [4.1,-4.1,3.8,-3.8]:
					var refuge:Vector3=p+Vector3.RIGHT.rotated(Vector3.UP,yaw)*float(side)
					var floor_y=a.city.floor_at(refuge,p.y,1.1)
					if not is_finite(floor_y):continue
					refuge.y=floor_y
					var query:=PhysicsShapeQueryParameters3D.new()
					var shape:=CapsuleShape3D.new()
					shape.radius=.36
					shape.height=1.86
					query.shape=shape
					query.collision_mask=7
					query.transform=Transform3D(Basis.IDENTITY,refuge+Vector3.UP*.99)
					query.exclude=[player.get_rid()]
					if not player.get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():continue
					player.restart_at(refuge+Vector3.UP*.055,yaw,0.)
					break
			for c in a.city.get_children():
				if c.get_script()==null or c.get_script().resource_path!="res://citylife/traffic.gd":continue
				for v in c.vehicles:
					if v.node.global_position.distance_to(p)<24.:
						print("LANE_WAIT ",row[0]," ",traffic_wait," ",v.node.global_position," ",v.speed," ",v.s," driver ",player.global_position)
		await tree.physics_frame
		traffic_wait+=1
	# A marked street can meet a narrower pedestrian bridge. Find a
	# collision-free initial parking pose before creating the first car.
	# Avoid relying on physics depenetration to push the vehicle clear.
	var start_offset:=0.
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
		for step in [.24,.46,.64]:
			var q:Vector3=p+Vector3.FORWARD.rotated(Vector3.UP,yaw)*step
			var contact=m._floor(q,m.board,.36,.48)
			if not contact.is_empty() and m._standing_space(contact.position):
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
	var recorded_contacts:=0
	var contact_path:=""
	var bumper_start:=-1
	var stopped_samples:=[]
	var reached:=false
	var tolerance:=minf(.98,length*.065)
	var limit:=int(660.+length*95.)
	for i in limit:
		if problem!="":break
		await tree.physics_frame
		ticks=i
		var actor:CharacterBody3D=player if m.mode==0 or not is_instance_valid(m.body) else m.body
		var centre:=actor.global_position
		now=Vector2(centre.x,centre.z)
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
				if owner_node!=null:contact_path=str(owner_node.get_path())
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
			if i-last_move>780 or (not waiting_gap and i-released_gap>90 and not _city_traffic(actor,4.6 if road else 2.3)):problem="STUCK"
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
		if i%10==0 and (mode!=2 or (m.grounded and not pivoting and not detouring)):
			# A shared street may cross a live motor route at its final
			# junction. Stay on the shoulder until the crossing clears.
			var mixed:bool=mode==0 and length-cursor<18. and row.size()>4 and row[4]=="living_street" and _city_traffic(actor,30.,true)
			var next_lane:=_corridor(path,cursor,lane,road or mixed,arriving)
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
			waiting_gap=(road or mixed) and (waiting_gap or merging) and _oncoming(actor,axis,mode==1 and length-cursor<merge_distance)
			if had_gap_brake and not waiting_gap:released_gap=i
			if not waiting_gap:lane=next_lane
		if waiting_gap:
			waited_for_gap+=1
			_release()
			if mode==1:Input.action_press("jump")
			elif mode==2:Input.action_press("backward")
			continue
		var track:=lane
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
		if mode==1 and lane>2.65 and centering<1. and cross<2.42 and _oncoming(actor,axis):
			centering=1.
		target+=Vector2(-axis.y,axis.x)*track*centering
		var tall_contact:=false
		if mode==2 and m.grounded and m.collisions>0 and i-last_move>=18:
			tall_contact=actor.test_move(actor.global_transform.translated(Vector3.UP*.205),-actor.global_basis.z*.38,null,.002)
			# A full rear-truck pivot through a hairpin can take up to 100
			# frames. Replanning sooner alternates left/right against a wall.
			if tall_contact and absf(m.speed)<.08 and i-pivot_start>=100 and (i-last_move-18)%36==0:
				# A pedestrian may have moved into the previous detour.
				# Stand on the rear axle, reassess, and find a clear route.
				pivot_start=-260
				pivoting=false
				detouring=false
		if mode==2 and m.grounded and not detouring and not pivoting:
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
			Input.action_press("forward")
			if i-last_move==27 and player.is_on_floor():Input.action_press("jump")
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
			var stop_roll:bool=mode==2 and m.grounded and m.speed<-.16 and m.collisions>0 and i-last_move>=22 and i-last_jump>=34
			if kickturn or stop_roll:Input.action_press("backward")
			elif m.speed<desired_speed:Input.action_press("forward")
			elif m.speed>desired_speed+(.25 if closing else 1.):Input.action_press("backward")
			if arriving and length-cursor<8.:
				var available:float=length-cursor-preload("res://v660/models.gd").dimensions(0).z*.5-.19
				if available<.025 or m.speed>sqrt(maxf(0.,available)*4.6):
					Input.action_release("forward")
					Input.action_press("jump")
			if mode==1 and _brake_distance(actor,m.speed):
				Input.action_release("forward")
				Input.action_press("jump")
				brake_ticks+=1
			if mode==2 and m.grounded:
				var lookahead:=clampf(.30+m.speed*.17,.38,1.28)
				var ahead:Vector3=centre-actor.global_basis.z*lookahead
				var lip:=false
				for side in [0.,-.16,.16]:
					var rise=m._floor(ahead+actor.global_basis.x*side,actor,.49,.5)
					if not rise.is_empty() and rise.position.y-centre.y>maxf(.022,.035+tan(m.grade)*lookahead):
						lip=true
						break
				# Pulse once. Repeating action_press every tick would move
				# Godot's just-pressed frame ahead until after the collision.
				if not tall_contact and not kickturn and not stop_roll and i-last_jump>=34 and ((lip and m.speed>1. and absf(error)<.58) or (i-last_move>=22 and m.collisions>0)):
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
