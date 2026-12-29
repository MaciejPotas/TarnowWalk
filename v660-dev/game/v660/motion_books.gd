extends RefCounted

# A486, Plac Katedralny 6. Match the as-built corners of the measured mesh.
# The shorter OSM north return is not the physical wall of this building.
var city
var origin:Vector3
var yaw:float
var frame:Basis
var lime
var sand
var shadow
var oak
var walnut
var brass
var black
var frame_white
var amber
var sign_ink
var awning
var panel
var board
var panes:=[]

# The two eastern roof ridges share the same surveyed height at
# (137.745, -106.37). Preserve the measured sill levels at street grade.
func _rise(y:float)->float:
	if y<11.401:return y
	if y>=18.594:return y-2.161
	return 11.401+(y-11.401)*.69957

func part(x,y,z,w,h,depth,m,roll:=0.,tint:=Color.WHITE):
	var low:=_rise(y-h*.5)
	var top:=_rise(y+h*.5)
	city.box(origin+frame*Vector3(x,(low+top)*.5,z),Vector3(w,top-low,depth),m,yaw,tint,0.,roll)

func paint(ink,x,y,z,em,material):
	var item:=Label3D.new()
	item.text=ink
	item.pixel_size=em/69.
	item.outline_size=0
	item.font_size=91
	item.modulate=material
	item.double_sided=false
	item.visibility_range_end=49.
	item.position=origin+frame*Vector3(x,y,z)
	item.rotation.y=yaw
	city.add_child(item)

func bay(x:float,sill:float,height:float,w:float,grille:bool=false,warm:bool=false,rectangular:bool=false):
	var y:=sill+height*.5
	part(x,y,.147,w+.429,height+.443,.221,shadow)
	part(x,y,.199,w+.377,height+.37,.158,frame_white)
	part(x,y,.242,w+.078,height+.082,.108,lime)
	part(x,y,.261,w,height,.089,walnut)
	part(x,y,.306,w-.151,height-.142,.023,panes[int(warm)])
	part(x,y,.344,.073,height,.074,oak)
	part(x,sill+height*.698,.349,w,.094,.069,oak)
	for s in [-1,1]:
		part(x+float(s)*(w-.067)*.5,y,.332,.083,height,.059,oak)
	part(x,sill-.067,.318,w+.252,.082,.258,shadow)
	part(x,sill-.011,.354,w+.332,.058,.244,walnut)
	if grille:
		for i in 8:
			part(x-w*.5+(i+.5)*w/8.,y,.388,.02,height*.992,.019,black)
		for y0 in ([-.375,-.25,-.125,0.,.125,.25,.375] if rectangular else [-.27,.0,.27]):
			part(x,y+height*y0,.391,w,.026,.031,black)
		if rectangular:return
		for s in [-1,1]:
			part(x,y,.404,.027,sqrt(w*w+height*height),.028,black,atan2(s*w,height))

