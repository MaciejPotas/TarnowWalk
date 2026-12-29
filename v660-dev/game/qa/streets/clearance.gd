extends Node
# Static public-space profile in the same expanded world as the driver.
# This probe does not replace traversal and does not change any colliders.
var tree
var ext
var root
var env
var m
var out
var report
var capsule:=CapsuleShape3D.new()
var query:=PhysicsShapeQueryParameters3D.new()

func run(a):
	env=a
	tree=get_tree()
	process_mode=PROCESS_MODE_ALWAYS
	for i in 12:await tree.process_frame
	root=a.city.get_parent()
	ext=load("res://v660/district.gd").new()
	root.add_child(ext)
	ext.setup(a)
	for i in 6:await tree.physics_frame
	root.get_node("Interface").choose_start(false)
	for i in 6:await tree.physics_frame
	out=OS.get_executable_path().get_base_dir()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--results="):out=out.path_join(arg.trim_prefix("--results="))
	var fleet=preload("res://v660/start.gd").PARK.duplicate(true)
	for place in fleet:
		var y=a.city.floor_at(Vector3(place[0],place[1],place[2]),place[1],6.)
		if is_finite(y):place[1]=y
	m=preload("res://v660/mobility.gd").new()
	root.add_child(m)
	m.setup(a,fleet)
	m.start(0)
	for i in 6:await tree.physics_frame
	capsule.radius=.31
	capsule.height=1.80
	query.shape=capsule
	query.collision_mask=5
	query.exclude=[a.walker.get_rid()]
	report=FileAccess.open(out.path_join("profile.jsonl"),FileAccess.WRITE)
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://v660/pilot.json"))
	if data.get("actors",false):
		a.walker.restart_at(Vector3(-20.,-.38,12.),2.07,0.)
		for i in 210:await tree.physics_frame
		_actor_profiles(a.city)
	for site in data.sites:
		_meshes(Vector3(site[0],site[1],site[2]),float(site[3]))
		await tree.physics_frame
	var n:=0
	for key in data.ways:
		_profile(key,data.ways[key])
		n+=1
		if n%5==0:
			report.flush()
			await tree.physics_frame
	report.close()
	var failures:=0
	if data.get("rails",false):failures=await _rails()
	if data.get("signs",false):failures+=_signs()
	if data.get("entries",false):failures+=await _entry_release()
	if data.get("drivers",false):failures+=await _drivers()
	print("PROFILE DONE ",n," ",data.sites.size()," ",a.city.settings.values.quality)
	tree.quit(int(a.city.settings.values.quality!=2 or failures>0))

func _drivers():
	var report_file=FileAccess.open(out.path_join("drivers.jsonl"),FileAccess.WRITE)
	var errors:=0
	var seen:={}
	var forced:=0
	for index in m.cars.size():
		var car:CharacterBody3D=m.cars[index]
		var model=car.get_child(0)
		m._enter(car)
		for i in 12:await tree.physics_frame
		var rider=model.get_node_or_null("shell/Motorist")
		if rider==null:
			errors+=1
			m.start(0)
			continue
		var problems:=[]
		var face=rider.get_node("Face")
		var hand=rider.get_node("Grip0")
		var origin:Vector3=hand.position
		var eye:Vector3=model.to_global(load("res://v660/models.gd").cockpit(m.car_model))
		var fallback:bool=m.camera.global_position.distance_to(eye)<.15
		if not rider.visible or face.visible==fallback:problems.append("exterior")
		m.cockpit=true
		m._camera_tick(.016,true)
		if face.visible or not rider.visible or m.camera.global_position.distance_to(eye)>.15:problems.append("cockpit")
		Input.action_press("left")
		for i in 21:await tree.physics_frame
		Input.action_release("left")
		var shift:float=hand.position.distance_to(origin)
		if shift<.025:problems.append("steering")
		m.cockpit=false
		m._camera_tick(.016,true)
		if face.visible==fallback:problems.append("return")
		# Swing the actual camera past nearby parked vehicles and walls.
		# A physically shortened chase boom may force a cabin view even
		# while the driver's explicit camera toggle is still off.
		var occluded:=0
		for i in 36:
			m.look=Vector2(-PI+float(i)*TAU/36.,.239)
			m.look_hold=1.
			m._camera_tick(.016,true)
			var cabin:bool=m.camera.global_position.distance_to(eye)<.15
			occluded+=int(cabin)
			if face.visible==cabin or not rider.visible:problems.append("obstructed_view")
		forced+=occluded
		var key:int=m.car_model
		m.start(0)
		if rider.visible:problems.append("exit")
		seen[key]=true
		errors+=int(not problems.is_empty())
		report_file.store_line(JSON.stringify({"slot":index,"model":key,"fallback":fallback,"forced_views":occluded,"hand_motion":shift,"issues":problems}))
	report_file.close()
	print("DRIVER_TOTAL ",m.cars.size()," models ",seen.size()," forced views ",forced," errors ",errors)
	return errors+int(seen.size()!=8)+int(forced==0)

