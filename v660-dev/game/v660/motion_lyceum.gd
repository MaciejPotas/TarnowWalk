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

# Two OSM monuments were already present in the original square. Carry
# their three material groups together to the resurveyed public ground.
# Static chased-bronze collars, coat folds and patina over the retained
# survey models. Their OSM coordinates are about 11 cm from the sockets.
func _patina(p:Vector3,n:int):
	var dark_cast=d.material("3a413a",.51,.64)
	var ridge=d.material("9a9981",.43,.44)
	var green=d.material("778675",.616,.343)
	_frame(Vector2(p.x,p.z),Vector2(p.x+1.,p.z))
	yaw=PI*.5
	var h:=p.y
	_ball(0.,h+2.357,0.,.687,.425,.398,green)
	_ball(0.,h+2.486,0.,.479,.341,.351,dark_cast)
	_ball(0.,h+2.594,.013,.254,.33,.278,green)
	_ball(0.,h+2.755,.016,.321,.401,.338,green)
	_ball(.006,h+2.822,-.022,.372,.338,.351,dark_cast)
	_ball(0.,h+2.636,.124,.159,.129,.117,dark_cast)
	for side in [-1.,1.]:
		_ball(side*.148,h+2.743,.013,.062,.1,.047,ridge)
		_ball(side*.057,h+2.774,.175,.094,.022,.031,ridge,side*.174)
		_ball(side*.099,h+2.705,.124,.093,.091,.069,green)
		_b(side*.109,h+2.4,.172,.078,.256,.062,ridge,-side*.61)
		_b(side*.09,h+2.522,.154,.115,.084,.085,dark_cast,side*.47)
		_b(side*.204,h+2.372,.139,.043,.19,.051,dark_cast,-side*.318)
		_ball(side*.046,h+2.665,.17,.114,.036,.045,ridge,-side*.198)
		if n==1:_ball(side*.094,h+2.622,.133,.119,.201,.072,dark_cast,side*.377)
		_ball(side*.057,h+2.49,.195,.112,.066,.059,green,side*.268)
	_ball(0.,h+2.722,.186,.056,.105,.05,ridge)
	for j in 17:
		var angle:=j*TAU/17.
		_ball(cos(angle)*.14,h+2.893+.018*sin(j*9.),-.03+sin(angle)*.138,.091,.085,.078,dark_cast if j%3 else green,.386*sin(angle))
	_b(0.,h+2.204,0.,.553,.072,.44,dark_cast)
	_b(0.,h+2.18,0.,.591,.032,.486,ridge)

