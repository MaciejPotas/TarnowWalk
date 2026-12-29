extends RefCounted

# SP 3. Mapped approaches reach the actual shell on walls 6 and 21.
# The opening positions are surveyed. Joinery and hardware are indicative.
# Walls of classrooms high above the yard were skipped by the
# standard street generator, which expects a ground-level facade.
static func _classes(b,ring:PackedVector2Array,frame):
	for side in [[1,15.10],[2,15.13],[3,14.73],[4,14.71],[5,14.71],[10,11.47],[11,11.46]]:
		var idx:int=side[0]
		var a:=ring[idx-1]
		var end:=ring[idx]
		var origin:=(a+end)*.5
		if idx!=1 and idx!=2 and absf(b.d.height(origin.x,origin.y)-2.194)<3.001:continue
		var axis:=(a-end).normalized()
		var outward:=Vector2(-axis.y,axis.x)
		if Geometry2D.is_point_in_polygon(origin+outward*.03,ring):
			push_error("School wing faces inside")
			return
		var flat=b.d.material("b3aea2",.83)
		var gold=b.d.material("c19142",.789)
		var span:=a.distance_to(end)
		b.foot=atan2(-axis.y,axis.x)
		b.local=Transform3D(Basis(Vector3.UP,b.foot),Vector3(origin.x,0.,origin.y))
		if idx in [1,2]:
			var inv:Transform3D=b.local.affine_inverse()
			var count:=0
			for key in b.d.batches:
				if key.x!=-3 or key.y not in [-3,-4]:continue
				var batch=b.d.batches[key]
				for j in range(batch[1].size()-1,-1,-1):
					var obj:Transform3D=batch[1][j]
					var p:Vector3=inv*obj.origin
					if absf(p.x)>span*.5 or p.z<.03 or p.z>.49 or p.y< -4.86 or p.y>15.24:continue
					if absf(obj.basis.x.normalized().dot(b.local.basis.x))<.99999:continue
					batch[1].remove_at(j)
					batch[2].remove_at(j)
					count+=1
			print("SCHOOL_FACADE ",idx," ",count)
		var eaves:float=side[1]
		var levels:int=3
		var height:float=(eaves-2.22)/levels
		var bays:=maxi(1,roundi(span/2.83))
		var width:float=minf(1.67,.61*span/bays)
		b._piece(0.,(eaves+2.202)*.5,.008,span-.016,eaves-2.202,.054,flat)
		b._piece(0.,eaves-.089,.076,span+.07,.159,.219,b.metal)
		b._piece(0.,eaves-.287,.074,span+.068,.19,.175,b.limestone)
		for j in levels:
			var base:=2.22+height*j
			if j>0:b._piece(0.,base,.05,span,.081,.176,b.limestone)
			for k in bays:
				var x:float=span*((float(k)+.5)/bays-.5)
				if idx==1 and j==0 and absf(x+.023263*span)<3.02:continue
				var h:float=minf(2.542,height-1.018)
				var y:=base+.728+h*.5
				if idx in [1,2,10] and j==0:
					b._piece(x,base+.354,.066,width+.292,.582,.104,gold)
				b._piece(x,y,.067,width+.21,h+.175,.176,b.limestone)
				b._piece(x,y,.139,width+.069,h+.045,.118,frame)
				b._piece(x,y,.201,width-.114,h-.157,.029,b.d.panes[int((j*7+k+idx)%6==0)])
				b._piece(x,y+.371,.224,width,.065,.044,frame)
				if k%2==1 and idx in [1,2,10]:
					b._piece(x+span/bays*.49,y,.068,.157,height,.126,b.limestone)
				for s in [-.151,.151]:
					b._piece(x+float(s)*width,y,.225,.063,h-.084,.056,frame)
				b._piece(x,base+.682,.152,width+.381,.115,.346,b.shade)
				b._piece(x,base+.567,.121,width+.198,.138,.237,b.limestone)
				b._piece(x,base+.745+h,.168,width+.259,.079,.208,b.limestone)
		if idx in [4,10]:
			var x:float=span*.5-.24
			b._piece(x,eaves*.5,.204,.107,eaves-.37,.094,b.metal)
			for h in range(1,int(eaves),2):b._piece(x,h,.217,.151,.078,.132,frame)
		print("SCHOOL_CLASSROOMS ",idx," ",levels*bays)

