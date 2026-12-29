extends "res://v660/motion_grand.gd"

# I LO. East and south elevations after F278/280. Four bays flank each
# side of the central projection. Follow the original surveyed wall
# returns and keep the roof, parapet and lettering in their own datum.
var peach
var cream
var oak
var quartz
var zinc
var glass
var amber
var ashlar
var basis:Transform3D
var span:float

func _begin(a:Vector2,b:Vector2):
	var face:=(b-a).normalized()
	yaw=atan2(-face.y,face.x)
	span=a.distance_to(b)
	basis=Transform3D(Basis(Vector3.UP,yaw),Vector3(a.x,0.,a.y))

func _b(u:float,y:float,z:float,w:float,h:float,depth:float,m,roll:=0.):
	d.box(basis*Vector3(u,y,z),Vector3(w,h,depth),m,yaw,Color.WHITE,0.,roll)

func _trim(u:float,base:float,w:float,h:float,j:int,k:int):
	var y:=base+h*.5
	var lens=amber if (k+19*j)%13==2 else glass
	_b(u,y,.123,w+.224,h+.219,.178,trim)
	_b(u,y,.159,w+.088,h+.087,.116,dark)
	_b(u,y,.229,w,h,.043,lens)
	_b(u,y,.273,.074,h,.069,oak)
	_b(u,y+.19*h,.279,w,.103,.071,oak)
	_b(u,y+.19*h+.089,.269,w,.027,.077,oak)
	for sign_u in [-1.,1.]:
		_b(u+sign_u*(w*.5-.022),y,.264,.063,h,.077,oak)
		_b(u+sign_u*(w*.5+.105),y,.258,.141,h+.248,.157,cream)
		_b(u,y+sign_u*(h*.5-.017),.266,w,.069,.053,oak)
		if j==1:
			_b(u+sign_u*(w*.5+.077),base+h+.26,.319,.161,.336,.208,cream)
			_b(u+sign_u*(w*.5+.053),base-.333,.235,.174,.494,.238,cream)
	_b(u,base-.098,.239,w+.431,.128,.39,cream)
	_b(u,base-.032,.259,w+.357,.031,.412,zinc)
	_b(u,base+h+.115,.241,w+.354,.185,.199,cream)
	if j==1:
		_b(u,base+h+.302,.224,w+.463,.134,.271,trim)
		_b(u,base+h+.407,.279,w+.641,.111,.457,cream)
		_b(u,base+h+.475,.293,w+.733,.055,.487,zinc)

func _arch_door():
	var ft:=-3.453
	var radius:=1.066
	var spring:=-.894
	_b(0.,-.084,.169,2.978,1.249,.121,cream)
	_b(0.,(ft+spring)*.5,.183,2.23,spring-ft,.123,oak)
	for j in 35:
		var theta:=PI*(j+.5)/35.
		var u:=radius*cos(theta)
		var dy:=radius*sin(theta)
		_b(u,spring+dy*.5,.249,.103,dy,.066,glass)
		_b(1.184*cos(theta),spring+1.184*sin(theta),.353,.117,.294,.233,cream,theta-PI*.5)
		_b(1.353*cos(theta),spring+1.353*sin(theta),.348,.136,.067,.267,trim,theta-PI*.5)
		if j%5==2:_b(u*.5,spring+dy*.5,.29,.027,radius,.022,bronze,theta-PI*.5)
	for side in [-1.,1.]:
		_b(side*1.204,(ft+spring)*.5,.299,.276,spring-ft,.288,cream)
		_b(side*1.204,spring,.322,.422,.197,.327,trim)
		_b(side*1.204,ft+.196,.313,.381,.39,.344,quartz)
		_b(side*.533,ft+1.602,.264,.813,1.406,.066,glass)
		_b(side*.533,ft+1.602,.301,.055,1.396,.061,oak)
		_b(side*.533,ft+.433,.264,.801,.55,.073,trim)
		_b(side*.533,ft+.433,.307,.727,.459,.028,oak)
		_b(side*.112,ft+1.181,.353,.054,.369,.081,bronze)
		_b(side*1.732,ft+1.828,.219,.449,.783,.147,bronze)
		for j in 6:_b(side*1.732,ft+2.013-.08*j,.303,.332-.092*(j%3),.015,.009,cream)
	_b(0.,spring,.281,2.228,.132,.096,oak)
	_b(0.,spring+1.24,.434,.32,.49,.204,cream)
	_b(0.,ft-.183,.32,2.536,.366,.658,quartz)
	var sill=d.barrier(basis*Vector3(0.,ft-.183,.32),Vector3(2.536,.366,.658))
	sill.name="LyceumEntry"
	sill.rotation.y=yaw

