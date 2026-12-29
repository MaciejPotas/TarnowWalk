extends RefCounted

# Measured OSM step centre lines and GUGiK side walls. Flight division on
# Bernardyńska is estimated from the visible nosings, F258–260. The northern
# division is inferred from the surveyed gradient (OSM handrail=no).
var d
var origin:Vector2
var axis:Vector2
var right:Vector2
var yaw:float
var quarry:Shader
var stone
var plaster
var dark
var bronze
var sandstone
var cap
var steel
var trim
var index:=0
var rng:=RandomNumberGenerator.new()

func _rock(tint:String):
	# A world-aligned triplanar grain avoids seams and smearing on the
	# curved muzzle, scroll ends, fluted blocks and broad horizontal slabs.
	if quarry==null:
		quarry=Shader.new()
		quarry.code="""shader_type spatial;
render_mode cull_disabled;
uniform sampler2D powder:filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint:source_color;
varying vec3 wp;
varying vec3 wn;
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
vec4 mineral(vec3 p,vec3 w){
 return texture(powder,p.yz)*w.x+texture(powder,p.xz)*w.y+texture(powder,p.xy)*w.z;
}
void fragment(){
 vec3 w=pow(abs(normalize(wn)),vec3(3.));
 w/=max(.001,w.x+w.y+w.z);
 vec4 a=mineral(wp*.653,w);
 vec4 b=mineral(wp*3.411,w);
 vec4 c=mineral(wp*8.789,w);
 float grain=.41+.55*a.a+.44*b.b+.2*c.a;
 ALBEDO=tint*grain*COLOR.rgb;
 ROUGHNESS=.74+.25*b.a;
 vec2 slope=.26*(b.xy-.5)+.19*(c.xy-.5);
 NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(slope.x,slope.y,slope.x-.3*slope.y));
}"""
	var surf:=ShaderMaterial.new()
	surf.shader=quarry
	surf.set_shader_parameter("powder",d.a.detail.fields.powder)
	surf.set_shader_parameter("tint",Color(tint))
	return surf

func _at(x:float,y:float,s:float)->Vector3:
	var t:=origin+axis*s+right*x
	return Vector3(t.x,y,t.y)

func _block(x:float,y:float,s:float,w:float,h:float,l:float,m,key:="",pitch:=0.,shade:=1.):
	var p:=_at(x,y,s)
	var size:=Vector3(w,h,l)
	d.box(p,size,m,yaw,Color(shade,shade,shade),pitch)
	if key!="":
		var b=d.barrier(p,size)
		b.name="Grand%s_%03d"%[key,index]
		index+=1
		b.rotation=Vector3(pitch,yaw,0.)

func _ball(x:float,y:float,s:float,w:float,h:float,l:float,m,roll:=0.):
	var n:=MeshInstance3D.new()
	var a:=SphereMesh.new()
	a.radial_segments=12
	a.rings=7
	a.material=m
	n.mesh=a
	n.position=_at(x,y,s)
	n.rotation=Vector3(0.,yaw,roll)
	n.scale=Vector3(w,h,l)
	d.add_child(n)

func _tube(a:Vector3,b:Vector3,r:float,m):
	var n:=MeshInstance3D.new()
	var mesh:=CylinderMesh.new()
	mesh.top_radius=r
	mesh.bottom_radius=r
	mesh.height=a.distance_to(b)
	mesh.radial_segments=12
	mesh.rings=1
	mesh.material=m
	n.mesh=mesh
	n.position=(a+b)*.5
	n.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	d.add_child(n)

func _frame(p:Vector2,q:Vector2):
	origin=p
	axis=(q-p).normalized()
	right=Vector2(-axis.y,axis.x)
	yaw=atan2(-axis.x,-axis.y)