func return_wall(a:Vector2,b:Vector2,corner:bool):
	var along:=(b-a).normalized()
	var length:=a.distance_to(b)
	yaw=atan2(-along.y,along.x)
	frame=Basis(Vector3.UP,yaw)
	origin=Vector3(a.x,0.,a.y)
	var x:=length*.5
	part(x,11.632,.039,length+.411,13.832,.335,lime)
	if not corner:part(27.29,12.436,.09,10.988,12.224,.339,lime)
	# Extend to the actual low corner of the ramp past the cathedral.
	part(x,5.328,.037,length+.39,.848,.34,lime)
	var block=city.barrier(origin+frame*Vector3(x,10.879,.084),Vector3(length-.144,12.477,.245))
	block.rotation.y=yaw
	if not corner:block.name="BiblosNorth"
	for spec in [[11.392,.119,.367],[11.521,.157,.407],[11.637,.084,.466],[17.893,.149,.408],[18.012,.128,.546],[18.147,.167,.677],[18.352,.203,.852]]:
		part(x,spec[0],.076,length+spec[2]*.59,spec[1],spec[2],frame_white if spec[0]!=11.521 else sand)
	part(x,11.525,.311,length+.381,.038,.077,walnut)
	part(x,18.424,.274,length+.447,.148,.276,walnut)
	part(x,18.561,.173,length+.412,.128,.421,oak)
	var rise:float=.329/length if corner else .039
	var wall_sill:float=7.558 if corner else 7.811
	for i in range(ceili(length/.782)):
		var span:=length/ceili(length/.782)
		var xx:float=(float(i)+.5)*span
		var h:=wall_sill+rise*xx if corner else wall_sill-rise*xx
		if not corner and xx>17.15:h=6.155-.012*(xx-17.15)
		part(xx,h-1.026,.155,span-.005,2.053,.183,sand,0.,Color.WHITE.darkened(.031*posmod(i*13,4)))
		part(xx,h+.042,.171,span+.004,.097,.238,shadow)
	if corner:
		for i in 5:bay(1.476+i*2.844,12.595,3.139,1.618,false,i==1)
		bay(1.452,7.902,2.719,1.336,true,false,true)
		bay(4.014,7.969,2.696,1.316,true,false,true)
		for s in [5.768,8.976]:
			part(s,12.019,.211,.119,.143,.342,black)
			part(s,12.042,.388,.185,.107,.116,walnut)
	else:
		# North wall photographed from the cathedral. West window group
		# runs all the way to the Scholasteria corner. One blind bay
		# at the eastern return, followed by the larger light.
		for i in 10:
			var xx:float=[1.71,5.51,9.21,12.328,15.448,18.568,21.688,24.808,27.928,31.048][i]
			var upper:float=1.714 if i==1 else 1.324
			var lower:float=1.582 if i==1 else 1.102
			var bottom:float=8.189-xx*.039 if xx<16. else 6.911-(xx-16.)*.019
			var h:float=2.213 if xx<16. else 2.592
			if i==0:
				for s in [[bottom,h,lower],[12.532,3.092,upper]]:
					var y:float=s[0]+s[1]*.5
					part(xx,y,.147,s[2]+.429,s[1]+.443,.221,shadow)
					part(xx,y,.199,s[2]+.377,s[1]+.37,.158,frame_white)
					part(xx,y,.184,s[2]+.041,s[1]+.022,.202,lime)
					for sg in [-1,1]:
						part(xx+sg*(s[2]*.5+.044),y,.327,.108,s[1]+.112,.235,frame_white if s[0]>11. else lime)
					part(xx,s[0]+s[1]+.044,.327,s[2]+.183,.123,.241,frame_white if s[0]>11. else lime)
					part(xx,s[0]-.067,.318,s[2]+.252,.082,.258,shadow)
					part(xx,s[0]-.011,.354,s[2]+.332,.058,.244,walnut)
				continue
			bay(xx,12.532,3.092,upper,false,i==1 or i==5)
			if i==9:
				# Secondary entry at the western end of the ramp.
				var foot:=5.079
				part(xx,foot+1.685,.187,1.876,3.763,.184,frame_white)
				part(xx,foot+1.719,.249,1.521,3.492,.145,walnut)
				part(xx,foot+2.812,.326,1.362,.876,.041,panes[0])
				for j in 3:part(xx+(j-1)*.321,foot+2.812,.369,.06,.923,.081,oak)
				for s in [-1,1]:
					part(xx+.347*s,foot+1.149,.322,.665,2.373,.088,oak)
					for j in 3:
						part(xx+.347*s,foot+.396+.763*j,.374,.548,.654,.044,walnut)
						part(xx+.347*s,foot+.396+.763*j,.402,.446,.559,.034,oak)
				part(xx+.144,foot+1.247,.456,.063,.361,.073,brass)
				part(xx,foot-.088,.273,1.755,.225,.514,sand)
			else:
				bay(xx,bottom,h,lower,true,false,true)
			if i==4:
				part(xx,6.982,.283,.694,.261,.084,black)
				for j in 7:part(xx+(j-3)*.094,6.982,.343,.018,.272,.038,walnut)
			if i==5:
				part(xx,5.739,.215,.539,.717,.196,shadow)
				part(xx,5.739,.324,.469,.644,.058,sand)
				part(xx+.169,5.76,.366,.022,.079,.047,walnut)
		lantern(.263,11.538)
		lantern(20.116,11.511)
		# Put the drains between adjacent bays, clear of the glass.
		for i in 3:
			var u:float=[7.403,22.*length/ceili(length/.782),32.459][i]
			var toe:float=6.982 if i==0 else (5.255 if i==1 else 5.051)
			part(u,toe+.112,.21,.171,.217,.364,walnut)
			part(u,(18.118+toe)*.5,.306,.122,18.118-toe,.114,walnut)
			for j in 6:part(u,7.33+j*1.854,.266,.155,.066,.247,black)

func lantern(x:float,sill:float):
	# A projecting iron bracket at the east corner and one beyond the drain.
	part(x,sill-.12,.324,.132,.59,.19,black)
	part(x,sill,.682,.075,.075,.923,black)
	part(x,sill-.23,.634,.064,.057,.612,black,.19)
	part(x,sill+.11,1.083,.116,.256,.113,black)
	for k in 6:
		var s:=float(k)/5.
		var size:=.213+.132*s
		part(x,sill+.285+.103*k,1.083,size,.119,size,frame_white)
		for a in [-1,1]:
			for b in [-1,1]:
				part(x+a*size*.5,sill+.285+.103*k,1.083+b*size*.5,.029,.127,.032,black)
	for k in 4:
		part(x,sill+.872+.054*k,1.083,.496-.11*k,.068,.496-.11*k,black)
	part(x,sill+.222,1.083,.304,.062,.295,black)
	part(x,sill+1.116,1.083,.068,.177,.067,black)

