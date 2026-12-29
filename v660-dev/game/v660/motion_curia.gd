extends "res://v660/motion_canons.gd"

# A891 and A880 split one GML envelope at Katedralna. Rebuild the
# surveyed volume, including the inner courtyard. D718 meets it on a
# shared ridge, so both sides use a single vertical reference.
var limestone
var stucco
var charcoal
var wooden
var amber_oak
var chalk
var red_tile
var green
var white
var red

func _remove_split_shell():
	# Match the two triangles of each old wall by both horizontal
	# endpoints and both heights. Nearby buildings share these points.
	var legacy:=[
		[121.669,-115.418,119.763,-109.996,4.953,10.653],
		[119.763,-109.996,143.536,-105.133,4.953,10.653],
		[119.763,-109.996,120.498,-103.932,5.045,11.306],
		[120.498,-103.932,123.104,-82.458,4.644,11.017],
		[120.498,-103.932,132.525,-104.418,5.045,11.306],
		[123.104,-82.458,145.37,-93.838,4.644,11.017],
		[126.309,-103.975,120.498,-103.932,5.045,11.017],
		[127.506,-98.301,126.309,-103.975,5.275,11.017],
		[132.525,-104.418,133.347,-100.469,5.606,11.306],
		[133.347,-100.469,127.506,-98.301,5.275,11.017],
		[133.347,-100.469,145.37,-93.838,5.606,11.306],
		[143.536,-105.133,119.763,-109.996,5.158,11.306],
		[145.37,-93.838,133.347,-100.469,5.317,11.017],
		[145.37,-93.838,143.536,-105.133,5.606,11.306],
	]
	var hit:CollisionShape3D=d.get_parent().get_node("approaches/Approach walls/CollisionShape3D")
	var triangles:PackedVector3Array=hit.shape.get_faces()
	var kept:=PackedVector3Array()
	var counts:=PackedInt32Array()
	counts.resize(legacy.size())
	for j in range(0,triangles.size(),3):
		var matched:=false
		var point:Vector3=hit.global_transform*triangles[j]
		if point.x>119.7 and point.x<145.4 and point.z< -82.4 and point.z> -115.45:
			for i in legacy.size():
				var wall:Array=legacy[i]
				var pair:=0
				for k in 3:
					var v:Vector3=hit.global_transform*triangles[j+k]
					var xy:=Vector2(v.x,v.z)
					if absf(v.y-wall[4])<.009:pair|=4
					elif absf(v.y-wall[5])<.009:pair|=8
					else:break
					if xy.distance_to(Vector2(wall[0],wall[1]))<.009:pair|=1
					elif xy.distance_to(Vector2(wall[2],wall[3]))<.009:pair|=2
					else:break
					if k==2 and pair==15:
						counts[i]+=1
						matched=true
				if matched:break
		if not matched:kept.append_array(triangles.slice(j,j+3))
	for n in counts:
		if n!=2:
			push_error("A880 or A891 profile changed "+str(counts))
			return
	var corrected:ConcavePolygonShape3D=hit.shape.duplicate()
	corrected.set_faces(kept)
	hit.shape=corrected
	print("PARISH_WALL_SWAP ",counts)

