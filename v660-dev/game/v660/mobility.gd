extends Node3D
# Position is the centre of the contact patch. +Y up, -Z forward, SI units.
const Models = preload("res://v660/models.gd")
const Rider = preload("res://v660/motion_rider.gd")
const WALK = 0
const CAR = 1
const SKATE = 2
const UP = Vector3.UP
const FORWARD = Vector3.FORWARD
var environment
var traffic_priority=preload("res://v660/motion_traffic.gd").new()
var player
var camera:Camera3D
var saved_camera:Camera3D
var saved_player:Dictionary
var mode := WALK
var speed := 0.
var grounded := true
var surface := "asfalt"
var collisions := 0
var last_hit := ""
var last_impact := 0.
var _last_contact_tick := -100
var body:CharacterBody3D
var cars:Array[CharacterBody3D] = []
var board:CharacterBody3D
var walking_outfit
var rider
var lights := false
var cockpit := false
var active := false
var steering := 0.
var vertical := 0.
var throttle := 0.
var braking := false
var travel := 0.
var grade := 0.
var cam_turn := 0.
var look := Vector2.ZERO
var look_hold := 0.
var orbit := Vector2.ZERO
var drive_yaw := 0.
var push_time := 0.
var push_period := .68
var jump_time := 0.
var curb := 0.
var on_kerb := false
var _wheel_y := PackedFloat32Array()
var hull_pitch := 0.
var hull_roll := 0.
var bounce := 0.
var bounce_v := 0.
var last_safe:Transform3D
var last_clear:Transform3D
var previous_safe:Transform3D
var safe_meter := 0.
var stalled := 0.
var recoveries := 0
var avoidance_requests := 0
var car_model := -1
var snow := false
var _ready_to_drive := false
var _keys:Array[int] = []
var _hud:CanvasLayer
var _text:Label
var _notice := ""
var _notice_s := 0.
var _car_areas:Array[PackedVector2Array] = []
var _road_grid := {}
var _car_ao:ImageTexture
var _board_ao:ImageTexture
var _skate_shade:MeshInstance3D
var _shade_material:StandardMaterial3D
var _lens := SphereShape3D.new()
var _winter_garden
var _canopy_orbit := 0.
var _clearance := CapsuleShape3D.new()
var _surface_hint := ""

func setup(a, parking:Array):
	environment = a
	# QA control probes can start before the district. Keep the shared
	# native mesh and collider in the same alignment in either order.
	var scene=a.city.get_parent()
	if scene.has_node("City/Street furniture/CollisionShape3D") and scene.has_node("City/Benches planters and lanterns"):
		preload("res://v660/motion_bollards.gd").relocate(scene)
	traffic_priority.connect_city(a.city)
	player = a.walker
	for shape in preload("res://citylife/road_areas641.json").data:
		var poly := PackedVector2Array()
		for q in shape.outer:
			poly.append(Vector2(q[0], q[1]))
		_car_areas.append(poly)
	_index_ways()
	if RenderingServer.get_current_rendering_method() != "gl_compatibility":
		_car_ao = _footprint(false)
		_board_ao = _footprint(true)
	snow = _winter()
	for p in parking:
		var car := _spawn(int(p[4]))
		car.global_position = Vector3(p[0], p[1], p[2])
		car.rotation.y = float(p[3])
		cars.append(car)
		Models.parked(car.get_child(0), snow)
	board = _spawn(-1)
	board.hide()
	_make_skate_shade()
	board.collision_layer = 0
	board.collision_mask = 0
	rider = Rider.new()
	board.get_child(0).add_child(rider)
	rider.winter(snow)
	var avatar=player.get_node_or_null("Avatar/Figure")
	if avatar:
		walking_outfit=Rider.new()
		walking_outfit.dress(avatar)
		add_child(walking_outfit)
		walking_outfit.winter(snow)
	camera = Camera3D.new()
	camera.name = "RideCamera"
	camera.near = .045
	camera.far = 1600.
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(camera)
	_lens.radius = .175
	_clearance.radius = .35
	_clearance.height = 1.86
	_make_hud()

func _winter() -> bool:
	return environment.quick_dusk or environment.city.settings.values.season == 2

func _spawn(i:int) -> CharacterBody3D:
	var c := CharacterBody3D.new()
	c.name = "Skate" if i < 0 else "Car_%02d_%d" % [cars.size(), i]
	c.set_meta("model", i)
	c.set_meta("odometer", 0.)
	c.set_meta("pitch", 0.)
	c.set_meta("roll", 0.)
	c.set_meta("lamps", false)
	# The base scene puts vehicles on layer 2 and street furniture on
	# layer 4, both with collision masks of zero. Use the same query mask
	# as the walker so moving into them stops the rider as well.
	c.collision_mask = player.collision_mask
	c.safe_margin = .002
	c.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	add_child(c)
	c.add_child(Models.car(i) if i >= 0 else Models.board())
	var cs := CollisionShape3D.new()
	if i >= 0:
		var size := Models.dimensions(i)
		var hull := BoxShape3D.new()
		hull.size = Vector3(size.x-.03, size.y-.26, size.z-.025)
		cs.position.y = .225 + hull.size.y*.5
		cs.shape = hull
	else:
		var cap := CapsuleShape3D.new()
		cap.radius = .265
		cap.height = 1.84
		cs.shape = cap
		cs.position.y = .045 + cap.height*.5
	c.add_child(cs)
	if _car_ao:
		var ao := Decal.new()
		ao.name = "Grounding"
		var size := Models.dimensions(i) if i>=0 else Vector3(.31,.1,.79)
		ao.texture_albedo = _car_ao if i >= 0 else _board_ao
		ao.size = Vector3(size.x*1.48,.29 if i >= 0 else .19,size.z*1.23)
		ao.normal_fade = .68
		ao.upper_fade = .82
		ao.lower_fade = .95
		ao.distance_fade_enabled = true
		ao.distance_fade_begin = 28.
		ao.distance_fade_length = 12.
		ao.position.y = .008
		c.add_child(ao)
	return c

