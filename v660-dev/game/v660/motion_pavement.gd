extends RefCounted

# Triangular infills already present in the walkable surface require a visible
# finish. Work in metres, in the same frame as the imported collision mesh.
static func _top(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3):
	var n:Vector3=(c-a).cross(b-a).normalized()
	if n.is_zero_approx():return
	if n.y<0.:n=-n
	for p in [a,b,c]:
		st.set_normal(n)
		st.set_uv(Vector2(-1.,1.))
		st.add_vertex(p)

static func _wall(st:SurfaceTool,body:PackedVector3Array,a:Vector3,b:Vector3,depth:float):
	var axis:=Vector3(b.x-a.x,0.,b.z-a.z)
	if axis.length_squared()<.0000001:return
	var outward:=axis.normalized().cross(Vector3.UP)
	var u:=axis.normalized()
	var down:=Vector3.DOWN*depth
	for p in [a,b,b+down,a,b+down,a+down]:
		st.set_normal(outward)
		st.set_uv(Vector2(u.dot(p),-p.y)/1.62)
		st.add_vertex(p)
		body.append(p)

static func _commit(st:SurfaceTool,city,name:String,material:Material):
	var n:=MeshInstance3D.new()
	n.name=name
	n.mesh=st.commit()
	n.material_override=material
	city.add_child(n)

# Terrain boundary cells use the heights of the nearest full lattice
# corner, sometimes from behind the higher walk. Keep those corners
# slightly under the actual joined planes, before building either mesh.
static func _trim(city,edges:Dictionary):
	for e in edges:
		if edges[e]!=1:continue
		var p:Vector3=e[0]
		var q:Vector3=e[1]
		var a:=Vector2(p.x,p.z)
		var b:=Vector2(q.x,q.z)
		if a.distance_squared_to(b)<.0001:continue
		for x in range(maxi(127,floori(minf(p.x,q.x))),ceili(maxf(p.x,q.x))+1):
			for z in range(floori(minf(p.z,q.z)),ceili(maxf(p.z,q.z))+1):
				var t:=Vector2(x,z)
				var projection:=Geometry2D.get_closest_point_to_segment(t,a,b)
				var delta:=projection.distance_to(t)
				if delta>.99:continue
				var cap:=lerpf(p.y,q.y,projection.distance_to(a)/a.distance_to(b))-.024
				var offset:int=3*(x-city.X+(z-city.Z)*city.W)
				city.data[offset]=minf(city.data[offset],cap)

