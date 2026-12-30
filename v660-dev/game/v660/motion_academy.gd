extends RefCounted

# Museum DD1B. East elevation seen from Plac Katedralny, from south to north:
# Scholasteria, Akademiola, Dom Mikolajowski. The city shell has a single
# material on the whole group. Cut the finish at each measured roof break.
var d
var station:Vector3
var angle:float
var frame:Basis
var plaster
var brick
var sandstone
var fossil
var freestone
var slate
var oak
var walnut
var black
var brass
var bronze
var lamp
var curtain
var glazed
var supports:=PackedVector3Array()
var trims:=0

func _p(x:float,y:float,z:float) -> Vector3:
	return station+frame*Vector3(x,y,z)

func _piece(x,y,z,w,h,b,m,r:=0.,color:=Color.WHITE):
	d.box(_p(x,y,z),Vector3(w,h,b),m,angle,color,0.,r)

func _solid(x,y,z,w,h,b,m):
	_piece(x,y,z,w,h,b,m)
	var hit=d.barrier(_p(x,y,z),Vector3(w,h,b))
	hit.rotation.y=angle

func _edge(a:Vector2,b:Vector2,y0:float,y1:float,skin):
	var t:Vector2=(b-a).normalized()
	var w:=a.distance_to(b)
	station=Vector3(a.x,0.,a.y)
	angle=atan2(-t.y,t.x)
	frame=Basis(Vector3.UP,angle)
	var top:=maxf(y0,y1)
	var base:=3.58
	# Seat a real wall below the corner of the original structure even
	# on the narrow, sloping path behind the medieval city wall.
	_piece(w*.5,(base+minf(y0,y1))*.5,.014,w+.194,minf(y0,y1)-base,.263,skin)
	var slope:=atan2(y1-y0,w)
	_piece(w*.5,(y1+y0)*.5-.282,.025,w+.197,.594,.277,skin,slope)
	for edge in [[-.102,0.],[w+.102,.182]]:
		var x:float=edge[0]
		var z:float=edge[1]
		var x2:float=w+.102 if x<0. else -.102
		var z2:float=.182 if z<.1 else 0.
		var low:=_p(x,base,z)
		var lower:=_p(x2,base,z)
		var upper:=_p(x2,top,z)
		var high:=_p(x,top,z)
		var end_lo:=_p(x,base,z2)
		var end_hi:=_p(x,top,z2)
		supports.append_array(PackedVector3Array([low,lower,upper,upper,high,low,low,high,end_hi,end_hi,end_lo,low]))
	_piece(w*.5,(y1+y0)*.5-.145,.157,w+.258,.13,.278,fossil,slope)
	_piece(w*.5,(y1+y0)*.5-.017,.212,w+.297,.139,.321,bronze,slope)
	trims+=1

func _arch(x:float,y:float,z:float,hw:float,h:float,thick:float,m):
	for j in 17:
		var t:=PI*(j+.5)/17.
		var c:=cos(t)
		var s:=sin(t)
		_piece(x+hw*c,y+h*s,z,sqrt(hw*hw*s*s+h*h*c*c)*.19,thick,.137,m,atan2(h*c,-hw*s))

func _motif(x,y,scale):
	_piece(x,y,.256,scale*.698,scale*.698,.022,slate,PI*.25)
	for k in [-1,1]:
		_piece(x,y+k*scale*.253,.272,scale*.323,scale*.323,.018,sandstone,PI*.25)