func _shell():
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://v660/curia.json"))
	var books=d.get_parent().get_node("approaches/A486 Plac Katedralny 6")
	var copper=red_tile
	for j in books.mesh.get_surface_count():
		var mat:Material=books.mesh.surface_get_material(j)
		if mat and mat.resource_name=="red roof":copper=books.get_active_material(j)
	for id in ["D717","D718"]:
		var parcels:Array=data[id]
		var base=plaster if id=="D717" else ochre
		for i in parcels.size():
			var entry=parcels[i]
			var ring:Array=entry[1]
			if entry[0]=="Ground":
				for j in ring.size():
					var a=ring[j]
					var b=ring[(j+1)%ring.size()]
					_polygon([[a[0],.85,a[2]],a,b,[b[0],.85,b[2]]],stone,false,id=="D717")
			elif entry[0]=="Wall":
				_polygon(ring,base,false,(id=="D717" and i<13) or (id=="D718" and i==8))
			else:
				_polygon(ring,copper if id=="D718" else red_tile,true)
	# Flashing from the two sloped eaves to the continuous cornice.
	# Its back edge follows the GML break at the fifth roof vertex.
	var edge:=[[143.085,16.13,-119.028],[134.605,16.46,-120.128],[110.645,16.35,-124.788]]
	var face:=[[143.0998,16.438,-119.5908],[134.745,16.438,-120.975],[110.6744,16.438,-124.9656]]
	for i in 2:
		_polygon([edge[i],edge[i+1],face[i]],copper,true)
		_polygon([face[i],face[i+1],edge[i+1]],copper,true)
	_polygon([[143.085,3.26,-119.028],edge[0],face[0],[143.0998,3.26,-119.5908]],ochre)
	_polygon([[110.645,3.26,-124.788],edge[2],face[2],[110.6744,3.26,-124.9656]],ochre)
	for name in ["A891 Plac Katedralny 7","A880 Katedralna 1","A486 Plac Katedralny 6"]:
		d.get_parent().get_node("approaches/"+name).hide()
		for item in d.get_parent().get_node("CityLife").find_children(name,"MeshInstance3D",true,false):item.hide()
	var shell:=MeshInstance3D.new()
	shell.name="ParishGML"
	var mesh:=ArrayMesh.new()
	for mat in skins:
		var st:SurfaceTool=skins[mat]
		st.set_material(mat)
		st.commit(mesh)
	shell.mesh=mesh
	d.add_child(shell)
	var body=StaticBody3D.new()
	body.name="ParishGMLWalls"
	var trap=CollisionShape3D.new()
	var shape=ConcavePolygonShape3D.new()
	shape.backface_collision=true
	shape.set_faces(faces)
	trap.shape=shape
	body.add_child(trap)
	d.add_child(body)
	print("PARISH_GML ",mesh.get_surface_count()," surfaces, ",faces.size()/3," wall faces")

func _label(text:String,x:float,y:float,z:float,em:float,tone:Color):
	var label:=Label3D.new()
	label.text=text
	label.pixel_size=em/69.
	label.font_size=91
	label.outline_size=0
	label.modulate=tone
	label.position=c._p(x,y,z)
	label.rotation.y=c.angle
	label.visibility_range_end=32.
	d.add_child(label)

func _trim(length:float,top:float,mid:float,start:float,end:float):
	for item in [[mid-.115,.069,.151],[mid,.174,.179],[mid+.12,.074,.248],[top-.372,.063,.149],[top-.25,.214,.214],[top-.093,.133,.322],[top+.031,.069,.421]]:
		_course(length*.5,item[0],.035,length+.167,item[1],item[2],chalk)
	_course(length*.5,top+.103,.196,length+.148,.099,.219,lead)
	var rise:=atan2(end-start,length)
	var base:=(end+start)*.5
	_course(length*.5,base-.815,.047,length+.061,1.633,.107,limestone,rise)
	_course(length*.5,base+.048,.074,length+.126,.092,.183,stone,rise)

func _light(x:float,sill:float,w:float,h:float,grille:bool=false):
	var y:=sill+h*.5
	_course(x,y,.035,w+.218,h+.23,.116,stucco)
	_course(x,y,.073,w+.094,h+.107,.084,sable)
	_course(x,y,.126,w,h,.098,wooden)
	_course(x,y,.185,w-.096,h-.118,.039,pane)
	_course(x,y,.219,.078,h,.068,wooden)
	_course(x,y+h*.173,.225,w,.061,.045,wooden)
	for k in [-1,1]:
		_course(x+(w-.051)*.5*k,y,.209,.055,h,.043,wooden)
		_course(x,y+(h-.053)*.5*k,.214,w,.059,.058,wooden)
	_course(x,sill-.067,.179,w+.227,.112,.313,stone)
	_course(x,sill-.005,.211,w+.259,.041,.338,lead)
	if grille:
		for i in 7:_course(x+(i-3)*w*.142,y,.268,.019,h,.022,carbon)
		for i in 4:_course(x,sill+h*(.12+i*.25),.264,w+.054,.019,.022,carbon)

func _door(x:float,y:float):
	_course(x,y+1.328,.094,1.495,2.77,.215,stucco)
	_course(x,y+1.325,.168,1.292,2.70,.138,sable)
	_course(x,y+1.317,.248,1.147,2.67,.106,amber_oak)
	for k in [-1,1]:
		_course(x+.469*k,y+1.121,.311,.095,2.228,.069,wooden)
		_course(x+.233*k,y+1.543,.305,.382,1.302,.039,frontglass)
		_course(x+.232*k,y+.461,.314,.344,.726,.038,wooden)
		_course(x+.23*k,y+.46,.335,.264,.636,.038,amber_oak)
		_course(x+.471*k,y+2.443,.343,.066,.288,.061,wooden)
		_course(x+.226*k,y+1.838,.339,.438,.03,.044,wooden)
	_course(x,y+1.351,.371,.056,2.616,.046,wooden)
	_course(x,y+2.448,.314,.867,.284,.034,pane)
	_course(x,y+2.229,.357,1.121,.099,.074,wooden)
	_course(x+.109,y+1.133,.396,.063,.418,.051,bronze)
	c._solid(x,y-.092,.191,1.478,.215,.481,stone)