# Multiplicative contact darkening projected only onto nearby upward faces.
# The broad centre is softer than the tyre contact areas near the axles.
func _footprint(skate:bool) -> ImageTexture:
	var im := Image.create(64,128,false,Image.FORMAT_RGBA8)
	for y in 128:
		for x in 64:
			var u := absf((x+.5)/32.-1.)
			var v := absf((y+.5)/64.-1.)
			var body_weight := pow(u*1.31,4.)+pow(v*1.18,4.)
			var wheel_weight := pow((u-.58)*7.,2.)+pow((v-(.39 if skate else .52))*9.,2.)
			var shade := .51*exp(-body_weight*2.7)+.40*exp(-wheel_weight)
			im.set_pixel(x,y,Color(.012,.017,.024,shade))
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)

# A diffuse skylight shadow beneath the rider remains visible during an
# ollie, when the wheels' much tighter contact shadows have faded away.
func _make_skate_shade():
	_skate_shade = MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(1.34,1.92)
	_skate_shade.mesh = plane
	_skate_shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var im := Image.create(64,64,false,Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var u := (x+.5)/32.-1.
			var v := (y+.5)/32.-1.
			var strength := .31*exp(-4.3*(u*u+v*v))+.19*exp(-11.*u*u-3.1*v*v)
			im.set_pixel(x,y,Color(.032,.039,.065,strength))
	im.generate_mipmaps()
	_shade_material = StandardMaterial3D.new()
	_shade_material.albedo_texture = ImageTexture.create_from_image(im)
	_shade_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_shade_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_skate_shade.material_override = _shade_material
	board.add_child(_skate_shade)

func _make_hud():
	_hud = CanvasLayer.new()
	_hud.layer = 3
	add_child(_hud)
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(panel)
	panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.offset_right = -24
	panel.offset_bottom = -27
	panel.offset_left = -158
	panel.offset_top = -76
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#132431e0")
	style.border_color = Color("#dcb882")
	style.border_width_left = 3
	style.set_corner_radius_all(4)
	style.set_content_margin_all(13)
	panel.add_theme_stylebox_override("panel",style)
	_text = Label.new()
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_text.add_theme_color_override("font_color", Color("#fff5db"))
	_text.add_theme_font_size_override("font_size", 18)
	panel.add_child(_text)
	_hud.hide()

func _notification(what):
	if what == NOTIFICATION_PAUSED and is_instance_valid(_hud):
		_hud.hide()

func _notice_for(text:String):
	_notice_s = 1.8
	_notice = text

func _hud_tick(dt:float):
	_notice_s = maxf(0.,_notice_s - dt)
	var s := ""
	if mode == WALK:
		if nearest_car() != null:
			s = "E   Wsiądź do auta"
	elif mode == CAR:
		s = "%s   %02d km/h   %s" % ["R" if speed < -.05 else "D", roundi(absf(speed)*3.6), "◈" if lights else ""]
	elif mode == SKATE:
		s = "Deska   %02d km/h" % roundi(absf(speed)*3.6)
	if _notice_s > 0.:
		s = _notice
	_text.text = s
	_hud.visible = active and not s.is_empty() and not get_tree().paused

# Game and automation feed identical queued transitions on fixed physics ticks.
func _input(event):
	if not active or get_tree().paused:
		return
	if event is InputEventMouseMotion and mode != WALK and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look -= event.screen_relative * float(player.rig.sensitivity)
		look.x = clampf(look.x, -1.53 if cockpit else -PI, 1.53 if cockpit else PI)
		look.y = clampf(look.y, -.92, .48 if cockpit else .30)
		look_hold = 1.5
		get_viewport().set_input_as_handled()
	if event is InputEventKey and event.pressed and not event.echo:
		var k:int = event.keycode if event.keycode else event.physical_keycode
		if k in [KEY_B,KEY_E] or (mode != WALK and k in [KEY_C,KEY_R,KEY_L]):
			command(k)
			get_viewport().set_input_as_handled()

func command(key:int):
	if active:
		_keys.append(key)

func nearest_car(unlimited := false) -> CharacterBody3D:
	var chosen:CharacterBody3D
	var best := INF
	for car in cars:
		var pt:Vector3 = car.to_local(player.global_position)
		var size := Models.dimensions(int(car.get_meta("model")))
		var d := Vector2(maxf(0., absf(pt.x)-size.x*.5),maxf(0.,absf(pt.z)-size.z*.5)).length()
		if not unlimited:
			if d > 1.45 or absf(pt.y) > 1. or absf(pt.z) > size.z*.49:
				continue
			var occluder := _ray(player.global_position + UP, car.global_position + UP, car)
			if not occluder.is_empty():
				continue
		d += absf(pt.y)
		if d < best:
			best = d
			chosen = car
	return chosen

func _dispatch(key:int):
	if key == KEY_B:
		if mode == WALK:
			_mount_board()
		elif mode == SKATE:
			_dismount()
		else:
			_notice_for("E   Najpierw wysiądź")
	elif key == KEY_E:
		if mode == WALK:
			var c := nearest_car()
			if c != null:
				_enter(c)
			else:
				_notice_for("Podejdź do drzwi auta")
		elif mode == CAR:
			_dismount()
		else:
			_notice_for("B   Najpierw schowaj deskę")
	elif mode != WALK:
		match key:
			KEY_C:
				cockpit = not cockpit
				look = Vector2.ZERO
				orbit = look
				_camera_tick(0.,true)
			KEY_L:
				if mode == CAR:
					lights = not lights
			KEY_R:
				_recover()

func start(initial:int):
	if mode != WALK:
		_restore(player.global_position, player.rig.rotation.y)
	active = true
	_keys.clear()
	_notice_s = 0.
	if not _ready_to_drive:
		_ground_fleet()
	if initial == CAR:
		var c := nearest_car(true)
		if c == null:
			_notice_for("Brak dostępnego auta")
		else:
			_enter(c)
	elif initial == SKATE:
		_mount_board(true)

func _ground_fleet():
	_ready_to_drive = true
	for car in cars:
		var h := _floor(car.global_position,car,1.3,1.8)
		if h.is_empty():
			push_warning("No support at parking spot "+str(car.global_position))
			continue
		car.global_position.y = h.position.y
		var contacts := _wheels(car)
		_fit(car,contacts,0.,true)
		car.reset_physics_interpolation()

func _enter(c:CharacterBody3D):
	body = c
	car_model = c.get_meta("model")
	mode = CAR
	lights = c.get_meta("lamps")
	Models.parked(c.get_child(0), false)
	Models.occupy(c.get_child(0),true)
	_begin_ride()

func _board_clear(pos:Vector3) -> bool:
	# Use the actual rider collider. The broader walking egress capsule
	# can reject a valid stance on narrow lanes and stair landings.
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = board.get_child(1).shape
	q.transform = Transform3D(Basis.IDENTITY,pos+board.get_child(1).position)
	q.exclude = [player.get_rid(),board.get_rid()]
	return get_world_3d().direct_space_state.intersect_shape(q,1).is_empty()

func _mount_board(starting:=false):
	# Legacy menu starts can still be settling when the menu releases
	# the player. Keep manual mounts limited to normal deck reach.
	var h := _floor(player.global_position, board, .33, 1.15 if starting else .38)
	# At a menu start near a pavement edge, find a clear deck-sized landing
	# within a single step. Normal B presses never move the player sideways.
	if starting and not h.is_empty() and not _board_clear(h.position):
		for step in [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT]:
			var offset:Vector3 = step.rotated(UP,player.rig.rotation.y)*.38
			var test := _floor(player.global_position+offset,board,.33,.38)
			if not test.is_empty() and test.normal.y>=.84 and absf(test.position.y-h.position.y)<.16 and _board_clear(test.position):
				h = test
				break
	if h.is_empty() or h.normal.y < .84 or not _board_clear(h.position):
		_notice_for("Wybierz płaskie, wolne miejsce")
		return
	body = board
	car_model = -1
	mode = SKATE
	body.global_position = h.position
	body.rotation.y = player.rig.rotation.y
	body.collision_layer = 1
	body.collision_mask = player.collision_mask
	body.show()
	_begin_ride()

func _begin_ride():
	saved_camera = get_viewport().get_camera_3d()
	saved_player = {"layer":player.collision_layer,"mask":player.collision_mask,
		"process":player.process_mode,"visible":player.visible}
	player.process_mode = PROCESS_MODE_DISABLED
	player.collision_layer = 0
	player.collision_mask = 0
	player.hide()
	player.velocity = Vector3.ZERO
	player.global_position = body.global_position
	_reset_ride()
	camera.make_current()
	_camera_tick(0.,true)

func _reset_ride():
	speed = 0.
	vertical = 0.
	hull_pitch = 0.
	hull_roll = 0.
	bounce = 0.
	bounce_v = 0.
	steering = 0.
	throttle = 0.
	grounded = true
	braking = false
	push_time = 0.
	jump_time = 0.
	curb = 0.
	on_kerb = false
	_wheel_y.clear()
	stalled = 0.
	safe_meter = 0.
	look = Vector2.ZERO
	look_hold = 0.
	orbit = Vector2.ZERO
	cockpit = false
	travel = body.get_meta("odometer")
	drive_yaw = body.rotation.y
	cam_turn = drive_yaw
	_canopy_orbit = 0.
	previous_safe = body.global_transform
	last_safe = previous_safe
	last_clear = previous_safe
	body.reset_physics_interpolation()
	_notice_s = 0.
	_fit(body, _wheels(body), 0., true)

func _standing_space(pos:Vector3, ignore:CharacterBody3D = null) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _clearance
	q.transform = Transform3D(Basis.IDENTITY,pos + UP*(.07 + _clearance.height*.5))
	q.exclude = [player.get_rid()]
	if ignore:
		q.exclude = [player.get_rid(),ignore.get_rid()]
	return get_world_3d().direct_space_state.intersect_shape(q,1).is_empty()

# The pedestrian capsule is 85 mm wider than the rider on each side.
# After a stop against a car or wall, test a short step away from it.
func _step_off_board() -> bool:
	var origin := body.global_position
	var yaw := body.rotation.y
	for radius in [.18,.32]:
		for angle in [PI,PI*.5,-PI*.5,0.,PI*.75,-PI*.75,PI*.25,-PI*.25]:
			var offset := FORWARD.rotated(UP,yaw+float(angle))*float(radius)
			var ground := _floor(origin+offset,body,.14,.14)
			if ground.is_empty() or ground.normal.y < .86:
				continue
			var target:Vector3 = ground.position
			if not _standing_space(target,body):
				continue
			# Sweep the current rider so a thin fence cannot be crossed.
			if body.test_move(body.global_transform,target-origin,null,.001):
				continue
			var middle := _floor(origin.lerp(target,.5),body,.09,.09)
			if middle.is_empty() or middle.normal.y < .86:
				continue
			_restore(target+UP*.021,yaw)
			return true
	return false

func _dismount():
	if not grounded or absf(speed) > (.6 if mode == CAR else 2.2):
		_notice_for("Zatrzymaj się, by wrócić do spaceru")
		return
	if mode == SKATE:
		if _standing_space(body.global_position,body):
			_restore(body.global_position + UP*.021,body.rotation.y)
			return
		if absf(speed)<.05 and _step_off_board():
			return
	else:
		var dims := Models.dimensions(car_model)
		for dz in [-.29,.57,-.96,1.18]:
			for side in [-1.,1.]:
				var pos := body.to_global(Vector3(side*(dims.x*.5+.64),0.,dz))
				var h := _floor(pos, body, .54, .52)
				if h.is_empty() or h.normal.y < .86:
					continue
				var target:Vector3 = h.position
				if not _ray(body.global_position + UP, target + UP,body).is_empty():
					continue
				if _standing_space(target):
					_restore(target + UP*.025,body.rotation.y)
					return
	_notice_for("Brak miejsca. Przesuń się i spróbuj ponownie")

func _restore(pos:Vector3, yaw:float):
	if mode == CAR:
		Models.parked(body.get_child(0),snow)
		Models.occupy(body.get_child(0),false)
		body.set_meta("lamps", lights)
		hull_pitch = 0.
		hull_roll = 0.
		braking = false
		bounce = 0.
		_fit(body,_wheels(body),0.,true)
	elif mode == SKATE:
		board.collision_layer = 0
		board.collision_mask = 0
		board.hide()
	body.set_meta("odometer",travel)
	body.velocity = Vector3.ZERO
	body = null
	car_model = -1
	mode = WALK
	speed = 0.
	vertical = 0.
	grounded = true
	cockpit = false
	lights = false
	_notice_s = 0.
	player.collision_layer = saved_player.layer
	player.collision_mask = saved_player.mask
	player.visible = saved_player.visible
	player.process_mode = saved_player.process
	player.restart_at(pos, yaw, -.08)
	if is_instance_valid(saved_camera):
		saved_camera.make_current()
	else:
		player.rig.camera.make_current()

func _ray(a:Vector3,b:Vector3,ignore:CharacterBody3D,mask:int=0xffffffff) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a,b,mask)
	q.exclude = [player.get_rid(),ignore.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(q)

func _floor(p:Vector3,c:CharacterBody3D,above:float=.36,below:float=.73) -> Dictionary:
	# CityLife obstacles are never road support.
	var h := _ray(p + UP*above,p - UP*below,c,1)
	if h.is_empty() or h.normal.y < .60 or h.collider is CharacterBody3D:
		return {}
	return h

func _index_ways():
	# Merged legacy collision meshes group multiple finishes. For those, use
	# mapped road centrelines with known surface tags, bucketed in 24 m cells.
	var path := "res://v660/ways.json"
	if not FileAccess.file_exists(path):
		return
	var ways = JSON.parse_string(FileAccess.get_file_as_string(path))
	var corridor = JSON.parse_string(FileAccess.get_file_as_string("res://v660/moscickiego/roads.json"))
	ways["mos"] = ["Ignacego Mościckiego","tertiary",corridor.axis,"asphalt"]
	for road in corridor.links:
		if road[2] in ["tertiary","residential","secondary"]:
			ways["mos"+road[0]] = [road[1],road[2],road[3],"asphalt"]
	for w in ways.values():
		if not w[3] in ["asphalt","sett","paving_stones"]:
			continue
		var distance := 1.55 if w[1] in ["path","footway","steps"] else 3.35
		for i in range(1,w[2].size()):
			var left := Vector2(w[2][i-1][0],w[2][i-1][1])
			var right := Vector2(w[2][i][0],w[2][i][1])
			var rect := Rect2(left,right-left).abs().grow(distance)
			var lo := Vector2i((rect.position/24.).floor())
			var hi := Vector2i((rect.end/24.).floor())
			for x in range(lo.x,hi.x+1):
				for y in range(lo.y,hi.y+1):
					var key := Vector2i(x,y)
					if not _road_grid.has(key):
						_road_grid[key] = []
					_road_grid[key].append([left,right,distance,w[3]])

func _mapped_surface(pt:Vector2) -> String:
	var best := INF
	var finish := ""
	for edge in _road_grid.get(Vector2i((pt/24.).floor()),[]):
		var d := Geometry2D.get_closest_point_to_segment(pt,edge[0],edge[1]).distance_to(pt)
		if d < best and d <= edge[2]:
			best = d
			finish = edge[3]
	if finish == "asphalt":
		return "asfalt"
	if finish == "paving_stones" and snow:
		return "śnieg"
	return "bruk"

func _material_at(h:Dictionary) -> String:
	var p:Vector3 = h.position
	var name_hint:String = str(h.collider.get_parent().name," ",h.collider.name).to_lower()
	if h.collider.has_meta("surface"):
		name_hint = str(h.collider.get_meta("surface")).to_lower()
	_surface_hint = name_hint
	if p.z>=11. and p.z<=40. and p.x> -219. and p.x< -198. and str(h.collider.name).begins_with("Public_"):
		return "asfalt" if preload("res://v660/moscickiego/parking.gd").surface(p)>=0. else ("śnieg" if snow else "bruk")
	if name_hint.contains("snow") or name_hint.contains("śnieg"):
		return "śnieg"
	if name_hint.contains("asphalt") or name_hint.contains("asfalt"):
		return "asfalt"
	if name_hint.contains("cobble") or name_hint.contains("sett") or name_hint.contains("bruk"):
		return "bruk"
	for polygon in _car_areas:
		if Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),polygon):
			# Central Krakowska uses setts. The eastern Targowa branch is asphalt.
			return "asfalt" if p.x > 54.0 else "bruk"
	if snow and ("grass" in name_hint or "pavement" in name_hint or "sidewalk" in name_hint or "walkway" in name_hint or "park" in name_hint):
		return "śnieg"
	return _mapped_surface(Vector2(p.x,p.z))