func _window(x:float,y0:float,w:float,h:float,style:=0,barred:=false):
	var y:=y0+h*.5
	var ornate:=style==1
	var trim:=.271 if ornate else .192
	var sand=sandstone if ornate else freestone
	if not ornate and w>.67:
		var n:=int(w*9.)+5
		for k in n:
			var t:float=(float(k)+.5)/float(n)-.5
			var lintel:float=y0+h+trim+.093+.117*(1.-4.*t*t)
			_piece(x+t*(w+.487),lintel,.172,(w+.416)/float(n),.233,.088,brick,-t*.58)
	_piece(x,y,.126,w+2.*trim+.059,h+2.*trim+.065,.11,slate)
	_piece(x,y,.177,w+2.*trim,h+2.*trim,.122,sand)
	_piece(x,y,.236,w+.088,h+.094,.066,fossil if ornate else slate)
	_piece(x,y,.263,w+.028,h+.039,.063,walnut)
	_piece(x,y,.302,w-.113,h-.117,.029,glazed if style!=2 else curtain)
	if ornate:
		# A dark hairline separates the painted border from the lime plaster.
		for side in [-1.,1.]:
			_piece(x+side*(w*.5+trim-.021),y,.245,.023,h+trim*2.,.023,slate)
			_piece(x,y+side*(h*.5+trim-.021),.245,w+trim*2.,.023,.023,slate)
			_piece(x+side*(w*.5+.039),y,.274,.021,h+.087,.021,slate)
		_piece(x,y0-trim+.021,.278,w+2.*trim+.09,.073,.291,freestone)
		_piece(x,y0-trim-.027,.331,w+2.*trim+.08,.024,.18,slate)
	for s in [-1,1]:
		_piece(x+.5*(w-.056)*s,y,.319,.051,h,.051,oak)
		_piece(x,y+.5*(h-.056)*s,.319,w,.052,.054,oak)
		if ornate:
			_motif(x+(w+trim)*.5*s,y,.167)
			_motif(x,y+(h+trim)*.5*s,.17)
			for k in [-1,1]:_motif(x+(w+trim)*.5*s,y+(h+trim)*.5*k,.223)
	if style==3:
		_piece(x,y,.33,.111,h,.114,sandstone)
		_piece(x,y+h*.127,.33,w,.133,.122,sandstone)
	else:
		_piece(x,y,.329,.058,h,.046,walnut)
		_piece(x,y,.329,w,.053,.044,walnut)
		if style!=2:
			for s in [-1,1]:
				_piece(x+w*.237*s,y,.337,.016,h,.016,black)
				_piece(x,y+h*.243*s,.337,w,.017,.016,black)
	if barred:
		for j in 7:_piece(x+w*(j-3.)/7.,y,.377,.021,h,.024,black)
		for s in [-1.,1.]:_piece(x,y+h*.293*s,.381,w,.021,.022,black)
	if style==4:_arch(x,y0+h-.029,.277,w*.57,.32,.118,freestone)
	_piece(x,y0-trim+.021,.219,w+2.*trim+.104,.069,.214,sand)
	if style==2:_piece(x,y0+h+trim+.027,.222,w+2.*trim+.138,.095,.259,freestone)