func _paving(start:float,end:float,low:float,high:float,half:float,south:bool):
	# A single adjustment to the source samples drives both Public meshes.
	# Leave full-height transitions under the first and last noses.
	for z in range(floori(origin.y-end-5.),ceili(origin.y+6.)):
		for x in range(floori(origin.x-14.),ceili(origin.x+9.)):
			var v:=Vector2(x,z)-origin
			var s:=v.dot(axis)
			var u:=absf(v.dot(right))
			if u>half+1.6 or s<start-1.6 or s>end+3.01:continue
			var id:int=3*((z-d.Z)*d.W+x-d.X)
			var src:float=d.data[id]
			var p:=smoothstep(start-1.55,start-.1,s)*(1.-smoothstep(end+1.,end+3.,s))
			p*=1.-smoothstep(half-.16,half+1.52,u)
			var t:=clampf((s-start)/(end-start),0.,1.)
			var target:=lerpf(low,high,t)
			var margin:=minf(s-start,end-s)
			target-=lerpf(.046,.20 if south else .26,smoothstep(.04,1.3,margin))
			if s>end-.435:target=high-(.0215 if south else .016)+maxf(0.,s-end)*.009
			if not south and s>end-1.621 and s<end-.19:target=minf(target,high-.199)
			if s<start:target=low-.032+(s-start)*.11
			d.data[id]=lerpf(src,target,p)

func _step(s:float,end:float,y:float,w:float):
	var half:=(end-s)*.5
	# Separate tread bodies keep each nose solid for board and walker.
	_block(0.,y-.362,s+half,w,.684,2.*half,stone)
	_block(0.,y-.026,s+half,w,.032,2.*half,dark)
	var b=d.barrier(_at(0.,y-.35,s+half),Vector3(w,.7,2.*half))
	b.name="GrandStair_%03d"%index
	index+=1
	b.rotation.y=yaw
	var n:=ceili(w/1.23)
	var rows:=ceili((end-s)/.66)
	for j in rows:
		var len_z:float=(end-s)/rows
		var sz:float=s+len_z*(j+.5)
		var xx:float=-w*.5
		for i in n:
			var width:=w/n+rng.randf_range(-.107,.107) if i+1<n else w*.5-xx
			_block(xx+width*.5,y-.018,sz,width-.0038,.036,len_z,cap,"",0.,rng.randf_range(.85,1.0))
			xx+=width
	_block(0.,y-.027,s+.012,w-.003,.039,.024,trim)

func _run(groups:Array,start:float,depth:float,rest:float,low:float,rise:float,w:float,south:bool):
	var count:=0
	for k in groups:count+=int(k)
	var end:=start+depth*count+rest*(groups.size()-1)
	_paving(start,end,low,low+rise*count,w*.5,south)
	var s:=start
	var y:=low
	var done:=0
	for g in groups.size():
		var a:=s
		var h:=y
		for k in int(groups[g]):
			var last:bool=k==int(groups[g])-1
			var far:=s+depth+(rest if last and g<groups.size()-1 else 0.)
			# Retain a wider stone landing at the high end of the first stair.
			if south and done+2==count:far-=.048
			if south and done+1==count:far+=.048
			y+=rise
			_step(s,far+(.688 if done+1==count else 0.),y,w)
			done+=1
			s=far
		if south:
			var t:=a+depth*int(groups[g])
			for sig in [-1.,1.]:
				var u:float=sig*3.073
				if sig>0. and g==groups.size()-1:
					# East entrance between the two returned handrails.
					for e in [13.244,14.867]:
						var z:float=13.244 if e<14. else t
						var h0:=lerpf(h,y,clampf((e-a)/(t-a),0.,1.))+.878
						var h1:=lerpf(h,y,clampf((z-a)/(t-a),0.,1.))+.878
						if z!=e:_tube(_at(u,h1,z),_at(u,h0,e),.031,steel)
						_tube(_at(u,h0,e),_at(3.344,h0,e),.031,steel)
						_ball(u,h0,e,.062,.062,.062,steel)
					continue
				_tube(_at(u,h+.878,a),_at(u,y+.878,t),.031,steel)
				if s>t:_tube(_at(u,y+.878,t),_at(u,y+.878,13.244 if sig>0. and g==groups.size()-2 else s),.031,steel)
				for k in 3:
					var f:=k*.43
					var py:=lerpf(h,y,f)+.878
					var ps:=lerpf(a,t,f)
					_tube(_at(u,py,ps),_at(u,py-.109,ps),.015,steel)
					_tube(_at(u,py-.109,ps),_at(sig*3.389,py-.109,ps),.015,steel)
	# Opposite stone edge returns disguise the joint to cobblestones.
	print("GRAND_FLIGHT ",origin," steps=",done," stations=",start,"..",s," y=",low,"..",y)

