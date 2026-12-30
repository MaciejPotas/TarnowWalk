extends RefCounted

# Kanonia I and II. The measured E170 surfaces describe the eastern wing.
# At its west edge OSM way 213811549 joins DD1B directly. Keep the two
# changes of direction at the front rather than using a single chord.
var c
var d
var skins:={}
var faces:=PackedVector3Array()
var plaster
var ochre
var frontglass
var pane
var stone
var carbon
var bronze
var sheet
var tile
var brick
var lead
var oak
var light
var sable
var coping
var threshold
var width:=0.

func _polygon(pts:Array,mat,roof:=false,solid:=false):
	var p:=PackedVector3Array()
	var screen:=PackedVector2Array()
	for x in pts:
		p.append(Vector3(x[0],x[1],x[2]))
	var base:Vector3=p[0]
	var axis:=Vector2.ZERO
	for q in p:
		if axis.length_squared()<.0001 and Vector2(q.x-base.x,q.z-base.z).length()>.01:
			axis=Vector2(q.x-base.x,q.z-base.z).normalized()
	for q in p:
		var flat:=Vector2(q.x-base.x,q.z-base.z)
		screen.append(flat if roof else Vector2(axis.dot(flat),q.y-base.y))
	var order=Geometry2D.triangulate_polygon(screen)
	if order.size()!=3*(p.size()-2):
		push_error("Kanonia degenerate face "+str(pts))
		return
	if not skins.has(mat):
		var stream:=SurfaceTool.new()
		stream.begin(Mesh.PRIMITIVE_TRIANGLES)
		skins[mat]=stream
	var st:SurfaceTool=skins[mat]
	for k in range(0,order.size(),3):
		var a:=p[order[k]]
		var b:=p[order[k+1]]
		var end:=p[order[k+2]]
		var normal:Vector3=(b-a).cross(end-a).normalized()
		if roof and normal.y<0.:normal=-normal
		if not roof:normal=Vector3(-axis.y,0.,axis.x)
		var turn:bool=(b-a).cross(end-a).dot(normal)>0.
		for q in ([a,end,b] if turn else [a,b,end]):
			st.set_normal(normal)
			st.set_uv(Vector2(q.x,q.z) if roof else Vector2(q.x*axis.x+q.z*axis.y,q.y))
			st.add_vertex(q)
			if solid:faces.append(q)

func _start(ax:float,az:float,bx:float,bz:float):
	var t:=Vector2(bx-ax,bz-az)
	c.angle=atan2(-t.y,t.x)
	c.station=Vector3(ax,0.,az)
	c.frame=Basis(Vector3.UP,c.angle)
	width=t.length()

func _course(x,y,z,w,h,b,m,r:=0.):
	c._piece(x,y,z,w,h,b,m,r)

func _build_link():
	var east=[131.975,16.77,-165.628]
	var west=[124.645,16.891,-162.348]
	var left=[118.245,17.101,-166.718]
	var ledge=[122.949,16.793,-171.885]
	var retreat=[120.965,16.262,-173.734]
	var gable=[125.384,16.487,-177.889]
	var lip=[125.894,16.441,-178.369]
	var edge=[128.025,16.69,-176.238]
	var edge2=[128.265,17.12,-175.588]
	var ridge=[129.925,20.56,-171.128]
	var apex=[121.955,20.122,-164.178]
	var hip=[126.524,19.388,-171.068]
	for face in [[west,east,ridge],[west,ridge,apex],[apex,ridge,hip],[apex,hip,ledge],[apex,ledge,left],
		[ledge,hip,retreat],[retreat,hip,gable],[gable,hip,lip],[lip,hip,edge],[edge,hip,edge2],[edge2,hip,ridge]]:
		_polygon(face,sheet,true)
	_polygon([left,[118.245,16.807,-166.718],[124.645,16.807,-162.348],west,apex],plaster)
	var ring=[west,east,edge,lip,gable,retreat,ledge,left]
	for i in [0,2,3,4,5,6]:
		var p=ring[i]
		var q=ring[i+1]
		_polygon([[p[0],1.7,p[2]],[q[0],1.7,q[2]],q,p],plaster,false,true)
		_start(p[0],p[2],q[0],q[2])
		_course(width*.5,(p[1]+q[1])*.5-.064,.101,width+.104,.167,.355,lead,atan2(q[1]-p[1],width))
		if i in [4,6]:
			for j in 2:
				_pane(width*(.211+j*.493),12.92,1.016,1.615,i==6,false)
				_pane(width*(.211+j*.493),8.545,1.112,1.858,i==6,false)
			_pane(width*.522,5.793,.76,.854,true,false)
	# Door side party wall at the junction with the former gable of DD1B.
	_polygon([[left[0],1.7,left[2]],[west[0],1.7,west[2]],west,left],plaster,false,true)
	_polygon([[east[0],1.7,east[2]],[edge[0],1.7,edge[2]],edge,east],plaster,false,true)

