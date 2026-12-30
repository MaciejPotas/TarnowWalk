extends RefCounted

# Batorego 13. The existing surveyed shell, original roof facets, stair,
# body collision and low rear terrain are independent of these details.
var d
var f:Transform3D
var yaw:float
var stone
var brick
var tile
var ash
var dark
var glass
var wood
var iron
var crest
var ring:PackedVector2Array

func _axes(a:Vector2,b:Vector2):
	var c:=(a+b)*.5
	yaw=atan2(a.y-b.y,b.x-a.x)
	f=Transform3D(Basis(Vector3.UP,yaw),Vector3(c.x,0,c.y))

func _front():
	_axes(Vector2(-151.813,-114.327),Vector2(-150.357,-112.957))

func _edge(i:int) -> float:
	var a:=ring[i]
	var b:=ring[i-1]
	_axes(a,b)
	return a.distance_to(b)

func _piece(x:float,y:float,z:float,w:float,h:float,depth:float,m,roll:=0.):
	d.box(f*Vector3(x,y,z),Vector3(w,h,depth),m,yaw,Color.WHITE,0.,roll)

func _solid(x:float,y:float,z:float,w:float,h:float,depth:float):
	var body=d.barrier(f*Vector3(x,y,z),Vector3(w,h,depth))
	body.rotation.y=yaw

func _arc(x:float,y:float,z:float,r:float,h:float,w:float,m,turn:=PI*.5):
	for j in 17:
		var step:=2.*turn/17.
		var a:=float(j-8)*step
		var length:=step*Vector2(cos(a)*r,sin(a)*h).length()
		_piece(x+sin(a)*r,y+cos(a)*h,z,length*1.04,w,.145,m,-atan2(h*sin(a),r*cos(a)))

func _lancet(x:float,sill:float,spring:float,z:float,w:float,h:float,grille:bool):
	var r:=w*.5
	var mid:=(spring+sill)*.5
	var span:=spring-sill
	_piece(x,mid,z,w+.095,span+.036,.055,dark)
	_piece(x,mid,z+.035,w-.075,span-.075,.037,glass)
	for j in 14:
		var side:=(float(j)+.5)/7.-1.
		var rise:=sqrt(1.-side*side)*h
		_piece(x+side*r,spring+rise*.5-.036,z+.029,w/14.+.003,rise+.103,.032,glass)
	_arc(x,spring,z+.06,r+.047,h+.039,.149,ash)
	_arc(x,spring,z+.094,r+.182,h+.168,.133,brick)
	for j in [-1.,1.]:
		var edge:=x+r*float(j)
		_piece(edge,mid,z+.069,.086,span,.129,wood)
		_piece(edge+float(j)*.103,spring-.228,z+.038,.201,.465,.186,stone)
	_piece(x,sill-.067,z+.091,w+.439,.157,.286,stone)
	_piece(x,spring-.37,z+.051,w,.094,.086,wood)
	_piece(x,mid+h*.495,z+.058,.065,span+h,.075,wood)
	if grille:
		for j in 12:
			var side:=(float(j)+.5)/6.-1.
			var rise:=sqrt(1.-side*side)*h
			_piece(x+side*r,mid+rise*.499,z+.119,.027,span+rise,.041,iron)
		for y in [spring-.066,sill+.167,sill+.306]:
			_piece(x,y,z+.125,w,.043,.041,iron)
	_piece(x,spring+h+.101,z+.193,.193,.418,.191,stone)

func _roundel(x:float,y:float,z:float,r:float):
	for j in 17:
		var t:=(float(j)-8.)/8.5
		_piece(x+t*r,y,z,r*.124,2.*r*sqrt(1.-t*t),.091,stone)
	_arc(x,y,z+.046,r+.042,r+.042,.092,ash,PI)
	for j in 5:
		var a:=TAU*float(j)/5.
		_piece(x+.43*r*sin(a),y+.43*r*cos(a),z+.061,.078,.494*r,.04,crest, -a)