func _wheels(c:CharacterBody3D) -> Dictionary:
	var i:int = c.get_meta("model")
	var track := Models.dimensions(i).x - .234 if i>=0 else .182
	var spacing := Models.wheelbase(i) if i>=0 else .366
	var heights := PackedFloat32Array()
	var hits := 0
	var sum := 0.
	var contact := {}
	var kerb := false
	var lip := {}
	var centre := _floor(c.global_position,c)
	for z in [-.5,.5]:
		for x in [-.5,.5]:
			var h := _floor(c.to_global(Vector3(x*track,0.,z*spacing)),c)
			if not h.is_empty():
				var shape_name:String = str(h.collider.name).to_lower()
				if "kerb" in shape_name or "curb" in shape_name:
					kerb = true
				heights.append(h.position.y)
				if lip.is_empty() or h.position.y>lip.position.y:lip=h
				sum += h.position.y
				hits += 1
				contact = h
			else:
				heights.append(INF)
	if not centre.is_empty():
		contact = centre
	var y := sum/hits if hits else c.global_position.y
	# While straddling a high ledge the wheels can sit on two levels.
	# The deck must rest on the lip instead of embedding the rider in it.
	if i<0:
		if not centre.is_empty():y=maxf(y,centre.position.y-.012)
		# A front axle on a sharp lip can raise the board even when the
		# deck centre is still over the lower slab. Keep the rider hull
		# above the contact plane, allowing for its 45 mm base clearance.
		for height in heights:
			if is_finite(height) and height-y>.072:
				y=height-.039
	for k in 4:
		if is_inf(heights[k]):
			heights[k] = y
	var rise := (heights[0]+heights[1]-heights[2]-heights[3])*.5
	var crossfall := (heights[1]+heights[3]-heights[0]-heights[2])*.5
	var err := (heights[0]-heights[1]-heights[2]+heights[3])*.25
	return {"hit":contact,"lip":lip,"n":hits,"kerb":kerb,"heights":heights,"y":y,"grade":atan2(rise,spacing),
		"camber":atan2(crossfall,track),"travel":PackedFloat32Array([err,-err,-err,err])}