func _entry_release():
	# Observe a real junction. No changes to the lane, the spawn timer,
	# its actors or their physics. Only the player receives input.
	var report_file=FileAccess.open(out.path_join("entry.jsonl"),FileAccess.WRITE)
	var nearest:=INF
	var manager=null
	for c in m.traffic_priority.controllers:
		if not c.local_lane or not c.path:continue
		var distance:float=c.path.sample_baked(0.).distance_to(Vector3(-549.31,-12.07,347.99))
		if distance<nearest:
			nearest=distance
			manager=c
	if manager==null or nearest>1.:return 1
	env.city.settings.values.traffic=2
	env.city.apply(true)
	print("ENTRY LANES ",str(env.city.traffic.lanes).left(420))
	var start:Vector3=manager.path.sample_baked(4.)
	var ahead:Vector3=(manager.path.sample_baked(5.)-start).normalized()
	var exit_axis:=Vector3(ahead.z,0.,-ahead.x)
	var yaw:=atan2(-exit_axis.x,-exit_axis.z)
	var origin_y=env.city.floor_at(start,start.y,1.)
	if not is_finite(origin_y):return 1
	start.y=origin_y
	env.walker.restart_at(start+Vector3.UP*.055,yaw,0.)
	var initial_holds:int=m.traffic_priority.delayed_entries
	var contact:=false
	var escaped:=false
	var departed:=false
	var frames_clear:=0
	var peak_drift:=0.
	var smallest:=INF
	var distance:=0.
	var complete_after:=-1
	var count=0
	for i in 2700:
		if i==540:Input.action_press("forward")
		await tree.physics_frame
		var p:Vector3=env.walker.global_position
		distance=Vector2(p.x-start.x,p.z-start.z).length()
		if i<540:peak_drift=maxf(peak_drift,distance)
		elif distance>6.:
			Input.action_release("forward")
			escaped=true
		var actors:=[]
		for v in manager.vehicles:
			if not v.node.is_visible_in_tree():continue
			var pos:Vector3=v.node.global_position
			var gap:=pos.distance_to(start)
			actors.append([v.index,v.s,v.speed,pos.x,pos.z])
			if i<540:
				smallest=minf(smallest,gap)
				if gap<3.6:contact=true
			if escaped and v.s<12. and v.speed>.12:
				departed=true
				if complete_after<0:complete_after=i+30
		var blocked:bool=m.traffic_priority._entry_occupied(manager,m)
		if escaped and not blocked:frames_clear+=1
		report_file.store_line(JSON.stringify({"tick":i,"driver":[p.x,p.y,p.z],"travel":distance,
			"protected":blocked,"delay_events":m.traffic_priority.delayed_entries-initial_holds,
			"scheduled":env.city.traffic.lanes.has(manager),"spawn_cd":manager.spawn_cd,"vehicles":actors}))
		count+=1
		if i==complete_after:break
	Input.action_release("forward")
	var ok:bool=peak_drift<.04 and not contact and m.traffic_priority.delayed_entries>initial_holds and escaped and departed and frames_clear>10
	print("ENTRY_RELEASE ",ok," samples ",count," hold drift ",peak_drift," nearest ",smallest," events ",m.traffic_priority.delayed_entries-initial_holds," exit ",distance," clear ",frames_clear," departed ",departed)
	report_file.close()
	return int(not ok)