func _door(x:float,y:float,width:float,height:float,style:int):
	var h:=height
	var hw:=width*.5
	var centre:=y+h*.5
	_piece(x,centre,.186,width+.522,h+.188,.263,fossil)
	_piece(x,centre,.287,width+.065,h,.119,black)
	for j in 10:
		_piece(x+width*(j-4.5)/10.,centre,.359,width/10.-.006,h-.031,.055,walnut if style==1 else oak,0.,Color.WHITE.darkened(.052*posmod(j*23,4)))
	for s in [-1,1]:
		_piece(x+s*(hw+.133),centre,.286,.259,h+.084,.253,freestone)
		_piece(x+s*(hw+.043),centre,.361,.066,h+.059,.152,sandstone)
		if style==1:
			for j in 9:
				_piece(x+s*(hw+.133),y+.136+j*h/9.,.426,.073,.072,.036,fossil,PI*.25)
	if style==0:
		for j in 19:
			var u:float=(float(j)-9.)/9.5
			var arc:=.778*sqrt(1.-u*u)
			_piece(x+u*hw,y+h+arc*.5,.236,width/19.+.004,arc,.206,walnut)
			if j%2==0:_piece(x+u*hw,y+h+arc*.5,.361,.026,arc,.032,black)
		_arch(x,y+h,.341,hw+.121,.871,.251,freestone)
		_arch(x,y+h,.432,hw+.071,.827,.061,fossil)
		_piece(x,y+h+.862,.466,.261,.332,.216,sandstone)
		for s in [-1.,1.]:
			_piece(x+s*.014,centre,.409,.028,h,.047,black)
			# Mitred boards stop at the two vertical stiles.
			for j in 17:
				_piece(x+s*hw*.5,y+.216+j*.122,.401,hw*1.053,.114,.036,oak,-s*.33,Color.WHITE.darkened(.046*posmod(j*23,5)))
		for j in 3:
			_piece(x,y+h+.152+j*.17,.407,width*sqrt(1.-pow((.152+j*.17)/.778,2)),.037,.04,black)
		_piece(x,y+h-.018,.402,width,.114,.181,walnut)
	elif style==1:
		_piece(x,y+h+.097,.373,width+.643,.245,.411,freestone)
		_piece(x,y+h-.023,.478,width+.594,.035,.188,fossil)
		_piece(x,y+h+.24,.413,width+.709,.044,.403,sandstone)
		for j in [-1.,0.,1.]:
			_piece(x+j*.727,y+h+.097,.594,.123,.123,.038,fossil,PI*.25)
			_piece(x+j*.727,y+h+.097,.618,.068,.068,.027,freestone,PI*.25)
		_window(x,y+h+.487,.587,.594,2,true)
	else:
		_piece(x,y+h+.219,.291,width+.524,.481,.229,sandstone)
		_arch(x,y+h-.057,.397,hw,.399,.153,freestone)
		for j in 3:_piece(x,y+h+.416+j*.112,.346,width+.646+j*.106,.108,.27+j*.048,freestone if j!=1 else fossil)
		for j in 20:_piece(x+(j-9.5)*(width+.618)/20.,y+h+.483,.493,.045,.086,.057,freestone)
		for k in [-1.,1.]:_piece(x+k*.113,y+h+.121,.478,.071,.319,.055,fossil,k*.757)
		_piece(x+1.02,y+h+1.071,.283,.597,.744,.135,freestone)
		_piece(x+1.02,y+h+1.096,.354,.414,.413,.055,fossil,PI*.25)
		_piece(x+1.02,y+h+1.114,.394,.337,.29,.059,sandstone,PI*.25)
	for j in 3:
		for k in 6:_piece(x+width*(k-2.5)/6.,y+.311+j*(h-.62)*.5,.405,.035,.034,.039,black,PI*.25)
	_piece(x-hw+.23,y+1.08,.427,.114,.321,.038,black)
	_piece(x-hw+.293,y+1.163,.474,.213,.041,.092,brass)
	_solid(x,y-.053,.19,width+.507,.214,.545,fossil)

func _iron(x,y,z,dy,dz,thickness):
	d.box(_p(x,y,z),Vector3(thickness,thickness,Vector2(dy,dz).length()+.005),black,angle,Color.WHITE,-atan2(dy,dz))

