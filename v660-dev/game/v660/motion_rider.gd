extends Node3D
# Same articulated figure and materials as in walking mode.
const FIGURE = preload("res://player/walker.glb")
const DECK = 0.099
const Geometry=preload("res://v660/models.gd")
var joints := {}
var figure:Node3D
var winter_parts:Array[Node3D] = []
var palette := {}
var lead := "R"
var rear := "L"

func _knit(parent:Node3D, centre:Vector3, scale_m:Vector3, dye:String, cuff:=false) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	if cuff:
		var band := CylinderMesh.new()
		band.radial_segments = 24
		band.height = 1.
		band.top_radius = .49
		band.bottom_radius = .5
		piece.mesh = band
	else:
		var dome := SphereMesh.new()
		dome.radial_segments = 24
		dome.rings = 12
		piece.mesh = dome
	if not palette.has(dye):
		var wool := StandardMaterial3D.new()
		wool.albedo_color = Color(dye)
		wool.roughness = .96
		wool.rim_enabled = true
		wool.rim = .20
		wool.rim_tint = .42
		palette[dye] = wool
	piece.material_override = palette[dye]
	piece.position = centre
	piece.scale = scale_m
	parent.add_child(piece)
	winter_parts.append(piece)
	return piece

func _boot():
	var g=Geometry.new()
	var leather:=Color("633b2c")
	var tongue:=Color("986049")
	var sole:=Color("d4b992")
	var trim:=Color("302a27")
	g.box(Vector3(0.,-.088,-.005),Vector3(.126,.024,.262),trim,1,.011)
	g.box(Vector3(0.,-.073,-.005),Vector3(.13,.027,.265),sole,1,.012)
	g.box(Vector3(0.,-.033,-.006),Vector3(.128,.077,.256),leather,1,.037)
	g.box(Vector3(0.,.004,.042),Vector3(.134,.137,.158),leather,1,.037)
	g.box(Vector3(0.,.05,.042),Vector3(.138,.049,.166),trim,1,.021)
	g.box(Vector3(0.,.011,-.049),Vector3(.081,.091,.045),tongue,1,.018,Basis(Vector3.RIGHT,.65))
	for k in 4:
		var z:= -.086+.015*k
		var y:= .005+.013*k
		for side in [-1.,1.]:
			g.tube(Vector3(.043*side,y,z),Vector3(-.043*side,y+.013,z+.014),.003,sole,1,6)
			g.tube(Vector3(.060*side,-.04,-.076+.032*k),Vector3(.064*side,-.069,-.051+.032*k),.003,trim,1,6)
	return g.bake().shell

func _glove(parent:Node3D,side:float):
	var leather:="3e4552"
	_knit(parent,Vector3(0.,-.186,0.),Vector3(.123,.041,.134),"193442",true)
	_knit(parent,Vector3(0.,-.195,0.),Vector3(.125,.008,.135),"b47b50",true)
	_knit(parent,Vector3(0.,-.23,.0),Vector3(.078,.126,.112),leather)
	var thumb:=_knit(parent,Vector3(-.024*side,-.239,-.048),Vector3(.041,.078,.042),"675149")
	thumb.rotation.x=.52
	for j in 4:
		var finger:=_knit(parent,Vector3(-.004*side,-.286+.006*absf(float(j)-1.),-.034+.023*j),
			Vector3(.031,.077-.007*absf(float(j)-1.),.026),leather)
		finger.rotation.z=-.22*side
	_knit(parent,Vector3(.037*side,-.239,0.),Vector3(.012,.036,.058),"9c6246")

