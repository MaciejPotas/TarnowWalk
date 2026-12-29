extends RefCounted

# The row on Krakowska was still on the centre of the old alignment.
# Project each foot onto the surveyed south granite edge and set it
# a further 31 cm into the paving, preserving its original spacing.
const EDGE_A := Vector3(-36.747,-1.092,24.143)
const EDGE_B := Vector3(2.082,.037,2.922)
const EDGE_C := Vector3(44.325,1.194,-17.489)
const COUNT := 13
const BIN_FROM := Vector3(17.162,.483,-5.751)
const BIN_TO := Vector3(17.875,.455,-4.276)

static func _move(vertices:PackedVector3Array,world:Transform3D,counts:Array,feet:Array,visual:bool):
	var inverse:=world.affine_inverse()
	for i in vertices.size():
		var p:=world*vertices[i]
		var far_bin:=Vector3(15.194,.565,-9.937)
		# Sink the former solid lid below the interior liner.
		if visual and Vector2(p.x-far_bin.x,p.z-far_bin.z).length_squared()<.0784 and absf(p.y-far_bin.y-.762)<.024:
			p.y-=.113
			vertices[i]=inverse*p
			continue
		if Vector2(p.x-BIN_FROM.x,p.z-BIN_FROM.z).length_squared()<.0784 and absf(p.y-BIN_FROM.y-.39)<.4:
			if visual and p.y-BIN_FROM.y>.737:p.y-=.113
			vertices[i]=inverse*(p+BIN_TO-BIN_FROM)
			counts[COUNT]+=1
			continue
		var j:=roundi((p.x+38.)/4.7)
		if j<0 or j>=COUNT:continue
		var base:=Vector3(-38.+4.7*j,-1.0597+.129*j,22.08-2.2795*j)
		if absf(p.y-base.y-.39)>.4 or Vector2(p.x-base.x,p.z-base.z).length_squared()>.005:continue
		var a:=EDGE_A if j<9 else EDGE_B
		var b:=EDGE_B if j<9 else EDGE_C
		var run:=Vector2(b.x-a.x,b.z-a.z)
		var right:=Vector2(-run.y,run.x).normalized()
		var t:=Vector2(base.x-a.x,base.z-a.z).dot(run)/run.length_squared()
		var foot:=a.lerp(b,t)+Vector3(right.x*.31,-.010,right.y*.31)
		feet[j]=foot
		vertices[i]=inverse*(p+foot-base)
		counts[j]+=1

# Terrain samples and visible Public triangles use the same height data.
# Patch only the measured boundary of City/Walk surface, after district
# setup has read the lattice and before it constructs either world mesh.
static func _ramp(world):
	var city=world.get_node_or_null("OldTownEast")
	if city==null or city.has_meta("city_join") or city.get("data")==null:return
	if city.data.size()!=3*city.W*city.H or city.W<1:return
	var table=JSON.parse_string(FileAccess.get_file_as_string("res://v660/motion_join.json"))
	var changed:=0
	var mismatch:=0
	for p in table.points:
		var x:int=int(p[0])-city.X
		var z:int=int(p[1])-city.Z
		if x<0 or z<0 or x>=city.W or z>=city.H:
			mismatch+=1
			continue
		var i:int=3*(z*city.W+x)
		if absf(city.data[i]-float(p[3]))<.00001:continue
		if absf(city.data[i]-float(p[2]))>.00001:
			mismatch+=1
			continue
		city.data[i]=float(p[3])
		changed+=1
	city.set_meta("city_join",changed)
	if mismatch:push_warning("Recheck City edge, samples changed %d"%mismatch)
	preload("res://v660/motion_grand.gd").new().build(city)
	preload("res://v660/motion_pavement.gd").build(world,city)
	print("CITY_JOIN ",changed,"/",table.points.size()," changed_baseline=",mismatch)

static func relocate(world):
	_ramp(world)
	var furniture:MeshInstance3D=world.get_node("City/Benches planters and lanterns")
	var body:CollisionShape3D=world.get_node("City/Street furniture/CollisionShape3D")
	if furniture.has_meta("tw660_bollards"):return
	var output:=ArrayMesh.new()
	var counts:=Array()
	counts.resize(COUNT+1)
	counts.fill(0)
	var physical:=counts.duplicate()
	var feet:=Array()
	feet.resize(COUNT)
	for i in furniture.mesh.get_surface_count():
		var arrays:=furniture.mesh.surface_get_arrays(i)
		if i==1 or i==2:
			var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
			_move(vertices,furniture.global_transform,counts,feet,true)
			arrays[Mesh.ARRAY_VERTEX]=vertices
		output.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		output.surface_set_material(i,furniture.mesh.surface_get_material(i))
	var shape:ConcavePolygonShape3D=body.shape.duplicate()
	var points:=shape.get_faces()
	_move(points,body.global_transform,physical,feet,false)
	if counts.min()<32 or physical.min()<36:
		push_error("Missing paired Krakowska bollard geometry %s %s"%[counts,physical])
		return
	shape.set_faces(points)
	body.shape=shape
	furniture.mesh=output
	furniture.set_meta("tw660_bollards",true)
	_details(world,feet)
	print("TW660 Krakowska paired posts ",counts," ",physical)