static func _plate(b,x:float,y:float,word:String):
	var red=b.d.material("8c1f24",.54)
	b._piece(x,y,.103,.524,.314,.044,b.metal)
	b._piece(x,y,.135,.493,.287,.024,red)
	var text:=Label3D.new()
	text.text=word
	text.font_size=42
	text.pixel_size=.000923
	text.line_spacing=1
	text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	text.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	text.transform=b.local*Transform3D(Basis.IDENTITY,Vector3(x,y,.154))
	text.visibility_range_end=38.
	b.d.add_child(text)

# Kopernika courtyard. Preserve the shell and window sill elevations.
# The step-window rhythm, canopy and mustard panels are taken from the
# school admissions photographs 70859 and 71293. Dimensions are inferred.
static func _court(b,ring:PackedVector2Array,frame):
	var belt=b.d.material("958978",.832)
	var render=b.d.material("b9b5a7",.865)
	var stone=b.d.material("b0a896",.879)
	for i in [21,22,23]:
		var a:=ring[i-1]
		var finish:=ring[i]
		var axis:=(a-finish).normalized()
		var outward:=Vector2(-axis.y,axis.x)
		var origin:=(a+finish)*.5
		var length:=a.distance_to(finish)
		var yaw:=atan2(-axis.y,axis.x)
		b.foot=yaw
		b.local=Transform3D(Basis(Vector3.UP,yaw),Vector3(origin.x,0.,origin.y))
		var inverse:Transform3D=b.local.affine_inverse()
		var removed:=0
		# Courtyards emitted standard classroom windows and a downpipe.
		# Match projected eaves, exact spacing and orientation. Retain the
		# long wall itself and masonry below it.
		var old:=roundi(length/2.98)
		for key in b.d.batches:
			if key.x< -3 or key.x> -2 or key.y!=-3:continue
			var groups=b.d.batches[key]
			for j in range(groups[1].size()-1,-1,-1):
				var t:Transform3D=groups[1][j]
				var p:Vector3=inverse*t.origin
				if absf(p.x)>length*.5 or p.z<.03 or p.z>.27 or p.y<-.9 or p.y>15.1:continue
				if absf(t.basis.x.normalized().dot(b.local.basis.x))<.998:continue
				var col:float=(p.x+length*.5)*old/length-.5
				if absf(roundf(col)-col)>.012 and not (absf(p.x)<.004 and t.basis.x.length()>length-.03) and absf(absf(p.x)-length*.5+.264)>.01:continue
				groups[1].remove_at(j)
				groups[2].remove_at(j)
				removed+=1
		print("SCHOOL_COURT ",i," ",removed)
		if removed<35:push_error("School facade template changed")
		var top:=10.817 if i==21 else (11.023 if i==22 else 14.585)
		var low:float=b._height(a.lerp(finish,.89777234)+outward*.24) if i==22 else 1.828
		var lift:=1.456
		var base:=2.102 if i==21 else (low if i==22 else lift)
		var h:float=(top-base-.44)/2. if i!=23 else (top-base-.64)/3.
		b._piece(0.,(base+top)*.5,.018,length,top-base,.081,render)
		b._piece(0.,top-.14,.063,length+.13,.158,.285,b.metal)
		b._piece(0.,top-.318,.116,length+.121,.258,.401,stone)
		for j in (2 if i!=23 else 3):
			var floor_y:float=base+j*h
			var mid:float=floor_y+h*.537
			b._piece(0.,floor_y+h-.204,.114,length,.168,.261,belt)
			b._piece(0.,floor_y+h-.364,.121,length,.082,.297,stone)
			var n:=5 if i==21 else (9 if i==22 else 8)
			for k in n:
				var x:=float(k)-(n-1)*.5
				x*=length/n
				if i==22 and j==0 and k<=1:continue
				if i==21 and j==0 and k==n-1:continue
				if i==23 and k>=5:continue
				var w:float=length/n-.473
				var rise:=3.037 if i==22 else 2.741
				b._piece(x,mid,.161,w+.156,rise+.103,.146,frame)
				b._piece(x,mid,.237,w-.106,rise-.166,.034,b.d.panes[int((k+j)%5==0)])
				b._piece(x,mid-.405,.279,w,.076,.055,frame)
				b._piece(x,mid,.276,.079,rise,.064,frame)
				b._piece(x,mid-rise*.5-.064,.181,w+.244,.135,.343,belt)
			if i==23:
				for side in [0,1]:
					var x:float=length*.5-1.526-side*2.83
					var y:float=mid+.75-float(side)*1.626
					b._piece(x,y,.111,2.351,1.092,.228,belt)
					b._piece(x,y,.227,2.042,.836,.028,b.d.panes[0])
					for s in [-.46,-.041,.46]:b._piece(x+float(s),y,.264,.051,.837,.052,frame)
		if i==22:
			var bottom:=base+2.*h
			# Narrow transom lights above the connecting wing.
			b._piece(0.,(bottom+top)*.5,.028,length,top-bottom-.1,.104,render)
			b._piece(0.,bottom+.06,.106,length,.14,.278,belt)
			var centre:=length*(.5-.89777234)
			for s in [-1.,1.]:
				var x:=centre+1.325*float(s)
				b._piece(x,base+1.451,.087,.661,2.91,.094,frame)
				b._piece(x,base+1.527,.159,.514,2.636,.067,b.d.panes[0])
				b._piece(x,base+1.257,.211,.61,.077,.045,frame)
			b._piece(centre,base+2.983,.229,3.575,.188,.538,b.metal)
			for k in 6:b._piece(centre+float(k)*.634-1.585,base+2.838,.256,.076,.149,.27,frame)