func _survey():
	var mapped=JSON.parse_string(FileAccess.get_file_as_string("res://v660/canons.json"))
	var wall_id:=0
	for entry in mapped:
		var ring:Array=entry[1]
		if entry[0]=="Ground":
			for i in ring.size():
				var p=ring[i]
				var q=ring[(i+1)%ring.size()]
				_polygon([[p[0],1.7,p[2]],p,q,[q[0],1.7,q[2]]],stone,false,true)
		elif entry[0]=="Wall":
			wall_id+=1
			_polygon(ring,plaster if wall_id in [3,4,5] else ochre,false,wall_id<=6)
		else:
			var eastern:bool=false
			for point in ring:
				if point[0]>139.5:eastern=true
			_polygon(ring,tile if eastern else sheet,true)

func _emit():
	var shell:=MeshInstance3D.new()
	shell.name="Kanonia"
	var mesh:=ArrayMesh.new()
	for mat in skins:
		var st:SurfaceTool=skins[mat]
		st.set_material(mat)
		st.commit(mesh)
	shell.mesh=mesh
	d.add_child(shell)
	var body=StaticBody3D.new()
	body.name="CanonsWalls"
	var trap=CollisionShape3D.new()
	var shape=ConcavePolygonShape3D.new()
	shape.backface_collision=true
	shape.set_faces(faces)
	trap.shape=shape
	body.add_child(trap)
	d.add_child(body)
	var prior:MeshInstance3D=d.get_parent().get_node("approaches/A701 Plac Katedralny 4")
	prior.hide()
	for node in d.get_parent().get_node("CityLife").find_children("A701 Plac Katedralny 4","MeshInstance3D",true,false):
		node.hide()
	print("KANONIA ",mesh.get_surface_count()," surfaces, ",faces.size()/3," boundary faces")

func _retire_chord():
	# The old mesh bridges the 0.447 m surveyed recess. Preserve all shapes
	# except its two triangles between the two known terminal corners.
	var hit:CollisionShape3D=d.get_parent().get_node("approaches/Approach walls/CollisionShape3D")
	var triangles:PackedVector3Array=hit.shape.get_faces()
	var kept:=PackedVector3Array()
	var removed:=0
	for j in range(0,triangles.size(),3):
		var pair:=0
		for k in 3:
			var v:Vector3=hit.global_transform*triangles[j+k]
			var xy:=Vector2(v.x,v.z)
			if minf(absf(v.y-7.17),absf(v.y-13.384))>.008:
				pair=0
				break
			if xy.distance_to(Vector2(131.973,-165.629))<.015:pair|=1
			elif xy.distance_to(Vector2(152.433,-170.833))<.015:pair|=2
			else:
				pair=0
				break
		if pair==3:removed+=1
		else:kept.append_array(triangles.slice(j,j+3))
	if removed!=2:
		push_error("Unexpected A701 collision endpoints")
		return
	var corrected:ConcavePolygonShape3D=hit.shape.duplicate()
	corrected.set_faces(kept)
	hit.shape=corrected

func _metal_roof():
	var copper:=ShaderMaterial.new()
	copper.shader=Shader.new()
	copper.shader.code="""shader_type spatial;
render_mode cull_disabled;
uniform sampler2D powder : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool winter = true;
varying vec3 world_p;
varying vec3 up;
void vertex() {
	world_p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	up=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	vec4 patina=texture(powder,world_p.xz/7.6);
	vec3 axis=normalize(vec3(up.z+.00001,0.,-up.x));
	float u=dot(world_p,axis)/.636;
	float edge=abs(fract(u)-.5);
	float ridge=1.-smoothstep(.007,.024+min(.071,fwidth(u)),edge);
	float relief=1.-smoothstep(.067,.37,fwidth(u));
	float tint=.026*sin(3.2*floor(u));
	vec3 sheet=vec3(.101,.085,.081)*(.746+.31*patina.a+.15*patina.b+tint);
	sheet*=1.-ridge*.49*relief;
	float snow=winter?smoothstep(.15,.83,.393+patina.a*.24+patina.b*.33-.12*ridge*relief):0.;
	ALBEDO=mix(sheet,vec3(.66,.728,.795)*(.78+.27*patina.b),snow);
	ROUGHNESS=mix(.493,.918,snow);
	METALLIC=.308*(1.-snow);
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*axis*sign(fract(u)-.5)*.49*relief*ridge);
}"""
	copper.set_shader_parameter("powder",d.a.detail.fields.powder)
	d.roof_materials.append(copper)
	return copper