func _lion(y:float,s:float):
	# Granite seat, carved lion and the scroll facing Rynek. Approximate
	# proportions from F258 and F260 with the base bearing on the stair.
	_block(0.,y-.17,s+1.01,1.346,1.09,2.035,stone,"Seat")
	_block(0.,y+.41,s+1.01,1.423,.089,2.112,cap,"Lip")
	_block(0.,y+.897,s+.365,.74,.946,.74,sandstone,"Lion")
	_block(0.,y+1.371,s+.365,.808,.105,.812,cap)
	_block(0.,y+1.432,s+.365,.668,.047,.672,sandstone)
	_block(0.,y+.583,s+.367,.783,.147,.808,trim)
	_block(0.,y+.755,s+1.364,.663,.64,1.257,stone,"Ledger")
	_block(0.,y+1.091,s+1.372,.737,.103,1.294,cap)
	_block(0.,y+1.158,s+1.35,.416,.039,1.067,sandstone)
	for k in [.87,1.854]:
		_tube(_at(-.218,y+1.179,s+k),_at(.218,y+1.179,s+k),.055,sandstone)
		for f in [-1.,1.]:_ball(.218*f,y+1.179,s+k,.015,.066,.066,stone)
	for k in 13:_block(0.,y+1.18,s+1.0+.060*k,.304 if k%4 else .244,.006,.009,stone)
	# Relief on the free-standing head, including the rear crest.
	var cy:=y+1.828
	var sc:=s+.365
	_block(0.,y+1.485,sc,.374,.153,.371,trim,"Plinth")
	_ball(0.,cy,sc,.421,.512,.357,sandstone)
	var b=d.barrier(_at(0.,cy,sc),Vector3(.418,.54,.369))
	b.name="GrandLionHead"
	b.rotation.y=yaw
	for k in 27:
		var a:=TAU*k/27.
		var r:=.196+.012*cos(5.*a)
		var xx:=r*sin(a)
		var yy:=cy+.239*cos(a)
		_ball(xx,yy,sc-.012,.067,.135,.186,stone,-a)
		_ball(xx*.96,yy-.014,sc-.062,.061,.163,.143,sandstone,-a+.254)
		_ball(xx*.84,yy-.035,sc+.055,.07,.111,.138,trim,-a-.289)
	_ball(0.,cy+.016,sc-.132,.327,.352,.169,cap)
	_ball(0.,cy-.102,sc-.188,.211,.216,.139,sandstone)
	for f in [-1.,1.]:
		_ball(.139*f,cy+.128,sc-.126,.078,.099,.063,stone,-f*.52)
		_ball(.139*f,cy+.132,sc-.143,.042,.062,.047,trim,-f*.52)
		_ball(.097*f,cy-.025,sc-.185,.104,.132,.093,sandstone)
		_ball(.066*f,cy+.042,sc-.207,.049,.029,.024,dark)
		_ball(.072*f,cy+.072,sc-.207,.137,.049,.046,trim,.29*f)
		_ball(.051*f,cy-.066,sc-.237,.127,.097,.109,cap)
		_ball(.078*f,cy-.132,sc-.182,.055,.12,.099,trim,.25*f)
		for j in 3:
			_ball((.037+j*.021)*f,cy-.067+.008*(j%2),sc-.289,.01,.01,.011,stone)
		_ball(.042*f,cy-.171,sc-.191,.065,.114,.046,trim,-f*.4)
	_ball(0.,cy+.014,sc-.221,.072,.126,.092,sandstone)
	_ball(0.,cy-.023,sc-.278,.082,.043,.039,stone)
	for i in [-1.,1.]:_ball(.019*i,cy-.031,sc-.293,.017,.017,.021,dark)
	_ball(0.,cy-.12,sc-.248,.119,.052,.04,dark)
	_tube(_at(0.,cy-.123,sc-.248),_at(0.,cy-.136,sc-.358),.029,bronze)
	_ball(0.,cy-.136,sc-.357,.043,.047,.021,dark)
	_ball(0.,cy,sc+.135,.346,.407,.124,sandstone)
	for i in 22:
		var a:=PI*(1.09+.82*i/22.)
		var t:=PI*(1.09+.82*(i+1)/22.)
		_tube(_at(.131*cos(a),cy+.127*sin(a),sc+.196),_at(.131*cos(t),cy+.127*sin(t),sc+.196),.007+.012*sin(PI*i/22.),bronze)
	for j in 3:d.box(_at(0.,cy+.052,sc+.196),Vector3(.019,.162,.022),bronze,yaw,Color.WHITE,0.,PI*j/3.)