func _front(a:Vector2,b:Vector2,n:int,side:=false,portal:=false):
	_begin(a,b)
	var mid:=span*.5
	var lower:= -6.923
	var base:=1.071
	var top:=12.988
	_b(mid,(lower+top)*.5,-.106,span+.115,top-lower,.392,peach)
	_b(mid,(lower-2.599)*.5,-.057,span+.111,-2.599-lower,.328,ashlar)
	_b(mid,-2.612,.103,span+.119,.203,.27,quartz)
	if not side:
		for j in 8:_b(mid,-2.29+.429*j,.105,span+.043,.408,.096,cream)
	for y in [base,7.15,12.531]:
		_b(mid,y-.161,.14,span+.166,.092,.218,trim)
		_b(mid,y,.177,span+.288,.255,.324,cream)
		_b(mid,y+.136,.246,span+.357,.091,.388,zinc)
	_b(mid,12.909,.167,span+.416,.207,.445,cream)
	for j in ceili(span/.29):
		_b((j+.5)*span/ceili(span/.29),12.728,.242,.108,.174,.189,trim)
	for j in n:
		var u:=(j+.5)*span/n
		if not portal:_trim(u,-2.144,1.369,2.628,0,j)
		_trim(u,2.18,1.414,3.319,1,j)
		_trim(u,7.666,1.373,3.287,2,j)
		if side:
			var p:=basis*Vector3(u,0.,.425)
			if d.height(p.x,p.z)< -3.945:
				_b(u,-3.252,.146,1.101,.822,.132,glass)
				for k in 6:_b(u+(k-2.5)*.177,-3.252,.243,.027,.868,.068,zinc)
	if portal:
		_b(mid,14.01,-.092,span+.178,2.118,.369,peach)
		var prev:=basis
		basis.origin=basis*Vector3(mid,0.,0.)
		_arch_door()
		basis=prev

func _leader(x:float):
	_b(x,4.59,.334,.122,16.474,.136,zinc)
	for j in 9:_b(x,-3.+1.871*j,.335,.164,.081,.177,dark)

func _pediment():
	_begin(Vector2(37.225,-221.598),Vector2(38.285,-239.038))
	var mid:=span*.5
	_b(mid,14.091,-.021,span+.252,2.219,.256,peach)
	_b(mid,13.423,.176,span+.375,.407,.409,cream)
	for j in [0.,3.401,span-3.401,span]:
		_b(j,14.199,.178,.259,2.123,.351,cream)
		_b(j,15.314,.256,.459,.234,.599,trim)
	_b(mid,15.235,.209,span+.462,.272,.593,cream)
	_b(mid,15.404,.244,span+.567,.059,.632,zinc)
	var title:=Label3D.new()
	title.text="L I C E U M"
	title.pixel_size=.0073
	title.font_size=133
	title.outline_size=4
	title.outline_modulate=Color("ad8768")
	title.modulate=Color("ffefce")
	title.shaded=true
	title.name="LyceumStoneLetters"
	d.add_child(title)
	title.transform=basis*Transform3D(Basis.IDENTITY,Vector3(mid,14.433,.448))
	_leader(.037)
	_leader(span-.041)

func restore(district,rock):
	d=district
	ashlar=rock
	peach=_rock("e7a688")
	cream=_rock("ece1c7")
	trim=_rock("d1bfa1")
	oak=d.material("573426",.51)
	quartz=d.material("928c82",.84)
	bronze=d.material("93724a",.51,.59)
	dark=d.material("393432",.79)
	zinc=d.material("655e54",.49,.42)
	glass=d.material("43545e",.22,.31)
	amber=d.material("aa8961",.31,.21)
	var world=d.get_parent()
	var shell=world.get_node("Walowa").find_child("*LO DDB6",false,false)
	var source:Mesh=shell.mesh
	var replacement:=ArrayMesh.new()
	for i in source.get_surface_count():
		var mat=source.surface_get_material(i)
		if not mat:continue
		if mat.resource_name in ["render LO wall","wa roof_796862"]:
			var n:=replacement.get_surface_count()
			replacement.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,source.surface_get_arrays(i))
			replacement.surface_set_material(n,shell.get_active_material(i))
	if replacement.get_surface_count()!=2:
		push_error("Lyceum primary surfaces changed")
		return
	for i in source.get_surface_count():shell.set_surface_override_material(i,null)
	shell.mesh=replacement
	for room in world.get_node("CityLife").find_children("*LO DDB6","MeshInstance3D",true,false):
		room.layers=0
	_front(Vector2(-3.785,-210.408),Vector2(36.485,-208.618),11,true)
	_leader(.351)
	_leader(span*.48)
	_front(Vector2(36.485,-208.618),Vector2(36.905,-221.608),4)
	for j in 32:_b(.188,-2.222+.464*j,.194,.501+.181*(j%2),.445,.171,cream)
	_leader(.934)
	_front(Vector2(37.225,-221.598),Vector2(37.635,-228.278),2)
	_front(Vector2(37.925,-228.258),Vector2(38.155,-232.188),1,false,true)
	_front(Vector2(37.865,-232.208),Vector2(38.285,-239.038),2)
	_front(Vector2(37.965,-239.068),Vector2(38.785,-252.458),4)
	for j in 32:_b(span-.188,-2.222+.464*j,.194,.501+.181*(j%2),.445,.171,cream)
	_leader(span-.934)
	_pediment()
	print("LYCEUM facade 13+11 ",source.get_surface_count()," surfaces")