func _loop(x:float,y:float,z:float,w:float,h:float,bar:float,mat):
	for k in 18:
		var t:float=k*PI/9.
		var v:float=t+PI/9.
		var a:=Vector2(x+w*cos(t),y+h*sin(t))
		var b:=Vector2(x+w*cos(v),y+h*sin(v))
		_course((a.x+b.x)*.5,(a.y+b.y)*.5,z,a.distance_to(b)+bar*.41,bar,bar*1.12,mat,(b-a).angle())

func _downpipe(x:float,y:float,top:float):
	var metal=d.material("79503b",.413,.573)
	_course(x,(top+y)*.5,.242,.112,top-y,.12,metal)
	for i in 6:
		_course(x,lerpf(y,top,.09+i*.161),.169,.151,.049,.297,carbon)
	_course(x,top-.161,.208,.218,.348,.191,metal)
	_course(x,y+.13,.344,.132,.184,.314,metal)

func _pane(x:float,sill:float,w:float,h:float,grid:bool,frame:bool):
	var y:=sill+h*.5
	if frame:
		_course(x,y,.045,w+.319,h+.367,.148,stone)
		_course(x,sill+h+.182,.109,w+.472,.122,.303,coping)
	_course(x,y,.097,w+.122,h+.141,.148,carbon)
	_course(x,y,.153,w+.079,h+.062,.121,oak)
	_course(x,y,.221,w-.092,h-.094,.028,pane)
	_course(x,y,.25,.061,h,.078,oak)
	for k in [-1,1]:
		_course(x+(w-.049)*.5*k,y,.251,.061,h,.052,oak)
		_course(x,y+(h-.045)*.5*k,.251,w,.059,.049,oak)
		_course(x,y+h*k/6.,.251,w,.041,.046,oak)
	_course(x,sill-.067,.161,w+.198,.113,.379,stone)
	_course(x,sill-.014,.189,w+.221,.045,.321,lead)
	if not grid:return
	for k in [-1,1]:
		for j in range(-5,6):
			var u:float=.253*j
			var lo:=maxf(-h*.499,u-w*.496)
			var hi:=minf(h*.499,u+w*.496)
			if hi>lo:
				var v:float=(hi+lo)*.5
				_course(x+(v-u)*k,y+v,.32,.022,(hi-lo)*sqrt(2.),.024,carbon,-k*PI*.25)
	for k in [-1,1]:_course(x,y+k*h*.498,.321,w+.048,.034,.033,carbon)

func _lantern(x:float,y:float,suspended:bool):
	var dist:float=.785 if suspended else .938
	_course(x,y+.587,dist*.5+.039,.073,.067,dist+.074,carbon)
	_course(x,y+.578,.061,.16,.432,.141,carbon)
	for j in range(5 if suspended else 1):
		_course(x,y+.375+j*.052,dist,.024,.069,.059,carbon)
	if not suspended:
		for j in 17:
			var t:float=(j+.5)/17.
			_course(x,y+.51*sin(t*PI*.5),.084+.857*t,.044,.058,.065,carbon)
	for k in 6:
		var t:=k*PI/3.
		var up:float=c.angle+t
		d.box(c._p(x+.171*sin(t),y+.104,dist+.171*cos(t)),Vector3(.196,.417,.027),light,up)
		d.box(c._p(x+.202*sin(t+PI/6.),y+.105,dist+.202*cos(t+PI/6.)),Vector3(.027,.449,.031),carbon,up)
		for side in [-1,1]:
			d.box(c._p(x+.187*sin(t),y+.101+.224*side,dist+.187*cos(t)),Vector3(.222,.055,.075),carbon,up)
	_course(x,y+.383,dist,.269,.093,.268,carbon,PI*.25)
	_course(x,y-.182,dist,.087,.122,.082,bronze)
	d.street_glass.append([light,.86,Color("ffc37d")])