func _dormer(x:float):
	var sill:=16.006
	for s in [-1,1]:
		_course(x+.802*s,sill+.566,-1.827,.106,1.315,1.82,lead)
		_course(x+.394*s,sill+1.292,-1.97,.985,.096,2.433,red_tile,-.418*s)
	_course(x,sill+.466,-1.045,1.639,1.772,.225,lead)
	_course(x,sill+.554,-.906,1.075,1.06,.104,wooden)
	_course(x,sill+.537,-.822,.921,.953,.044,pane)
	_course(x,sill+.534,-.777,.068,.973,.064,wooden)
	for s in [-1,1]:_course(x,sill+.512+.462*s,-.801,1.041,.071,.061,wooden)
	_course(x,sill-.082,-.744,1.378,.23,.327,red_tile)
	for j in 17:
		var xx:float=x+(j-8)*.077
		var h:=.096+posmod(j*23,11)*.009
		_course(xx,sill+.046,-.676,.092,h,.136,green,sin(float(j))*.396)
		_course(xx,sill+h,-.613,.061,.073,.064,red if j%3!=1 else white,.43)

func _front():
	_start(145.305,-94.358,143.865,-105.078)
	_trim(width,14.971,10.329,7.429,7.587)
	for x in [.235,.732]:_light(width*x,11.284,1.036,2.139)
	_light(width*.729,7.667,.953,1.814)
	# The parish ground-floor window has a crossed grille.
	var centre:=width*.729
	for k in [-1,1]:
		for j in range(-5,6):
			var offset:float=.245*j
			var lo:=maxf(-.903,offset-.472)
			var hi:=minf(.903,offset+.472)
			if hi>lo:
				var v:float=(hi+lo)*.5
				_course(centre+(v-offset)*k,8.574+v,.289,.022,(hi-lo)*sqrt(2.),.024,carbon,-k*PI*.25)
		_course(centre+k*.47,8.574,.291,.031,1.839,.036,carbon)
	_door(width*.366,6.873)
	# F249 shows the two insignia and three short rows of small print.
	# Lettering below the resolution of the reference is not transcribed.
	var panel:=width*.366
	_course(panel,9.877,.206,1.353,.562,.118,stone)
	_course(panel,9.877,.256,1.326,.544,.048,chalk)
	_loop(panel-.422,10.006,.297,.073,.073,.014,bronze)
	_course(panel-.422,10.006,.298,.05,.058,.018,bronze,PI*.25)
	_course(panel+.406,10.011,.299,.086,.084,.016,d.material("315c86",.648),.29)
	_course(panel+.469,9.973,.301,.074,.061,.016,d.material("9f4935",.65),.29)
	for i in 3:
		for j in range(6-i):
			var ax:=float(j)-(5.-i)*.5
			_course(panel+ax*.164,9.907-i*.081,.294,.136-(i+j)%3*.013,.023,.013,stone)
	for k in [-1,1]:
		for s in [-1,1]:_course(panel+.625*s,9.877+.234*k,.293,.029,.029,.019,bronze,PI*.25)
	_course(width*.366-.115,7.95,.431,.039,.241,.052,bronze)
	_course(width*.366+.106,7.954,.439,.163,.046,.09,bronze)
	for x in [.363,.73]:_dormer(width*x)
	_downpipe(width-.091,6.821,15.108)
	_lantern(5.642,9.487,false)
	var notice:=1.622
	_course(notice,8.489,.098,1.464,1.151,.165,wooden)
	_course(notice,8.487,.192,1.354,1.027,.049,carbon)
	for j in 3:
		var x:float=notice+(j-1)*.442
		_course(x,8.501,.228,.385,.868,.033,chalk)
		for k in 6:_course(x,8.803-.105*k,.259,.258+(k%2)*.037,.018,.018,stone)
	_course(notice,9.092,.162,1.649,.16,.425,lead)
	_course(notice,9.178,.122,1.697,.057,.477,wooden)
	for side in [-1,1]:
		_course(notice+side*.713,7.971,.137,.117,2.401,.141,wooden)
		_course(notice+side*.713,6.896,.154,.165,.218,.193,lead)
	_course(4.947,9.012,.115,.294,.31,.069,carbon)
	_label("1",4.947,9.012,.166,.177,Color("eedaa4"))

