extends RefCounted

# A physical survey of the original City meshes found exposed masonry
# below these sixteen building shells. Never fill an unverified courtyard,
# arcade or tunnel. The original upper elevations stay in place.
const PROFILE=["D949","DA14","DA16","DA17","DA71","DB89","DC42","DC43",
	"DC45","DC4A","DC4C","DC4D","DDC2","DDD5","E162","D6B0"]
var d
var ashlar:ShaderMaterial
var limestone
var shade
var metal
var pane
var local:Transform3D
var foot:float

func _height(p:Vector2) -> float:
	var x:int=clampi(floori(p.x)-d.X,0,d.W-2)
	var z:int=clampi(floori(p.y)-d.Z,0,d.H-2)
	var a:float=clampf(p.x-d.X-x,0.,1.)
	var b:float=clampf(p.y-d.Z-z,0.,1.)
	var j:int=3*(z*d.W+x)
	var nw:float=d.data[j]
	var ne:float=d.data[j+3]
	var sw:float=d.data[j+3*d.W]
	var se:float=d.data[j+3*d.W+3]
	return nw+(se-ne)*b+(ne-nw)*a if a>b else nw+(se-sw)*a+(sw-nw)*b

func _piece(x:float,y:float,z:float,w:float,h:float,depth:float,m):
	d.box(local*Vector3(x,y,z),Vector3(w,h,depth),m,foot)

func _vent(x:float,top:float,h:float,w:float):
	var mid:=top-h*.5
	# Recess, bevel, transom and forged vertical guards, with a projecting
	# drip edge. Positions follow the surveyed wall instead of level ground.
	_piece(x,mid,.071,w+.101,h+.108,.035,shade)
	_piece(x,mid,.092,w-.037,h-.065,.019,pane)
	for side in [-1.,1.]:
		_piece(x+float(side)*w*.5,mid,.092,.057,h+.028,.08,limestone)
	_piece(x,top+.033,.11,w+.168,.107,.116,limestone)
	_piece(x,top-h-.031,.139,w+.143,.076,.157,limestone)
	_piece(x,top-h-.081,.128,w+.091,.029,.098,shade)
	_piece(x,mid,.111,.044,h,.027,metal)
	if h>.8:_piece(x,mid+.12,.114,w,.038,.033,metal)
	for i in 6:_piece(x+(float(i)-2.5)*w/6.,mid,.142,.017,h-.007,.021,metal)
	for i in [-1.,1.]:_piece(x,mid+float(i)*(h*.5-.108),.16,w,.031,.023,metal)

func _entry(x:float,ground:float,top:float,dark,bronze):
	# A paired joinery entrance replaces an existing shop bay. Keep the
	# head at the measured shop height and the foot at the sloping street.
	local.origin+=local.basis.z*.121
	var h:=top-ground
	var y:=ground+h*.5
	var cross:=ground+clampf(h*.738,2.14,2.81)
	_piece(x,y,.23,2.39,h+.18,.042,dark)
	_piece(x,y+.045,.255,2.07,h-.15,.032,pane)
	for s in [-1.,1.]:
		var signum:=float(s)
		var post:=x+signum*1.155
		_piece(post,y,.207,.185,h+.12,.211,limestone)
		_piece(post,ground+.23,.209,.242,.53,.259,shade)
		_piece(post,top-.153,.233,.226,.083,.237,limestone)
		_piece(post,top-.102,.233,.195,.031,.199,shade)
		var leaf:=x+signum*.524
		var knee:=ground+.69
		_piece(leaf,ground+.39,.294,.962,.718,.044,dark)
		_piece(leaf,ground+.372,.323,.756,.41,.026,bronze)
		_piece(leaf,ground+.372,.342,.706,.366,.022,dark)
		_piece(leaf,ground+.128,.319,.933,.143,.044,bronze)
		for p in [knee,cross-.42,top-.14]:
			_piece(leaf,p,.295,1.033,.061,.079,dark)
		for p in [-.423,.423]:
			_piece(leaf+float(p),ground+.48*(cross-ground),.295,.06,cross-ground-.011,.078,dark)
		var handle:=x+signum*.154
		for p in [ground+.865,ground+1.285]:
			_piece(handle,p,.351,.068,.071,.133,bronze)
		_piece(handle,ground+1.075,.412,.038,.466,.044,bronze)
	for side in [-1.,0.,1.]:
		_piece(x+float(side)*1.03,y,.305,.09,h,.092,dark)
	_piece(x,cross,.287,2.114,.119,.122,dark)
	_piece(x,top+.036,.167,2.603,.158,.369,limestone)
	_piece(x,top-.051,.174,2.478,.04,.325,shade)
	_piece(x,ground-.058,.177,2.375,.279,.41,limestone)
	_piece(x,ground+.08,.239,2.158,.032,.327,shade)
	var strike=d.barrier(local*Vector3(x,y-.07,.181),Vector3(2.42,h+.38,.342))
	strike.rotation.y=foot
	local.origin-=local.basis.z*.121