func _side_windows(lamp):
	var pale=d.material("efe4d2",.89)
	var glass=d.material("374954",.28,.17)
	var oak=d.material("805037",.69)
	var old_p:=origin
	var old_axis:=axis
	var old_right:=right
	for side in [-1.,1.]:
		var sign_x:float=-side
		var p:Vector2=old_p+old_right*float(side)*3.25
		_frame(p,p+side*old_right)
		var bays:Array=[5.,10.,15.] if side<0. else [4.6,10.]
		for y in [2.192,5.732]:
			_block(sign_x*9.711,y,-.066,14.676,.093,.149,pale)
		for j in 2:
			for u in bays:
				var x:float=sign_x*float(u)
				var center:float=.071+j*3.493
				if side<0.:
					_window(x,center,pale,glass,false)
				else:
					_block(x,center,-.064,1.173,2.127,.086,pale)
					_block(x,center,-.117,.867,1.848,.045,dark)
					for a in [-1.,1.]:
						_block(x+.198*a,center-.203,-.164,.357,1.301,.034,glass)
						_block(x+.198*a,center+.671,-.164,.357,.361,.034,glass)
						_block(x,center+a*1.029,-.141,1.284,.089,.215,pale)
		if side>0.:
			_block(-12.534,-.59,-.062,.581,.574,.068,oak)
			_block(-12.534,-.59,-.099,.549,.531,.04,trim)
			for k in 6:_block(-12.534,-.49-.039*k,-.124,.352 if k>0 else .233,.014,.013,dark)
			_portal(-13.983,-2.598,oak,pale)
			_window(-13.983,3.564,pale,glass,false)
		else:
			var u:float=8.273
			_block(u,1.535,-.351,.061,.063,.723,steel)
			_block(u,1.359,-.082,.201,.623,.191,steel)
			_block(u,1.41,-.601,.069,.267,.068,steel)
			_block(u,1.047,-.601,.274,.388,.236,lamp)
			for x in [-.132,.132]:
				for f in [-.123,.123]:_block(u+x,1.047,-.601+f,.026,.419,.023,steel)
			for y in [.826,1.271]:_block(u,y,-.601,.344,.063,.327,steel)
	_frame(old_p,old_p+old_axis)