# Batorego end of the school lawn. The entrance width follows the
# break between mapped nodes 9225310132 and 9225310138.
static func _stairs(b,ring:PackedVector2Array,frame):
	var a:=ring[0]
	var finish:=ring[1]
	var axis:=(a-finish).normalized()
	var outward:=Vector2(-axis.y,axis.x)
	var origin:=a.lerp(finish,.523263)
	b.foot=atan2(-axis.y,axis.x)
	b.local=Transform3D(Basis(Vector3.UP,b.foot),Vector3(origin.x,0.,origin.y))
	var stone=b.d.material("bbb7ae",.851)
	var edge=b.d.material("8b847d",.779)
	var steel=b.d.material("898d91",.399,.624)
	var grey=b.d.material("535452",.664)
	var grade:float=b._height(origin+outward*3.98)
	var top:=grade+.986
	var width:=4.32
	var riser:=.986/6.
	var tread:=.308
	for j in 6:
		var y:=top-riser*j
		var depth:=2.134+float(j)*tread
		var span:=tread if j>0 else 2.134
		var mid:=depth-span*.5
		var h:=y-grade+.811
		b._piece(0.,y-h*.5,mid,width,h,span,stone)
		b._piece(0.,y-.052,depth,width+.064,.103,.057,edge)
		b._piece(0.,y-.009,depth-.037,width,.014,.021,grey)
		# Match all six nosings. A rolling skateboard should encounter
		# the risers, while a walker can step up from tread to tread.
		var step=b.d.barrier(b.local*Vector3(0.,y-h*.5,mid),Vector3(width,h,span))
		step.rotation.y=b.foot
		step.name="SchoolLanding" if j==0 else "SchoolStair_%d"%j
	var run:=tread*6.
	var slope:=atan2(.986,run)
	var centre:=Vector3(0.,top-.493,2.134+run*.5)
	for side in [-1.,1.]:
		var x:float=side*2.049
		for i in 4:
			var z:=2.134+run*float(i)/3.
			var y:=top-.986*float(i)/3.
			b._piece(x,y+.488,z,.045,1.053,.045,steel)
			b._piece(x,y+.015,z,.124,.09,.124,grey)
		for y in [.28,.506,.742,1.008]:
			b._piece(x,top+float(y),1.145,.048,.045,2.03,steel)
			b.d.box(b.local*(centre+Vector3(x,float(y),0.)),Vector3(.048,.045,run/cos(slope)+.073),steel,b.foot,Color.WHITE,slope)
		b._piece(x,top+.481,.151,.053,1.051,.053,steel)
		var bar=b.d.barrier(b.local*Vector3(x,top-.164,1.957),Vector3(.083,2.33,3.713))
		bar.rotation.y=b.foot
		b._piece(x,top+1.689,.608,.197,3.514,1.207,frame)
	b._piece(0.,top+3.546,1.478,4.538,.233,3.114,frame)
	b._piece(0.,top+3.692,1.498,4.567,.079,3.17,b.metal)
	b._piece(0.,top+3.439,2.386,1.513,.088,.166,stone)
	b._piece(0.,top+1.667,.125,4.143,3.536,.186,grey)
	for k in 4:
		var x:float=(float(k)-1.5)*.873
		b._piece(x,top+1.536,.234,.857,2.933,.064,frame)
		b._piece(x,top+1.599,.301,.712,2.62,.083,b.d.panes[0])
		for h in [1.052,2.349]:b._piece(x,top+float(h),.343,.789,.098,.039,frame)
		if k in [1,2]:
			b._piece(x*.385,top+1.121,.427,.068,.748,.073,steel)
			for sy in [.766,1.486]:
				b._piece(x*.385,top+float(sy),.38,.081,.077,.151,grey)
	b.local.origin.y=top
	b.local.origin+=b.local.basis.z*.269
	_plate(b,-1.836,1.272,"SZKOŁA\nPODSTAWOWA NR 3")
	print("SCHOOL_STAIR ",origin," ",width," ",grade," ",top)