func _fit(c:CharacterBody3D, contacts:Dictionary,dt:float, reset:bool):
	var model:Node3D = c.get_child(0)
	var skate := c == board
	var p:float = c.get_meta("pitch")
	var r:float = c.get_meta("roll")
	if contacts.n >= 2 and (c != body or grounded):
		var y:float = contacts.y
		var climb := y-c.global_position.y
		if not reset and not skate:
			bounce_v -= clampf(climb*12.,-.48,.48)
		c.global_position.y = y
		p = clampf(contacts.grade,-.42,.42)
		r = clampf(contacts.camber,-.33,.33)
		c.set_meta("pitch",p)
		c.set_meta("roll",r)
	model.rotation = Vector3(p,0.,r)
	if _car_ao:
		var shadow:Decal = c.get_node("Grounding")
		shadow.rotation = model.rotation
		var separation:float = maxf(0.,c.global_position.y-contacts.y)
		shadow.position.y = .008-separation
		shadow.modulate.a = (1.-smoothstep(.0,.48,separation)) if contacts.n >= 2 else 0.
	c.get_child(1).rotation = Vector3(p,0.,r) if not skate else Vector3.ZERO
	if skate:
		var air_gap:float = maxf(0.,c.global_position.y-contacts.y)
		_skate_shade.visible = contacts.n>=2 and air_gap<.68
		_skate_shade.rotation = model.rotation
		_skate_shade.position = Vector3(.075,.026-air_gap,.055)
		_skate_shade.scale = Vector3.ONE*(1.+air_gap*.46)
		_shade_material.albedo_color.a = 1.-smoothstep(.0,.68,air_gap)
	if c == body:
		grade = p
		on_kerb = contacts.kerb
		_wheel_y = contacts.heights
		if not contacts.hit.is_empty() and grounded:
			surface = _material_at(contacts.hit)
		if skate:
			var kick := sin(PI*clampf(jump_time/.49,0.,1.))
			var tip := kick * clampf(vertical*.15,-.17,.37)
			model.rotation.x += tip+hull_pitch
			model.position.y = .183*sin(hull_pitch)
			model.rotation.z += .09*steering
			var phase := clampf(1.-push_time/push_period,0.,1.) if push_time > 0. else 0.
			rider.pose(steering,phase,kick,clampf(bounce*10.,0.,1.),speed)
			Models.pose(model,travel,steering*.12)
		else:
			bounce_v -= (110.*bounce+13.*bounce_v)*dt
			bounce = clampf(bounce + bounce_v*dt,-.045,.055)
			Models.pose(model,travel,steering,lights,braking,hull_pitch,hull_roll,bounce,contacts.travel,absf(speed))
	elif not skate:
		Models.pose(model,c.get_meta("odometer"),0.,c.get_meta("lamps"),false,0.,0.,0.,contacts.travel)