func build(city):
	d=city
	rng.seed=180605867
	stone=_rock("897f73")
	cap=_rock("b8ad9f")
	sandstone=_rock("bfa482")
	dark=d.material("514741",.88)
	trim=_rock("a49b8b")
	plaster=d.material("d6c6ab",.94)
	steel=d.material("383739",.45,.65)
	bronze=d.material("98673d",.45,.48)
	_frame(Vector2(226.047,44.055),Vector2(221.839,23.713))
	_run([6,6,5,5,5],1.61,.4,1.078,-4.195,.067,6.83,true)
	_lion(-4.195+22*.067,13.441)
	# Wall returns and iron brackets along the lower flight.
	var salmon=d.material("dcb79f",.88)
	for i in [-1.,1.]:
		_block(i*3.791,2.285,9.71,.994,14.61,14.75,plaster,"Wall")
		for r in (31 if i<0. else 0):
			_block(i*3.273,-4.28+r*.393,9.71,.054,.369,14.77,salmon)
		_block(i*3.241,-3.768,9.71,.104,2.02,14.76,stone)
		_block(i*3.245,-2.729,9.71,.123,.082,14.76,cap)
		if i<0.:
			# Taras 2 on the lower flight, west side. Keep the handrail
			# outside the stone bands, with a continuous pale cap.
			var rust=d.material("b07e67",.96)
			_block(-3.218,-3.375,9.71,.112,2.904,14.735,bronze)
			for course in 7:
				_block(-3.191,-4.579+course*.391,9.71,.101,.355,14.699,rust)
			_block(-3.159,-1.908,9.71,.168,.203,14.742,trim)
			_block(-3.147,-1.77,9.71,.189,.096,14.782,cap)
			for offset in [2.611,16.809]:
				_block(-3.198,2.157,offset,.138,7.673,.517,plaster)
		for s in [1.61,16.722]:
			var h:float=(-4.195 if s==1.61 else -2.386)+.878
			_tube(_at(i*3.073,h,s),_at(i*3.073,h-.906,s),.028,steel)
			_tube(_at(i*3.073,h-.789,s),_at(i*3.394,h-.789,s),.024,steel)
			_ball(i*3.073,h,s,.061,.061,.061,steel)
		# The existing side walls splay outward. Masonry returns tie the
		# replacement dado into both original elevations above the rail.
		var low:float=-4.212
		_block(i*3.711,1.987,2.071,.863,12.445,.543,plaster,"Corner")
		_block(i*3.706,1.983,17.114,.852,12.446,.511,plaster,"Corner")
		_block(i*3.525,low+.421,2.071,.682,1.02,.593,stone)
		_block(i*3.523,low+.974,2.071,.723,.132,.619,cap)
	var light=d.material("ffe4af",.36)
	light.emission_enabled=true
	light.emission=Color("f7ce79")
	light.emission_energy_multiplier=1.65
	_block(2.818,.892,13.983,.214,.359,.211,light)
	for xx in [2.706,2.934]:
		for zz in [13.867,14.096]:_block(xx,.926,zz,.021,.389,.021,steel)
	for yy in [.718,1.14]:_block(2.818,yy,13.983,.331,.057,.331,steel)
	_block(3.069,1.25,13.983,.612,.067,.067,steel)
	_block(2.818,1.195,13.983,.064,.175,.064,steel)
	_block(3.246,1.017,13.983,.178,.653,.185,steel)
	for x in [2.302,2.914]:_block(x,-3.445,4.657,.035,1.511,.043,steel)
	_block(2.608,-2.792,4.657,.702,.759,.078,steel,"Sign")
	_block(2.608,-2.792,4.602,.643,.698,.039,cap)
	for x in [2.48,2.749]:
		_block(x,-2.794,4.582,.246,.529,.027,plaster)
		_block(x,-2.603,4.567,.208,.072,.013,bronze)
		for j in 10:_block(x,-2.667-.036*j,4.565,.149 if j%3==0 else .198,.011,.011,dark)
	_side_windows(light)
	_frame(Vector2(211.841,-19.598),Vector2(206.741,-36.838))
	_run([5,5,5],1.118,.383,1.142,3.861,.1188,5.992,false)
	_landing()
	_north_lots()
	_footings()