static func entries(builder,ring:PackedVector2Array):
	_lawn(builder)
	var pine=builder.d.material("3f5659",.596)
	var plate=builder.d.material("b7905f",.59,.48)
	var frame=builder.d.material("dddcd4",.651)
	_classes(builder,ring,frame)
	_court(builder,ring,frame)
	_stairs(builder,ring,frame)
	for end in [[6,.53520379],[21,.09885471],[22,.89777234]]:
		var i:int=end[0]
		var start:=ring[i-1]
		var finish:=ring[i]
		var origin:=start.lerp(finish,float(end[1]))
		var axis:=(start-finish).normalized()
		var outward:=Vector2(-axis.y,axis.x)
		if Geometry2D.is_point_in_polygon(origin+outward*.03,ring):
			push_error("School opening faces inside")
			return
		var floor_y:float=builder._height(origin+outward*.19)
		builder.foot=atan2(-axis.y,axis.x)
		builder.local=Transform3D(Basis(Vector3.UP,builder.foot),Vector3(origin.x,floor_y,origin.y))
		if i==6:_plate(builder,-1.223,1.52,"SZKOŁA\nPODSTAWOWA\nNR 3")
		elif i==21:_plate(builder,-1.281,1.57,"SP 3\nKOPERNIKA 10")
		builder._piece(0.,1.262,.088,1.82,2.658,.054,frame)
		builder._piece(0.,1.195,.124,1.669,2.558,.042,pine)
		for s in [-1.,1.]:
			var x:=float(s)*.408
			builder._piece(x,.945,.15,.738,1.838,.02,builder.d.panes[0])
			builder._piece(x,.297,.17,.742,.536,.012,pine)
			builder._piece(x,.075,.182,.745,.151,.018,plate)
			builder._piece(x,1.2,.17,.746,.071,.016,pine)
			builder._piece(x,2.189,.151,.74,.477,.026,builder.d.panes[0])
			builder._piece(x*.36,1.103,.207,.04,.48,.032,plate)
			for y in [.881,1.326]:
				builder._piece(x*.36,y,.182,.053,.041,.067,plate)
		builder._piece(0.,.012,.094,1.856,.078,.258,builder.limestone)
		builder._piece(0.,2.635,.112,1.975,.122,.313,builder.limestone)
		builder._piece(0.,2.725,.137,2.015,.082,.388,builder.metal)
		builder._piece(0.,2.568,.133,.188,.09,.078,frame)
		print("SCHOOL_OPENING ",i," ",origin," ",floor_y)

# Grass follows OSM 999267234. Generate the draped ribbon at a fraction
# of the terrain sample spacing, with the flower bed clear of both paths.
static func _bed(b,st,a:Vector2,c:Vector2,d:Vector2,e:Vector2,n:int,m:int):
	for j in n:
		for i in m:
			for k in [0,1,3,0,3,2]:
				var u:float=(float(j)+(int(k)&1))/n
				var v:float=(float(i)+(int(k)>>1))/m
				var pos:=a.lerp(c,u).lerp(d.lerp(e,u),v)
				st.set_color(Color("649147") if (i*37+j*17)%11>5 else Color("588444"))
				st.set_normal(Vector3.UP)
				st.add_vertex(Vector3(pos.x,b._height(pos)+(.048 if pos.y<=-126. else .108),pos.y))