func _signs():
	var signs=JSON.parse_string(FileAccess.get_file_as_string("res://v660/signs.json"))
	var file=FileAccess.open(out.path_join("signs.jsonl"),FileAccess.WRITE)
	var code=load("res://v660/crossings.gd")
	var state=m.get_world_3d().direct_space_state
	var failed:=0
	for row in signs:
		var label="D6_"+row[0]+("_a" if row[1]>0 else "_b")
		var pole=root.find_child(label,true,false)
		if pole==null:
			file.store_line(JSON.stringify({"id":label,"pass":false,"error":"not found"}))
			failed+=1
			continue
		var p:Vector3=pole.global_position
		var omit:Array[RID]=[env.walker.get_rid(),m.board.get_rid()]
		var bracket:bool=row.size()>5
		var problems:=[]
		var shapes:=[]
		for child in pole.get_children():
			if child is StaticBody3D:
				omit.append(child.get_rid())
				shapes.append(child)
		if shapes.size()!=int(not bracket):problems.append("body count")
		if not shapes.is_empty():
			var a=p+Vector3.UP*1.12
			var contact=m._ray(a+Vector3.RIGHT*.16,a-Vector3.RIGHT*.16,m.board,1)
			if contact.is_empty() or contact.collider!=shapes[0]:problems.append("no contact")
		var samples:=[]
		for i in 17:
			samples.append(["plate",Vector3((i/16.-.5)*code.SIZE,code.CENTER-.5*code.SIZE,.084)])
		if bracket:
			var reach:float=row[5]+.062
			for i in 33:
				samples.append(["arm",Vector3(i/32.*reach,code.CENTER-.265,.007)])
			samples.append(["anchor",Vector3(reach-.146,code.CENTER-.38,.007)])
		samples.append(["axis",Vector3(0.,code.CENTER-.5*code.SIZE,0.)])
		var readings:=[]
		var gap:=INF
		for sample in samples:
			var edge:Vector3=pole.to_global(sample[1])
			var bottom=Vector3(edge.x,p.y,edge.z)
			var ray:=PhysicsRayQueryParameters3D.create(bottom+Vector3.UP*.70,bottom-Vector3.UP*1.5,1,omit)
			var h=state.intersect_ray(ray)
			if h.is_empty() or h.normal.y<.60:
				problems.append("no ground "+str(sample[0]))
				continue
			var ground:float=h.position.y
			var clearance:float=edge.y-ground
			var offset:float=p.y-ground
			gap=minf(gap,clearance)
			readings.append([sample[0],edge.x,edge.z,ground,offset,clearance,str(h.collider.get_path())])
			if clearance<.045+1.84+2.64*2.64/21.3:problems.append("headroom "+str(sample[0]))
			if sample[0]=="axis" and not bracket and absf(offset)>.08:problems.append("base height")
		var ok:=problems.is_empty()
		if not ok:failed+=1
		file.store_line(JSON.stringify({"id":label,"bracket":bracket,"pass":ok,"errors":problems,
			"base":[p.x,p.y,p.z],"samples":readings,"minimum_m":gap if is_finite(gap) else null}))
		print("D6 physics ",label," ",ok," minimum ",gap," ",problems.slice(0,3))
	file.close()
	print("D6 TOTAL ",signs.size()," failures ",failed)
	return failed