static func build(world,city):
	var source:CollisionShape3D=world.get_node("PavementRepairs/Surface")
	var faces:PackedVector3Array=source.shape.get_faces()
	var st:=SurfaceTool.new()
	var curb:=SurfaceTool.new()
	var body:=PackedVector3Array()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	curb.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count:=0
	var edges:={}
	for j in range(0,faces.size(),3):
		var a:Vector3=source.global_transform*faces[j]
		var b:Vector3=source.global_transform*faces[j+1]
		var c:Vector3=source.global_transform*faces[j+2]
		var centre:Vector3=(a+b+c)/3.
		if centre.x<119. or centre.x>143. or centre.y<4.6:continue
		if not (absf(centre.z+124.)<8.5 or absf(centre.z+82.)<6.):continue
		_top(st,a,b,c)
		count+=1
		for e in [[a,b],[b,c],[c,a]]:
			if e[0]>e[1]:e.reverse()
			if edges.has(e):edges[e]+=1
			else:edges[e]=1
	_trim(city,edges)
	# Walk surface is lower beside the plaza at the south bend. The
	# terrain cell shares this side with the street, not with the top
	# of the retaining wall. Continue its measured grade to the corner.
	var idx:int=3*(126-city.X+(-81-city.Z)*city.W)
	if absf(city.data[idx]-5.14)<.025:
		city.data[idx]=lerpf(city.height(126,-82),city.height(126,-83),-1.)
		for at in [[127,-81,4.87],[127,-82,4.56],[128,-82,5.09],[129,-83,5.05]]:
			var i:int=3*(at[0]-city.X+(at[1]-city.Z)*city.W)
			city.data[i]=minf(city.data[i],at[2])
	# Where the public terrain stops at z=-123, its clipped 1m cell and
	# the ramp share only a partial edge. Close that corner at the surveyed
	# heights of both neighbours, leaving the two levels distinct.
	var n0:=Vector3(126.,6.254,-123.27)
	var n1:=Vector3(127.662,6.308,-122.044)
	var n2:=n0.lerp(n1,(-123.-n0.z)/(n1.z-n0.z))
	var n3:=Vector3(126.,city.height(126,-123),-123.)
	var n4:=Vector3(n2.x,lerpf(n3.y,city.height(127,-123),n2.x-126.),-123.)
	for p in [n0,n3,n4,n0,n4,n2]:
		curb.set_normal((n3-n0).cross(n4-n0).normalized())
		curb.set_uv(Vector2(p.x,-p.y)/1.62)
		curb.add_vertex(p)
	body.append_array(PackedVector3Array([n0,n3,n4,n0,n4,n2]))
	# Exposed edge of the upper paving, below the Market pavement.
	# Its visible fascia and collision are generated from the same vertices.
	for e in edges:
		if edges[e]!=1:continue
		_wall(curb,body,e[0],e[1],1.61)
	# The outside paving touches the City at its integer contour. At the end
	# of the upper courtyard the exterior cell rises about a metre above
	# the lower kerb. Close that side down to the old, exposed paving.
	for edge in [[-82.,-81.],[-124.,-123.],[-123.,-122.]]:
		var a:=Vector3(126.,city.height(126,int(edge[0])),edge[0])
		var b:=Vector3(126.,city.height(126,int(edge[1])),edge[1])
		if absf(b.y-a.y)>.22:_wall(curb,body,a,b,1.71)
	var s1:=Vector3(126.,5.186,-80.759)
	_wall(curb,body,Vector3(126.,5.187,-80.79),s1,1.56)
	var s2:=Vector3(126.085,5.173,-80.037)
	var s3:=Vector3(126.112,5.174,-80.052)
	_wall(curb,body,s1,s2,1.56)
	_wall(curb,body,s2,s3,1.56)
	_top(st,s1,s2,Vector3(126.085,5.192,-80.805))
	body.append_array(PackedVector3Array([s1,s2,Vector3(126.085,5.192,-80.805)]))
	var rim:CollisionShape3D=world.get_node("Rynek/Market floor/CollisionShape3D")
	var slabs:PackedVector3Array=rim.shape.get_faces()
	var count_edges:={}
	for j in range(0,slabs.size(),3):
		for k in 3:
			var a:Vector3=rim.global_transform*slabs[j+k]
			var b:Vector3=rim.global_transform*slabs[j+(k+1)%3]
			if a.x>b.x or (a.x==b.x and a.z>b.z):
				var t:=a
				a=b
				b=t
			if b.x<119. or a.x>143. or a.x<114. or b.x>147.:continue
			if not ((a.z< -117. and b.z< -117.) or (a.z> -90. and a.z< -75. and b.z< -75.)):continue
			var edge:=[a,b]
			count_edges[edge]=int(count_edges.get(edge,0))+1
	for e in count_edges:
		if count_edges[e]!=1:continue
		var inset:=Vector3(0.,0.,-.006 if e[0].z< -100. else .006)
		_wall(curb,body,e[0]+inset,e[1]+inset,1.76)
	_commit(st,city,"PavementApron",city.mat)
	var stone:=StandardMaterial3D.new()
	stone.resource_name="Market granite backing"
	stone.albedo_texture=preload("res://world/district_walk41.jpg")
	stone.albedo_color=Color("e2decc")
	stone.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	stone.roughness=.91
	stone.cull_mode=BaseMaterial3D.CULL_DISABLED
	_commit(curb,city,"MarketApronWall",stone)
	var b:=StaticBody3D.new()
	b.name="MarketApronBacking"
	var shape:=ConcavePolygonShape3D.new()
	shape.backface_collision=true
	shape.set_faces(body)
	var collider:=CollisionShape3D.new()
	collider.shape=shape
	b.add_child(collider)
	city.add_child(b)
	_cathedral(world,city)
	_tower_access(city)
	_south_portal(city)
	preload("res://v660/motion_books.gd").new().build(city)
	preload("res://v660/motion_academy.gd").new().build(city)
	print("MARKET_APRON ",count," traces, ",body.size()/3," closing faces")