# Round cast-iron shafts, stepped brass ferrules, anchor plates and
# fasteners. All fittings share one draw call and the original body.
static func _lathe(st:SurfaceTool,foot:Vector3,n:int,profile:Array):
	for j in range(1,profile.size()):
		var low=profile[j-1]
		var high=profile[j]
		var delta:=Vector2(high[0]-low[0],high[1]-low[1]).normalized()
		st.set_color(Color(high[2]))
		for i in n:
			var u:=Vector3(cos(TAU*i/n),0.,sin(TAU*i/n))
			var v:=Vector3(cos(TAU*(i+1)/n),0.,sin(TAU*(i+1)/n))
			for slot in [0,1,2,2,1,3]:
				var side:=u if slot%2==0 else v
				var sample=low if slot<2 else high
				st.set_normal(side*delta.y-Vector3.UP*delta.x)
				st.add_vertex(foot+side*sample[0]+Vector3.UP*sample[1])

static func _details(world,feet:Array):
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in feet:
		_lathe(st,p,24,[
			[.109,-.048],[.109,.035,"252e35"],[.102,.044,"545c60"],[.077,.044,"434f58"],
			[.073,.052,"36414a"],[.070,.092,"3e505c"],[.066,.099,"647880"],
			[.064,.101,"283743"],[.064,.661,"33414b"],[.066,.664,"65747b"],
			[.066,.672,"202c37"],[.064,.675,"535e68"],[.064,.710,"3c4952"],
			[.069,.714,"785433"],[.069,.722,"cf9b51"],[.065,.727,"e9c483"],
			[.065,.771,"b48a52"],[.069,.775,"ebbc72"],[.069,.783,"ca9a5c"],
			[.062,.792,"f1c47b"],[.05,.799,"ae854c"],[.001,.804,"c99c5f"]])
		for i in 4:
			var angle:=TAU*(i+.5)/4.
			var bolt:Vector3=p+Vector3(cos(angle),0.,sin(angle))*.089
			_lathe(st,bolt,6,[[.010,.041],[.010,.053,"7a8282"],[.008,.056,"b4b8af"],[.0001,.056,"9fa49d"]])
	# The deep black liner is recessed inside the rolled lip. A small
	# ring anchors the ribbed sheet-metal basket to the stone pedestal.
	for p in [BIN_TO,Vector3(15.194,.565,-9.937)]:
		_lathe(st,p,32,[[.19,-.022],[.19,.022,"283139"],[.179,.033,"63737a"],
			[.169,.033,"323d42"],[.165,.028,"121a1c"]])
		_lathe(st,p,36,[[.241,.713],[.241,.73,"364049"],[.246,.733,"8c6b41"],
			[.246,.742,"dfa755"],[.241,.746,"efd19d"],[.241,.763,"313c43"],
			[.248,.768,"586970"],[.248,.782,"58646b"],[.241,.79,"aec0c7"],
			[.214,.79,"7c8e96"],[.209,.785,"c4c9cf"],[.209,.777,"353d41"],
			[.197,.777,"c69b5c"],[.192,.771,"986838"],[.192,.692,"192026"],
			[.176,.677,"0e1518"],[.0001,.677,"06090b"]])
	var material:=StandardMaterial3D.new()
	material.vertex_color_use_as_albedo=true
	material.vertex_color_is_srgb=true
	material.metallic=.58
	material.roughness=.382
	st.set_material(material)
	var fixtures:=MeshInstance3D.new()
	fixtures.name="Krakowska_Metalwork"
	fixtures.mesh=st.commit()
	world.add_child(fixtures)
	_shadows(world,feet)

static func _shadows(world,feet:Array):
	var image:=Image.create(64,64,false,Image.FORMAT_RGBA8)
	for x in 64:
		for y in 64:
			var r:=Vector2((x-31.5)/32.,(y-31.5)/32.).length()
			image.set_pixel(x,y,Color(.02,.031,.052,.77*exp(-5.*r*r)+.21*(1.-smoothstep(.19,.42,r))))
	image.generate_mipmaps()
	var material:=StandardMaterial3D.new()
	material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode=BaseMaterial3D.CULL_DISABLED
	material.albedo_texture=ImageTexture.create_from_image(image)
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(material)
	for p in feet:
		for side in [Vector2(-1,-1),Vector2(-1,1),Vector2(1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)]:
			var offset:Vector2=side*.355
			st.set_uv(side*.5+Vector2.ONE*.5)
			st.set_normal(Vector3.UP)
			st.add_vertex(p+Vector3(offset.x,.029+.0146*offset.x-.0265*offset.y,offset.y))
	var shadows:=MeshInstance3D.new()
	shadows.name="Krakowska_Anchors"
	shadows.mesh=st.commit()
	shadows.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(shadows)