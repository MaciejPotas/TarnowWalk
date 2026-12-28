extends Node
var a
var m
var tree
var trace
var passed := 0
var failed := 0
var frame := 0
var route := "controls"

func _expect(condition:bool,what:String):
	if condition:
		print("PASS ",what)
		passed += 1
	else:
		print("FAIL ",what," ",m.telemetry())
		failed += 1

func _frames(n:int):
	for i in n:
		await tree.physics_frame
		var d:Dictionary = m.telemetry()
		d.tick = frame
		d.route = route
		d.fps = Engine.get_frames_per_second()
		trace.store_line(JSON.stringify(d))
		frame += 1

func _key(k:int):
	for press in [true,false]:
		var e := InputEventKey.new()
		e.pressed = press
		e.keycode = k
		e.physical_keycode = k
		Input.parse_input_event(e)
		await _frames(2)

func _hold(action:String,n:int):
	Input.action_press(action)
	await _frames(n)
	Input.action_release(action)

func run(env):
	a = env
	process_mode = PROCESS_MODE_ALWAYS
	tree = get_tree()
	var idx := 0
	var run_id := "test"
	var asphalt := "--asphalt" in OS.get_cmdline_user_args()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--model="): idx = int(arg.trim_prefix("--model="))
		if arg.begins_with("--motion-id="): run_id = arg.trim_prefix("--motion-id=")
	trace = FileAccess.open(OS.get_executable_path().get_base_dir().path_join(run_id+".jsonl"),FileAccess.WRITE)
	for i in 12: await tree.process_frame
	var world = a.city.get_parent()
	world.get_node("Interface").choose_start(false)
	if "--meeting" in OS.get_cmdline_user_args():
		await _meeting(idx)
		_finish()
		return
	if "--crowd" in OS.get_cmdline_user_args():
		await _crowd(idx)
		_finish()
		return
	if "--contacts" in OS.get_cmdline_user_args():
		await _actor_layers()
	a.city.settings.values.traffic = 0
	a.city.settings.values.quality = 2
	a.city.apply(true)
	for i in 10: await tree.physics_frame
	if "--bench" in OS.get_cmdline_user_args():
		await _bench()
		_finish()
		return
	if "--contacts" in OS.get_cmdline_user_args():
		await _encounters(idx)
		_finish()
		return
	if "--routes" in OS.get_cmdline_user_args():
		await _routes(idx)
		_finish()
		return
	m = load("res://v660/mobility.gd").new()
	world.add_child(m)
	var p := Vector3(-85.5815,-2.5489,49.0538)
	var yaw := -1.060
	if asphalt:
		p = Vector3(-359.425,-9.846,209.715)
		yaw = -.964
	var park := p+Vector3.FORWARD.rotated(Vector3.UP,yaw)*21.
	m.setup(a,[[p.x,p.y,p.z,yaw,idx],[park.x,park.y+.54,park.z,yaw,(idx+1)%8]])
	# Initial condition only. All travel uses the normal game controls.
	a.walker.restart_at(p-Vector3.RIGHT.rotated(Vector3.UP,yaw)*1.62+Vector3.UP*.1,yaw,0.)
	m.start(0)
	await _frames(15)
	_expect(a.walker.is_on_floor(),"walker ground")
	await _key(KEY_E)
	_expect(m.mode==1 and m.car_model==idx,"E enter model")
	if m.mode!=1:
		_finish()
		return
	await _key(KEY_L)
	_expect(m.lights and m.body.get_child(0).get_node("shell/Light0").visible,"headlights")
	await _key(KEY_C)
	_expect(m.cockpit and get_viewport().get_camera_3d()==m.camera,"cockpit")
	await _key(KEY_C)
	_expect(not m.cockpit,"chase")
	await _hold("forward",100)
	_expect(m.speed>2. and m.body.global_position.distance_to(p)>2.,"accelerate")
	_expect(m.grounded and m.surface==("asfalt" if asphalt else "bruk"),"asphalt" if asphalt else "setts")
	var prev:float = m.speed
	await _frames(12)
	_expect(m.speed>1. and m.speed<prev,"coast")
	await _hold("jump",80)
	_expect(absf(m.speed)<.04,"handbrake")
	await _hold("backward",45)
	_expect(m.speed<-.6,"reverse")
	await _hold("jump",48)
	await _key(KEY_E)
	_expect(m.mode==0 and a.walker.visible and a.walker.collision_layer!=0,"exit")
	await _key(KEY_E)
	_expect(m.mode==1,"re-enter")
	await _key(KEY_E)
	await _frames(8)
	_expect(m.mode==0,"exit twice")
	await _key(KEY_B)
	_expect(m.mode==2 and m.board.visible,"skate")
	await _hold("forward",80)
	_expect(m.speed>.7,"push")
	prev = m.speed
	await _frames(18)
	_expect(m.speed>0. and m.speed<prev,"board inertia")
	await _hold("jump",6)
	_expect(not m.grounded and m.vertical>0.,"ollie")
	await _frames(38)
	_expect(m.grounded,"land")
	var board_yaw:float = m.body.rotation.y
	await _hold("left",16)
	_expect(m.body.rotation.y > board_yaw+.02,"board steer")
	await _key(KEY_C)
	_expect(m.cockpit and not m.rider.visible,"board camera")
	await _hold("backward",60)
	_expect(absf(m.speed)<.04,"board brake")
	await _key(KEY_B)
	_expect(m.mode==0 and not m.board.visible and not m.board.collision_layer and m.cars.size()==2,"dismount")
	await _key(KEY_B)
	_expect(m.mode==2,"mount twice")
	await _key(KEY_B)
	_expect(m.mode==0,"back on foot")
	# Start a fresh car route at the nearest parked model, no position changes
	# during the drive. The second car stays stationary as a physical obstacle.
	m.start(1)
	await _frames(4)
	_expect(m.car_model==idx,"nearest vehicle")
	await _hold("forward",60)
	var theta:float = m.body.rotation.y
	await _hold("left",14)
	_expect(m.body.rotation.y>theta+.02,"steer left")
	theta=m.body.rotation.y
	await _hold("right",32)
	_expect(m.body.rotation.y<theta-.01,"steer right")
	await _key(KEY_R)
	_expect(m.speed==0. and m.recoveries==1,"restore from route")
	var n:int = m.collisions
	await _hold("forward",280)
	_expect(m.collisions>n and m.last_hit==str(m.cars[1].name),"car collision")
	_expect(m.body.global_position.distance_to(m.cars[1].global_position)>3.,"no overlap")
	await _key(KEY_R)
	_expect(m.speed==0. and m.recoveries==2 and m.body.global_position.distance_to(park)>5.,"recover from blockage")
	await _hold("jump",40)
	_expect(absf(m.grade)>.005 and absf(m.speed)<.01,"park on grade")
	await _key(KEY_E)
	await _frames(5)
	await _key(KEY_B)
	_expect(m.mode==2,"skate after car exit")
	await _key(KEY_B)
	await _key(KEY_E)
	_expect(m.mode==1,"car after skate")
	await _key(KEY_E)
	await _key(KEY_B)
	_expect(m.mode==2,"skate car walk skate sequence")
	if m.mode==2:
		Input.action_press("backward")
		await _frames(5)
		var rear:Vector3=m.body.to_global(Vector3(0.,0.,.183))
		var initial:float=m.body.rotation.y
		await _hold("left",43)
		_expect(angle_difference(initial,m.body.rotation.y)>.54 and m.hull_pitch>.08,"kickturn lifts front axle")
		var after:Vector3=m.body.to_global(Vector3(0.,0.,.183))
		_expect(Vector2(rear.x,rear.z).distance_to(Vector2(after.x,after.z))<.035,"kickturn anchors rear axle")
		Input.action_release("backward")
		await _frames(17)
		_expect(absf(m.hull_pitch)<.005,"front axle returns")
	_finish()