func _actor_profiles(node):
	var f=FileAccess.open(out.path_join("actors.jsonl"),FileAccess.WRITE)
	var seen={}
	var todo=[node]
	for traffic in m.traffic_priority.controllers:
		var path:Curve3D=traffic.path
		if not path:continue
		var samples:=[]
		for i in ceili(path.get_baked_length()*4.):
			var p:=path.sample_baked(i*.25)
			samples.append([p.x,p.y,p.z])
		f.store_line(JSON.stringify({"controller":str(traffic.get_path()),"local":traffic.local_lane,
			"stations":samples,"half_width":1.12,"half_length":2.5,"spacing":.25}))
	for actor in node.traffic.vehicles:
		f.store_line(JSON.stringify({"sample":str(actor).left(1700)}))
	while todo:
		var obj=todo.pop_back()
		if not obj is Node:continue
		todo.append_array(obj.get_children())
		if obj.get_script()==null:continue
		var path:=str(obj.get_script().resource_path)
		if seen.has(path):continue
		seen[path]=true
		var props:={}
		for entry in obj.get_property_list():
			if entry.usage&PROPERTY_USAGE_SCRIPT_VARIABLE:
				var val=obj.get(entry.name)
				props[entry.name]=str(val).left(90) if typeof(val) in [TYPE_INT,TYPE_FLOAT,TYPE_BOOL,TYPE_OBJECT,TYPE_VECTOR3] else type_string(typeof(val))
		var methods:=[]
		for entry in obj.get_script().get_script_method_list():methods.append([entry.name,entry.args.map(func(x):return x.name)])
		f.store_line(JSON.stringify({"script":path,"path":str(obj.get_path()),"props":props,"methods":methods}))
	f.close()

func _rails():
	var log=FileAccess.open(out.path_join("rails.jsonl"),FileAccess.WRITE)
	var origin:=Vector3(446.17,-9.579,171.9)
	var state=m.get_world_3d().direct_space_state
	var plate:=PhysicsShapeQueryParameters3D.new()
	plate.shape=m.board.get_child(1).shape
	plate.collision_mask=5
	plate.exclude=[env.walker.get_rid(),m.board.get_rid()]
	var failures:=0
	var cases:=0
	for side in [-1,1]:
		var outward:=Vector3.RIGHT*float(side)
		for height in [0.,.30]:
			for station in [-10.,-7.,-3.,0.,3.,7.,10.]:
				var p:Vector3=origin+Vector3.BACK*float(station)+Vector3.UP*float(height)
				plate.transform=Transform3D(Basis.IDENTITY,p+m.board.get_child(1).position)
				plate.motion=outward*3.
				var range_hit=state.cast_motion(plate)
				var wall=m._ray(p+Vector3.UP*.54,p+Vector3.UP*.54+outward*2.,m.board,5)
				var distance:float=range_hit[0]*3.
				var actual:float=wall.position.distance_to(p+Vector3.UP*.54) if not wall.is_empty() else 0.
				var success:=absf(distance-.7535)<.013 and absf(actual-1.0185)<.005
				failures+=int(not success)
				cases+=1
				log.store_line(JSON.stringify({"kind":"sweep","side":side,"station":station,"height":height,
					"distance":distance,"wall":actual,"pass":success}))
		for jump in [false,true]:
			m.start(0)
			env.walker.restart_at(origin+Vector3.UP*.055,atan2(-outward.x,-outward.z),0.)
			for i in 6:await tree.physics_frame
			var key:=InputEventKey.new()
			key.keycode=KEY_B
			key.physical_keycode=KEY_B
			key.pressed=true
			Input.parse_input_event(key)
			for i in 3:await tree.physics_frame
			var release=key.duplicate()
			release.pressed=false
			Input.parse_input_event(release)
			var before:int=m.collisions
			var samples:=[]
			var peak:=-INF
			var highest:=-INF
			var low:=INF
			var trial:bool=m.mode==2
			var jump_at:=-1
			Input.action_press("forward")
			for i in 150:
				await tree.physics_frame
				if m.mode!=2:
					trial=false
					break
				var d:Vector3=m.body.global_position-origin
				var travelled:=d.dot(outward)
				peak=maxf(peak,travelled)
				low=minf(low,d.y)
				highest=maxf(highest,d.y)
				if jump and jump_at<0 and travelled>.22:
					Input.action_press("jump")
					jump_at=i
				if jump_at>=0 and i==jump_at+3:Input.action_release("jump")
				samples.append([i,travelled,d.y,m.speed,m.collisions-before,m.grounded])
			Input.action_release("forward")
			Input.action_release("jump")
			trial=trial and m.collisions>before and peak>.73 and peak<.765 and low>-.045 and m.grounded and m.recoveries==0
			if jump:trial=trial and highest>.245
			cases+=1
			failures+=int(not trial)
			log.store_line(JSON.stringify({"kind":"drive","side":side,"jump":jump,"peak":peak,"high":highest,
				"low":low,"hits":m.collisions-before,"last_hit":m.last_hit,"pass":trial,"samples":samples}))
			print("RAIL ",side," ",jump," ",peak," ",highest," ",trial)
	m.start(0)
	log.close()
	print("RAIL CHECKS ",cases," failures ",failures)
	return failures