# D719 has a surveyed hundred-segment shell and separate projecting
# brick buttresses. Continue both from their actual lower edges. The
# southern portal, stair returns and the existing sill remain exposed.
static func _stoneface(st:SurfaceTool,body:PackedVector3Array,a:Vector3,b:Vector3,upper:float,outer:Vector3):
	var u:=Vector3(a.x,upper,a.z)
	var v:=Vector3(b.x,upper,b.z)
	if u.distance_squared_to(v)<.00001:return
	var axis:Vector3=(v-u).normalized()
	var p:=u+Vector3.DOWN*3.48
	var q:=v+Vector3.DOWN*3.48
	for point in [p,u,v,p,v,q]:
		st.set_normal(outer)
		st.set_uv(Vector2(axis.dot(point),point.y))
		st.add_vertex(point)
		body.append(point)

static func _cathedral(world,city):
	var n:MeshInstance3D=world.get_node("Rynek/Cathedral D719")
	var shell:=PackedVector3Array()
	for parcel in JSON.parse_string(FileAccess.get_file_as_string("res://v660/parcels.json")):
		if parcel[0]!="D719":continue
		for p in parcel[1]:
			shell.append(Vector3(p[0],8.078,p[1]))
		break
	if shell.size()<3:return
	var stone:=SurfaceTool.new()
	var ledge:=SurfaceTool.new()
	var body:=PackedVector3Array()
	stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	ledge.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corners:=PackedVector3Array()
	for j in shell.size():
		var a:=Vector3.UP.cross(shell[j]-shell[j-1]).normalized()
		var b:=Vector3.UP.cross(shell[(j+1)%shell.size()]-shell[j]).normalized()
		var normal:Vector3=(a+b).normalized()
		corners.append(shell[j]+normal*(.082/maxf(.55,normal.dot(a))))
	for j in shell.size():
		var a:Vector3=corners[j-1]
		var b:Vector3=corners[j]
		var normal:=Vector3.UP.cross(b-a).normalized()
		_stoneface(stone,body,a,b,8.078,normal)
		var rear_a:Vector3=shell[j-1]*2.-a
		var rear_b:Vector3=shell[j]*2.-b
		_top(ledge,a,rear_a,rear_b)
		_top(ledge,a,rear_b,b)
		body.append_array(PackedVector3Array([a,rear_a,rear_b,a,rear_b,b]))
	var arrays=n.mesh.surface_get_arrays(0)
	var pos:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var index=arrays[Mesh.ARRAY_INDEX]
	var length:int=index.size() if index!=null else pos.size()
	var sills:=0
	var pillars:={}
	for j in range(0,length,3):
		var face:=[]
		for i in 3:
			var p:Vector3=n.global_transform*pos[index[j+i] if index!=null else j+i]
			if absf(p.y-8.029)<.004:face.append(p)
		if face.size()!=2:continue
		var a:Vector3=face[0]
		var b:Vector3=face[1]
		if a.distance_squared_to(b)<.04:continue
		var edge:=[a,b] if a<b else [b,a]
		if pillars.has(edge):continue
		pillars[edge]=true
		var outward:=Vector3.UP.cross(b-a).normalized()
		_stoneface(stone,body,a,b,8.058,outward)
		sills+=1
	var field:=ShaderMaterial.new()
	field.shader=Shader.new()
	field.shader.code="""shader_type spatial;
render_mode cull_disabled;
uniform sampler2D powder : filter_linear_mipmap_anisotropic, repeat_enable;
void fragment() {
	vec2 uv=UV*vec2(1.48,3.8);
	uv.x+=mod(floor(uv.y),2.0)*.5;
	vec2 edges=abs(fract(uv)-.5);
	float d=min((.5-edges.x)*.68,(.5-edges.y)*.263);
	float block=fract(sin(dot(floor(uv),vec2(15.43,91.74)))*439.179);
	float antialias=clamp(fwidth(d)*.72,.001,.012);
	float bevel=smoothstep(.002-antialias,.008+antialias,d);
	float grit=texture(powder,UV*.63).a;
	float wash=texture(powder,UV*.34+vec2(.5,.2)).a;
	vec3 ashlar=mix(vec3(.184,.164,.151),vec3(.423,.389,.325),.26+.5*block+.23*grit);
	ashlar*=.78+.22*grit+.18*wash;
	float cap=smoothstep(7.938,7.953,UV.y);
	ALBEDO=mix(mix(ashlar*.49,ashlar,bevel),vec3(.425,.382,.313)*(.76+.26*grit),cap);
	ROUGHNESS=.88;
}"""
	field.set_shader_parameter("powder",city.a.detail.fields.powder)
	_commit(stone,city,"D719_StoneBase",field)
	_commit(ledge,city,"D719_WaterTable",city.material("bfbaa9",.845))
	var barrier:=StaticBody3D.new()
	barrier.name="D719_Foundation"
	var shape:=ConcavePolygonShape3D.new()
	shape.backface_collision=true
	shape.set_faces(body)
	var collider:=CollisionShape3D.new()
	collider.shape=shape
	barrier.add_child(collider)
	city.add_child(barrier)
	print("D719_BASE ",shell.size()," edges ",sills," projections ",body.size()/3," faces")