# Each scenario starts from a fresh parked car or stationary skateboard.
# No transform writes are made by the test between start and observation.
func _case(label:String,idx:int,p:Vector3,yaw:float):
	if is_instance_valid(m):
		m.start(0)
		m.queue_free()
		await tree.process_frame
	route = label
	a.walker.restart_at(p+Vector3.UP*.1,yaw,0.)
	m = load("res://v660/mobility.gd").new()
	a.city.get_parent().add_child(m)
	var spaces := [[p.x,p.y,p.z,yaw,idx]] if idx>=0 else []
	m.setup(a,spaces)
	m.start(1 if idx>=0 else 2)
	await _frames(5)
	_expect(m.mode==(1 if idx>=0 else 2),label+" start")

func _routes(idx:int):
	await _case("Rynek U-turn",idx,Vector3(215.,6.97,-90.),0.)
	var heading:float = m.body.rotation.y
	await _hold("forward",80)
	Input.action_press("left")
	for i in 315:
		if m.speed < 2.85:
			Input.action_press("forward",.64)
		if m.speed > 3.55:
			Input.action_release("forward")
		if absf(angle_difference(heading,m.body.rotation.y)) > 3.04:
			break
		await _frames(1)
	Input.action_release("left")
	Input.action_release("forward")
	_expect(absf(angle_difference(heading,m.body.rotation.y)) > 3.04 and m.collisions==0,"U-turn without contact")
	var anchor := Vector3(-359.425,-9.846,209.715)
	var axis := Vector3.FORWARD.rotated(Vector3.UP,.608)
	var prev_mat := ""
	for s in range(-100,101):
		var h = m._floor(anchor+axis*s*.10,m.body,1.,1.)
		if h.is_empty():continue
		if str(h.collider.name)!=prev_mat:
			print("SECTION ",s," ",h.position," ",h.collider.name)
			prev_mat = str(h.collider.name)
	await _case("Asphalt crossing",idx,anchor,.608)
	var finishes := {}
	Input.action_press("forward")
	for i in 240:
		finishes[m.surface]=true
		await _frames(1)
		if m.collisions > 0:break
	Input.action_release("forward")
	print("FINISHES ",finishes," ",m.telemetry())
	_expect(absf(m.curb)>.02,"wheel on kerb")
	_expect(finishes.has("śnieg") and finishes.has("asfalt"),"from asphalt to snow")
	await _case("Krakowska wall",idx,Vector3(-30.5,-.88,18.05),-2.63)
	await _hold("forward",190)
	_expect(m.collisions>0 and "wall" in m.last_hit.to_lower() and m.speed<.5,"facade collision")
	await _case("Skateboard kerb",-1,anchor,.608)
	await _hold("forward",240)
	print("CURB ",m.telemetry())
	_expect(m.collisions>0 and "kerb" in m.last_hit.to_lower(),"skateboard vs kerb")
	await _case("Skateboard hop",-1,anchor,.608)
	Input.action_press("forward")
	for i in 165:
		if m.travel>1.47:break
		await _frames(1)
	await _hold("jump",5)
	_expect(not m.grounded,"jump before kerb")
	await _frames(34)
	Input.action_release("forward")
	_expect(m.grounded and m.travel>2.50 and m.collisions==0,"land on raised pavement")
	await _case("Skateboard wall",-1,Vector3(-30.5,-.88,18.05),-2.63)
	await _hold("forward",265)
	_expect(m.collisions>0 and m.speed<.5,"skateboard obstacle")
	await _case("Krakowska cruise",idx,Vector3(-32.,-.86,17.46),-1.071)
	for dz in range(-18,10):
		var origin := Vector3(-32.,-.94,19.86+dz*.4)
		var orientation := Basis(Vector3.UP,-1.071)
		var t := Transform3D(orientation,origin)
		var length := 0.
		var free:bool = m._pose_clear(t)
		while free and length<50.:
			length += .5
			t.origin = origin-orientation.z*length + Vector3.UP*length*.0255
			free = m._pose_clear(t)
		print("CLEAR ",origin," ",length)
	Input.action_press("forward")
	for i in 420:
		if m.travel > 37.0 or m.collisions > 0: break
		await _frames(1)
	Input.action_release("forward")
	_expect(m.travel>37. and m.collisions==0,"Krakowska through intersection")