func _tower():
	_front()
	var x:=-6.813
	var z:=-2.533
	_piece(x,9.725,z,3.126,6.239,3.456,brick)
	_piece(x,10.312,z,3.234,.206,3.556,ash)
	_piece(x,12.493,z,3.319,.123,3.642,ash)
	_piece(x,12.739,z,3.482,.107,3.818,tile)
	for s in [-1.,1.]:
		var signum:=float(s)
		for j in 4:
			var at:=float(j)-1.5
			_piece(x+at*.887,13.139,z+signum*1.685,.493,.848,.374,brick)
			_piece(x+at*.887,13.583,z+signum*1.685,.548,.157,.532,tile)
			_piece(x+signum*1.393,13.139,z+at*.986,.38,.848,.567,brick)
			_piece(x+signum*1.393,13.583,z+at*.986,.465,.157,.614,tile)
		_piece(x+signum*1.601,11.413,z,.124,.87,.363,dark)
	_roundel(x,11.553,z+1.754,.402)
	for j in 4:
		for s in [-1.,1.]:
			_piece(x+float(s)*(1.194-.161*j),12.266-.49*j,z+1.76,.108,.103,.071,iron,PI*.25)
	# Scarlet coping around the stepped gable. The gate is closed.
	f.origin+=f.basis.z*.247
	_piece(x,3.134,-.136,3.622,7.172,1.121,brick)
	_piece(x,3.832,.422,3.761,.192,.197,stone)
	_piece(x,3.651,.436,3.821,.089,.224,ash)
	_piece(x,6.904,-.892,3.114,4.053,1.253,brick)
	for j in 9:
		var h:=6.413+(4.-absf(float(j)-4.))*.478
		_piece(x+(float(j)-4.)*.406,(h+5.25)*.5,.257,.41,h-5.22,.342,brick)
		_piece(x+(float(j)-4.)*.406,h+.046,.284,.436,.158,.509,tile)
	_arc(x,4.619,.49,1.423,1.396,.262,brick)
	_arc(x,4.619,.48,1.278,1.216,.061,ash)
	_roundel(x,5.151,.568,.336)
	# Recess the closed gate behind the jambs. Segmental brick arch
	# and the reveals project to the same plane as the flanking piers.
	_piece(x,1.128,.451,2.29,3.207,.042,dark)
	_piece(x,1.053,.479,1.987,3.092,.036,wood)
	for j in 17:
		var u:=(float(j)-8.)/8.5
		var h:=.538*sqrt(1.-u*u)
		_piece(x+u*1.164,2.721+h*.5,.459,.139,h+.036,.055,dark)
		_piece(x+u*1.164,2.79+h,.661,.145,.141,.477,brick)
	for s in [-1.,1.]:
		_piece(x+s*1.121,1.17,.666,.131,3.169,.442,ash)
		_piece(x+s*.479,1.172,.51,.849,2.528,.06,dark)
		_piece(x+s*.479,1.172,.555,.698,2.399,.047,wood)
	_arc(x,2.742,.913,1.152,.557,.218,brick)
	_arc(x,2.742,.926,1.074,.47,.084,ash)
	_piece(x,3.355,.957,.298,.437,.17,stone)
	for s in [-1.,1.]:
		_piece(x+float(s)*1.428,1.32,.585,.566,4.53,.621,brick)
		_piece(x+float(s)*1.428,3.641,.585,.61,.173,.654,tile)
	_solid(x,2.011,.587,3.482,5.56,.524)