# OSM 584469075. Retain the original plinth's polygonal base, replace
# its missing coping, urn, cables, fieldstones and planted chevron.
func _memorial(b):
	var p:=Vector2(51.918,-204.802)
	basis=Transform3D(Basis(Vector3.UP,.303),Vector3(p.x,0.,p.y))
	yaw=.303
	var pale=_rock("d8c6a9")
	var brass=d.material("493e38",.44,.68)
	var patina=d.material("5f655c",.48,.59)
	var flame=d.material("ac7343",.51,.61)
	rng.seed=584469075
	for j in 23:
		var a:=TAU*j/23.
		var q:=p+Vector2.from_angle(a)*1.507
		var m=_rock("9f9081") if j==0 else quartz
		var scale0:=rng.randf_range(.27,.48)
		_frame(q,q-Vector2(1.,0.))
		_ball(0.,b._height(q)+.098,0.,scale0+.12,scale0,scale0,m,rng.randf_range(-.311,.331))
	yaw=.303
	_b(0.,-1.583,0.,1.192,1.281,1.09,pale)
	_b(0.,-1.068,0.,1.39,.191,1.21,cream)
	_b(0.,-.934,0.,1.131,.139,.945,trim)
	_b(0.,-1.483,.578,.682,.745,.083,cream)
	for j in 8:_b(0.,-1.236-.061*j,.623,.525-.091*(j%3),.015,.009,brass)
	_b(0.,-.814,0.,.893,.133,.775,pale)
	for i in 4:
		var corner:=Vector3(.289 if i%2 else -.289,-.744,.228 if i<2 else -.228)
		_tube(basis*corner,basis*(corner+Vector3.UP*.68),.029,brass)
		_tube(basis*(corner+Vector3.UP*.584),basis*Vector3(0.,-.055,0.),.027,brass)
	_frame(p,p-Vector2(1.,0.))
	_ball(0.,-.028,0.,.575,.442,.575,brass)
	_ball(0.,.057,0.,.624,.069,.624,patina)
	_ball(0.,.207,0.,.389,.086,.389,patina)
	_ball(0.,.264,0.,.172,.108,.172,brass)
	_ball(0.,.373,0.,.069,.151,.078,flame,.269)
	for j in 12:
		var a:=TAU*j/12.
		_tube(Vector3(p.x+cos(a)*.281,.058,p.y+sin(a)*.281),Vector3(p.x+cos(a)*.159,.198,p.y+sin(a)*.159),.012,patina)
	for ring in [[1.523,-2.729,-2.31],[1.188,-2.311,-1.89],[.937,-1.891,-1.63],[.649,-1.631,-.78],[.303,-.78,.42]]:
		var radius:float=ring[0]
		var solid:=StaticBody3D.new()
		var node:=CollisionShape3D.new()
		var shape:=CylinderShape3D.new()
		shape.radius=radius
		shape.height=ring[2]-ring[1]
		node.shape=shape
		solid.position=Vector3(p.x,(ring[2]+ring[1])*.5,p.y)
		solid.name="Katyn_584469075_"+str(index)
		index+=1
		solid.add_child(node)
		d.add_child(solid)
	# Chevrons of pale and red flowers on the pedestrian side.
	yaw=.303
	var red=d.roof_material("b53621")
	var white=d.roof_material("edeacb")
	var leaf=d.material("345224",.955)
	for j in 26:
		var v:=float(j)/26.
		var band:=1.199*(1.-v)+.089
		var z:=1.97+v*2.886
		var centre:=basis*Vector3(0.,0.,z)
		var level:float=b._height(Vector2(centre.x,centre.z))
		_b(0.,level+.013,z,2.*band,.131,.115,leaf)
		for s in [-1.,1.]:_b(s*(band+.052),level+.026,z,.116,.176,.129,cream)
		for i in ceili(17.*band):
			var u:float=(float(i)+.5)*2.*band/ceili(17.*band)-band
			var h:float=level+rng.randf_range(.109,.174)
			_b(u,h-.05,z,.056,.118,.053,leaf)
			_b(u,h,z,.089,.059,.093,red if u<0. else white,rng.randf_range(-.47,.47))

func _square(world,b):
	var obj=world.get_node("Walowa/Surveyed fixtures and monuments")
	var source:Mesh=obj.mesh
	var inverse:Transform3D=obj.global_transform.affine_inverse()
	var updated:=ArrayMesh.new()
	var sites:=[Vector3(43.914,-4.776,-217.697),Vector3(44.664,-5.904,-240.995)]
	var shifts:=PackedFloat32Array()
	for site in sites:shifts.append(b._height(Vector2(site.x,site.z))-site.y-.108)
	var counts:=[0,0]
	for k in source.get_surface_count():
		var surf=source.surface_get_material(k)
		var data=source.surface_get_arrays(k)
		if surf and surf.resource_name in ["sandstone","stone trim","bronze"]:
			var vert:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
			var indices:PackedInt32Array=data[Mesh.ARRAY_INDEX] if data[Mesh.ARRAY_INDEX]!=null else PackedInt32Array()
			for i in vert.size():
				var p:Vector3=obj.global_transform*vert[i]
				for n in 2:
					var v:Vector3=p-sites[n]
					if absf(v.x)<.47 and absf(v.z)<.44 and v.y>=-.01 and v.y<2.8:
						vert[i]=inverse*(p+Vector3.UP*shifts[n])
			data[Mesh.ARRAY_VERTEX]=vert
			for i in range(vert.size() if indices.is_empty() else indices.size()):
				var p:Vector3=obj.global_transform*vert[i if indices.is_empty() else indices[i]]
				for n in 2:
					var v:Vector3=p-sites[n]-Vector3.UP*shifts[n]
					if absf(v.x)<.47 and absf(v.z)<.44 and v.y>=-.01 and v.y<2.8:counts[n]+=1
		updated.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		updated.surface_set_material(k,surf)
	if counts!=[1416,1416]:
		push_error("Lyceum monument geometry changed "+str(counts))
		return
	obj.mesh=updated
	for n in 2:
		var p:Vector3=sites[n]+Vector3.UP*shifts[n]
		var solid=d.barrier(p+Vector3.UP*1.108,Vector3(.899,2.218,.865))
		solid.name="LyceumBust_"+str(8591320209-n)
		basis=Transform3D(Basis(Vector3.UP,PI*.5),p)
		yaw=PI*.5
		_b(0.,.298,.0,1.171,.184,1.202,cream)
		_b(0.,.142,.0,1.258,.195,1.293,trim)
		_b(0.,2.045,.0,1.06,.104,1.032,trim)
		_b(0.,2.132,.0,1.13,.089,1.087,cream)
		_b(0.,1.43,.401,.663,.475,.109,trim)
		var title:=Label3D.new()
		title.text="KAZIMIERZ\nBRODZI\u0143SKI" if n==0 else "J\u00d3ZEF\nSZUJSKI"
		title.shaded=true
		title.pixel_size=.000836
		title.font_size=97
		title.outline_size=0
		title.modulate=Color("4b4039")
		d.add_child(title)
		title.transform=basis*Transform3D(Basis.IDENTITY,Vector3(0.,1.438,.462))
		_patina(p,n)
	_memorial(b)
	print("LYCEUM sockets ",counts," ",shifts)
	_garden(b)