func _portal():
	var sill:=7.963
	var top:=10.566
	var h:=top-sill
	var mid:=(top+sill)*.5
	_course(0.,mid,.091,1.972,h+.067,.357,carbon)
	for k in [-1,1]:
		_course(.404*k,mid,.303,.78,h,.112,oak)
		_course(.843*k,mid,.233,.061,h,.198,sable)
		for j in 7:
			_course(k*.984,sill+(j+.5)*h/7.,.268,.295,h/7.-.008,.314,stone,0.)
		for j in 3:
			var y:=sill+(j+.5)*h/3.
			_course(.404*k,y,.36,.59,.676,.038,sable)
			_course(.404*k,y,.389,.484,.559,.034,oak)
		_course(.133*k,sill+1.168,.425,.048,.348,.09,bronze)
	for j in 15:
		var u:float=(float(j)-7.)/7.42
		var rise:=.308*(1.-u*u)
		_course(.813*u,top+.5*rise-.021,.201,.12,rise+.048,.305,oak)
		_course(u,top+rise+.149,.268,.136,.284,.381,stone,-.501*u)
	_course(0.,top+.593,.352,.367,.722,.312,coping)
	_course(0.,top+.637,.519,.198,.365,.071,carbon)
	_course(0.,top+.566,.557,.128,.139,.058,stone)
	_course(-.013,top+.706,.562,.099,.111,.066,stone,PI*.16)
	# Cast oval plaque suspended by two iron stays above the sandstone arch.
	_course(0.,12.688,.547,.068,.077,1.095,carbon)
	_course(0.,12.675,.137,.116,.536,.154,carbon)
	_course(0.,12.644,.993,.595,.05,.058,carbon)
	for k in [-1,1]:
		_course(k*.202,12.499,.995,.028,.312,.035,carbon)
		_loop(k*.223,12.745,.969,.155,.084,.022,carbon)
	for i in 19:
		var u:float=(i-9.)/9.38
		_course(.315*u,12.006,.987,.037,.922*sqrt(1.-u*u),.095,sable)
	_loop(0.,12.006,1.041,.318,.463,.041,bronze)
	_loop(0.,12.006,1.049,.276,.411,.016,stone)
	_course(0.,12.086,1.055,.084,.423,.047,bronze)
	_course(0.,12.143,1.057,.248,.082,.046,bronze)
	for i in 5:_course((i-2)*.072,11.821,1.058,.048,.077,.034,stone)
	c._solid(0.,sill-.103,.177,2.273,.236,.689,stone)

func _mansions():
	_start(124.645,-162.348,131.975,-165.628)
	_course(3.964,6.901,.049,8.084,2.432,.141,stone,.043)
	for x in [1.587,4.492]:
		_pane(x,9.276,1.218,1.893,true,false)
		_pane(x,13.314,1.225,1.889,true,false)
	_lantern(3.023,10.837,false)

	_course(5.994,10.027,.149,.64,.749,.137,bronze)
	for k in 4:_course(5.994,10.185-.109*k,.234,.438,.023,.056,stone)
	_course(2.943,7.994,.104,.72,.258,.108,carbon)
	for i in 7:_course(2.661+i*.096,7.991,.158,.019,.248,.021,bronze)
	_course(4.015,16.757,.127,8.167,.188,.453,lead,-.015)
	_start(131.975,-165.628,139.425,-167.988)
	_course(3.95,6.979,.046,7.887,2.743,.145,stone,.049)
	for x in [2.767,5.477]:
		_pane(x,8.976,1.218,1.893,true,false)
		_pane(x,13.014,1.225,1.889,false,false)
	_downpipe(1.295,7.966,16.558)
	_course(6.947,9.883,.119,.388,.785,.118,sable)
	_course(6.947,9.851,.177,.274,.566,.091,stone)
	_course(3.817,16.412,.119,7.687,.152,.429,lead,-.07)
	_start(131.975,-165.628,139.325,-168.454)
	_portal()
	_pane(0.,13.133,1.059,1.819,false,false)
	# Original facade tie-rods are small and mounted flush to the two planes.
	for pair in [[126.029,20.931,-168.839],[134.386,21.127,-174.114]]:
		var p:=Vector3(pair[0],pair[1],pair[2])
		d.box(p,Vector3(.701,2.119,.576),brick,c.angle)
		d.box(p+Vector3.UP*1.065,Vector3(.804,.16,.677),lead,c.angle)
		d.box(p+Vector3.UP*1.153,Vector3(.535,.034,.312),carbon,c.angle)