func _pose_clear(t:Transform3D) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = body.get_child(1).shape
	q.transform = t * body.get_child(1).transform
	q.exclude = [player.get_rid(),body.get_rid()]
	return get_world_3d().direct_space_state.intersect_shape(q,1).is_empty()

func _recover():
	for pose in [previous_safe,last_safe,last_clear]:
		if not _pose_clear(pose):
			continue
		var h := _floor(pose.origin, body, .6, .6)
		if h.is_empty():
			continue
		body.global_transform = pose
		body.velocity = Vector3.ZERO
		_reset_ride()
		_camera_tick(0.,true)
		recoveries += 1
		_notice_for("Pozycja przywrócona")
		return
	_notice_for("Pozycja zajęta. Spróbuj ponownie")

func _rotate_safe(yaw:float):
	if absf(yaw) < .000001:
		return
	var candidate := body.global_transform
	candidate.basis = Basis(UP,body.rotation.y + yaw)
	if mode == SKATE or _pose_clear(candidate):
		body.rotation.y += yaw
	else:
		speed *= .86

# Give the native pedestrian controller room to walk around the bonnet.
# It normally steers around a single walking player; the occupied vehicle
# extends roughly two metres further. Its own step_actor() still decides
# each stride, including collision checks, speed and animation.
func _pedestrian_clearance():
	if not is_instance_valid(environment.city.people):
		return
	var size := Models.dimensions(car_model) if mode==CAR else Vector3(.53,1.8,.812)
	var direction := -1. if speed<-.1 or (absf(speed)<=.1 and throttle<-.05) else 1.
	# Predict the next 1.65 s. Throttle adds the distance the vehicle can
	# cover from rest, while coasting only depends on the current speed.
	var launch := maxf(0.,direction*throttle)*4.5 if not braking else 0.
	var advance := clampf(1.05+absf(speed)*1.65+launch,1.05,11.5)
	if mode==SKATE:
		# A walker needs time to sidestep an approaching rider. Shorten
		# the forecast when carving, and avoid moving people behind us.
		direction=1.
		var look_ahead:=lerpf(.94,.48,absf(steering))
		advance=clampf(.42+maxf(0.,speed)*look_ahead,.77,4.4)
	for person in environment.city.people.actors:
		if not is_instance_valid(person) or not person.is_visible_in_tree() or person.seat_mix>.1:
			continue
		var here:Vector3=person.global_position
		var local:=body.to_local(here)
		var width:float=size.x*.5+person.radius
		if absf(local.y)>.75 or absf(local.x)>width+.36:
			continue
		var along:float=-local.z*direction
		if mode==SKATE and along<-.2:continue
		if along< -size.z*.5-.52 or along>size.z*.5+advance:
			continue
		if person.escape_time>.05 and person.escape_goal.is_finite():
			continue
		var sign_x:=1. if local.x>=0. else -1.
		for delta in [0.,.77,-.77,1.46,-1.46]:
			var dest:=body.to_global(Vector3(sign_x*(width+.94),local.y,local.z+float(delta)))
			var h:=_floor(dest,body,.3,.36)
			if h.is_empty() or h.normal.y<.85 or not _standing_space(h.position,body):
				continue
			# Retain a clear route to the pavement and reject drop-offs.
			var middle:=_floor(here.lerp(h.position,.5),body,.24,.25)
			if middle.is_empty() or not _ray(here+UP*.75,h.position+UP*.75,body,1).is_empty():
				continue
			person.escape_goal=h.position
			person.escape_time=clampf(here.distance_to(h.position)*1.25,1.35,3.8)
			avoidance_requests+=1
			break

