extends Node3D
const WINDOW=preload("res://citylife/interior.gdshader")
const COVER=preload("res://citylife/snow.gdshader")
var city
var sun:DirectionalLight3D
var env:Environment
var sky:ProceduralSkyMaterial
var leaf_surfaces=[]
var snow_surfaces=[]
var window_nodes=[]
var garlands=[]
const FESTIVE_RULES=preload("res://citylife/festive650.json")
var window_mat=ShaderMaterial.new()
var coating=ShaderMaterial.new()
var exposed=ShaderMaterial.new()
var absent=ShaderMaterial.new()
var lamps=[]
var lamp_mist=preload("res://k63/lamplight.gd").new()
var residential=ShaderMaterial.new()
var wet_road=ShaderMaterial.new()
var road_surfaces=[]
var background=[]
var festive
var litter
var flakes
var flake_mat=ShaderMaterial.new()
var daylight_dir:Vector3
var day_shadow_strength=1.
var dark=.0
var elapsed=.0
var last_season=-1
var last_snow=-1
var slow=.0
var last_christmas=-1
var overrides={}
var last_light_key=Vector3i(-1,-1,-1)
var settling=0.
var winter_branches
var street=preload("res://k63/street.gd").new()
var tracks=preload("res://k63/tracks.gd").new()
var walker
var photo = preload("res://citylife/photo/profile.gd").new()

var minification=preload("res://k63/minification.gd").new()
var square=preload("res://k63/sobieski.gd").new()
var study=preload("res://k63/study.gd").new()
var blue_enabled=true
var plaza_detail=true
var refine=true
var detail=preload("res://k63/sobieski_detail.gd").new()
var snowfield=preload("res://k63/square_snow.gd").new()
var plaza=preload("res://k63/plaza.gd").new()
var quick_dusk=false
var golden=true
var climate=preload("res://v660/climate.gd").new()
func toggle_gold():
	golden=not (golden and city.settings.values.time==2 and not quick_dusk)
	quick_dusk=false
	if golden:city.settings.values.time=2
	seasonal(city.settings.values)
	update_light(0.,city.settings.values,get_viewport().get_camera_3d(),true)
	climate.reflect_choices(self)
	climate.save(self)

var stability=false
var diagnostics
var prior_filter=[]
func toggle_stability():
	if diagnostics:
		diagnostics.legacy()
		return
	var vp=get_viewport()
	if not stability:
		prior_filter=[vp.texture_mipmap_bias,vp.use_taa,vp.screen_space_aa]
		vp.texture_mipmap_bias=maxf(.45,vp.texture_mipmap_bias)
		if RenderingServer.get_current_rendering_method()=="forward_plus":
			vp.use_taa=true
			vp.screen_space_aa=Viewport.SCREEN_SPACE_AA_DISABLED
		elif RenderingServer.get_current_rendering_method()=="mobile":
			vp.screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA
	else:
		vp.texture_mipmap_bias=prior_filter[0]
		vp.use_taa=prior_filter[1]
		if RenderingServer.get_current_rendering_method()!="gl_compatibility":vp.screen_space_aa=prior_filter[2]
	stability=not stability
	print("TW stability ",stability," TAA ",vp.use_taa," mip ",vp.texture_mipmap_bias)
func _unhandled_key_input(event):
	if diagnostics and event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_F5,KEY_F6,KEY_F10]:diagnostics.reset()
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F10 and city and not get_tree().paused:
		refine=not refine
		seasonal(city.settings.values)
		update_light(0.,city.settings.values,get_viewport().get_camera_3d(),true)
		get_viewport().set_input_as_handled()
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F5 and city and not get_tree().paused:
		quick_dusk=not quick_dusk
		seasonal(city.settings.values)
		update_light(0.,city.settings.values,get_viewport().get_camera_3d(),true)
		get_viewport().set_input_as_handled()
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F8:
		toggle_stability()
		get_viewport().set_input_as_handled()
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F6:
		set_photographic_profile(not photo.enabled)
		get_viewport().set_input_as_handled()