func entrance():
	var x:=6.861
	var y:=7.191
	part(x,y+1.476,.198,1.881,3.174,.268,lime)
	part(x,y+1.412,.306,1.643,2.941,.148,walnut)
	part(x,y+1.382,.361,1.48,2.714,.146,oak)
	for s in [-1,1]:
		for row in 2:
			var h:float=.583 if row==0 else 1.753
			part(x+.349*s,y+.484+row*1.132,.444,.496,h,.036,walnut)
			part(x+.349*s,y+.484+row*1.132,.46,.401,h-.086,.034,oak)
		part(x+.714*s,y+1.431,.402,.138,2.903,.184,shadow)
		part(x+.548*s,y+1.395,.475,.062,2.492,.042,amber)
	part(x,y+1.377,.467,.065,2.809,.054,walnut)
	part(x+.186,y+1.219,.493,.063,.425,.049,brass)
	part(x+.187,y+1.222,.539,.026,.256,.077,brass)
	part(x,y-.051,.254,1.883,.147,.557,sand)
	var sill=city.barrier(origin+frame*Vector3(x,y-.094,.249),Vector3(1.881,.229,.54))
	sill.rotation.y=yaw
	part(x,y+2.783,.364,1.525,.129,.15,walnut)
	for j in 19:
		var theta:float=PI*(j+.5)/19.
		var xx:float=x+.732*cos(theta)
		var yy:float=y+2.811+.583*sin(theta)
		part(xx,yy,.357,.144,.171,.172,shadow,-theta)
		var t:float=(j+.5)/19.*2.-1.
		var h:float=.586*sqrt(1.-t*t)
		part(x+t*.714,y+2.821+h*.5,.327,.079,h,.052,black)
	for j in 7:
		var v:float=(j-3)*.307
		part(x+.341*sin(v),y+2.812+.241*cos(v),.382,.022,.591,.027,brass,-v)
	for sign in [[5.146,9.083,.591,.598],[8.332,8.886,.586,.431]]:
		part(sign[0],sign[1],.321,sign[2],sign[3],.157,brass if sign[0]<6. else board)
		part(sign[0],sign[1],.401,sign[2]-.064,sign[3]-.062,.026,black)
		for j in 4:part(sign[0],sign[1]-.064+j*.051,.417,.33-j*.032,.012,.014,amber)
	part(5.169,9.534,.293,.154,.197,.279,black)
	paint("6",8.342,9.261,.401,.154,Color("3c3030"))

func window():
	var x:=11.222
	part(x,9.328,.178,4.721,3.985,.274,walnut)
	part(x,9.336,.327,4.516,3.816,.066,black)
	part(x,8.774,.376,4.431,2.636,.054,panes[1])
	for s in [-1,1]:part(x+.856*s,8.777,.438,.073,2.698,.091,walnut)
	for j in 4:
		part(x,7.632+.465*j,.42,4.367,.044,.138,oak)
		for k in 13:
			var xx:=x-2.+k*.332
			if absf(absf(xx-x)-.856)<.108:continue
			var h:=.205+.038*posmod((k*11+j*7),5)
			var tint:=Color(["836642","c38a53","5f4942","ad9d83","704937","536067","9f4e35"][posmod(k*7+j*11+k*k,7)])
			part(xx,7.652+j*.465+h*.5,.453,.218,h,.057,panel,0.,tint)
			part(xx,7.652+j*.465+h*.748,.489,.144,.031,.019,panel,0.,Color("d3c7b1"))
	part(x,10.634,.432,4.67,1.104,.233,sign_ink)
	for s in [-1,1]:
		part(x,10.634+s*.486,.556,4.544,.029,.041,board)
		part(x+s*2.252,10.634,.556,.028,.991,.041,board)
	part(x+.766,10.635,.559,.034,.963,.039,board)
	paint("DOM DOBREJ",x-.717,10.819,.586,.277,Color("f9f3db"))
	paint("KSIĄŻKI",x-.717,10.448,.587,.284,Color("f9f3db"))
	paint("BIBLOS",x+1.526,10.714,.587,.214,Color("fff7dd"))
	paint("TARNÓW",x+1.526,10.441,.587,.103,Color("edd99d"))
	part(x,11.219,.417,4.758,.075,.447,awning)

