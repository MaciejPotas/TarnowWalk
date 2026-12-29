extends RefCounted

# Lower courses and the thresholds on the real road grade. The Bristol
# canopies and arch openings are preserved from the surveyed K09 model.
var d
var f:Transform3D
var yaw:float
var frame
var brass
var granite
var ledge
var iron
var pane

func _orient(a:Vector2,b:Vector2):
	var c:=(a+b)*.5
	yaw=atan2(a.y-b.y,b.x-a.x)
	f=Transform3D(Basis(Vector3.UP,yaw),Vector3(c.x,0,c.y))

func box(x:float,y:float,z:float,w:float,h:float,depth:float,m,roll:=0.):
	d.box(f*Vector3(x,y,z),Vector3(w,h,depth),m,yaw,Color.WHITE,0.,roll)

func obstacle(x:float,y:float,z:float,w:float,h:float,depth:float):
	var body=d.barrier(f*Vector3(x,y,z),Vector3(w,h,depth))
	body.rotation.y=yaw

func stair(x:float,top:float,width:float,count:int,step:float):
	# A flight on cross-falling terrain can have its downhill corner
	# exposed. Carry the solid riser below both edges of each tread.
	for j in count:
		var outer:=.455+float(j)*.293
		var level:=top-step*float(j)
		var lower:=top-step*count-.435
		var high:=level-lower
		var z:=outer-.153
		box(x,level-high*.5-.028,z,width,high-.054,.309,granite)
		box(x,level-.032,z+.015,width+.044,.064,.334,ledge)
		box(x,level-.076,z+.155,width,.028,.024,iron)
		obstacle(x,level-high*.5,z+.007,width+.03,high,.322)

func _plaque(x:float,y:float,w:float,h:float,crest:bool):
	box(x,y,.147,w,h,.083,iron)
	if crest:
		for s in [-1.,1.]:
			box(x+float(s)*w*.493,y,.148,w*.133,h*.52,.085,iron)
			box(x,y+float(s)*h*.488,.149,w*.6,h*.123,.085,iron)
	for s in [-1.,1.]:
		box(x+float(s)*(w*.5-.031),y,.193,.018,h-.041,.013,brass)
		box(x,y+float(s)*(h*.5-.03),.192,w-.041,.015,.014,brass)
		for t in [-1.,1.]:
			box(x+float(s)*(w*.5-.07),y+float(t)*(h*.5-.07),.194,.024,.024,.026,brass)
	# Relief and horizontal lettering bands; no guessed inscription.
	for j in 6:
		var width:float=w*[.39,.58,.67,.61,.65,.38][j]
		box(x,y+h*(.243-float(j)*.097),.19,width,.009,.012,brass)

func _evergreen(x:float,y:float):
	var planter=MeshInstance3D.new()
	var pot=CylinderMesh.new()
	pot.height=.614
	pot.top_radius=.206
	pot.bottom_radius=.151
	pot.radial_segments=24
	pot.material=iron
	planter.mesh=pot
	planter.position=f*Vector3(x,y+.282,.533)
	d.add_child(planter)
	var foliage=d.material("234834",.93)
	var boughs=SphereMesh.new()
	boughs.material=foliage
	boughs.radial_segments=9
	boughs.rings=5
	var rng:=RandomNumberGenerator.new()
	rng.seed=absi(roundi(x*71.))
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.mesh=boughs
	mm.instance_count=91
	for j in mm.instance_count:
		var a:=float(j)*2.39996
		var t:float=float(j)/mm.instance_count
		var r:float=.165*(1.-t)+.026
		var p:=f*Vector3(x+r*cos(a),y+.571+1.178*t,.533+r*sin(a))
		var b:=Basis.from_euler(Vector3(.15,a,.27)).scaled_local(Vector3(.153-.085*t,.388,.137-.057*t))
		mm.set_instance_transform(j,Transform3D(b,p))
		var tint:=rng.randf_range(.66,1.)
		mm.set_instance_color(j,Color(tint,tint,tint))
	var plant=MultiMeshInstance3D.new()
	plant.multimesh=mm
	d.add_child(plant)
	obstacle(x,y+.839,.533,.48,1.78,.47)