func _window(x:float,y:float,ivory,glass,grille:bool):
	_block(x,y,-.069,1.421,1.983,.082,ivory)
	_block(x,y,-.113,1.171,1.744,.035,dark)
	_block(x,y,-.139,1.064,1.626,.035,glass)
	for k in range(-1,2):
		_block(x+k*.367,y+.165,-.17,.304,.019,.025,ivory)
	for k in [-1,1]:
		_block(x+k*.182,y,-.17,.041,1.668,.032,ivory)
		_block(x,y+k*.94,-.182,1.502,.127,.258,ivory)
	_block(x,y+1.079,-.162,1.694,.082,.265,ivory)
	if grille:
		for j in 9:_block(x+.128*(j-4),y,-.256,.016,1.831,.021,steel)
		for j in [-1,1]:_block(x,y+.589*j,-.267,1.188,.033,.03,steel)

func _portal(x:float,base:float,oak,ivory):
	_block(x,base+1.04,-.075,1.508,2.14,.087,ivory)
	_block(x,base+1.031,-.132,1.213,2.1,.068,oak)
	for k in [-1,1]:
		for j in 3:
			_block(x+k*.307,base+.388+.642*j,-.18,.481,.567,.039,dark)
			_block(x+k*.307,base+.388+.642*j,-.21,.416,.487,.034,oak)
		_block(x+k*.742,base+1.034,-.131,.187,2.164,.146,ivory)
		_ball(x+.116*k,base+1.03,-.254,.064,.043,.053,bronze)
	for j in 20:
		var theta:=PI*(j+.5)/20.
		var xx:=x+.727*cos(theta)
		var yy:=base+2.01+.727*sin(theta)
		d.box(_at(xx,yy,-.131),Vector3(.119,.211,.157),ivory,yaw,Color.WHITE,0.,theta-PI*.5)
		var dx:=(.603-j*.0635)
		var h:=sqrt(maxf(.0001,.391-dx*dx))
		_block(x+dx,base+2.015+h*.5,-.116,.065,h,.092,oak)
	_block(x,base+2.039,-.184,1.655,.089,.129,ivory)
	_block(x,base-.381,-.135,1.627,.789,.595,stone,"Threshold")