func _sample(q:Vector2,seed:float)->Array:
	var p:=Vector3(q.x,seed,q.y)
	var hit=m._floor(p,m.board,.54,1.3)
	if hit.is_empty():
		hit=m._floor(p,m.board,1.38,1.9)
	if hit.is_empty():
		hit=m._floor(p,m.board,5.,7.)
	if hit.is_empty():return []
	query.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*(.065+capsule.height*.5))
	var walls=m.get_world_3d().direct_space_state.intersect_shape(query,1)
	var blocker:="" if walls.is_empty() else str(walls[0].collider.name)
	return [snappedf(hit.position.y,.001),snappedf(hit.normal.y,.001),str(hit.collider.name),blocker]

func _seed(p:Vector2)->float:
	return ext.height(p.x,p.y) if p.x>=ext.X else maxf(-12.2,p.x*.0146-p.y*.0265)

func _profile(id:String,row):
	var curve:=Curve2D.new()
	curve.bake_interval=.1
	for p in row[2]:curve.add_point(Vector2(p[0],p[1]))
	var length:=curve.get_baked_length()
	var steps:=maxi(1,ceili(length/.90))
	var road:bool=row[1] in ["residential","living_street","service","tertiary","unclassified"]
	var offsets:=[0.,-1.,1.,-2.,2.,-3.,3.,-4.,4.,-5.,5.] if road else [0.,-.75,.75,-1.5,1.5]
	var samples:=[]
	var last_level:=INF
	for i in steps+1:
		var distance:=length*i/steps
		var point:=curve.sample_baked(distance)
		var heading:=(curve.sample_baked(minf(length,distance+.15))-curve.sample_baked(maxf(0.,distance-.15))).normalized()
		var right:=Vector2(-heading.y,heading.x)
		var lanes:=[]
		for offset in offsets:
			var q:Vector2=point+right*float(offset)
			var seed:=_seed(q)
			# Follow the surface from the previous point, keeping the
			# actual deck instead of sampling the riverbed below a bridge.
			if is_finite(last_level) and absf(last_level-seed)<3.8:seed=last_level
			var sample:=_sample(q,seed)
			lanes.append(sample)
			if offset==0.:last_level=sample[0] if not sample.is_empty() else INF
		samples.append([snappedf(point.x,.001),snappedf(point.y,.001),lanes])
	report.store_line(JSON.stringify({"id":id,"length":length,"offsets":offsets,"samples":samples}))
	print("PROFILE ",id," ",steps+1)