func _driving(dt:float,accel:float,brake:float,turn:float):
	# Friction circle bounds simultaneous longitudinal and lateral demand.
	var mu := .38 if surface == "śnieg" else (.69 if surface == "bruk" else .91)
	var gravity := 9.81
	var hand := Input.is_action_pressed("jump")
	var prev := speed
	var power := float([3.5,4.1,4.5,4.2,3.0,4.4,5.1,2.9][car_model])
	var reverse := speed < -.04
	var service := (accel > 0. and reverse) or (brake > 0. and speed > .04)
	braking = service or hand
	throttle = move_toward(throttle,0. if braking else accel-brake,dt*(4.4 if accel > 0. or brake > 0. else 30.))
	if hand or service:
		speed = move_toward(speed, 0., dt * gravity * mu * (.75 if hand else .94))
	elif grounded:
		var drive := power * maxf(0.,1.-maxf(0.,speed)/27.) * throttle if throttle > 0. else throttle*2.7
		var grade_force := -gravity*sin(grade)
		if throttle == 0. and absf(speed) < .22 and absf(grade_force) < 1.65:
			speed = move_toward(speed,0.,1.5*dt)
		else:
			speed += dt*(clampf(drive,-mu*gravity,mu*gravity)+grade_force)
			speed = move_toward(speed,0.,dt*(.24+.0048*speed*speed+.17*float(surface=="śnieg")))
	speed = clampf(speed, -5.5, 23.)
	var max_steer := .61/(1.+speed*speed*.006)
	steering = move_toward(steering, turn*max_steer, dt*(1.9 if turn == 0. else 1.48))
	var wheelbase := Models.wheelbase(car_model)
	var requested := tan(steering) * speed / wheelbase
	var remaining := sqrt(maxf(.12,1.-pow(clampf((speed-prev)/(dt*mu*gravity),-.97,.97),2.)))
	var limit := mu*gravity*remaining/maxf(1.0,absf(speed))
	var yaw_rate := clampf(requested,-limit,limit)
	if hand:
		yaw_rate += turn * .35 * signf(speed) * smoothstep(.5, 4.,absf(speed))
	if grounded:
		_rotate_safe(yaw_rate*dt)
	# The rear axle loses lateral authority under the handbrake. Let the
	# travel direction relax towards the front axle instead of snapping.
	drive_yaw = lerp_angle(drive_yaw, body.rotation.y + steering*.29, 1.-exp(-dt*(2.3 if hand else 14.*mu)))
	hull_pitch = lerpf(hull_pitch, clampf((speed-prev)/dt * .004,-.043,.034),1.-exp(-dt*8.))
	hull_roll = lerpf(hull_roll, clampf(-yaw_rate*speed*.008,-.064,.064),1.-exp(-dt*8.))

func _skating(dt:float,accel:float,brake:float,turn:float):
	var grip := .46 if surface == "śnieg" else (.82 if surface == "bruk" else 1.)
	var drag := .96 if surface == "śnieg" else (.57 if surface == "bruk" else .29)
	braking = brake > 0.
	steering = move_toward(steering,turn,dt*3.65)
	if grounded:
		if Input.is_action_just_pressed("jump"):
			# Holding push during a low-speed takeoff transfers a short
			# forward impulse from the rear foot. Space alone stays vertical.
			if accel>0. and not braking and speed>=-.16:
				var takeoff := minf(1.23,9.81*grip*.19)*accel
				speed=maxf(speed,takeoff)
			vertical = 2.64
			grounded = false
			jump_time = 0.
			push_time = 0.
		if braking:
			push_time = 0.
			speed = move_toward(speed, 0., dt * (2.65 + 2.4*grip))
		elif grounded:
			if accel > 0. and push_time <= 0.:
				push_period = lerpf(.70,.53,smoothstep(0.,6.,speed))
				push_time = push_period
			if push_time > 0.:
				push_time = maxf(0.,push_time-dt)
				var phase := 1.-push_time/push_period
				var impulse := sin(PI*clampf((phase-.16)/.59,0.,1.))
				var uphill := 1.+.48*smoothstep(.02,.13,grade)
				speed += impulse * dt * 7.8 * uphill * sqrt(grip) * maxf(0.,1.-speed/9.3)
			speed -= 9.81 * sin(grade)*dt
			speed = move_toward(speed,0., dt*(drag+.018*speed*speed+.17*absf(steering)))
		speed = clampf(speed,-3.8,11.)
		# Front and rear trucks countersteer. At walking pace the trucks
		# determine turn radius. Faster turns run out of lateral grip first.
		var curvature := 2.*tan(steering*.12)/.366
		var limit := minf(1.68,9.81*grip/maxf(.25,absf(speed)))
		var rate := clampf(curvature*speed,-limit,limit)
		# With the tail loaded under braking, the front truck can clear
		# the ground for a kickturn around the rear truck. Sweep the
		# capsule along that arc, preserving nearby walls and parked cars.
		var load_tail := (1.-smoothstep(.2,1.4,absf(speed))) if braking and grounded else 0.
		hull_pitch=move_toward(hull_pitch,absf(steering)*load_tail*.113,.71*dt)
		var rear := body.global_basis.z*.183
		var pivot := smoothstep(.008,.066,hull_pitch)*load_tail
		_rotate_safe(lerpf(rate,steering*2.15,pivot)*dt)
		if pivot>0.:
			body.move_and_collide((rear-body.global_basis.z*.183)*pivot,false,.002)
		drive_yaw = lerp_angle(drive_yaw,body.rotation.y,1.-exp(-14.*grip*dt))
	else:
		jump_time += dt
	bounce = move_toward(bounce,0.,dt*.38)

func _count_contact(label:String):
	var tick := Engine.get_physics_frames()
	# One sustained impact produces many physics contacts. Keep its peak
	# approach speed instead of reporting one new crash per solver tick.
	if last_hit != label or tick-_last_contact_tick>8:
		collisions += 1
		last_impact = absf(speed)
	else:
		last_impact = maxf(last_impact,absf(speed))
	last_hit = label
	_last_contact_tick = tick

func _impact(hit:KinematicCollision3D):
	var n := hit.get_normal()
	var other := hit.get_collider()
	_count_contact(str(other.name) if other is Node else "world")
	var dir := FORWARD.rotated(UP,drive_yaw) * signf(speed)
	var glancing := absf(dir.dot(n))
	var slide := hit.get_remainder().slide(n)
	slide.y = 0.
	if glancing < .68 and slide.length_squared() > .000001:
		body.move_and_collide(slide,false,.002)
		speed *= .93*(1.-glancing*.6)
	else:
		speed = 0.
		throttle = 0.
		push_time = 0.
		bounce = .04