func _oriel():
	# Segmental ground floor windows beneath the machicolated round bay.
	var c:=Vector2(-150.854,-115.481)
	for j in 13:
		var a:=-1.372+float(j)*.1235
		var n:=Vector2(sin(a),cos(a))
		var u:=Vector2(n.y,-n.x)
		_axes(c+n*1.929-u,c+n*1.929+u)
		_piece(0.,6.005,-.108,.277,.236,.319,ash)
		_piece(0.,6.313,-.092,.271,.118,.334,brick)
		if j%2==0:
			_piece(0.,6.633,-.053,.279,.598,.353,brick)
			_piece(0.,6.932,-.05,.321,.137,.441,tile)
		if j in [1,6,11]:
			var w:=.855 if j==6 else .502
			_lancet(0.,1.881,4.139,.11,w,.253,j!=6)
			if j==6:
				var blank=d.material("ba915d",.742)
				_piece(0.,3.008,.206,.806,2.307,.073,blank)
				for k in 13:
					var v:=(float(k)-6.)/6.5
					var t:=.243*sqrt(1.-v*v)
					_piece(v*.401,4.14+t*.5,.204,.062,t+.035,.073,blank)
				for k in [-.262,-.141,.163,.295]:
					_piece(float(k),3.008,.244,.005,2.291,.005,ash)
	# Carved frames on the chamfered wing.
	_edge(44)
	_lancet(0.,1.106,4.034,.221,1.285,.621,true)
	for j in [43,44,45]:
		var w:=_edge(j)
		_piece(0.,5.327,.12,w+.058,.115,.315,stone)
		_piece(0.,5.583,.117,w+.059,.148,.387,stone)
		_piece(0.,5.707,.162,w+.082,.079,.404,tile)
	_edge(26)
	_lancet(0.,1.641,4.392,.139,1.093,.501,true)
	for signum in [-1.,1.]:
		_lancet(.318*float(signum),7.414,8.476,.151,.441,.241,false)
	_arc(0.,7.981,.19,.841,1.086,.164,brick)
	for j in range(16,28):
		var length:=_edge(j)
		for y in [5.719,9.923,10.397]:
			_piece(0.,y,.093,length+.079,.138,.239,stone)
		_piece(0.,10.516,.134,length+.121,.082,.296,tile)
		var bays:=maxi(1,roundi(length/.415))
		for k in bays:
			_piece(length*((float(k)+.5)/bays-.5),10.074,.095,.154,.122,.178,stone)
		if j==21:_roundel(0.,7.824,.107,.323)
	_edge(17)
	for x in [-1.416,0.,1.416]:
		_lancet(x,1.604,4.282,.233,1.041,.399,x==0.)
		if x!=0.:
			var lime=d.material("c19268",.883)
			_piece(x,2.944,.367,.933,2.724,.061,lime)
			for j in 17:
				var u:=(float(j)-8.)/8.5
				var rise:=.342*sqrt(1.-u*u)
				_piece(x+u*.467,4.28+rise*.5,.367,.056,rise+.02,.061,lime)
	# Twin lights, shared pointed hood and a single stone sill.
	for side in [-1.,1.]:
		_lancet(.498*side,7.076,8.338,.263,.689,.448,false)
		_piece(.641*side,9.151,.402,1.616,.177,.224,ash,-side*.657)
		_piece(.641*side,9.362,.397,1.672,.178,.255,brick,-side*.657)
	_piece(0.,6.976,.351,2.267,.186,.397,stone)
	for p in [Vector3(-144.751,16.3,-118.16),Vector3(-146.792,14.64,-114.21)]:
		d.box(p+Vector3.UP*.426,Vector3(.048,1.081,.048),iron)
		d.box(p+Vector3.UP*.78,Vector3(.187,.187,.187),crest,.37,Color.WHITE,.663,.71)
	d.box(Vector3(-144.17,13.48,-123.62),Vector3(.782,5.232,.814),brick,.012)
	d.box(Vector3(-144.17,16.115,-123.62),Vector3(.915,.213,.928),iron,.012)

func _lantern(centre:Vector3,r:float,h:float,top_radius:float,m):
	var mesh=CylinderMesh.new()
	mesh.top_radius=top_radius
	mesh.bottom_radius=r
	mesh.height=h
	mesh.material=m
	mesh.radial_segments=24
	mesh.rings=2
	var shaft=MeshInstance3D.new()
	shaft.mesh=mesh
	shaft.position=centre
	d.add_child(shaft)