func _pack():
	var g=Geometry.new()
	var leather:=Color("915039")
	var edge:=Color("452e28")
	var sand:=Color("deb77b")
	g.box(Vector3.ZERO,Vector3(.286,.349,.165),leather,1,.059)
	g.box(Vector3(0.,-.053,.084),Vector3(.228,.159,.05),Color("784130"),1,.024)
	g.box(Vector3(0.,.092,.078),Vector3(.275,.094,.035),Color("a46240"),1,.017)
	g.box(Vector3(0.,.092,.099),Vector3(.063,.033,.004),sand)
	for side in [-1.,1.]:
		g.box(Vector3(.081*side,.026,.11),Vector3(.026,.12,.016),edge,1,.005)
		g.box(Vector3(.081*side,.04,.12),Vector3(.036,.024,.006),sand,2)
		g.box(Vector3(.081*side,.04,.124),Vector3(.021,.013,.005),edge)
	g.box(Vector3(0.,-.017,.111),Vector3(.181,.005,.006),edge)
	g.box(Vector3(.041,-.028,.116),Vector3(.012,.024,.005),sand,2)
	joints.Chest.get_node("Daypack").mesh=g.bake().shell

func winter(on:bool):
	for suffix in ["L","R"]:
		joints["Forearm"+suffix].get_node("Hand"+suffix).visible=not on
	for part in winter_parts:
		part.visible = on

# Use the same accessories and anatomical anchors on the existing walker.
# The walker's animation controller retains sole ownership of its pose.
func _ready():
	if figure:return
	figure = FIGURE.instantiate()
	add_child(figure)
	dress(figure)
	figure.rotation.y = 1.48
	pose(0., 0., 0., 0., 0.)

func dress(target:Node3D):
	figure=target
	for part in ["Pelvis", "Chest", "Head", "ArmL", "ArmR", "ForearmL", "ForearmR",
			"ThighL", "ShinL", "ShoeL", "ThighR", "ShinR", "ShoeR"]:
		joints[part] = figure.find_child(part, true, false)
	# Mirrored model uses anatomical L at positive local X. Assign by
	# rest pose so knees follow their own ankles in either mesh convention.
	if joints.ThighL.position.x > joints.ThighR.position.x:
		lead = "L"
		rear = "R"
	preload("res://v660/wardrobe.gd").portrait(joints.Head)
	_knit(joints.Head,Vector3(0.,.248,.021),Vector3(.247,.238,.272),"be6136")
	_knit(joints.Head,Vector3(0.,.236,.008),Vector3(.252,.055,.274),"a2462c",true)
	_knit(joints.Head,Vector3(0.,.222,.008),Vector3(.253,.009,.275),"f7cc85",true)
	_knit(joints.Head,Vector3(.0,.366,.052),Vector3(.074,.081,.074),"db8845")
	_knit(joints.Chest,Vector3(0.,.434,0.),Vector3(.329,.167,.33),"933e2e")
	_knit(joints.Chest,Vector3(0.,.403,0.),Vector3(.337,.031,.338),"b75d38",true)
	_pack()
	for j in 4:
		var y=.095+j*.078
		_knit(joints.Chest,Vector3(0.,y,-.014),Vector3(.424+.016*j,.167,.303+.005*j),"274946")
	for s in [-1.,1.]:
		_knit(joints.Chest,Vector3(s*.121,.212,-.15),Vector3(.042,.335,.045),"704635",true)
		_knit(joints.Chest,Vector3(s*.12,.167,-.163),Vector3(.048,.019,.032),"d8a256",true)
		_knit(joints.ForearmL if s>0 else joints.ForearmR,Vector3(0.,-.074,0.),Vector3(.141,.291,.143),"284d4d")
	var pair=_boot()
	for suffix in ["L","R"]:
		var forearm:Node3D = joints["Forearm"+suffix]
		_glove(forearm,signf(joints["Arm"+suffix].position.x))
		joints["Shoe"+suffix].mesh=pair
		var arm:Node3D=joints["Arm"+suffix]
		_knit(arm,Vector3(0.,-.065,0.),Vector3(.174,.178,.174),"315352")
		_knit(arm,Vector3(0.,-.119,0.),Vector3(.166,.015,.166),"dca465",true)
	_knit(joints.Chest,Vector3(0.,.063,0.),Vector3(.403,.084,.269),"1b4143",true)
	var trim=Geometry.new()
	for i in 28:
		var theta=TAU*i/28.
		trim.tube(Vector3(.126*cos(theta),.218,.008+.137*sin(theta)),Vector3(.125*cos(theta),.259,.008+.136*sin(theta)),.003,Color("d07441"),1,5)
	trim.box(Vector3(.0,.237,.146),Vector3(.055,.032,.006),Color("704230"),1,.003)
	winter_parts.append(Geometry._add(joints.Head,"Ribbing",trim.bake().shell,13.))
	var scarf=Geometry.new()
	scarf.box(Vector3(.098,.306,-.176),Vector3(.106,.262,.044),Color("983b2d"),1,.018,Basis(Vector3.BACK,.13))
	for i in 3:
		scarf.box(Vector3(.11,.195+i*.011,-.20),Vector3(.099,.005,.006),Color("e5a667"),1,.002,Basis(Vector3.BACK,.13))
	winter_parts.append(Geometry._add(joints.Chest,"Scarf",scarf.bake().shell,16.))