# At the tower the street centre passes within 2.4 m of the portal.
# Bring the steps up parallel to the plinth to preserve the through lane.
static func _tower_access(city):
	var centre:=Vector3(123.717,8.084,-141.166)
	var yaw:=atan2(-8.35,.75)
	var frame:=Basis(Vector3.UP,yaw)
	var slab=city.material("b8ad99",.864)
	var rim=city.material("d0c3ac",.77)
	var iron=city.material("423a31",.46,.57)
	var cap=city.material("886843",.389,.66)
	var pos:=centre+frame*Vector3(0.,-.927,.209)
	var size:=Vector3(2.404,1.854,1.64)
	city.box(pos,size,slab,yaw)
	city.barrier(pos,size).rotation.y=yaw
	city.box(centre+frame*Vector3(0.,-.047,1.037),Vector3(2.46,.092,.057),rim,yaw)
	for j in 7:
		var x:float=-1.342-j*.283
		var h:float=-.161*(j+1)
		pos=centre+frame*Vector3(x,h-.875,.491)
		size=Vector3(.284,1.75,1.077)
		city.box(pos,size,slab,yaw,Color.WHITE.darkened(.021*posmod(j*23,4)))
		city.barrier(pos,size).rotation.y=yaw
		city.box(centre+frame*Vector3(x-.141,h-.034,.5),Vector3(.049,.064,1.108),rim,yaw)
	# Dressed stone cladding follows each tread, never across its nosing.
	var joint=city.material("706759",.889)
	var coping=city.material("9f9684",.856)
	var facade:=centre+frame*Vector3(0.,-.723,1.034)
	city.box(facade,Vector3(2.404,1.256,.012),joint,yaw)
	for row in 5:
		for col in 5:
			var x0:=maxf(-1.202,-1.202+.601*col-.301*(row%2))
			var x1:=minf(1.202,-.601+.601*col-.301*(row%2))
			if x1-x0<.04:continue
			pos=centre+frame*Vector3((x0+x1)*.5,-.221-row*.251,1.044)
			city.box(pos,Vector3(x1-x0-.006,.245,.016),coping if posmod(7*col+row,3)==1 else slab,yaw)
	for x in [-3.121,-2.16,-1.186,-.38,.389,1.151]:
		var h:float=.872+minf(0.,x+1.201)*.5689
		pos=centre+frame*Vector3(x,h-.504,.981)
		city.box(pos,Vector3(.043,1.042,.043),iron,yaw)
		city.box(pos+Vector3.UP*.431,Vector3(.068,.076,.068),cap,yaw)
		city.box(pos-Vector3.UP*.382,Vector3(.077,.086,.077),iron,yaw)
	# Return across the free end. Its post reaches the full handrail height.
	for x in [-3.147,1.163]:
		var h:float=.872+minf(0.,x+1.201)*.5689
		pos=centre+frame*Vector3(x,h,.981)
		city.box(pos,Vector3(.069,.065,.069),cap,yaw)
		if x<0.:continue
		city.box(centre+frame*Vector3(x,.426,.076),Vector3(.044,.938,.045),iron,yaw)
		for y in [.872,.514]:
			city.box(centre+frame*Vector3(x,y,.531),Vector3(.048,.046,.948),iron,yaw)
		for z in [.306,.529,.756]:
			city.box(centre+frame*Vector3(x,.422,z),Vector3(.018,.885,.018),iron,yaw)
		city.barrier(centre+frame*Vector3(x,.426,.531),Vector3(.048,.931,.948)).rotation.y=yaw
	for h in [.872,.514]:
		pos=centre+frame*Vector3(-.007,h,.981)
		city.box(pos,Vector3(2.43,.045,.054),iron,yaw)
		pos=centre+frame*Vector3(-2.187,h-.561,.981)
		city.box(pos,Vector3(2.314,.045,.054),iron,yaw,Color.WHITE,0.,.5172)
	pos=centre+frame*Vector3(.0,.385,.981)
	city.barrier(pos,Vector3(2.436,.962,.053)).rotation.y=yaw
	var guard=city.barrier(centre+frame*Vector3(-2.187,-.178,.981),Vector3(2.31,.968,.053))
	guard.basis=frame*Basis(Vector3.BACK,.5172)
	for x in [-2.895,-2.655,-2.416,-1.929,-1.688,-1.45,-.928,-.654,-.127,.137,.647,.903]:
		var h:float=.835+minf(0.,x+1.201)*.5689
		city.box(centre+frame*Vector3(x,h-.458,.981),Vector3(.018,.919,.024),iron,yaw)