func _court():
	var saved_pane=pane
	pane=frontglass
	_start(139.425,-167.988,152.435,-170.838)
	_course(6.7,7.912,.054,13.43,1.66,.114,stone)
	_course(6.652,17.066,.116,13.492,.166,.385,lead,-.041)
	for x in [1.764,4.987,8.343,11.551]:
		_pane(x,12.917,1.408,1.918,false,false)
		_course(x,14.356,.244,1.408,.032,.066,oak)
		_course(x,13.402,.244,1.408,.032,.066,oak)
		if x<2.:continue
		_pane(x,9.127,1.423,2.053,false,false)
		for k in 9:
			_course(x+(k-4)*.161,10.157,.361,.025,2.101,.031,carbon)
		for k in 5:_course(x,9.331+.409*k,.353,1.401,.023,.032,carbon)
		for i in 5:
			var u:float=x+(i-2)*.278
			_loop(u,10.994,.387,.122,.133,.018,carbon)
			_course(u,11.062,.386,.034,.044,.024,bronze,PI*.25)
		if x<10.:
			_course(x,8.618,.162,.842,.267,.115,carbon)
			for k in 8:_course(x+(k-3.5)*.099,8.617,.237,.022,.267,.031,bronze)
	pane=saved_pane
	var x:=1.736
	_course(x,9.962,.083,2.176,2.856,.194,coping)
	_course(x,9.964,.145,1.71,2.562,.155,sable)
	for k in 4:
		for j in 14:
			_course(x+.41*(k-1.5),8.797+j*.144,.256,.43,.115,.06,oak,.294*(1-2*(k%2)))
	_course(x,9.748,.293,.074,2.145,.045,lead)
	_course(x,10.971,.235,1.643,.317,.057,pane)
	for k in 7:_course(x+(k-3.)*.25,10.975,.287,.032,.334,.064,oak)
	for k in [-1,1]:_course(x,10.964+k*.188,.267,1.727,.084,.146,oak)
	_course(x+.146,9.934,.323,.082,.376,.064,bronze)
	_course(x+1.228,10.123,.133,.178,.472,.11,carbon)
	for j in 5:_course(x+1.226,10.27-.065*j,.203,.077,.034,.028,bronze)
	_course(x+1.247,10.986,.114,.281,.264,.098,lead)
	var label:=Label3D.new()
	label.text="4"
	label.pixel_size=.0031
	label.font_size=64
	label.position=c._p(x+1.247,10.986,.177)
	label.rotation.y=c.angle
	label.visibility_range_end=35.
	d.add_child(label)
	for i in 3:
		var h:float=8.692-i*.129
		c._solid(x,(h+8.123)*.5,.251+i*.296,2.317+.055*i,h-8.123,.305,stone)
	for x0 in [.145,13.159]:
		_downpipe(x0,8.281,17.316-.043*x0)
	_lantern(12.633,11.836,false)
	for pair in [[140.785,-168.898,143.405,-169.688,17.557],[146.825,-170.838,149.305,-171.578,17.465]]:
		_start(pair[0],pair[1],pair[2],pair[3])
		_course(width*.5,pair[4]+.601,.039,width,1.253,.079,lead)
		_course(width*.5,pair[4]+.609,.146,1.588,.867,.075,frontglass)
		for i in 4:_course(width*.5+.517*(i-1.5),pair[4]+.606,.203,.057,.893,.051,coping)
		for i in 2:_course(width*.5,pair[4]+.198+i*.81,.201,1.614,.054,.056,coping)
	_start(144.885,-188.188,133.565,-181.048)
	for i in 4:
		var q:=width*(.122+.25*i)
		_pane(q,13.211,1.199,1.828,false,false)
		_pane(q,9.079,1.199,1.828,false,false)
		_pane(q,5.317,.692,1.162,true,false)
	_start(133.565,-181.048,128.025,-176.238)
	for i in 2:
		var q:=width*(.226+.521*i)
		_pane(q,13.001,1.139,1.723,false,false)
		_pane(q,8.858,1.086,1.761,false,false)
		_pane(q,5.28,.738,1.227,true,false)

func build(academy):
	c=academy
	d=c.d
	carbon=c.black
	bronze=c.bronze
	brick=c.brick
	light=c.lamp
	plaster=d.material("e3d8bf",.917)
	ochre=d.material("bda884",.925)
	frontglass=d.material("8a999d",.315,.443)
	pane=d.material("334048",.184,.559)
	stone=d.material("a5937b",.825)
	lead=d.material("463930",.472,.547)
	oak=d.material("593829",.595)
	sable=d.material("30241f",.595)
	coping=d.material("d8cbb1",.795)
	sheet=_metal_roof()
	tile=d.roof_material("654a3e")
	_build_link()
	_survey()
	_mansions()
	_court()
	_retire_chord()
	_emit()