func set_photographic_profile(active: bool):
	if not city or photo.enabled == active:
		return
	photo.enabled = active
	photo.render_key = Vector3i(-1,-1,-1)
	photo.refresh_materials()
	if photo.enabled:minification.prepare(city.get_parent(),photo)
	last_snow = -1
	last_season = -1
	window_mat.set_shader_parameter("photographic",active)
	seasonal(city.settings.values)
	update_light(0.,city.settings.values,get_viewport().get_camera_3d(),true)
var preparing=false
func setup(root):
	var loader=get_node_or_null("/root/WinterLoading")
	preparing=loader!=null
	add_child(preload("res://k63/recorder.gd").new())
	await preload("res://k63/install.gd").apply(root.get_parent(),loader)
	if loader:await loader.stage(31,"Oświetlenie uliczne")
	city=root;sun=root.get_parent().get_node("Summer/Sun");env=root.get_parent().get_node("Summer/Atmosphere").environment
	env.sky.process_mode=Sky.PROCESS_MODE_QUALITY
	env.sky.radiance_size=Sky.RADIANCE_SIZE_64
	sky=env.sky.sky_material;daylight_dir=sun.rotation
	day_shadow_strength=sun.shadow_opacity
	photo.prepare(env,sun,sky)
	residential.shader=preload("res://citylife/residential.gdshader")
	wet_road.shader=preload("res://citylife/wet.gdshader")
	for wall in root.get_parent().get_node("K63").find_children("TW_Facade_*","MeshInstance3D",true,false):
		background.append([wall,wall.material_override])
	var shader=Shader.new();shader.code="shader_type spatial; render_mode unshaded, shadows_disabled; void fragment(){discard;}"
	absent.shader=shader
	coating.shader=COVER;coating.set_shader_parameter("shelter",preload("res://citylife/assets/shelter.png"))
	tracks.bind(coating)
	snowfield.setup(coating)
	walker=root.get_parent().get_node("Walker")
	exposed.shader=COVER
	exposed.set_shader_parameter("legacy_shelter",false)
	for mesh in root.get_parent().find_children("*","MeshInstance3D",true,false):
		if loader and loader.budget_spent():await loader.stage(31,"Materiały elewacji")
		if not mesh.mesh or not mesh.visible:continue
		for i in mesh.mesh.get_surface_count():
			var m=mesh.get_active_material(i)
			if not m is StandardMaterial3D:continue
			var id=m.resource_name.to_lower()
			if i==0 and id=="bark" and (mesh.name.begins_with("Linden") or mesh.name.begins_with("Tree OSM")):street.crown(mesh)
			photo.register(mesh,i,m,id)
			if id=="asphalt" and mesh.name.begins_with("asphalt650_"):
				road_surfaces.append([mesh,i])
			if id.begins_with("foliage") or id=="leaf":leaf_surfaces.append([mesh,i,m])
			if snow_material(id):snow_surfaces.append([mesh,i,m])
	if loader:await loader.stage(32,"Tekstury i detale")
	photo.refresh_materials()
	if photo.enabled:await minification.prepare(city.get_parent(),photo,loader)
	if loader:await loader.stage(32,"Witryny i wnętrza")
	var room=preload("res://citylife/assets/window_rooms.glb").instantiate();add_child(room)
	preload("res://k63/windows.gd").prepare(room)
	window_mat.shader=WINDOW
	window_mat.set_shader_parameter("square_view",detail.texture("square_view.rgba",2048,1024,Image.FORMAT_RGBA8))
	window_mat.set_shader_parameter("photographic",photo.enabled)
	window_mat.set_shader_parameter("rooms",preload("res://citylife/assets/lookup651.png"))
	window_mat.set_shader_parameter("palette",preload("res://citylife/assets/palette651.png"))
	window_mat.set_shader_parameter("furnishings",preload("res://citylife/assets/furnish650.png"))
	for mesh in room.find_children("*","MeshInstance3D",true,false):
		mesh.material_override=window_mat;mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	window_mat.set_shader_parameter("home_fraction",FESTIVE_RULES.data.residential.accent_fraction)
	window_mat.set_shader_parameter("retail_fraction",FESTIVE_RULES.data.commercial.accent_fraction)
	window_nodes.append(room)
	for m in root.get_parent().get_node("Krakowska").find_children("*","MeshInstance3D",true,false):
		if m.name.begins_with("rooms"):
			m.material_override=window_mat
			m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			window_nodes.append(m)
		if m.name.begins_with("holiday"):garlands.append(m)
	for q in preload("res://world/krakowska.json").data.lights:add_lamp(Vector3(q[0],q[1],q[2]))
	litter=load("res://citylife/assets/litter.glb").instantiate();add_child(litter);preload("res://citylife/pigment.gd").apply(litter);litter.hide()
	var singles=lamps.size()
	for q in preload("res://citylife/map.json").data.lamps:
		var p=Vector3(q[0],0,-q[1]);p.y=city.floor_at(p,p.x*.0146-p.z*.0265,3.8)+3.83
		if p.is_finite():add_lamp(p)
	lamp_mist.build(self,lamps,lamps.size(),singles)
	# Warm architectural wash at the outer walls. Locations are artistic lighting decisions.
	for p in [Vector3(224,0,-78),Vector3(251,0,-84),Vector3(206,0,-103),Vector3(277,0,-94)]:
		p.y=city.floor_at(p,8.,5.)+2.8
		if p.is_finite():add_lamp(p)
	festive=preload("res://citylife/festive.gd").new();add_child(festive);festive.hide()
	if loader:await loader.stage(33,"Plac Sobieskiego")
	square.setup(root.get_parent(),exposed)
	plaza.setup(root.get_parent(),square.wet,window_mat)
	snowfield.bind_square(root.get_parent(),square.paving)
	await detail.setup(root.get_parent(),self,loader)
	if loader and loader.budget_spent():await loader.stage(33,"Śnieg i oświetlenie")
	make_snow()
	city.settings.values.merge(study.twilight(city.settings.values),true)
	climate.read(self)
	city.settings.values.quality=2
	var player_ui=city.get_parent().get_node("Interface")
	player_ui.config.set_value("display","quality",2)
	player_ui.apply_settings()
	if loader and loader.budget_spent():await loader.stage(33,"Warunki zimowe")
	if DisplayServer.get_name()!="headless":
		if OS.has_environment("TW660_ISOLATED"):
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_size(Vector2i(1920,1080))
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		else:DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	preparing=false
	# Legacy CityLife starts asynchronously on its first physics frame.
	# Its initial apply may have run while the overlay was yielding.
	if loader:root.apply(true)
	if "--tw-probe" in OS.get_cmdline_user_args():
		var probe=preload("res://v660/probe.gd").new()
		add_child(probe)
		probe.call_deferred("run",self)
	elif "--sobieski" in OS.get_cmdline_user_args():study.run(self)
	elif "--sobieski-walk" in OS.get_cmdline_user_args():study.launch_walk(self)
	else:
		var hub=preload("res://v660/start.gd").new()
		hub.name="Explore"
		add_child(hub)
		hub.call_deferred("run",self)