func _north_lots():
	var ivory=d.material("ede4cf",.81)
	var glass=d.material("3a505e",.23,.26)
	var oak=d.material("8b5a3d",.71)
	var walls=[d.material("bfcabf",.87),d.material("dfab94",.89)]
	var k:=0
	for row in JSON.parse_string(FileAccess.get_file_as_string("res://v660/parcels.json")):
		if row[0] not in ["D945","D946"]:continue
		k=0 if row[0]=="D945" else 1
		var n=d.get_parent().get_node("Rynek/Survey "+row[0])
		# Translate the entire shell, retaining every roof and wall vertex
		# relative to its surveyed datum. The north door is beside the flight.
		var delta:float=-.931 if k==0 else -2.046
		n.position.y+=delta
		var base:float=4.564 if k==0 else 3.267
		var eave:float=base+(6.699 if k==0 else 7.338)
		var ring=row[1]
		for i in ring.size():
			var a=ring[i]
			var b=ring[(i+1)%ring.size()]
			var p:=Vector2(a[0],a[1])
			var q:=Vector2(b[0],b[1])
			var l:=p.distance_to(q)
			var bottom:=base-.53
			for r in ceili(l)+1:
				var station:=p.lerp(q,r/float(ceili(l)))
				bottom=minf(bottom,d.height(station.x,station.y)-.54)
			# Right axis is the tangent. Positive local front protrudes to the alley.
			_frame(q,q+Vector2(p.y-q.y,q.x-p.x))
			var h:=base-bottom+.182
			_block(l*.5,bottom+h*.5,.035,l+.024,h,.192,stone,"Plinth")
			if i>0:continue
			_block(l*.5,(base+eave)*.5,.034,l+.008,eave-base,.149,walls[k],"Front")
			_block(l*.5,base+.175,-.034,l+.012,.416,.132,stone)
			for j in 3:_block(l*.5,eave-.024-.092*j,-.063,l+.038,.104,.333-.048*j,dark if j==0 else ivory)
			_block(l*.5,base+3.321,-.074,l+.011,.123,.189,ivory)
			if k==0:
				_three_bays(l,base,ivory,glass,oak)
				continue
			var lower=d.material("926755",.88)
			_block(l*.5,base+1.477,-.042,l,3.456,.056,lower)
			_block(l*.5,base+3.217,-.125,l,.079,.246,trim)
			# Short terrace return visible above the salmon wall from Krótka.
			var rail:=l*.421
			_block(l-.5*rail,eave+.041,-.052,rail,.139,.422,trim)
			for j in 17:
				var rail_x:float=l-rail*j/16.
				_block(rail_x,eave+.474,-.117,.027,.811,.027,steel)
				if j%4==0:_block(rail_x,eave+.478,-.117,.066,.949,.066,dark)
			for bar_level in [.162,.733,.878]:
				_block(l-.5*rail,eave+bar_level,-.117,rail+.029,.041,.063,steel)
			var bays:=4
			for r in bays:
				var x:=l*(r+.5)/bays
				_window(x,base+5.263,ivory,glass,false)
				if r==bays-1:
					# The high edge of the pavement rises above the shell base.
					var threshold:=base+.647
					for j in 7:
						var sample:=_at(x+(j-3)*.227,0.,-.546)
						threshold=maxf(threshold,d.height(sample.x,sample.z)+.094)
					var rise:=threshold-(base+.3395)
					_block(x,base+1.572+rise*.5,-.104,1.416,2.616-rise,.106,ivory)
					_block(x,base+1.552+rise*.5,-.173,1.174,2.427-rise,.118,oak,"Oak")
					for side in [-1,1]:
						_block(x+side*.281,base+1.916+rise*.5,-.246,.463,1.358-rise,.045,glass)
						_block(x+side*.281,base+.758+rise,-.246,.436,.637,.043,dark)
						_block(x+side*.281,base+2.18,-.279,.477,.049,.048,oak)
					_block(x,threshold-.346,-.397,1.494,.692,.927,trim,"Threshold")
					_block(x,base+2.935,-.194,1.663,.145,.383,ivory)
				else:
					_window(x,base+1.731,ivory,glass,true)
			_tube(_at(.06,base-1.042,-.24),_at(.06,eave,-.24),.057,dark)
			for j in 4:_block(.06,base+.72+1.675*j,-.145,.144,.063,.254,dark)


func _footings():
	# Continue the four side pilasters of Rynek 6 into the existing brick
	# foundation. Their bases follow the stepped approach, not the eaves.
	var a:=Vector2(212.322,-31.412)
	var line:=Vector2(215.714,-17.866)-a
	var v:=line.normalized()
	var bearing:=atan2(-v.y,v.x)
	for k in 4:
		var mid:=a+line*((k+.411)*.25)+Vector2(-v.y,v.x)*.215
		var bottom:float=minf(4.979,d.height(mid.x,mid.y)-.381)
		var upper:=5.734
		var post:=Vector3(mid.x,(bottom+upper)*.5,mid.y)
		var size:=Vector3(.456,upper-bottom,.341)
		d.box(post,size,stone,bearing)
		d.box(Vector3(mid.x,5.589,mid.y),Vector3(.508,.123,.387),trim,bearing)
		var body=d.barrier(post,size)
		body.name="GrandPilaster_%d"%k
		body.rotation.y=bearing

func _landing():
	# Continue the last tread to the paving of Krótka. The matching box
	# carries board and walker over the recessed kerb of the old ramp.
	var y0:=5.643
	var run:=1.561
	var pitch:=atan2(.041,run)
	var len_s:=run/cos(pitch)
	var heel:=9.831
	var u:=5.959/6.
	var part:=len_s/3.
	for j in 3:
		for i in 6:
			var s:=heel+(j+.5)*run/3.
			var y:=y0+(s-heel)*tan(pitch)
			_block((i-2.5)*u,y-.027,s,u-.004,.054,part-.004,cap,"",pitch,rng.randf_range(.85,1.0))
	_block(0.,y0+.0205-.093,heel+.5*run,5.959,.152,len_s,stone,"",pitch)
	var support=d.barrier(_at(0.,y0+.0205-.081,heel+.5*run+.0019),Vector3(5.959,.162,len_s+.004))
	support.name="GrandLanding"
	support.rotation=Vector3(pitch,yaw,0.)