func _actor_layers():
	for i in 45:await tree.physics_frame
	var layers:={}
	for item in a.city.find_children("*","CollisionObject3D",true,false):
		var key:=str(item.collision_layer,"/",item.collision_mask)
		if not layers.has(key):layers[key]=[str(item.get_path()),0]
		layers[key][1]+=1
	print("CITYLIFE ",layers," player ",a.walker.collision_layer,"/",a.walker.collision_mask)

func _encounters(idx:int):
	var p:=Vector3(-85.5815,-2.5489,49.0538)
	var yaw:=-1.060
	var d:=Vector3.FORWARD.rotated(Vector3.UP,yaw)
	for model in [idx,-1]:
		for layer in [2,4]:
			var label:=str("ActorLayer",layer,"m",model)
			await _case(label,model,p,yaw)
			var obstacle:=StaticBody3D.new()
			obstacle.name=label
			obstacle.collision_layer=layer
			obstacle.collision_mask=0
			var shape:=CollisionShape3D.new()
			var bounds:=BoxShape3D.new()
			bounds.size=Vector3(.66,1.64,.70)
			shape.shape=bounds
			obstacle.add_child(shape)
			a.city.add_child(obstacle)
			obstacle.global_position=p+d*6.+Vector3.UP*.92
			obstacle.rotation.y=yaw
			await _frames(3)
			await _hold("forward",203)
			_expect(m.collisions>0 and m.last_hit==label,label+" impact")
			_expect((m.body.global_position-p).dot(d)<5.5 and absf(m.speed)<.5,label+" clearance")
			obstacle.queue_free()
			await _frames(2)