func _lantern(x:float,y:float):
	# Plac Katedralny. The bracket curls below the arm in a vertical
	# plane normal to the facade. All pieces share the district batches.
	var reach:=1.217
	_piece(x,y-.158,.217,.138,.584,.197,black)
	_piece(x,y,.789,.068,.053,1.147,black)
	_iron(x,y-.156,.657,.312,.747,.045)
	for curl in [[.437,-.116,.104],[.657,-.068,.064],[1.217,.116,.11]]:
		for j in 14:
			var t:=TAU*(j+.5)/14.
			var r:float=curl[2]
			_iron(x,y+curl[1]+r*sin(t),curl[0]+r*cos(t),.45*r*cos(t),-.45*r*sin(t),.025)
	_piece(x,y+.233,reach,.319,.058,.319,black)
	for j in 6:
		var width:=.213+j*.034
		_piece(x,y+.303+j*.083,reach,width,.084,width,lamp)
		_piece(x,y+.81+j*.031,reach,.507-j*.082,.033,.507-j*.082,black)
	for s in [-1.,1.]:
		for t in [-1.,1.]:
			d.box(_p(x+s*.16,y+.511,reach+t*.16),Vector3(.026,.536,.026),black,angle,Color.WHITE,t*.186,-s*.186)
			_piece(x+s*.217,y+.82,reach+t*.217,.026,.148,.026,black)
	_piece(x,y+.773,reach,.493,.062,.493,black)
	_piece(x,y+1.021,reach,.057,.168,.057,bronze)
	var glow:=OmniLight3D.new()
	glow.name="AcademyLantern"+str(trims)+"_"+str(roundi(x*1000.))
	glow.position=_p(x,y+.503,reach)
	glow.omni_range=3.68
	glow.light_color=Color("ffcc94")
	glow.light_energy=1.48
	glow.distance_fade_enabled=true
	glow.distance_fade_begin=18.
	glow.distance_fade_length=8.
	d.add_child(glow)

func _forecourt():
	# A flight descending from the cathedral square to the portal. The
	# older city pavement bounds the landing, so the top step is approached
	# on a shallow paved apron pitched back to the surrounding grade.
	for i in 3:
		var y:=5.276+.098*i
		_solid(6.361,(4.814+y)*.5,1.252+.31*i,1.873,y-4.814,.316,fossil)
		_piece(6.361,y-.033,1.226+.31*i,1.88,.071,.334,freestone)
	for q in [[4.7,1.478],[7.933,1.269]]:
		_solid(q[0],5.31,1.875,q[1],1.008,.384,fossil)
		_piece(q[0],5.82,1.867,q[1]+.028,.138,.451,freestone)
		_piece(q[0],5.774,1.868,q[1]+.037,.044,.462,slate)
		for k in 4:_piece(q[0]+q[1]*(k-1.5)/4.,5.828,1.869,.013,.141,.455,slate)
	for x in [5.311,7.412]:
		_solid(x,5.222,1.406,.238,.796,.811,fossil)
		_piece(x,5.639,1.407,.296,.081,.838,freestone)
	var slab:=PackedVector3Array()
	var quads=[[2.529,4.993,5.023],[5.445,5.471,5.181],[7.292,5.471,5.284],[8.503,5.33,5.352]]
	for j in 3:
		var a=quads[j]
		var b=quads[j+1]
		var p:=_p(a[0],a[1],2.026)
		var q:=_p(b[0],b[1],2.026)
		var r:=_p(b[0],b[2],4.398)
		var s:=_p(a[0],a[2],4.398)
		slab.append_array(PackedVector3Array([p,q,r,p,r,s]))
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX]=slab
	var normals:=PackedVector3Array()
	for j in range(0,slab.size(),3):
		var normal:Vector3=(slab[j+2]-slab[j]).cross(slab[j+1]-slab[j]).normalized()
		normals.append_array(PackedVector3Array([normal,normal,normal]))
	arr[Mesh.ARRAY_NORMAL]=normals
	var uv:=PackedVector2Array()
	uv.resize(slab.size())
	uv.fill(Vector2(-1.72,2.0))
	arr[Mesh.ARRAY_TEX_UV]=uv
	var apron:=MeshInstance3D.new()
	apron.name="ScholasteriaApron"
	apron.mesh=ArrayMesh.new()
	apron.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	apron.material_override=d.mat
	d.add_child(apron)
	supports.append_array(slab)