# Wielkie Schody 3. Each threshold meets a different part of the upper flight.
# The shallow brick arches share a spring line. Their doors do not share a sill.
func _three_bays(length:float,base:float,ivory,glass,oak):
	var sage=d.material("b2c4b8",.86)
	_block(.5*length,base+1.216,-.076,length,4.027,.121,sage)
	for i in 3:
		var x:float=(i+.5)*length/3.
		var y:=base+4.897
		_block(x,y,-.133,1.027,2.067,.129,ivory)
		_block(x,y,-.214,.877,1.921,.075,glass)
		_block(x,y+.358,-.266,.886,.071,.061,ivory)
		_block(x,y,-.266,.062,1.933,.062,ivory)
		_block(x,y-1.071,-.218,1.242,.107,.414,trim)
		var foot:float=[4.119,4.478,4.719][i]
		var spring:=base+2.661
		var height:=spring-foot
		var wood=oak if i==2 else steel
		_block(x,foot+height*.5,-.177,1.212,height,.11,wood)
		for s in [-1,1]:
			var u:float=x+s*.28
			_block(u,foot+.507,-.235,.479,.827,.035,dark)
			_block(u,foot+.505,-.269,.403,.748,.042,wood)
			_block(u,foot+.5*height+.35,-.234,.444,height-1.459,.056,glass if i<2 else dark)
			_block(u,foot+.5*height+.35,-.274,.036,height-1.488,.047,wood)
			_block(x+s*.651,foot+.5*height,-.168,.111,height,.189,sage)
			_ball(x+s*.079,foot+1.087,-.326,.034,.049,.043,bronze)
		for j in 17:
			var u:float=.073*(j-8)
			var dy:=.227*sqrt(maxf(.0,1.-u*u/.408))
			_block(x+u,spring+dy*.5-.018,-.177,.075,dy+.056,.112,wood)
			_block(x+u,spring+dy+.031,-.184,.079,.089,.147,ivory)
		# The middle bay is glazed above a low masonry breast.
		if i==1:
			_block(x,foot+.393,-.274,1.218,.786,.118,sage)
			_block(x,foot+.808,-.338,1.311,.092,.271,trim)
			_block(x,foot+.962,-.259,1.155,.217,.092,glass)
			_block(x,foot+1.052,-.311,1.198,.064,.069,oak)
		# The sashes close in front of the cadastral wall. Keep the
		# projecting display sill solid above the walkable landing.
		var leaf_depth:float=.474 if i==1 else .293
		var closed=d.barrier(_at(x,foot+height*.5,-leaf_depth*.5),Vector3(1.235,height,leaf_depth))
		closed.name="GrandBay_%d"%i
		closed.rotation.y=yaw
		# Each coping and its collision share a plane, including their edges.
		_block(x,foot-.408,-.441,1.443,.684,.895,stone)
		_block(x,foot-.036,-.441,1.455,.072,.895,cap,"Sill")
		_block(x,foot-.349,-1.042,1.448,.392,.316,stone)
		_block(x,foot-.175,-1.042,1.448,.064,.316,cap,"Apron")
		# Two shallow risers connect the crossfall to the existing apron.
		if i!=1:
			_block(x,foot-.107,-1.042,1.448,.072,.316,trim,"HalfStep")
			_block(x,foot-.261,-1.356,1.448,.236,.312,stone,"Extension")
			_block(x,foot-.351,-1.667,1.448,.276,.31,trim,"Toe")
	_block(length*.5,base+3.263,-.188,length,.157,.391,ivory)
	_tube(_at(.065,3.825,-.264),_at(.065,base+6.641,-.264),.059,dark)