func _bench():
	var p:=Vector3(60.42175,3.433,-93.44795)
	var yaw:=1.27656173706055
	var d:=Vector3.FORWARD.rotated(Vector3.UP,yaw)
	var x:=Vector3.RIGHT.rotated(Vector3.UP,yaw)
	await _case("Walowa profile",-1,p,yaw)
	for i in 235:
		var profile:=[]
		for lane in [-.09,0.,.09]:
			var hit=m._floor(p+d*(i*.03)+x*float(lane),m.board,.65,.65)
			profile.append([hit.position,hit.collider.name] if not hit.is_empty() else [])
		print("PROFILE ",i," ",profile)
	await _hold("forward",215)
	print("BENCH ",m.telemetry())
	# The surveyed sidewalk is 138 mm higher than the road. It is
	# impossible to reach the bench on 28 mm wheels without an ollie.
	_expect(m.last_hit=="Walowa floor" and m.travel<.85 and m.collisions>0,"raised sidewalk blocks skateboard")
	await _case("Walowa bench",-1,p+d*1.45+Vector3.UP*.138,yaw)
	await _hold("forward",215)
	_expect(m.last_hit=="W01" and m.travel>3.75 and m.travel<4.75,"bench contact from sidewalk")
	await _case("Walowa hop",-1,p,yaw)
	Input.action_press("forward")
	await _frames(29)
	await _hold("jump",5)
	await _frames(201)
	Input.action_release("forward")
	print("BENCH HOP ",m.telemetry())
	_expect(m.last_hit=="W01" and m.travel>5.3 and m.travel<6.2,"bench contact after hop")

func _meeting(idx:int):
	var scene=a.city.get_parent()
	if not scene.has_node("OldTownEast"):
		var district=preload("res://v660/district.gd").new()
		scene.add_child(district)
		district.setup(a)
		for _i in 6:await tree.physics_frame
	a.city.settings.values.traffic=2
	a.city.settings.values.quality=2
	a.city.apply(true)
	var moving:bool=idx==7 or idx==1
	await _case("Krakowska priority",idx,Vector3(-32.,-1.,19.122),-1.07159265 if moving else 2.07)
	if m.mode!=1:return
	var stationary:Vector3=m.body.global_position
	Input.action_press("jump")
	var count:=0
	var nearest:=INF
	var incoming:=0.
	var seen:=false
	var aligned:=0.
	var waiting={}
	var origin:=Vector3.ZERO
	var drift:=0.
	var widths=preload("res://v660/traffic660.gd")
	for i in 2400:
		await _frames(1)
		for car in a.city.traffic.vehicles:
			var other:Node3D=car.node
			var to:Vector3=stationary-other.global_position
			var d:=to.length()
			if d>35.:continue
			nearest=minf(d,nearest)
			if not seen:
				incoming=maxf(incoming,car.speed)
				aligned=to.normalized().dot(other.global_basis.z)
			if m.traffic_priority.holds.has(other.get_instance_id()):
				if not seen:
					print("MEETING ",i," ",stationary," ",other.global_position," aligned ",aligned," index ",car.index," distance ",d)
					origin=other.global_position
					seen=true
					waiting=car
				if other==waiting.node:
					count+=1
					drift=maxf(drift,origin.distance_to(other.global_position))
		if count>=90:break
	Input.action_release("jump")
	_expect(m.traffic_priority.controllers.size()>=1,"traffic controllers")
	_expect(incoming>1. and seen,"approaching actor stopped")
	_expect(count>=90 and drift<.05,"continuous hold")
	_expect(absf(m.speed)<.04 and m.collisions==0 and stationary.distance_to(m.body.global_position)<.02,"no displacement")
	_expect(not waiting.is_empty() and nearest>widths.LENGTHS[waiting.index]*.5+widths.LENGTHS[idx]*.5+.15,"safe separation")
	print("TRAFFIC ",incoming," min ",nearest," stopped ",count," drift ",drift," alignment ",aligned," controllers ",m.traffic_priority.controllers.size())
	if moving and seen:
		for q in [Vector3(-28.6,-.81,17.521),Vector3(-27.54,-.84,19.46)]:
			var hit=m._ray(q+Vector3.UP*.99,q+Vector3.UP*.2,m.body,5)
			if not hit.is_empty():print("PRIORITY PROBE ",q," ",hit.position," ",hit.collider.get_path())
			else:print("PRIORITY PROBE ",q," clear")
			if q.x < -28.:_expect(hit.is_empty(),"old post site clear")
			else:_expect(not hit.is_empty() and hit.collider.name=="Street furniture","new post site solid")
		var ai_position:Vector3=waiting.node.global_position
		Input.action_press("forward")
		await _frames(165)
		Input.action_release("forward")
		_expect(m.body.global_position.distance_to(stationary)>5. and m.collisions==0,"follow lane after yielding")
		_expect(waiting.node.global_position.distance_to(ai_position)>1.25,"native traffic resumes")
	if seen:
		m.start(0)
		m.queue_free()
		await tree.process_frame
		_expect(waiting.cruise>0.,"native speed restored")