func _arch(x:float,sill:float):
	var top:=9.286
	var height:=top-sill
	var centre:=(sill+top)*.5
	_course(x,centre,.093,2.557,height,.193,limestone)
	_course(x,centre,.179,2.283,height,.153,charcoal)
	for i in 23:
		var u:float=(float(i)-11.)/11.38
		var lift:=.542*(1.-u*u)
		var xx:float=x+1.079*u
		_course(xx,centre+lift*.5,.221,.091,height+lift,.092,wooden)
		_course(x+1.237*u,top+lift+.083,.136,.123,.193,.267,limestone,-.677*u)
	for i in [-1,1]:
		for j in 4:
			_course(x+i*.531,sill+.418+.75*j,.298,.99,.645,.084,amber_oak)
			_course(x+i*.531,sill+.418+.75*j,.346,.828,.482,.065,wooden)
		_course(x+i*.111,sill+1.26,.352,.062,.374,.076,bronze)
	# Stone reveal and shorter returns down the western slope.
	c._solid(x,sill-.407,.179,2.528,.833,.421,limestone)
	c._solid(x-.337,sill-.46,.495,1.852,.65,.263,stone)
	c._solid(x-.946,sill-.512,.761,.651,.408,.271,limestone)
	_course(x,9.922,.183,.263,.421,.295,chalk)
	_course(x,9.986,.327,.137,.107,.041,stone,PI*.25)

func _street():
	_start(123.105,-82.458,144.935,-93.698)
	_trim(width,14.961,10.316,5.057,7.413)
	# Continue the lower plinth up to the grade below every opening.
	for j in 17:
		var x:=width*(float(j)+.5)/17.
		var top:=lerpf(5.057,7.413,x/width)
		_course(x,top-.696,.14,width/17.-.007,1.355,.079,limestone,.095)
	for i in 8:
		var x:float=width*[.14,.26,.36,.49,.61,.70,.81,.91][i]
		_light(x,11.219,1.089,2.194)
		if i==3:
			_arch(x,6.175)
			continue
		var start:float=6.632+.153*i if i<3 else 7.446
		_light(x,start,.996,9.361-start,i<3)
		if i in [1,2]:
			var y:=5.392 if i==1 else 5.838
			_course(x,y,.155,.874,.397,.136,limestone)
			_course(x,y,.247,.722,.296,.074,charcoal)
			for k in 7:_course(x+.088*(k-3),y,.299,.02,.292,.041,lead)
	_lantern(width-.874,9.694,false)
	_downpipe(1.122,4.114,15.117)
	_downpipe(14.029,6.107,15.117)
	# Chamfer between the two recorded planes.
	_start(144.935,-93.698,145.305,-94.358)
	_trim(width,14.957,10.324,7.4,7.429)
	_downpipe(width*.558,6.685,15.134)

func _court_lights():
	for pair in [[135.155,-101.178,125.375,-96.278],[123.655,-103.728,133.655,-104.288]]:
		_start(pair[0],pair[1],pair[2],pair[3])
		for i in 4:
			var x:=width*(.116+.247*i)
			_light(x,11.066,.915,1.896)
			if i==2:_door(x,6.59)
			else:_light(x,7.91,.833,1.598)

func install(academy):
	c=academy
	d=c.d
	carbon=c.black
	bronze=c.bronze
	light=c.lamp
	plaster=d.material("e8ddd1",.913)
	ochre=d.material("eed697",.868)
	limestone=d.material("b8a896",.81)
	stucco=d.material("e8ddd1",.844)
	wooden=d.material("6f4128",.533)
	amber_oak=d.material("b97336",.507)
	stone=d.material("97897d",.849)
	lead=d.material("4e4141",.511,.472)
	sable=d.material("2e231e",.836)
	chalk=d.material("efeadd",.825)
	charcoal=d.material("292527",.564)
	pane=d.material("344752",.18,.34)
	frontglass=d.material("43525d",.229,.412)
	green=d.material("4b6939",.775)
	white=d.material("f2e8de",.711)
	red=d.material("ba352d",.72)
	red_tile=d.roof_material("904839")
	_shell()
	_remove_split_shell()
	_front()
	_street()
	_court_lights()