func _step(dt:float):
	var start_pos := body.global_position
	var motion := FORWARD.rotated(UP,drive_yaw) * speed * dt
	if not grounded:
		vertical -= 10.65*dt
		if vertical > 0.:
			var ceiling := body.move_and_collide(UP*vertical*dt,false,.002)
			if ceiling:
				# At the beginning of an ollie the foot capsule may still
				# touch a kerb. A side contact can slide upward. Only a
				# downward facing surface should cancel the jump.
				var normal:=ceiling.get_normal()
				if normal.y<-.08:
					vertical = 0.
				else:
					var continue_up:=ceiling.get_remainder().slide(normal)
					if continue_up.y>.00001:
						var edge:=body.move_and_collide(continue_up,false,.001)
						if edge and edge.get_normal().y<-.08:
							vertical=0.
	if motion.length_squared() > .00000001:
		var hit := body.move_and_collide(motion,false,.002)
		if hit:
			_impact(hit)
	var contacts := _wheels(body)
	var dy:float = contacts.y-body.global_position.y
	var support:bool = contacts.n >= 2
	var threshold := .04 if mode == SKATE else .20
	if grounded and (not support or dy < -threshold):
		grounded = false
		vertical = 0.
	if not grounded and vertical <= 0.:
		if support and dy >= vertical*dt and dy <= threshold+.035:
			grounded = true
			bounce = clampf(-vertical*.03,0.,.11)
			vertical = 0.
			jump_time = 0.
		else:
			var land := body.move_and_collide(UP*vertical*dt,false,.002)
			if land and land.get_normal().y > .68:
				grounded = true
				vertical = 0.
				jump_time = 0.
				contacts = _wheels(body)
	# Resolve individual tyre impulses, even when only one axle or one
	# wheel mounts a kerb and the centre of mass rises by a few millimetres.
	var step_up := 0.
	if grounded and contacts.kerb and not on_kerb and _wheel_y.size()==4:
		for i in 4:
			step_up = maxf(step_up,contacts.heights[i]-_wheel_y[i])
		curb = step_up
		if mode == CAR:
			speed *= 1.-minf(.24,step_up*1.6)
			bounce_v -= step_up*6.
	if grounded and (dy > threshold+.035 or (mode==SKATE and step_up>.028)):
		# Abrupt rise too large to climb. Undo only this physics step.
		body.global_position = start_pos
		# Preserve the actual raised collider in impact telemetry. This also
		# identifies a sustained wheel and hull contact as one obstruction.
		var lip:Dictionary=contacts.lip
		_count_contact(str(lip.collider.name) if not lip.is_empty() else "kerb")
		speed = 0.
		contacts = _wheels(body)
	elif grounded and absf(dy) > .022:
		curb = dy
		speed *= .81 if mode == SKATE else .96
	var planar := body.global_position-start_pos
	planar.y = 0.
	travel += signf(speed)*planar.length()
	_fit(body,contacts,dt,false)
	body.velocity = (body.global_position-start_pos)/dt
	if grounded and contacts.n == 4:
		last_clear = body.global_transform
		safe_meter += planar.length()
		if safe_meter > 3.2 and absf(speed) > 1. and _pose_clear(body.global_transform):
			previous_safe = last_safe
			last_safe = body.global_transform
			safe_meter = 0.
	if body.global_position.y < last_clear.origin.y-2.8 or body.global_position.y < -32.:
		_recover()
	player.global_position = body.global_position

# Step onto the low, square lips of the older Krakowska meshes. Walking
# remains collision-driven. Test both parts of the move with the complete
# player capsule and only use the horizontal distance lost to the kerb.
func _walk_step(dt:float):
	if not player.is_on_floor() or player.get_slide_collision_count()==0:
		return
	var keys := Input.get_vector("left","right","forward","backward")
	if keys.length_squared()<.2 or Input.is_action_pressed("jump"):
		return
	var dir:Vector3 = (player.rig.basis*Vector3(keys.x,0.,keys.y)).normalized()
	var along:float = player.get_real_velocity().dot(dir)
	if along>1.8 or along<-.25:
		return
	var lip := _floor(player.global_position+dir*.39,board,.22,.10)
	if lip.is_empty() or lip.normal.y<.85:
		return
	var rise:float = lip.position.y-player.global_position.y
	if rise<.035 or rise>.19:
		return
	var up := UP*(rise+.005)
	var forward := dir*minf(.046,(2.55-along)*dt)
	if player.test_move(player.global_transform,up,.001) or player.test_move(player.global_transform.translated(up),forward,.001):
		return
	player.move_and_collide(up,false,.001)
	player.move_and_collide(forward,false,.001)

func _exit_tree():
	traffic_priority.release()

# CityLife can reactivate an actor and set its layer during this very
# frame. Spatial notifications for the reparented collision body would
# otherwise reach the server after the controller's move. Synchronize only
# freshly streamed actors before performing any steering or motion queries.
var _people_last:={}
var actor_syncs:=0
func _sync_people():
	var current:={}
	for person in environment.city.people.actors:
		if not is_instance_valid(person) or not person.is_visible_in_tree():continue
		var point:Vector3=person.global_position
		var key:int=person.get_instance_id()
		current[key]=point
		if _people_last.has(key) and point.distance_squared_to(_people_last[key])<.16:continue
		for child in person.get_children():
			if not child is StaticBody3D or (child.collision_layer&2)==0:continue
			var rid:RID=child.get_rid()
			var expected:Transform3D=child.global_transform
			var previous:Transform3D=PhysicsServer3D.body_get_state(rid,PhysicsServer3D.BODY_STATE_TRANSFORM)
			if previous.origin.distance_squared_to(expected.origin)<.000001:continue
			child.force_update_transform()
			var updated:Transform3D=PhysicsServer3D.body_get_state(rid,PhysicsServer3D.BODY_STATE_TRANSFORM)
			if updated.origin.distance_squared_to(expected.origin)>.000001:
				PhysicsServer3D.body_set_state(rid,PhysicsServer3D.BODY_STATE_TRANSFORM,expected)
			actor_syncs+=1
			if "--trace-crossers" in OS.get_cmdline_user_args():
				var final:Transform3D=PhysicsServer3D.body_get_state(rid,PhysicsServer3D.BODY_STATE_TRANSFORM)
				print("ACTOR_SYNC ",Engine.get_physics_frames()," ",person.name," previous ",previous.origin," expected ",expected.origin," actual ",final.origin," rider ",player.global_position)
	_people_last=current