func _crowd(idx:int):
	a.city.settings.values.traffic=2
	a.city.settings.values.quality=2
	a.city.apply(true)
	for i in 65:await tree.physics_frame
	var p:=Vector3(57.091,1.96,-42.402)
	var q:=Vector3(53.822,1.55,-26.007)
	var axis:=(q-p).normalized()
	await _case("Katedralna south",idx,p,atan2(-axis.x,-axis.z))
	if m.mode!=1:return
	var people=a.city.people
	var query:=PhysicsShapeQueryParameters3D.new()
	query.shape=m.body.get_child(1).shape
	query.collision_mask=2
	var overlaps:=0
	var last_name:=""
	var nearby:={}
	var brakes:=0
	var dims:Vector3=preload("res://v660/models.gd").dimensions(idx)
	for j in 470:
		await _frames(1)
		var remaining:=q.distance_to(m.body.global_position)
		var closing:bool=remaining<m.speed*m.speed/7.+.70
		# A pedestrian already standing close to the nose of a van
		# needs time to step clear. Use the actual handbrake input.
		for person in people.actors:
			if not is_instance_valid(person) or not person.is_visible_in_tree():continue
			var local:Vector3=m.body.to_local(person.global_position)
			if absf(local.y)>.75 or absf(local.x)>dims.x*.5+person.radius+.15:continue
			if local.z<0. and -local.z<dims.z*.5+1.35+m.speed*m.speed/5.4:
				closing=true
				brakes+=1
				break
		if remaining<1.6 or closing or m.speed>4.65:
			Input.action_release("forward")
			if remaining<1.6 or closing:Input.action_press("jump")
		else:
			Input.action_release("jump")
			Input.action_press("forward")
		if j%5==0:
			for who in people.actors:
				if not is_instance_valid(who) or not who.is_visible_in_tree():continue
				var x:Vector3=m.body.to_local(who.global_position)
				if absf(x.y)>.75 or absf(x.x)>2.7 or absf(x.z)>6.5:continue
				nearby[str(who.name)]=true
				print("NEAR ",j," ",who.name," ",x," ",who.escape_goal," ",who.escape_time)
		query.transform=m.body.get_child(1).global_transform
		for result in m.get_world_3d().direct_space_state.intersect_shape(query,12):
			if not people.is_ancestor_of(result.collider):continue
			overlaps+=1
			if last_name!=str(result.collider.name) or j%20==0:
				last_name=str(result.collider.name)
				print("CONTACT ",j," ",result.collider.get_path()," ",m.body.to_local(result.collider.global_position))
		if j>90 and remaining<1.6 and absf(m.speed)<.04:break
	Input.action_release("forward")
	Input.action_release("jump")
	print("CROWD ",people.actors.size()," braking ",brakes," near ",nearby," contacts ",overlaps," escapes ",m.avoidance_requests)
	_expect(not nearby.is_empty(),"live crowd present near driver")
	_expect(m.avoidance_requests>0,"controller issued a request")
	_expect(m.collisions==0 and overlaps==0,"yield without collision or overlap")
	_expect(m.body.global_position.distance_to(q)<1.6,"driver reached destination")

func _finish():
	trace.close()
	print("CHECKS ","PASS" if failed==0 else "FAIL"," passed=",passed," failed=",failed)
	tree.quit(1 if failed>0 else 0)