# The masonry of landmarks.church() sits above two different grades.
# Bond the side plinths into the paving and add a tapered top slab on the
# last tread. North-east end of the tread was below the finished paving.
static func _south_portal(city):
	var centre:=Vector3(138.92,8.049,-125.05).lerp(Vector3(147.8,8.049,-126.15),.48)
	var yaw:=atan2(1.1,8.88)
	var frame:=Basis(Vector3.UP,yaw)
	var slab=city.material("b2a692",.842)
	var string=city.material("998b78",.852)
	var rim=city.material("ccbca6",.835)
	for side in [-1,1]:
		var plinth:=centre+frame*Vector3(side*3.159,-.674,.374)
		city.barrier(plinth,Vector3(1.471,1.151,.467)).rotation.y=yaw
		city.box(plinth,Vector3(1.471,1.151,.467),string,yaw)
		for j in 4:
			var p:=centre+frame*Vector3(float(side)*(2.61+.366*j),-.647,.405)
			city.box(p,Vector3(.36,1.06,.448),slab,yaw,Color.WHITE.darkened(.018*posmod(j*23,3)))
		city.box(centre+frame*Vector3(side*3.159,-.142,.389),Vector3(1.55,.091,.549),rim,yaw)
		city.box(centre+frame*Vector3(side*2.29,-.921,.745),Vector3(.87,.187,1.22),slab,yaw)
	var slope:=atan2(.088,4.52)
	var pos:=centre+frame*Vector3(0.,-.662,2.911)
	var size:=Vector3(4.539,.134,.411)
	city.box(pos,size,slab,yaw,Color.WHITE,0.,slope)
	city.barrier(pos,size).basis=frame*Basis(Vector3.BACK,slope)
	city.box(pos+frame*Vector3(0.,.042,.206),Vector3(4.549,.049,.036),rim,yaw,Color.WHITE,0.,slope)
