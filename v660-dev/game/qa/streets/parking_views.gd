extends RefCounted

# A test camera only. Production starts, physics, traffic, weather, the
# parking roster and the city's colliders are all unmodified.
var controller
var camera:Camera3D
var log_file

func _take(tag:String, i:int, eye:Vector3, focus:Vector3, angle:float, vertical:=false):
	var car:CharacterBody3D=controller.hub.ride.cars[i]
	var pose:=car.global_transform
	# Keep the overhead camera level even if a car is parked on a slope.
	var space:=Transform3D(Basis(Vector3.UP,car.rotation.y),pose.origin)
	camera.global_position=space*eye
	camera.look_at(space*focus,space.basis.x if vertical else Vector3.UP)
	camera.fov=angle
	camera.reset_physics_interpolation()
	camera.make_current()
	await controller.shot(tag)
	var p:=car.global_position
	var c:=camera.global_position
	var wheels:=[]
	for axle in ["Axle0","Axle1","Axle2","Axle3"]:
		var tire=car.get_child(0).find_child(axle,true,false)
		if tire is Node3D:
			var v:Vector3=tire.global_position
			var radius:float=preload("res://v660/models.gd").PROFILES[car.get_meta("model")][4]
			var hit=controller.hub.ride._floor(v,car,.16,.9)
			var road:String=str(hit.collider.get_path()) if not hit.is_empty() else ""
			var gap:float=v.y-radius-hit.position.y if not hit.is_empty() else 99.
			wheels.append([axle,v.x,v.y,v.z,road,gap])
	log_file.store_line(JSON.stringify({"id":tag,"slot":i,"parked":[p.x,p.y,p.z],"yaw":car.rotation.y,
		"camera":[c.x,c.y,c.z],"wheels":wheels,"vertical":vertical,"model":car.get_meta("model")}))
	log_file.flush()
	controller.check(tag+"_locked",pose.origin.distance_to(car.global_position)<.01 and camera.current)

func run(qa):
	controller=qa
	for i in 12:await qa.t.process_frame
	await qa.hub.begin(10,0)
	await qa.tick(9)
	qa.check("parking_display",DisplayServer.window_get_mode()==3 and qa.hub.ui.config.get_value("display","quality")==2 and qa.hub.a.city.settings.values.quality==2)
	qa.check("parking_roster",qa.hub.ride.cars.size()==10)
	log_file=FileAccess.open(qa.dir+"/parked.jsonl",FileAccess.WRITE)
	camera=Camera3D.new()
	camera.near=.038
	camera.far=1600.
	qa.add_child(camera)
	for season in [0,2]:
		var a=qa.hub.a
		var settings=a.city.settings.values
		settings.time=1
		settings.season=season
		settings.weather=0
		a.quick_dusk=false
		a.seasonal(settings)
		a.update_light(.1,settings,qa.get_viewport().get_camera_3d(),true)
		await qa.tick(9)
		qa.check("season_"+str(season),qa.hub.ride.snow==(season==2))
		for i in qa.hub.ride.cars.size():
			var tag:="park_%02d_%d_"%[i,season]
			await _take(tag+"top",i,Vector3(0.,8.35,0.),Vector3.ZERO,47.,true)
			if i in [5,6]:
				await _take(tag+"context",i,Vector3(0.,22.8,7.8),Vector3(0.,0.,7.8),43.,true)
				await _take(tag+"road",i,Vector3(-3.78,1.87,5.75),Vector3(0.,.78,0.),44.)
				await _take(tag+"pavement",i,Vector3(3.21,1.67,-4.35),Vector3(0.,.63,0.),47.)
				await _take(tag+"wheels",i,Vector3(1.95,.49,.42),Vector3(.92,.29,-1.58),59.)
	log_file.close()
	if "--parking-slope" in OS.get_cmdline_user_args():await _slope()
	qa.log.close()
	print("PARKING END failures=",qa.bad)
	qa.t.quit(int(qa.bad>0))

func _slope():
	var qa=controller
	var car:CharacterBody3D=qa.hub.ride.cars[5]
	var ride=qa.hub.ride
	var avatar=qa.hub.a.walker
	var door:Vector3=car.to_global(Vector3(-1.68,.22,-.25))
	var contact=ride._floor(door,car,.85,1.15)
	qa.check("door_floor",not contact.is_empty())
	if contact.is_empty():return
	avatar.restart_at(contact.position+Vector3.UP*.055,car.rotation.y,0.)
	avatar.reset_physics_interpolation()
	await qa.tick(9)
	qa.check("find_suv",ride.nearest_car()==car)
	ride.command(KEY_E)
	await qa.tick(6)
	qa.check("suv_entry",ride.mode==1 and ride.body==car)
	if ride.mode!=1 or ride.body!=car:return
	ride.camera.make_current()
	ride.command(KEY_C)
	await qa.tick(11)
	await qa.shot("hill_hood")
	qa.check("hood",ride.cockpit and ride.camera.current)
	ride.command(KEY_C)
	await qa.tick(5)
	var trace=FileAccess.open(qa.dir+"/slope.jsonl",FileAccess.WRITE)
	var anchor:Vector3=car.global_position
	var stopped_at:Vector3
	var initial_drift:=0.
	var final_drift:=0.
	var top_speed:=0.
	var traveled:=0.
	var released:=-1
	var parked:=-1
	var max_grade:=0.
	Input.action_press("jump")
	for tick in 575:
		if tick==120:
			Input.action_release("jump")
			Input.action_press("forward")
			released=tick
		if tick>120 and parked<0 and (ride.speed>2.65 or tick>=175):
			parked=tick
			Input.action_release("forward")
			Input.action_press("jump")
		await qa.t.physics_frame
		var point:=car.global_position
		var wheels=ride._wheels(car)
		if tick<120:initial_drift=maxf(initial_drift,point.distance_to(anchor))
		if parked>=0 and tick==parked+110:stopped_at=point
		if parked>=0 and tick>parked+110:final_drift=maxf(final_drift,stopped_at.distance_to(point))
		max_grade=maxf(max_grade,absf(ride.grade))
		top_speed=maxf(top_speed,ride.speed)
		traveled=maxf(traveled,anchor.distance_to(point))
		trace.store_line(JSON.stringify({"tick":tick,"xyz":[point.x,point.y,point.z],"brake":ride.braking,
			"wheels":wheels.n,"mps":ride.speed,"grade":ride.grade,"grounded":ride.grounded,"on_handbrake":Input.is_action_pressed("jump"),
			"collision":ride.collisions,"recovered":ride.recoveries}))
		if parked>=0 and tick>=parked+230:break
	trace.close()
	Input.action_release("forward")
	Input.action_release("jump")
	qa.check("initial_still",initial_drift<.04)
	qa.check("launch",released==120 and top_speed>2.3 and traveled>1.)
	qa.check("handbrake",parked>=0 and final_drift<.045 and absf(ride.speed)<.04 and ride.grounded)
	qa.check("no_impacts",ride.recoveries==0 and ride.collisions==0)
	print("PARKING SLOPE grade ",max_grade," launch ",top_speed," travel ",traveled," parked ",parked," drift ",initial_drift," ",final_drift)
	await qa.shot("hill_held")
	ride.command(KEY_E)
	await qa.tick(9)
	qa.check("suv_exit",ride.mode==0)