func _doors(code:String,ring:PackedVector2Array):
	if code!="D949" and code!="DDD5":return
	var i:=9 if code=="D949" else 4
	var a:=ring[i]
	var b:=ring[i-1]
	var axis:=(b-a).normalized()
	var normal:=Vector2(-axis.y,axis.x)
	var centre:=(a+b)*.5
	foot=atan2(-axis.y,axis.x)
	local=Transform3D(Basis(Vector3.UP,foot),Vector3(centre.x,0.,centre.y))
	var dark=d.material("583430" if code=="D949" else "194342",.41)
	var bronze=d.material("be9456",.33,.68)
	if code=="D949":
		_entry(-14.941,1.235,5.439,dark,bronze)
		_entry(0.,1.309,5.439,dark,bronze)
		_entry(14.941,.74,5.439,dark,bronze)
	else:
		_entry(0.,-3.731,-.374,dark,bronze)
	# Patinated copper rainwater pipes on the piers, with fastening collars.
	for x in [-7.47,7.47] if code=="D949" else [-8.0,8.0]:
		var g:=_height(centre+float(x)*axis+normal*.31)
		var top:=12.076 if code=="D949" else 11.942
		_piece(x,(g+top-.28)*.5,.36,.086,top-g+.28,.091,dark)
		_piece(x,top-.038,.274,.251,.254,.297,dark)
		_piece(x,top+.018,.283,.304,.046,.342,bronze)
		for j in 7:
			var y:=g+.218+(top-g-.576)*float(j)/6.
			_piece(x,y,.364,.121,.045,.147,bronze)
			_piece(x,y,.147,.043,.063,.331,metal)

func _seams(shell:MeshInstance3D,ring:PackedVector2Array) -> PackedFloat32Array:
	# Original City walls have individual sloping undersides. The lowest
	# bounding-box corner is up to 1.04 m below the opposite end of the wall.
	var first:=PackedFloat32Array()
	first.resize(ring.size())
	first.fill(INF)
	for j in shell.mesh.get_surface_count():
		var material=shell.get_active_material(j)
		if not material or not material.resource_name.begins_with("render "):continue
		for v in shell.mesh.surface_get_arrays(j)[Mesh.ARRAY_VERTEX]:
			var p:Vector3=shell.global_transform*v
			for i in ring.size():
				if ring[i].distance_squared_to(Vector2(p.x,p.z))<.0036:first[i]=minf(first[i],p.y)
	return first