func snow_material(id):
	for token in ["roof","slate60","tile60","pavement","sidewalk","square60","square setts","setts","cobble","grey flags","square flags","square_plate","paving band","courtpaving","kerb","wa51 curb","park grass","yard grass","park asphalt"]:
		if id.contains(token) and not id.contains("glaz"):return true
	return false
func add_lamp(p):
	var l=OmniLight3D.new();add_child(l);l.position=p;l.light_color=Color("#ffbc7b");l.omni_range=10.;l.omni_attenuation=1.55;l.shadow_enabled=false;l.hide();lamps.append(l)
func make_snow():
	flakes=GPUParticles3D.new();add_child(flakes);flakes.emitting=false;flakes.lifetime=4.6;flakes.preprocess=1.8;flakes.amount=4900;flakes.local_coords=false;flakes.visibility_aabb=AABB(Vector3(-20,-20,-20),Vector3(40,40,40))
	var proc=ParticleProcessMaterial.new();proc.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX;proc.emission_box_extents=Vector3(12,.4,12);proc.direction=Vector3(.14,-1,.06);proc.spread=13;proc.initial_velocity_min=1.9;proc.initial_velocity_max=2.9;proc.gravity=Vector3(.12,-.58,.05);proc.scale_min=.22;proc.scale_max=1.05;flakes.process_material=proc
	var quad=QuadMesh.new();quad.size=Vector2(.074,.074)
	flake_mat.shader=preload("res://citylife/flakes.gdshader");flake_mat.set_shader_parameter("shelter",preload("res://citylife/assets/shelter.png"));quad.material=flake_mat;flakes.draw_pass_1=quad;flakes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func seasonal(v):
	if preparing:return
	if quick_dusk:v=study.twilight(v)
	for row in background:row[0].material_override=residential if photo.enabled and v.interiors==1 else row[1]
	for rec in road_surfaces:
		if rec[0].has_meta("district_road"):continue
		if photo.enabled and v.weather>=2:rec[0].set_surface_override_material(rec[1],wet_road)
		elif rec[0].get_surface_override_material(rec[1])==wet_road:rec[0].set_surface_override_material(rec[1],null)
	wet_road.set_shader_parameter("water",1. if v.weather==3 else .79)
	residential.set_shader_parameter("occupancy",clampf(v.window_pct*.01,0.,1.))
	flake_mat.set_shader_parameter("photographic",photo.enabled)
	if last_season!=v.season:
		last_season=v.season;litter.visible=v.season==1
		for rec in leaf_surfaces:
			var m=photo.material(rec[2])
			if v.season==0:rec[0].set_surface_override_material(rec[1],m)
			elif v.season==2:rec[0].set_surface_override_material(rec[1],absent)
			else:
				if not overrides.has(m):
					var autumn=m.duplicate();autumn.albedo_color=[Color("#b48840"),Color("#a96532"),Color("#997440"),Color("#ca9a4a"),Color("#ac7041")][posmod(hash(m.resource_name),5)];overrides[m]=autumn
				rec[0].set_surface_override_material(rec[1],overrides[m])
	var snow=v.season==2
	if int(snow)!=last_snow:
		last_snow=int(snow)
		var copies={}
		for rec in snow_surfaces:
			if rec[0].has_meta("district_road"):continue
			var m=photo.material(rec[2])
			if snow:
				if not copies.has(m):
					var layer=m.duplicate();layer.next_pass=exposed if m.resource_name=="roof" else coating;copies[m]=layer
				rec[0].set_surface_override_material(rec[1],copies[m])
			else:rec[0].set_surface_override_material(rec[1],m)
	square.season(photo.enabled and blue_enabled,v)
	var active=photo.enabled and blue_enabled and plaza_detail and v.season==2
	plaza.enable(active,v)
	snowfield.enable(active)
	detail.enable(refine and photo.enabled and blue_enabled and plaza_detail,v.season==2)
	var restaurant=active and detail.enabled and v.interiors==1 and v.window_pct>=24
	snowfield.walkway.set_shader_parameter("restaurant_lit",1. if restaurant else 0.)
	plaza.ledges.align_planter(detail.enabled)
	square.wet.next_pass=snowfield.rail if active else null
	window_mat.set_shader_parameter("plaza_detail",active)
	window_mat.set_shader_parameter("winter_glass",active and refine)
	coating.set_shader_parameter("cover",.43 if v.weather<2 else .68 if v.weather==2 else .86)
	exposed.set_shader_parameter("cover",coating.get_shader_parameter("cover"))
	if v.christmas!=last_christmas:
		last_christmas=v.christmas
		window_mat.set_shader_parameter("christmas",v.christmas==1)
		if v.christmas==1 and festive.get_child_count()==0:festive.setup(city);festive.shopfronts()
		festive.visible=v.christmas==1
		for m in garlands:m.visible=festive.visible and FESTIVE_RULES.data.public.garlands
	climate.wind(self,v)
	var snowing=snow and v.weather>=2
	flakes.amount_ratio=([.16,.54,1.][v.quality])*(.81 if v.weather==2 else 1.)
	flakes.emitting=snowing;flakes.visible=snowing
	window_mat.set_shader_parameter("density",v.window_pct*.01)
	for room in window_nodes:room.visible=v.interiors==1