func _gable(pinnacle:Vector3):
	var rim:=[Vector3(108.675,15.061,-122.938),Vector3(111.835,14.981,-130.938),Vector3(102.975,15.011,-134.128),Vector3(99.905,14.941,-125.928)]
	for j in 4:
		var a:Vector3=rim[j].lerp(pinnacle,.501)
		var b:Vector3=rim[(j+1)%4].lerp(pinnacle,.501)
		var axis:Vector3=(b-a).normalized()
		var yaw:=atan2(-axis.z,axis.x)
		var centre:Vector3=(a+b)*.5
		d.box(centre,Vector3(a.distance_to(b)+.229,.128,.26),bronze,yaw,Color.WHITE,0.,asin(axis.y))
		d.box(centre+Vector3.UP*.079,Vector3(a.distance_to(b)+.215,.103,.155),brick,yaw,Color.WHITE,0.,asin(axis.y))
	d.box(Vector3(109.133,17.716,-130.747),Vector3(.687,3.203,.611),brick,angle)
	d.box(Vector3(109.133,19.254,-130.747),Vector3(.812,.172,.745),bronze,angle)
	d.box(Vector3(109.133,19.343,-130.747),Vector3(.399,.033,.279),black,angle)
	station=Vector3(107.365,0.,-132.548)
	angle=atan2(-3.19,8.86)
	frame=Basis(Vector3.UP,angle)
	for x in [-1.303,0.,1.303]:
		var h:=1.674 if x==0. else 1.175
		_piece(x,15.531+h*.5,.135,.927,h,.226,fossil)
		for k in [-1.,1.]:_piece(x+.514*k,15.531+h*.5,.219,.138,h,.187,brick)
		_arch(x,15.531+h,.217,.518,.508,.168,brick)
		for j in 13:
			var u:float=(float(j)-6.)/6.5
			var cap:=.447*sqrt(1.-u*u)
			_piece(x+.473*u,15.534+h+cap*.5,.174,.075,cap,.147,fossil)
	for k in [-1.,1.]:
		for j in 4:
			var x:float=k*(2.144+.428*j)
			_piece(x,15.837,.174,.29,.733,.129,sandstone)
			_piece(x,15.846,.224,.183,.614,.071,fossil)
	_piece(0.,18.88,.141,.624,.803,.184,black)
	for x in [-.257,0.,.257]:_piece(x,18.88,.255,.041,.88,.059,oak)