# Arching sprays of juniper, one shared mesh under the windows.
static func _spray(st:SurfaceTool, seedling:Vector3, r:RandomNumberGenerator, scale:float):
	for j in 17:
		var az:=j*2.39996+r.randf_range(-.31,.31)
		var walk:=Vector3(sin(az),0.,cos(az))
		var angle:=walk.cross(Vector3.UP)
		var breadth:=r.randf_range(.27,.65)*scale
		var h:=scale*r.randf_range(.48,.97)
		var cap:=seedling+walk*breadth+Vector3.UP*h
		var spine:=seedling.lerp(cap,.73)-Vector3.UP*.071
		var shade:=Color("254024").lerp(Color("61803d"),r.randf())
		for k in 6:
			var u:=float(k)/6.
			var root:=spine.lerp(seedling,u)
			var tip:=spine.lerp(cap,r.randf_range(.73,1.12))-Vector3.UP*u*.27+angle*r.randf_range(-.132,.132)
			for side in [-1.,1.]:
				var shoulder:=angle*float(side)*r.randf_range(.088,.171)*scale
				for p in [root,root+shoulder+Vector3.UP*.145,tip]:
					var col:=shade.lerp(Color("122c1a"),clampf((cap.y-p.y)*1.13,0.,.77))
					st.set_color(col)
					st.set_normal((walk+shoulder*2.79+Vector3.UP*.52).normalized())
					st.add_vertex(p)