# Analytic two-link leg pose. Anchor each shoe in board coordinates. During
# a push the rear foot leaves the deck, sweeps backwards, then returns.
func _leg(side:String, target:Vector3, toe:float):
	var thigh:Node3D = joints["Thigh"+side]
	var shin:Node3D = joints["Shin"+side]
	var shoe:Node3D = joints["Shoe"+side]
	var hip := thigh.position
	var a := shin.position.length()
	var b := shoe.position.length()
	var rest := Basis(Vector3.UP,toe)
	var ankle:Vector3 = figure.transform.affine_inverse() * target - joints.Pelvis.position
	var axis := (ankle - hip).normalized()
	var d := clampf(ankle.distance_to(hip), absf(a-b)+.0001, a+b-.0001)
	var span := (d*d+a*a-b*b)/(2.*d)
	var knee := hip + axis*span + (-rest.z).slide(axis).normalized()*sqrt(maxf(a*a-span*span, 0.))
	var top := Basis(Quaternion(shin.position.normalized(), (knee-hip).normalized()))
	var lower := Basis(Quaternion(shoe.position.normalized(), (ankle-knee).normalized()))
	thigh.basis = top
	shin.basis = top.inverse() * lower
	shoe.basis = lower.inverse() * rest

func pose(turn:float, push:float, air:float, pump:float, speed:float):
	var swing := sin(push*PI)
	var bend := .034*absf(turn) + .105*air + .057*swing + .048*pump
	joints.Pelvis.position = Vector3(.026-.042*swing, .816+DECK-bend, -.017*turn)
	joints.Chest.rotation = Vector3(-.30 - .20*air - .08*smoothstep(0.,7.,speed), -.53 + .11*swing, -.19*turn - .18 - .056*pump)
	joints.Head.rotation = Vector3(.23-.1*air, -.88, .10*turn)
	joints.ArmR.rotation = Vector3(.23-.35*swing, .1, signf(joints.ArmR.position.x)*(.75+.56*air+.23*turn+.22*pump))
	joints.ArmL.rotation = Vector3(.14+.45*swing, -.1, signf(joints.ArmL.position.x)*(.64+.57*air-.23*turn+.19*pump))
	joints.ForearmR.rotation.x = .33+.36*swing
	joints.ForearmL.rotation.x = .31+.30*absf(turn)
	_leg(lead, Vector3(.013,DECK+.10,-.21), -.46-.56*swing)
	var contact := smoothstep(.03,.38,push)*(1.-smoothstep(.72,.99,push))
	var reach := sin((push-.5)*PI)*.33*swing
	_leg(rear, Vector3(-.01-.237*swing,DECK+.10-DECK*contact, .212*(1.-.56*swing)+reach), -.065-1.30*swing)