func _turret():
	var p:=Vector3(-144.106,0.,-111.843)
	var copper=d.material("466e64",.596,.435)
	for row in [[6.62,.02,.816,.489,brick],[7.072,.489,.137,.546,ash],[7.246,.546,.215,.594,brick],[7.417,.594,.13,.61,ash],[8.576,.523,2.185,.514,brick],[9.752,.528,.174,.589,stone],[9.9,.584,.133,.627,ash],[10.078,.624,.211,.692,stone],[10.215,.693,.091,.734,copper],[11.051,.706,1.614,.064,copper],[12.309,.026,.984,.019,iron],[12.133,.056,.152,.056,crest]]:
		_lantern(p+Vector3.UP*float(row[0]),row[1],row[2],row[3],row[4])
	for a in [0.,1.02,2.01]:
		var shift:=Vector3(sin(a),0.,cos(a))
		d.box(p+Vector3.UP*8.554+shift*.523,Vector3(.158,1.173,.047),dark,a)
		d.box(p+Vector3.UP*9.163+shift*.556,Vector3(.256,.114,.091),ash,a)
		d.box(p+Vector3.UP*7.932+shift*.558,Vector3(.273,.123,.123),stone,a)

func _arcade():
	var w:=_edge(1)
	_piece(0.,2.868,.156,w,8.925,.197,brick)
	_piece(0.,-.894,.224,w+.08,.389,.166,ash)
	_piece(0.,3.646,.213,w+.157,.209,.204,stone)
	_piece(0.,3.481,.198,w+.208,.086,.249,ash)
	_piece(0.,6.787,.183,w+.217,.128,.362,ash)
	for i in 5:
		var x:=(float(i)-2.)*1.721+.895
		_piece(x,5.183,.265,1.132,2.542,.061,stone)
		_arc(x,6.382,.281,.562,.46,.115,ash)
		for j in [-1.,1.]:
			_piece(x+float(j)*.687,5.357,.294,.206,2.742,.253,brick)
			_piece(x+float(j)*.687,6.812,.287,.303,.288,.331,tile)
	for x in [-3.637,-.524,2.786]:
		_lancet(x,.024,2.352,.281,.984,.371,false)
		_piece(x,1.128,.391,.885,2.233,.057,d.material("997b58",.799))
	for x in [-4.18,-.21,3.994]:
		for s in [-1.,1.]:
			_piece(x+float(s)*.072,2.984,.291,.071,.472,.093,iron,float(s)*.721)

func _eaves():
	# Follow the stepped cornices in the measured roof. All original
	# survey triangles, including the rear of the bay, remain in place.
	_front()
	var points:=[Vector3(-5.66,9.23,.02),Vector3(-3.74,7.97,.38),Vector3(-2.59,8.04,-.36),Vector3(-2.45,7.82,-.19),Vector3(-2.27,7.59,-.02),Vector3(-2.08,7.38,.11),Vector3(-1.87,7.19,.21),Vector3(-1.58,6.96,.32),Vector3(-1.34,6.8,.36),Vector3(-1.09,6.67,.37)]
	for i in range(1,points.size()):
		var a:Vector3=f*points[i-1]
		var b:Vector3=f*points[i]
		var v:=b-a
		d.box((a+b)*.5,Vector3(.228,.165,v.length()+.029),tile,atan2(v.x,v.z),Color.WHITE,-asin(v.y/v.length()))
	# Drip courses at the heads of the barred openings.
	for j in [17,19,20,21,22,23,24,25,26,27,43,44,45]:
		var w:=_edge(j)
		var y:=4.128 if j<28 else 3.819
		if j in [17,26,44]:
			var span:=.32 if j==17 else .207
			for s in [-1.,1.]:_piece(float(s)*(w-span)*.5,y,.13,span+.066,.307,.246,stone)
		else:_piece(0.,y,.128,w+.102,.291,.247,stone)