# Grass polygons 925741753/4 stop before the marked crossing. The
# southern lawn narrows at its lower end, leaving the footpath clear.
func _garden(b):
	var school=preload("res://v660/motion_school.gd")
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	school._bed(b,st,Vector2(42.197,-256.898),Vector2(40.982,-231.687),Vector2(49.905,-256.625),Vector2(48.997,-231.211),99,31)
	school._bed(b,st,Vector2(40.902,-228.74),Vector2(39.935,-211.774),Vector2(49.002,-228.032),Vector2(47.851,-211.227),68,31)
	school._bed(b,st,Vector2(39.935,-211.774),Vector2(39.836,-209.293),Vector2(47.851,-211.227),Vector2(47.05,-207.937),13,31)
	school._bed(b,st,Vector2(39.836,-209.293),Vector2(39.607,-205.638),Vector2(47.05,-207.937),Vector2(45.397,-205.703),15,31)
	school._bed(b,st,Vector2(39.607,-205.638),Vector2(39.495,-203.212),Vector2(45.397,-205.703),Vector2(42.949,-204.015),11,22)
	var patch:=MeshInstance3D.new()
	patch.name="Lyceum_Osm925741753_4"
	patch.mesh=st.commit()
	patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var lawn=d.get_node_or_null("SP3_Lawn_999267234")
	patch.material_override=lawn.material_override if lawn else d.material("547844",.981)
	d.add_child(patch)
	var reeds:=SurfaceTool.new()
	reeds.begin(Mesh.PRIMITIVE_TRIANGLES)
	rng.seed=925741753
	for n in 2:
		for j in 35:
			var z:float= -217.591 if n==0 else -240.878
			var x:float=43.899 if n==0 else 44.649
			var point:=Vector2(x,z)+Vector2.from_angle(2.39996*j)*rng.randf_range(1.34,2.98)
			school._spray(reeds,Vector3(point.x,b._height(point)+.031,point.y),rng,rng.randf_range(.43,1.14))
	var underwood:=MeshInstance3D.new()
	underwood.name="LyceumGarden"
	underwood.mesh=reeds.commit()
	underwood.material_override=d.material("ffffff",.9)
	underwood.visibility_range_end=108.
	d.add_child(underwood)
	for n in [0,1,2]:
		var p:=Vector2(41.923+n*2.091,-211.231+.187*n)
		var post:=Vector3(p.x,b._height(p),p.y)
		_tube(post,post+Vector3.UP*5.438,.029,zinc)
		var support=d.barrier(post+Vector3.UP*2.716,Vector3(.058,5.442,.058))
		support.name="LyceumFlagBase_"+str(n)
		_tube(post+Vector3.UP*5.436,post+Vector3(0.,5.436,.81),.024,zinc)

func restore(district,rock,b):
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
	_leader(span*5./11.)
	_front(Vector2(36.485,-208.618),Vector2(36.905,-221.608),4)
	for j in 32:_b(.188,-2.222+.464*j,.194,.501+.181*(j%2),.445,.171,cream)
	_leader(.456)
	_front(Vector2(37.225,-221.598),Vector2(37.635,-228.278),2)
	_front(Vector2(37.925,-228.258),Vector2(38.155,-232.188),1,false,true)
	_front(Vector2(37.865,-232.208),Vector2(38.285,-239.038),2)
	_front(Vector2(37.965,-239.068),Vector2(38.785,-252.458),4)
	for j in 32:_b(span-.188,-2.222+.464*j,.194,.501+.181*(j%2),.445,.171,cream)
	_leader(span-.456)
	_pediment()
	_square(world,b)
	print("LYCEUM facade 13+11 ",source.get_surface_count()," surfaces")