func _rooms():
	_edge(Vector2(108.675,-122.938),Vector2(111.835,-130.938),15.022,14.981,brick)
	_window(2.121,6.324,1.302,1.974,0,true)
	_window(2.181,10.87,1.192,1.713,0,true)
	_window(6.323,10.91,1.201,1.717,0,true)
	_door(6.358,5.227,1.482,2.4,0)
	_forecourt()
	# The pyramid over the south house is part of the survey model.
	# Place the metal cap directly at its measured summit.
	var pinnacle:=Vector3(105.825,18.931,-128.458)
	for j in 5:
		d.box(pinnacle+Vector3.UP*(.091*j-.166),Vector3(.504-.088*j,.124,.504-.088*j),bronze,angle)
	d.box(pinnacle+Vector3.UP*.747,Vector3(.059,1.224,.059),bronze,angle)
	d.box(pinnacle+Vector3.UP*1.126,Vector3(.168,.178,.168),brass,angle)
	d.box(pinnacle+Vector3.UP*1.33,Vector3(.051,.28,.051),bronze,angle)
	_window(4.847,6.743,.427,.683,4,false)
	_piece(4.847,6.996,.421,.176,.32,.151,brass)
	_piece(4.847,7.214,.427,.106,.112,.111,sandstone,PI*.25)
	_piece(4.847,6.816,.456,.237,.076,.187,brass)
	_piece(4.847,6.723,.423,.542,.114,.247,freestone)
	_piece(4.181,9.316,.206,.938,.597,.134,bronze)
	_piece(4.181,9.315,.286,.77,.436,.072,brass)
	_piece(4.181,9.315,.335,.291,.291,.052,bronze,PI*.25)
	_gable(pinnacle)
	_edge(Vector2(111.835,-130.938),Vector2(119.615,-151.048),15.711,16.181,plaster)
	for i in 5:
		var x:float=1.989+4.352*i
		_window(x,11.507+i*.059,1.542,1.889,1)
		if i!=3:_window(x,6.83+i*.147,1.522,2.204-i*.052,1,true)
	_door(15.045,6.771,1.309,2.456,1)
	# Raised metal emblem between the third window axis and the doorway.
	_piece(13.294,10.367,.212,.077,.791,.112,bronze)
	_piece(13.294,10.478,.216,.418,.078,.117,bronze)
	_piece(13.294,10.458,.294,.136,.136,.068,black,PI*.25)
	_lantern(.617,10.299)
	_lantern(16.708,10.455)
	for side in [-1.,1.]:
		var x:float=.073 if side<0. else 21.509
		_piece(x,10.814,.364,.118,9.253,.134,bronze)
		for j in 5:_piece(x,6.593+2.037*j,.363,.149,.046,.169,black)
		_iron(x,15.528,.429,.227,.216,.121)
	for i in 27:
		var x:float=(i+.5)*21.562/27.
		var y:float=5.827+.082*x-.019*maxf(0.,x-16.)
		var grade:float=atan(.082 if x<16. else .063)
		_piece(x,y-.838,.137,.797,1.676,.102,fossil,grade,Color.WHITE.darkened(.019*posmod(i*47,4)))
		_piece(x,y,.155,.801,.058,.132,freestone,grade)
	_edge(Vector2(119.615,-151.048),Vector2(124.645,-162.348),16.951,16.891,brick)
	for x in [2.068,6.085,10.109]:_window(x,12.253 if x!=6.085 else 12.379,1.106 if x!=6.085 else .893,1.831 if x!=6.085 else 1.316,2)
	_window(2.156,8.739,1.017,1.314,2)
	_window(10.251,8.94,.885,1.069,2)
	_window(4.48,7.503,.436,.561,0,true)
	_window(4.486,9.637,.625,.821,0,true)
	_window(10.312,7.661,.573,.326,0,true)
	_door(6.151,7.31,1.367,2.275,2)
	_piece(6.052,15.284,.143,.413,.443,.113,black)
	_piece(6.052,15.282,.213,.287,.322,.049,fossil,PI*.25)
	_lantern(11.822,11.831)
	_edge(Vector2(124.645,-162.348),Vector2(118.245,-166.718),16.891,17.101,brick)
	_window(3.887,12.222,1.216,1.782,2)
	_window(4.918,8.819,.823,1.287,0,true)
	_edge(Vector2(118.245,-166.718),Vector2(112.465,-154.458),17.101,16.301,brick)
	_window(2.86,12.378,1.495,1.991,3)
	_window(4.573,12.287,.351,.436,0)
	_window(4.574,13.512,.368,.461,0)
	_window(6.653,12.717,.776,1.009,4)
	for s in [-1,1]:
		for j in 9:
			var u:float=(float(j)+.5)/9.
			var step:float=.227*(.5+.5*cos(u*PI))
			_piece(6.653+.481*(u-1.)*s,13.917+.233-step,.282,.112,.129,.19,freestone,atan2(.358*sin(u*PI),.481)*s)
	_window(10.671,11.937,1.319,1.478,2)
	_window(7.245,7.812,.737,.942,2,true)
	var plug=d.material("c08767",.927)
	for i in 23:
		for j in 4:
			_piece(4.573+(j-1.5)*.251,5.578+i*.088,.168,.246,.081,.045,plug,0.,Color.WHITE.darkened(.054*posmod(j*23+17*i,5)))
	_edge(Vector2(112.465,-154.458),Vector2(102.975,-134.128),16.301,15.871,brick)
	for x in [1.337,6.678,8.656,10.634,12.612,14.59,16.568]:
		var high:bool=x>11.
		_window(x,13.881 if high else 12.041-x*.029,.88,1.187 if high else 1.311,2)
	_edge(Vector2(102.975,-134.128),Vector2(99.905,-125.928),14.981,14.941,brick)
	# The adjoining Wałowa 9 rear roof meets this wall at y=11.31..11.58.
	# Keep the lower window clear of the actual flashing.
	_window(1.143,12.512,.446,1.713,0)
	_window(3.473,13.139,.735,1.091,2)
	_window(7.397,13.142,.77,1.109,2)
	_window(5.314,11.813,1.413,1.36,0)
	_piece(4.378,11.493,.281,8.243,.112,.341,bronze,.0329)
	_edge(Vector2(99.905,-125.928),Vector2(108.675,-122.938),14.941,15.061,brick)
	_window(2.291,10.927,1.114,1.752,0,true)
	_window(6.722,10.881,1.114,1.761,0,true)