func build(env):
	city=env
	lime=city.material("eed697",.868)
	sand=city.material("918373",.841)
	shadow=city.material("ae9b7c",.824)
	frame_white=city.material("eee9dd",.835)
	oak=city.material("723e25",.516)
	walnut=city.material("402b21",.54)
	black=city.material("27231f",.514,.54)
	brass=city.material("af9256",.39,.613)
	amber=city.material("9d653a",.51)
	board=city.material("d0caab",.664)
	awning=city.material("625e59",.686,.49)
	sign_ink=city.material("254f7d",.687)
	panel=city.material("ffffff",.742)
	for hot in [false,true]:
		var mat:=ShaderMaterial.new()
		mat.shader=preload("res://v660/panes.gdshader")
		mat.set_shader_parameter("warm",hot)
		mat.set_shader_parameter("powder",city.a.detail.fields.powder)
		city.panes.append(mat)
		panes.append(mat)
	var corner:=Vector2(143.070404,-119.413162)
	return_wall(Vector2(143.535995,-105.133003),corner,true)
	entrance()
	window()
	return_wall(corner,Vector2(110.645,-124.788),false)
	_roof()
	print("D718_BIBLOS ",5," east bays, 10 northern bays")
# Standing seam finish over the surveyed hipped shell, with winter
# coverage evaluated in world space so the triangular facets share snow.
func _roof():
	var wall:MeshInstance3D=city.get_parent().get_node("approaches/A486 Plac Katedralny 6")
	var copper:=ShaderMaterial.new()
	copper.shader=Shader.new()
	copper.shader.code="""shader_type spatial;
render_mode cull_disabled;
uniform sampler2D powder : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool winter = true;
varying vec3 world_p;
varying vec3 up;
void vertex() {
	world_p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	up=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	vec4 patina=texture(powder,world_p.xz/7.6);
	vec3 axis=normalize(vec3(up.z+.00001,0.,-up.x));
	float u=dot(world_p,axis)/.636;
	float edge=abs(fract(u)-.5);
	float ridge=1.-smoothstep(.007,.024+min(.071,fwidth(u)),edge);
	float relief=1.-smoothstep(.067,.37,fwidth(u));
	float tint=.026*sin(3.2*floor(u));
	vec3 sheet=vec3(.367,.096,.065)*(.746+.31*patina.a+.15*patina.b+tint);
	sheet*=1.-ridge*.49*relief;
	float snow=winter?smoothstep(.15,.83,.393+patina.a*.24+patina.b*.33-.12*ridge*relief):0.;
	ALBEDO=mix(sheet,vec3(.66,.728,.795)*(.78+.27*patina.b),snow);
	ROUGHNESS=mix(.493,.918,snow);
	METALLIC=.308*(1.-snow);
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*axis*sign(fract(u)-.5)*.49*relief*ridge);
}"""
	copper.set_shader_parameter("powder",city.a.detail.fields.powder)
	for j in wall.mesh.get_surface_count():
		var mat:Material=wall.mesh.surface_get_material(j)
		if mat and mat.resource_name=="red roof":wall.set_surface_override_material(j,copper)
	city.roof_materials.append(copper)
	var brick=city.material("904b3b",.847)
	var tile=city.material("ad5540",.544,.26)
	var lead=city.material("514746",.593,.46)
	yaw=atan2(14.280159,.465591)
	frame=Basis(Vector3.UP,yaw)
	origin=Vector3(143.535995,0.,-105.133003)
	for item in [[8.835,5.474,23.748,1.123],[2.329,5.123,23.164,.819]]:
		var x:float=item[0]
		var y:float=item[2]
		var z:float=-item[1]
		var w:float=item[3]
		part(x,y-1.566,z,w,3.132,.641,brick)
		part(x,y-.296,z,w+.077,.163,.691,tile)
		part(x,y-.088,z,w+.179,.186,.755,lead)
		for j in 2:
			part(x-w*.234+j*w*.468,y-.621,z+.326,w*.292,.239,.045,black)
			part(x-w*.234+j*w*.468,y+.012,z,w*.306,.039,.384,black)
	# Ribbed copper cover around each arched loft light. The flashing
	# returns into the sloped eaves, instead of leaving a gap at the rear.
	for x in [3.121,8.982]:
		var sill:float=20.298 if x<5. else 20.411
		for i in 12:
			var angle:float=(float(i)+.5)*PI/12.
			part(x+.528*cos(angle),sill+.512*sin(angle),-2.926,.158,.061,1.178,tile,angle+PI*.5)
			var dx:float=(float(i)+.5)/6.-1.
			var rise:float=.515*sqrt(1.-dx*dx)
			part(x+.529*dx,sill+rise*.5-.186,-2.841,.091,rise+.373,.955,lead)
		part(x,sill+.098,-2.343,.427,.25,.057,black)
		part(x,sill+.089,-2.299,.037,.232,.053,walnut)