func _profile(code:String,ring:PackedVector2Array,sill:float,i:int):
	var a:=ring[i-1]
	var b:=ring[i]
	var length:=a.distance_to(b)
	if length<.08:return
	var axis:=(b-a).normalized()
	var normal:=Vector2(-axis.y,axis.x)
	var centre:=(a+b)*.5
	if Geometry2D.is_point_in_polygon(centre+normal*.035,ring):
		axis=-axis
		normal=-normal
	var low:=INF
	var n:=ceili(length/.38)
	for j in n+1:
		var p:=a.lerp(b,float(j)/float(n))
		low=minf(low,minf(_height(p),_height(p+normal*.42)))
	if low>sill+.23:return
	foot=atan2(-axis.y,axis.x)
	local=Transform3D(Basis(Vector3.UP,foot),Vector3(centre.x,sill,centre.y))
	# Protect the corners against cracks, but never extend to the pavement
	# centreline. The nearest path is more than 64 cm from the old facade.
	var bottom:=minf(-.44,low-sill-.43)
	var height:=.075-bottom
	var middle:=bottom+height*.5
	_piece(0.,middle,-.06,length+.048,height,.24,ashlar)
	# Meet the solid mass behind the original visual shell, which can start above its plinth.
	var hull=d.barrier(local*Vector3(0.,middle+.625,-.045),Vector3(length+.045,height+1.25,.24))
	hull.name="Foundation_"+code+"_"+str(i)
	hull.rotation.y=foot
	if low>sill-.035:return
	_piece(0.,.042,.059,length+.082,.092,.164,limestone)
	_piece(0.,-.017,.067,length+.064,.03,.123,shade)
	if code=="E162" and i in [6,7,8,9,10,11,22]:return
	if length<1.6 or code=="DA17" and i!=10 or code=="DC4C" and i==12:return
	if code=="D949" and i==9 or code=="DDD5" and i==4:return
	var count:=maxi(1,roundi(length/2.95))
	for j in count:
		var x:=(float(j)+.5)*length/count-length*.5
		var point:=centre+axis*x+normal*.18
		var width:=minf(.796,length/count-.77)
		var limit:=maxf(_height(point-axis*width*.61),_height(point+axis*width*.61))-sill
		if limit> -1.14 or width<.65:continue
		var level:=-.27
		var h:=minf(1.31,-limit+level-.35)
		if h>.33:_vent(x,level,h,width)
		if limit< -3.1:
			var second:=minf(1.32,-limit-2.67)
			_vent(x,-2.31,second,width)

func build(district):
	d=district
	ashlar=ShaderMaterial.new()
	ashlar.shader=preload("res://v660/motion_ashlar.gdshader")
	ashlar.set_shader_parameter("powder",d.a.detail.fields.powder)
	preload("res://v660/motion_backing.gd").build(d,ashlar)
	limestone=d.material("b9a993",.81)
	shade=d.material("544c43",.94)
	metal=d.material("303235",.6,.38)
	pane=d.material("243036",.294,.245)
	var count:=0
	var world=d.get_parent()
	for row in JSON.parse_string(FileAccess.get_file_as_string("res://v660/parcels.json")):
		if not PROFILE.has(row[0]):continue
		var shell=world.get_node_or_null(NodePath(str(row[2])))
		if not shell is MeshInstance3D or not shell.is_visible_in_tree():continue
		var bounds:AABB=shell.global_transform*shell.get_aabb()
		var ring:=PackedVector2Array()
		for coord in row[1]:ring.append(Vector2(coord[0],coord[1]))
		var levels:=_seams(shell,ring)
		for i in ring.size():
			if row[0]=="D6B0" and not i in [39,0,1,2,3]:continue
			var sill:=maxf(levels[i],levels[i-1])
			if not is_finite(sill):
				push_warning("Missing lower outline on "+str(row[0])+" edge "+str(i))
				sill=bounds.position.y+1.09
			_profile(str(row[0]),ring,sill,i)
		_doors(str(row[0]),ring)
		if row[0]=="E162":preload("res://v660/motion_school.gd").entries(self,ring)
		if row[0]=="DC4C":preload("res://v660/motion_castle.gd").new().build(d,shell,ring)
		count+=1
	preload("res://v660/motion_stoops.gd").new().build(d)
	preload("res://v660/motion_lyceum.gd").new().restore(d,ashlar,self)
	print("CITY_FOOTINGS ",count)