# Capture actual visible, pre-shader triangles, excluding shadow-only meshes.
# The static gameplay surface is probed separately at 20 cm intervals.
func _meshes(p:Vector3,r:float):
	var half:=Vector3(r,4.,r)
	var box:=AABB(p-half,2.*half)
	var f=FileAccess.open(out.path_join("site%s-%s.jsonl"%[p.x,p.z]),FileAccess.WRITE)
	var cap:=PhysicsShapeQueryParameters3D.new()
	cap.shape=m.board.get_child(1).shape
	cap.collision_mask=5
	cap.exclude=[env.walker.get_rid(),m.board.get_rid()]
	var space=m.get_world_3d().direct_space_state
	for i in range(-int(r*5.),int(r*5.)+1):
		for j in range(-int(r*5.),int(r*5.)+1):
			var q:=Vector2(p.x+i*.2,p.z+j*.2)
			var sample:=_sample(q,_seed(q))
			var stance:={}
			if not sample.is_empty():
				var floor_pos:=Vector3(q.x,sample[0],q.y)
				var up=m._ray(floor_pos+Vector3.UP*.065,floor_pos+Vector3.UP*4.,m.board,5)
				var checks:=[]
				for height in [0.,.31]:
					cap.transform=Transform3D(Basis.IDENTITY,floor_pos+Vector3.UP*float(height)+m.board.get_child(1).position)
					var hit=space.intersect_shape(cap,1)
					checks.append("" if hit.is_empty() else str(hit[0].collider.name))
				stance={"board":checks[0],"ollie":checks[1],"ceiling":"" if up.is_empty() else str(up.collider.name),
					"headroom":null if up.is_empty() else up.position.y-floor_pos.y}
			f.store_line(JSON.stringify({"q":[q.x,q.y],"physical":sample,"clearance":stance}))
	var fixtures=root.get_node_or_null("City/Street furniture")
	if fixtures:
		for shape in fixtures.get_children():
			if not shape is CollisionShape3D or shape.disabled or not shape.shape is ConcavePolygonShape3D:continue
			var points=shape.shape.get_faces()
			var faces:=[]
			for index in range(0,points.size(),3):
				var u:Vector3=shape.global_transform*points[index]
				var v:Vector3=shape.global_transform*points[index+1]
				var w:Vector3=shape.global_transform*points[index+2]
				if not box.grow(40.).intersects(AABB(u,Vector3.ZERO).expand(v).expand(w).grow(.001)):continue
				faces.append([u.x,u.y,u.z,v.x,v.y,v.z,w.x,w.y,w.z])
			f.store_line(JSON.stringify({"physics":str(shape.get_path()),"triangles":faces}))
	for node in root.find_children("*","MeshInstance3D",true,false):
		if not node.is_visible_in_tree() or not node.mesh or node.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:continue
		if not box.intersects(node.global_transform*node.get_aabb()):continue
		if str(node.name).begins_with("terrain650_") and node.material_override:continue
		var x:Transform3D=node.global_transform
		for i in node.mesh.get_surface_count():
			var arrays=node.mesh.surface_get_arrays(i)
			if not arrays or arrays[Mesh.ARRAY_VERTEX]==null:continue
			var vertices=arrays[Mesh.ARRAY_VERTEX]
			var indices=arrays[Mesh.ARRAY_INDEX]
			var count:int=indices.size() if indices!=null else vertices.size()
			if count%3!=0 or vertices.is_empty() or not vertices[0] is Vector3:continue
			var tris:=[]
			for j in range(0,count,3):
				var a:Vector3=x*vertices[indices[j] if indices!=null else j]
				var b:Vector3=x*vertices[indices[j+1] if indices!=null else j+1]
				var c:Vector3=x*vertices[indices[j+2] if indices!=null else j+2]
				if not box.intersects(AABB(a,Vector3.ZERO).expand(b).expand(c).grow(.001)):continue
				tris.append([a.x,a.y,a.z,b.x,b.y,b.z,c.x,c.y,c.z])
			if tris.is_empty():continue
			var material=node.get_active_material(i)
			var label:=str(material.resource_name) if material else ""
			f.store_line(JSON.stringify({"mesh":str(node.get_path()),"surface":i,"mat":label,"triangles":tris}))
	f.close()
	print("SURFACES ",p," ",r)