static func _lawn(b):
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_bed(b,st,Vector2(-123.034,-137.31),Vector2(-123.501,-119.157),Vector2(-118.031,-137.31),Vector2(-118.391,-119.863),68,22)
	_bed(b,st,Vector2(-123.501,-119.157),Vector2(-101.594,-105.176),Vector2(-118.391,-119.863),Vector2(-99.714,-115.565),90,34)
	_bed(b,st,Vector2(-118.391,-119.863),Vector2(-99.714,-115.565),Vector2(-118.391,-119.863),Vector2(-106.691,-119.604),80,11)
	_bed(b,st,Vector2(-100.4,-135.958),Vector2(-88.12,-135.59),Vector2(-100.6,-131.93),Vector2(-88.36,-131.661),55,21)
	var grass:=ShaderMaterial.new()
	var coating:=Shader.new()
	coating.code="""shader_type spatial;
render_mode cull_disabled;
uniform bool winter=true;
uniform sampler2D powder : source_color, repeat_enable, filter_linear_mipmap;
varying vec3 garden;
float seed(vec2 p) {
 vec3 h=fract(vec3(p.xyx)*vec3(.1231,.1179,.1631));
 h+=dot(h,h.yzx+31.314);
 return fract((h.x+h.y)*h.z);
}
float turf(vec2 p){
 vec2 a=floor(p);
 vec2 f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(seed(a),seed(a+vec2(1.,0.)),f.x),mix(seed(a+vec2(0.,1.)),seed(a+vec2(1.)),f.x),f.y);
}
void vertex(){garden=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
vec3 grains=texture(powder,garden.xz*.78).rgb;
float blade=texture(powder,garden.xz*4.8).r;
vec2 p=garden.xz;
float field=turf(p*1.22)*.62+turf(p*3.1)*.38;
float fine=turf(p*vec2(42.,23.))-.5;
float wind=turf(p*vec2(12.,17.))-.5;
float soil=1.-smoothstep(.365,.578,length(vec2(p.x+118.98+.022*(p.y+130.),max(0.,abs(p.y+128.49)-8.02))));
soil=max(soil,1.-smoothstep(.521,.724,length(vec2(max(0.,abs(p.x+94.322)-5.365),p.y+135.301-.029*(p.x+95.)))));
vec3 blade_color=mix(vec3(.037,.081,.013),vec3(.184,.265,.051),field);
blade_color=mix(blade_color,vec3(.092,.055,.022),soil);
ALBEDO=winter?mix(grains,vec3(.62,.67,.68),.655):blade_color*(1.+fine*.77+wind*.58);
if(!winter) NORMAL=normalize(NORMAL+vec3(fine,wind,0.)*.29);
ROUGHNESS=.942;
}"""
	grass.shader=coating
	grass.set_shader_parameter("powder",b.d.a.detail.fields.powder)
	b.d.roof_materials.append(grass)
	var patch:=MeshInstance3D.new()
	patch.name="SP3_Lawn_999267234"
	patch.mesh=st.commit()
	patch.material_override=grass
	patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.d.add_child(patch)
	var flowers:=SurfaceTool.new()
	flowers.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng:=RandomNumberGenerator.new()
	rng.seed=999267234
	var shrubs:=SurfaceTool.new()
	shrubs.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 26:
		var x:float=-99.96+.434*i
		var z:float=-135.35+.012*i
		_spray(shrubs,Vector3(x,b._height(Vector2(x,z))+.041,z),rng,rng.randf_range(.86,1.26))
	for i in 14:
		var z:float=rng.randf_range(-136.625,-121.014)
		var x:float=rng.randf_range(-122.349,-120.137)
		_spray(shrubs,Vector3(x,b._height(Vector2(x,z))+.054,z),rng,rng.randf_range(.233,.377))
	var hedge:=MeshInstance3D.new()
	hedge.name="SP3_Junipers"
	hedge.mesh=shrubs.commit()
	hedge.material_override=b.d.material("ffffff",.916)
	hedge.visibility_range_end=108.
	b.d.add_child(hedge)
	for i in 3700:
		var under:=i<1630
		var x:float=rng.randf_range(-100.4,-88.5) if under else rng.randf_range(-122.98,-118.58)
		var z:float=rng.randf_range(-135.53,-132.08)+.029*(x+98.) if under else rng.randf_range(-137.12,-120.3)
		var root:=Vector3(x,b._height(Vector2(x,z))+(.048 if z< -126. else .108),z)
		for j in 3:
			var a:=rng.randf_range(0.,TAU)
			var swing:=Vector3(.011,0.,.0).rotated(Vector3.UP,a)
			var tip:=Vector3(sin(a)*.053,rng.randf_range(.057,.22) if under else rng.randf_range(.038,.107),cos(a)*.031)
			for p in [root-swing,root+swing,root+tip]:
				flowers.set_color(Color("4a701c").lerp(Color("9bac50"),rng.randf()))
				flowers.set_normal(Vector3.UP)
				flowers.add_vertex(p)
	for i in 513:
		var x:float=rng.randf_range(-100.07,-88.65)
		var z:float=rng.randf_range(-134.28,-132.09)+.024*(x+100.)
		if i>=270:
			z=rng.randf_range(-136.838,-120.572)
			x=-118.98-.022*(z+130.)+rng.randf_range(-.314,.314)
			if i>=442:
				var patch_at:Vector2=[Vector2(-120.58,-135.92),Vector2(-122.394,-129.77),Vector2(-121.492,-125.31)][i%3]
				z=patch_at.y+rng.randf_range(-.462,.439)
				x=patch_at.x+rng.randf_range(-.432,.395)
		var h:=rng.randf_range(.292,.516)
		var stem:=Vector3(x,b._height(Vector2(x,z))+.036,z)
		var bulb:=stem+Vector3(.034,h,.01)
		for j in 3:
			var leaf:=Vector3(.021,0.,0.).rotated(Vector3.UP,j*2.094)
			for p in [stem-leaf,stem+leaf,bulb+leaf*float(j)*3.]:
				flowers.set_color(Color("539238"))
				flowers.set_normal(Vector3.UP)
				flowers.add_vertex(p)
		for j in 6:
			var a:float=j*TAU/6.
			for p in [Vector3.ZERO,Vector3(.069,.032,0.).rotated(Vector3.UP,a),Vector3(.048,.019,0.).rotated(Vector3.UP,a+1.049)]:
				flowers.set_color(Color("f39308") if p==Vector3.ZERO else (Color("fff17b") if i%7 else Color("f5ab29")))
				flowers.set_normal(Vector3.UP)
				flowers.add_vertex(bulb+p)
	var bunch:=MeshInstance3D.new()
	bunch.mesh=flowers.commit()
	bunch.material_override=b.d.material("ffffff",.84)
	bunch.visibility_range_end=49.
	bunch.visible=not b.d.winter
	b.d.summer_fountains.append(bunch)
	b.d.add_child(bunch)