func hotel():
	_orient(Vector2(-131.825,59.982),Vector2(-117.575,52.092))
	frame=d.material("72452f",.447)
	for x in [-2.28,1.791]:
		stair(x,-2.899,2.528,3,.126 if x<0. else .097)
		# Traditional glazed double doors aligned with the two
		# middle arches and original brass and glass throat.
		for s in [-1.,1.]:
			var mid:=float(x)+float(s)*.58
			box(mid,-2.47,-.048,1.146,.798,.093,frame)
			box(mid,-2.476,.016,.927,.591,.049,brass)
			box(mid,-2.476,.041,.877,.535,.035,frame)
			for k in [-1.,0.,1.]:
				box(mid+.518*float(k),-1.275,-.016,.083,3.167,.116,frame)
			for h in [-2.088,-1.301,-.508,.316]:
				box(mid,h,-.007,1.173,.094,.102,frame)
			box(mid-float(s)*.363,-1.746,.068,.071,.44,.121,brass)
		box(x,.444,-.02,2.414,.182,.123,frame)
	_plaque(-4.27,-.749,.79,.51,true)
	_plaque(-.201,-.706,.855,.521,true)
	_plaque(3.783,-.747,.605,.431,false)
	_evergreen(-4.324,-3.334)
	_evergreen(-.419,-3.231)
	var lit=d.material("fdefc9",.31,.24)
	lit.emission_enabled=true
	lit.emission=Color("fce8bc")
	lit.emission_energy_multiplier=.72
	for j in 4:
		var x:=5.447+float(j)*.364
		var mesh=ImmediateMesh.new()
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,lit)
		for i in 10:
			mesh.surface_add_vertex(Vector3(0.,0.,.027))
			for corner in [i,i+1]:
				var angle:=TAU*float(corner)/10.
				var rad:=.154 if int(corner)%2==0 else .069
				mesh.surface_add_vertex(Vector3(rad*sin(angle),rad*cos(angle),0.))
		mesh.surface_end()
		var star=MeshInstance3D.new()
		star.mesh=mesh
		star.transform=f*Transform3D(Basis.IDENTITY,Vector3(x,2.712,.171))
		d.add_child(star)

func _front(code:String,a:Vector2,b:Vector2):
	_orient(a,b)
	var width:=a.distance_to(b)
	var n:=3 if code=="DC44" else 4
	var tone=d.material("947658" if n==3 else "7e7567",.794)
	frame=d.material("563527" if n==3 else "254347",.51)
	var head:=1.561 if n==3 else 1.824
	for j in n:
		var x:=width*((float(j)+.5)/n-.5)
		var w:=width/n-.014
		var base:float=[-.366,-.06,.023][j] if n==3 else [.058,.094,.142,.197][j]
		var sill:float=[.074,.243,.291][j] if n==3 else [.311,.367,.409,.462][j]
		if j==0:
			# One raised threshold on the downhill side, with the
			# transom below the existing horizontal string course.
			box(x,base+.051,.123,w-.16,.273,.275,granite)
			box(x,base+.154,.224,w-.16,.045,.089,ledge)
			var h:=head-base+.148
			var y:=base+h*.5+.129
			box(x,y,.231,w*.749,h,.027,frame)
			for signum in [-1.,1.]:
				var c:=x+float(signum)*w*.183
				box(c,y+.219,.252,w*.319,h-.586,.023,pane)
				box(c,base+.408,.252,w*.312,.247,.027,tone)
				box(c,base+.408,.271,w*.288,.211,.024,frame)
				box(c,y+.482,.27,w*.326,.052,.025,frame)
				box(c-float(signum)*w*.114,base+1.056,.292,.036,.311,.054,brass)
			box(x,y+h*.5,.204,w*.79,.107,.169,ledge)
		else:
			var bottom:=base-.227
			box(x,(sill+bottom)*.5,.095,w,sill-bottom,.274,tone)
			box(x,sill-.067,.223,w,.041,.039,granite)
			box(x,sill+.017,.127,w+.003,.061,.274,ledge)
			box(x,sill+.088,.208,w*.733,.085,.061,frame)
		obstacle(x,(base+head)*.5,.109,w,head-base+.4,.235)

func build(district):
	d=district
	brass=d.material("a4844b",.336,.538)
	granite=d.material("786c5e",.83)
	ledge=d.material("bcab97",.763)
	iron=d.material("392f27",.517,.45)
	pane=d.material("233341",.292,.176)
	_front("DC44",Vector2(128.175,77.002),Vector2(123.805,68.892))
	_front("DD52",Vector2(123.805,68.892),Vector2(118.425,59.122))
	hotel()
	for row in JSON.parse_string(FileAccess.get_file_as_string("res://v660/facets.json")):
		if row[0] not in ["D6B0","DC4C"]:continue
		var a:=Vector2(row[1],row[2])
		var b:=Vector2(row[3],row[4])
		var extent:=a.distance_to(b)
		if extent<=4.68:continue
		if row[0]=="D6B0" and absf(a.x+147.255)>.003:continue
		if row[0]=="DC4C" and absf(a.x+139.275)>.003:continue
		if absf(d.height((a.x+b.x)*.5,(a.y+b.y)*.5)-float(row[7]))>3.:continue
		_orient(b,a)
		var mid:=(a+b)*.5
		var p:=a.lerp(b,.5/roundf(extent/3.39))
		var x:float=(f.affine_inverse()*Vector3(p.x,0,p.y)).x
		var top:float=d.height(mid.x,mid.y)-.039
		var count:=5 if row[0]=="DC4C" else 4
		var rise:=.159 if row[0]=="DC4C" else .158
		stair(x,top,1.969,count,rise)