func build(city):
	d=city
	brick=ShaderMaterial.new()
	brick.shader=preload("res://v660/masonry.gdshader").duplicate()
	brick.shader.code=brick.shader.code.replace("if(curved){\n  float weather", "if(!curved){\n  float weather")
	brick.set_shader_parameter("powder",city.a.detail.fields.powder)
	brick.set_shader_parameter("curved",false)
	var shell:MeshInstance3D=city.get_parent().get_node("Rynek/Museum DD1B")
	var mute:=ShaderMaterial.new()
	mute.shader=Shader.new()
	mute.shader.code="shader_type spatial;render_mode shadows_disabled;void fragment(){discard;}"
	var roof=city.roof_material("a84d31")
	for j in shell.mesh.get_surface_count():
		var mat:Material=shell.mesh.surface_get_material(j)
		if not mat:continue
		if mat.resource_name in ["stone60","frame60","glass60"]:shell.set_surface_override_material(j,mute)
		if mat.resource_name=="tile60":shell.set_surface_override_material(j,roof)
	plaster=ShaderMaterial.new()
	plaster.shader=Shader.new()
	plaster.shader.code="""shader_type spatial;
uniform sampler2D powder:filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 uv=vec2(dot(wp.xz,vec2(.3608,-.9327)),wp.y);
 vec4 a=texture(powder,uv/2.95);
 vec4 b=texture(powder,uv/9.132);
 vec4 c=texture(powder,uv/.322);
 float stain=smoothstep(.22,.7,b.a*.5+a.b*.31+c.a*.204);
 float soot=smoothstep(12.96,15.838,wp.y+.37*b.a);
 float salt=1.-smoothstep(6.417,8.921,wp.y-.09*(uv.x-162.));
 vec3 base=mix(vec3(.487,.415,.351),vec3(.747,.665,.549),stain);
 ALBEDO=base*(.88+.19*c.a)*mix(1.,.51,soot)*mix(1.,.886,salt);
 ROUGHNESS=.907;
}"""
	plaster.set_shader_parameter("powder",city.a.detail.fields.powder)
	sandstone=d.material("dfcdb1",.81)
	fossil=d.material("a89276",.847)
	freestone=d.material("ded8c4",.869)
	slate=d.material("5f5143",.872)
	oak=d.material("674129",.655)
	walnut=d.material("3d2c28",.715)
	black=d.material("252529",.458,.453)
	brass=d.material("a98651",.336,.717)
	bronze=d.material("494137",.623,.454)
	lamp=d.material("c5985e",.397,.182)
	lamp.emission_enabled=true
	lamp.emission=Color("f6ae66")
	lamp.emission_energy_multiplier=.193
	d.street_glass.append([lamp,.93,Color("ffdaaa")])
	curtain=d.material("1d2024",.224,.525)
	glazed=d.material("454f57",.174,.58)
	_rooms()
	preload("res://v660/motion_canons.gd").new().build(self)
	preload("res://v660/motion_curia.gd").new().install(self)
	var body:=StaticBody3D.new()
	body.name="DD1B_Wall"
	var box:=CollisionShape3D.new()
	var hull:=ConcavePolygonShape3D.new()
	hull.backface_collision=true
	hull.set_faces(supports)
	box.shape=hull
	body.add_child(box)
	d.add_child(body)
	print("DIOCESAN_MUSEUM ",trims," sections, ",supports.size()/3," faces")