func _fence():
	_front()
	var cuts:=[-8.172,-7.41,-6.216,-3.639,-1.037,1.572,4.118,6.557,8.925]
	var faces:Array[float]=[]
	for i in cuts.size():
		var x:float=cuts[i]
		var point:=f*Vector3(x,0.,1.667)
		var floor_y:float=d.height(point.x,point.z)
		faces.append(floor_y)
		_piece(x,floor_y+1.037,1.667,.411,2.626,.441,brick)
		_piece(x,floor_y+2.361,1.667,.534,.142,.536,stone)
		_piece(x,floor_y+2.48,1.667,.401,.102,.41,stone)
		_piece(x,floor_y+2.576,1.667,.264,.098,.271,stone)
		var ball:=MeshInstance3D.new()
		var mesh:=SphereMesh.new()
		mesh.radius=.133
		mesh.height=.266
		mesh.radial_segments=14
		mesh.rings=8
		mesh.material=stone
		ball.mesh=mesh
		ball.position=f*Vector3(x,floor_y+2.753,1.667)
		d.add_child(ball)
		if i<1:continue
		var length:float=cuts[i]-cuts[i-1]
		var centre:=x-length*.5
		var joint:float=(floor_y+faces[i-1])*.5
		var slope:=atan2(floor_y-faces[i-1],length)
		var total:=length/cos(slope)
		_solid(centre,joint+.932,1.667,length+.411,2.731,.408)
		if i!=2:
			_piece(centre,joint+.071,1.667,total,.966,.262,brick,slope)
			_piece(centre,joint+.563,1.667,total,.083,.32,ash,slope)
		for y in [.654,.759,1.806,1.879]:
			_piece(centre,joint+float(y),1.667,total,.028,.041,iron,slope)
		var count:=maxi(2,roundi(length/.128))
		for j in count:
			var t:=(float(j)+.5)/count
			var start:=.036 if i==2 else .602
			var level:=lerpf(faces[i-1],floor_y,t)
			var u:float=cuts[i-1]+t*length
			_piece(u,level+(2.+start)*.5,1.667,.024,2.-start,.024,iron)
			_piece(u,level+2.,1.667,.046,.046,.046,iron,.785)
			_piece(u,level+2.054,1.667,.011,.078,.011,iron)
		if i==2:
			_piece(centre,joint+2.139,1.668,total-.27,.093,.173,iron,slope)
			_piece(centre,joint+1.027,1.737,.124,.207,.065,crest)

func build(city,model,boundary):
	d=city
	ring=boundary
	brick=ShaderMaterial.new()
	brick.shader=preload("res://v660/motion_bond.gdshader")
	brick.set_shader_parameter("powder",d.a.detail.fields.powder)
	stone=d.material("d9c9ad",.78)
	ash=d.material("6b4638",.871)
	tile=d.roof_material("da6736")
	var roof=d.roof_material("f47a34")
	var replacement:Mesh=model.mesh.duplicate()
	model.mesh=replacement
	dark=d.material("241e1b",.794)
	glass=d.material("273338",.288,.191)
	wood=d.material("552e25",.74)
	iron=d.material("2f2522",.486,.31)
	crest=d.material("8a896e",.457,.308)
	for i in model.mesh.get_surface_count():
		var mat=model.mesh.surface_get_material(i)
		if not mat:continue
		if mat.resource_name.begins_with("render "):
			var outer=brick.duplicate()
			outer.set_shader_parameter("shell",true)
			model.set_surface_override_material(i,outer)
		elif mat.resource_name.begins_with("roof "):
			model.mesh.surface_set_material(i,roof)
			model.set_surface_override_material(i,roof)
		else:
			var strip:=ShaderMaterial.new()
			strip.shader=preload("res://v660/motion_clean.gdshader")
			strip.set_shader_parameter("paint",Color("292d2e") if mat.resource_name.begins_with("window") or mat.resource_name=="display" else Color("8c7460"))
			model.set_surface_override_material(i,strip)
	_tower()
	_front()
	# Flues on the ridges behind the battlement and the corner wing.
	for run in [[-6.2,-4.88,14.53],[3.77,-4.28,15.118]]:
		var x:float=run[0]
		var z:float=run[1]
		var h:float=run[2]
		_piece(x,h-2.95,z,1.035,5.866,.713,brick)
		_piece(x,h-.441,z,1.151,.103,.802,ash)
		_piece(x,h-.184,z,1.133,.263,.803,brick)
		_piece(x,h+.014,z,1.201,.155,.884,tile)
		for s in [-.25,.25]:
			_piece(x+float(s),h+.107,z,.294,.046,.422,dark)
	_oriel()
	_arcade()
	_eaves()
	_turret()
	_fence()
	print("BATOREGO GOTHIC ",model.get_path())