func update_light(dt,v,cam,immediate=false):
	if preparing:return
	if quick_dusk:v=study.twilight(v)
	street.tick(city,dt,v.season==2)
	if walker.process_mode!=Node.PROCESS_MODE_DISABLED:tracks.tick(walker,v.season==2,coating)
	snowfield.sync()
	elapsed+=dt
	photo.apply(env,sun,sky,v.quality,v.weather,v.time)
	var amber=golden and v.time==2 and not quick_dusk
	plaza.update_sky(sky,v.time==2 and not amber)
	var h=[7.2,14.5,18.8,23.3,fmod(14.5+elapsed/40.,24.)][v.time]
	var elevation=sin((h-6)*PI/12.)
	var night=1.-smoothstep(-.49,.17,elevation)
	var blue=0.
	if v.season==2 and photo.enabled and blue_enabled:
		blue=smoothstep(-.68,-.25,elevation)*(1.-smoothstep(-.14,.085,elevation))
		night=maxf(night,.73*blue)
	# The directional key stands in for diffuse twilight after sunset.
	# At this time direct solar shadows should contribute very little.
	# Local shadows and the baked sky visibility remain independent.
	if amber:
		blue=0.
		night=.34
	var strength=day_shadow_strength*lerpf(1.,.165,blue if detail.enabled else 0.)
	if not is_equal_approx(sun.shadow_opacity,strength):sun.shadow_opacity=strength
	var t=1. if immediate else 1.-exp(-dt*1.6)
	dark=lerpf(dark,night,t)
	var cloudy=float(v.weather!=0)
	var dusk=1.-smoothstep(.05,.55,absf(elevation))
	var cold=float(v.season==2)
	var key=Vector3i(5 if amber else v.time,v.season,v.weather+10*(0 if quick_dusk else climate.effect))
	if key!=last_light_key:
		settling=4.5
		last_light_key=key
	if immediate or v.time==4 or settling>0.:
		settling=maxf(0.,settling-dt)
		if settling==0. and v.time!=4:t=1.
		var top=Color("#467ab8").lerp(Color("#889aa8"),cloudy*.82).lerp(Color("#404d76"),dusk*.58).lerp(Color("#131d32"),dark)
		var horizon=Color("#bfd1db").lerp(Color("#c0bec0"),cloudy*.65).lerp(Color("#d39372"),dusk*.62).lerp(Color("#384359"),dark)
		# Compose the target once before interpolation. Re-tinting the previous
		# frame made daylight depend on how recently F5 had been used.
		if photo.enabled:
			top=top.lerp(Color("#527d9f"),.19*(1.-dark)*(1.-cloudy))
			top=top.lerp(Color("#413943"),.75*cold*dark*cloudy)
			top=top.lerp(Color("#04194b" if detail.enabled else "#234675"),blue)
		# Cooler zenith under the winter cloud deck. Leave the peach
		# horizon and the non-photographic weather cycle unchanged.
		if detail.enabled and v.time==2:top=top.lerp(Color("#011b46"),blue*.78)
		sky.sky_top_color=sky.sky_top_color.lerp(top,t);sky.sky_horizon_color=sky.sky_horizon_color.lerp(horizon,t);sky.ground_horizon_color=sky.sky_horizon_color;sky.ground_bottom_color=Color("#68736e").lerp(Color("#182236"),dark)
		sun.light_energy=lerpf(sun.light_energy,lerpf((.93-cloudy*.46)*(1.-dusk*.35)*(1.025 if photo.enabled else 1.),.12,dark),t)
		sun.light_color=Color("#fff0d6").lerp(Color("#e4edff"),cold*.60).lerp(Color("#feb484"),dusk*.74).lerp(Color("#acbdd8"),dark)
		var rot=daylight_dir if v.time==1 else Vector3(-maxf(.16,absf(elevation)*1.04),deg_to_rad((h-12)*15.+35.),0.)
		sun.rotation=Vector3(lerp_angle(sun.rotation.x,rot.x,t),lerp_angle(sun.rotation.y,rot.y,t),0)
		env.ambient_light_color=Color("#e2e6ed").lerp(Color("#879ab5"),dark);env.ambient_light_energy=lerpf(.39,.23,dark)
		env.fog_enabled=photo.enabled or v.weather!=0 or dark>.05
		env.fog_density=(.00044 if photo.enabled else .0008)+cloudy*.0013+float(v.weather==3)*.0020
		env.fog_light_color=horizon
		if photo.enabled:
			env.ambient_light_color=env.ambient_light_color.lerp(Color("#c5d5e5"),.21*(1.-dark))
			env.ambient_light_energy=lerpf(.403,.175,dark)
			env.fog_density*=lerpf(.72,.93,dark)
			var snow_night=cold*dark*cloudy
			sky.sky_horizon_color=horizon.lerp(Color("#725c58"),snow_night*.64)
			sky.ground_horizon_color=sky.sky_horizon_color
			env.fog_light_color=sky.sky_horizon_color
			env.ambient_light_color=env.ambient_light_color.lerp(Color("#ab9ea1"),snow_night*.38)
			env.glow_intensity=.22+.32*dark
			env.glow_hdr_threshold=1.16-.24*dark
			env.adjustment_saturation=.985
			if blue>0.:
				sky.sky_horizon_color=sky.sky_horizon_color.lerp(Color("#102d57" if detail.enabled else ("#969eba" if plaza.enabled else "#a9a8b7")),blue)
				sky.ground_horizon_color=sky.sky_horizon_color
				sky.ground_bottom_color=sky.ground_bottom_color.lerp(Color("#566882"),blue)
				env.ambient_light_color=env.ambient_light_color.lerp(Color("#b4c4e1" if detail.enabled else "#adc8f4"),blue)
				env.ambient_light_energy=lerpf(env.ambient_light_energy,.312 if detail.enabled else .34,blue)
				env.fog_light_color=env.fog_light_color.lerp(Color("#667ea0" if detail.enabled else "#8092b4"),blue)
				env.fog_density*=1.-.24*blue
				sun.light_color=sun.light_color.lerp(Color("#b1caff"),blue)
				sun.light_energy=lerpf(sun.light_energy,.055 if detail.enabled else .25,blue)
				env.glow_hdr_threshold=lerpf(env.glow_hdr_threshold,.87,blue)
				env.adjustment_saturation=lerpf(.985,.902 if detail.enabled else 1.04,blue)
		if amber:
			# Grazing southwest sun along Krakowska. Keep a cool sky fill
			# so snow stays blue in shade, including the north side of the square.
			var mist=float(v.weather==3)
			var peach=Color("ffb270").lerp(Color("e5c4ad"),mist*.69)
			sky.sky_top_color=Color("486890")
			sky.sky_horizon_color=peach
			sky.ground_horizon_color=peach
			sky.ground_bottom_color=Color("797782")
			sun.rotation=Vector3(deg_to_rad(-9.2),deg_to_rad(-59.),0.)
			sun.light_color=Color("ffa558")
			sun.light_energy=1.72-.55*mist
			env.ambient_light_color=Color("b6bfeb")
			env.ambient_light_energy=.42
			env.fog_enabled=true
			env.fog_density=.00132+.0019*mist
			env.fog_light_color=Color("f89a66")
			if photo.enabled:
				env.glow_intensity=.38
				env.glow_hdr_threshold=1.04
				env.adjustment_saturation=1.19
		climate.sky_profile(self,v,amber)
	square.light(dark,v.quality,blue if plaza.enabled else 0.)
	plaza.light(blue,dark)
	detail.light(self,blue,dark,v.quality)
	window_mat.set_shader_parameter("blue_hour",blue)
	window_mat.set_shader_parameter("darkness",dark);window_mat.set_shader_parameter("schedule",elapsed*.005)
	flake_mat.set_shader_parameter("darkness",dark)
	residential.set_shader_parameter("night",smoothstep(.1,.94,dark))
	if cam:flakes.global_position=cam.global_position+Vector3.UP*7.+(Vector3(-8.,0.,2.) if climate.applied_wind else Vector3.ZERO)
	slow-=dt
	if slow<=0 or immediate:
		slow=.25
		lamp_mist.refresh(photo.enabled,dark,v.weather)
		for l in lamps:
			l.visible=dark>.001
			l.light_energy=(1.68 if l.position.distance_to(Vector3(-630,-10,340))<43. else 3.12)*smoothstep(0.,1.,dark)
			if detail.enabled and l.global_position.distance_to(Vector3(23.4,4.,-7.5))<1.6:
				l.light_energy*=1.-.21*blue
		if blue>0.:
			for rec in lamp_mist.pool:
				var lamp=rec[0]
				lamp.light_energy*=1.+.62*blue
		if festive.visible:festive.lighting(dark)