func _physics_process(dt:float):
	if not active or get_tree().paused:
		return
	_sync_people()
	traffic_priority.tick(self)
	if snow != _winter():
		snow = _winter()
		rider.winter(snow)
		if walking_outfit:walking_outfit.winter(snow)
		for car in cars:
			if car != body:
				Models.parked(car.get_child(0),snow)
	while not _keys.is_empty():
		_dispatch(_keys.pop_front())
	if mode == WALK:
		_walk_step(dt)
	else:
		var throttle_in := Input.get_action_strength("forward")
		var brake_in := Input.get_action_strength("backward")
		var turn := Input.get_axis("right","left")
		if mode == CAR:
			_driving(dt,throttle_in,brake_in,turn)
			if Engine.get_physics_frames()%3==0:_pedestrian_clearance()
		else:
			_skating(dt,throttle_in,brake_in,turn)
			if grounded and (speed>.50 or throttle_in>.5) and Engine.get_physics_frames()%6==0:
				_pedestrian_clearance()
		_step(dt)
		stalled = stalled+dt if throttle_in > .5 and body.velocity.length() < .08 else 0.
		if stalled > 2.:
			_notice_for("R   Przywróć pozycję")
	_hud_tick(dt)

func _process(dt:float):
	if active and mode != WALK and not get_tree().paused:
		_camera_tick(dt,false)

# A branch has no driving collider. For the default chase view, turn the
# boom towards the near tangent of the crown before testing solid walls.
func _clear_canopy(centre:Vector3,heading:float,reach:float) -> float:
	if not is_instance_valid(_winter_garden):
		_winter_garden=get_tree().get_first_node_in_group("chase_canopies")
	if not _winter_garden or not _winter_garden.is_visible_in_tree():
		return 0.
	var adjust := 0.
	for crown in _winter_garden.camera_crowns:
		var delta:Vector3=crown[0]-centre
		var radius:float=crown[2]
		if delta.y>1. or -delta.y>float(crown[1])+1.:continue
		var d := Vector2(delta.x,delta.z).length()
		if d<.01 or d>=reach+radius:continue
		var off := angle_difference(atan2(delta.x,delta.z),heading+adjust)
		var angle := asin(minf(.92,radius/d))
		if absf(off)>=angle:continue
		var side := -1. if off<0. else 1.
		if absf(off)<.08 and absf(_canopy_orbit)>.1:side=signf(_canopy_orbit)
		var weight := 1.-smoothstep(reach+radius*.12,reach+radius,d)
		adjust+=(side*angle-off)*weight
	return clampf(adjust,-1.2,1.2)

func _camera_tick(dt:float,snap:bool):
	var skate := mode == SKATE
	var ease := 1. if snap else 1.-exp(-dt*12.)
	look_hold = maxf(0.,look_hold-dt)
	if look_hold <= 0. and absf(speed) > .6:
		look = look.lerp(Vector2.ZERO,1.-exp(-dt*3.6))
	orbit = orbit.lerp(look,ease)
	cam_turn = lerp_angle(cam_turn,body.rotation.y,ease)
	var target_fov := (72. if cockpit else 67.) + 5.*smoothstep(3.,16.,absf(speed))
	camera.fov = lerpf(camera.fov,target_fov,ease)
	if skate:
		rider.visible = not cockpit
	if cockpit:
		if not skate:Models.head(body.get_child(0),false)
		var eye := Vector3(0.,1.61 - bounce,-.11) if skate else Models.cockpit(car_model)
		var rot := Vector3(orbit.y+grade*.6+(.55*hull_pitch)-(.14 if skate else .208),body.rotation.y+orbit.x,hull_roll*.5)
		camera.global_rotation = rot
		var local:Node3D = body.get_child(0)
		camera.global_position = local.to_global(eye+UP*bounce*.55) if not skate else body.to_global(eye)
	else:
		var lift := .92 if skate else Models.dimensions(car_model).y*.73
		var centre := body.global_position+UP*lift
		var length := 3.15 if skate else (3.19+Models.dimensions(car_model).z*.58)
		var offset := (.39 if skate else -.22) * (1.-smoothstep(1.,8.,absf(speed)))
		var rot := Vector3((-.174 if skate else -.225) + orbit.y + grade*.5,cam_turn+orbit.x+offset,0.)
		var correction := 0. if look_hold>0. else _clear_canopy(centre,rot.y,length)
		_canopy_orbit=lerpf(_canopy_orbit,correction,ease)
		rot.y+=_canopy_orbit
		var wish := Basis.from_euler(rot).z*length
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = _lens
		q.transform = Transform3D(Basis.IDENTITY,centre)
		q.motion = wish
		q.exclude = [player.get_rid(),body.get_rid()]
		var fractions := get_world_3d().direct_space_state.cast_motion(q)
		camera.global_position = centre + wish*maxf(0.,fractions[0]-.008)
		camera.global_rotation = rot
		# A wall can force the chase view into the cabin even when
		# the driver has not explicitly selected first person.
		if not skate:Models.head(body.get_child(0),fractions[0]>=.45)
		if fractions[0] < .45 and not skate:
			camera.global_position = body.get_child(0).to_global(Models.cockpit(car_model))
			camera.global_rotation = Vector3(orbit.y-.075,body.rotation.y+orbit.x,0.)
		elif skate and fractions[0] < .28:
			rider.hide()
			camera.global_position = body.to_global(Vector3(0.,1.59,0.))

func telemetry() -> Dictionary:
	var actor:CharacterBody3D = player if mode == WALK else body
	var p := actor.global_position
	var v := actor.velocity
	return {"mode":mode,"model":car_model,"mps":speed if mode != WALK else v.length(),
		"position":[p.x,p.y,p.z],"velocity":[v.x,v.y,v.z],"yaw":actor.rotation.y if mode != WALK else player.rig.rotation.y,
		"steering":steering,"grounded":grounded if mode != WALK else player.is_on_floor(),
		"surface":surface,"collider":_surface_hint,"grade":grade,"curb":curb,
		"collisions":collisions,"last_hit":last_hit,"impact":last_impact,"recoveries":recoveries,"avoidance_requests":avoidance_requests,
		"lights":lights,"cockpit":cockpit,"odometer":travel,"stalled_s":stalled,"ai_brakes":traffic_priority.interventions,"ai_stops":traffic_priority.stops,"ai_entry_holds":traffic_priority.delayed_entries}
