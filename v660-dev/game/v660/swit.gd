extends RefCounted
# DH Świt, GUGiK 1263 DE03. Geometry relative to the centre of the Krakowska frontage.
# Reference photography by K. Krasny, Architektura-Murator (2026), used for observation only.
const Geometry=preload("res://v660/models.gd")
const CREAM=Color(.861,.831,.728)
const CARAMEL=Color(.77,.574,.296)
const GOLD=Color(.959,.768,.409)
const BRONZE=Color(.379,.287,.262)
const LILAC=Color(.686,.682,.751)
const FRAME=Color(.143,.132,.147)
const GLINT=Color(.454,.532,.594)
const INK=Color(.105,.135,.343)
const SIGN=Color(.949,.909,.828)
const WHITE=Color(.96,.975,.989)
const SNOW=Color(.862,.9,.935)
const RUSSET=Color(.594,.303,.15)
const SIDES=[-1.,1.]
var m=Geometry.new()
var root:Node3D
var matrix=Transform3D.IDENTITY
var rng=RandomNumberGenerator.new()

static func build(parent:Node3D):
 var mesh=new()
 mesh.install(parent)
 if parent.has_method("terrain"):
  mesh.restore_approach(parent)

func block(x:float,y:float,z:float,b:float,h:float,d:float,color:Color,kind:int=1,axis:Basis=Basis.IDENTITY):
 m.box(matrix*Vector3(x,y,z),Vector3(b,h,d),color,kind,0.,matrix.basis*axis)

func rod(p:Vector3,q:Vector3,r:float,color:Color,kind:int=1,n:int=8):
 m.tube(matrix*p,matrix*q,r,color,kind,n)

func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,out:Vector3,color:Color,kind:int=1):
 m.layer(kind).quad(matrix*a,matrix*b,matrix*c,matrix*d,matrix.basis*out,color)

func label(x:float,y:float,z:float,word:String,height:float,width:float,tint:Color):
 var txt=Label3D.new()
 txt.text=word
 txt.font_size=112
 txt.outline_size=0
 txt.modulate=tint
 txt.pixel_size=height/82.
 txt.double_sided=false
 txt.shaded=false
 txt.visibility_range_end=98.
 root.add_child(txt)
 var font=ThemeDB.fallback_font
 var extent=font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,112).x*txt.pixel_size
 txt.transform=matrix*Transform3D(Basis.IDENTITY.scaled(Vector3(width/maxf(.1,extent),1.,1.)),Vector3(x,y,z))

func solid(p:Vector3,size:Vector3,axis:Basis=Basis.IDENTITY):
 var body=StaticBody3D.new()
 body.transform=Transform3D(axis,p)
 var col=CollisionShape3D.new()
 var shape=BoxShape3D.new()
 shape.size=size
 col.shape=shape
 body.add_child(col)
 root.add_child(body)
 return body

func install(parent:Node3D):
 root=Node3D.new()
 root.name="DH_Swit_DE03"
 root.position=Vector3(-541.515,-12.28,236.555)
 root.rotation.y=.01818
 parent.add_child(root)
 rng.seed=1263650
 m.group="Podium"
 frontage()
 m.group="Logo"
 sunrise()
 m.group="Roof"
 panels()
 m.group="Service"
 sides()
 m.group="Forecourt"
 plaza()
 forecourt_details()
 m.group="Context"
 service_context()
 var meshes=m.bake()
 for group in meshes:
  var part=MeshInstance3D.new()
  part.mesh=meshes[group]
  if group in ["Podium","Service","Context","Survey_E191"]:
   for index in part.mesh.get_surface_count():
    if part.mesh.surface_get_material(index)==Geometry._material(1):
     var aged=ShaderMaterial.new()
     var shader=Shader.new()
     shader.code="""
shader_type spatial;
varying vec3 local;
void vertex(){local=VERTEX;}
float hash3(vec3 p){
 p=fract(p*0.1031);
 p+=dot(p,p.yzx+33.33);
 return fract((p.x+p.y)*p.z);
}
float mottling(vec3 p){
 vec3 cell=floor(p);
 vec3 d=fract(p);
 d=d*d*(3.-2.*d);
 return mix(mix(mix(hash3(cell), hash3(cell+vec3(1.,0.,0.)), d.x),
 mix(hash3(cell+vec3(0.,1.,0.)),hash3(cell+vec3(1.,1.,0.)),d.x),d.y),
 mix(mix(hash3(cell+vec3(0.,0.,1.)),hash3(cell+vec3(1.,0.,1.)),d.x),
 mix(hash3(cell+vec3(0.,1.,1.)),hash3(cell+vec3(1.)),d.x),d.y),d.z);
}
void fragment(){
 vec3 raw=mix(COLOR.rgb/12.92,pow((COLOR.rgb+0.055)/1.055,vec3(2.4)),step(vec3(0.04045),COLOR.rgb));
 float dirt=mottling(local*vec3(9.,0.53,7.));
 float grain=mottling(local*36.);
 float streaks=smoothstep(.35,.91,dirt)*smoothstep(8.,14.7,local.y);
 float soot=1.-smoothstep(.2,1.56,local.y);
 ALBEDO=raw*(1.008+0.112*(grain-.5)-.239*streaks-.133*soot);
 ROUGHNESS=.766+.124*grain;
}
"""
     aged.shader=shader
     part.set_surface_override_material(index,aged)
  part.name=group
  part.visibility_range_end=108. if group in ["Forecourt","Logo"] else 220.
  root.add_child(part)
  if group=="Spruce" and parent.has_node("WinterTrees"):
   var garden=parent.get_node("WinterTrees")
   garden.original.append(part)
   part.visible=garden.previous!=2


func ribbon(width:float,count:int,background:float):
 var pitch=width/count
 block(0.,7.594,background+.04,width,1.336,.08,FRAME)
 for j in count:
  var cx=-width*.5+pitch*(j+.5)
  block(cx,7.596,background+.088,pitch-.069,1.054,.031,GLINT.darkened(.16+.27*rng.randf()),0)
  block(cx+pitch*.5,7.596,background+.141,.065,1.22,.143,FRAME,2)
  if j%4==0:
   block(cx+pitch*.5,7.628,background+.314,.046,1.187,.49,FRAME,2)
 for y in [7.03,8.178]:block(0.,y,background+.158,width,.092,.146,FRAME,2)

func fascia(width:float,depth:float,cap:float,tiles:int):
 var span=width+depth*.56
 block(0.,5.332,depth*.50,width,2.790,depth,BRONZE)
 block(0.,6.863,depth*.50,width,.286,depth,CARAMEL)
 block(0.,7.017,depth*.50,width+.034,.055,depth+.043,FRAME,2)
 block(0.,3.921,depth*.50,width,.061,depth+.027,BRONZE.darkened(.36))
 block(0.,8.581,depth*.50,span,.749,depth,CARAMEL)
 block(0.,9.193,depth*.49,span,.501,depth,GOLD)
 block(0.,9.661,depth*.48,span,.462,depth,Color(.88,.757,.519))
 block(0.,(cap+9.883)*.5,depth*.47,span,cap-9.883,depth,CREAM)
 block(0.,cap,depth*.5,span+.103,.137,depth+.135,BRONZE.darkened(.45),2)
 block(0.,cap+.087,depth*.5,span+.088,.049,depth+.125,SNOW,6)
 for i in tiles:
  block(-width*.5+2.03+i*1.713,cap-.894,depth*.978,.773,.773,.035,Color(.50,.615,.711))
 # Joint lines and weathering below the sheet metal coping.
 for j in int(width*1.3):
  var height=rng.randf_range(.148,1.941)
  block(rng.randf_range(-width*.49,width*.49),cap-height*.5-.084,depth*.972,rng.randf_range(.012,.051),height,.007,CREAM.darkened(.034+.091*rng.randf()))
 for j in range(1,int(width/3.)):
  block(-width*.5+3.*j,(cap+9.883)*.5,depth*.973,.010,cap-10.,.013,CREAM.darkened(.084))

func frontage():
 fascia(30.21,1.186,14.78,6)
 ribbon(29.59,29,.036)
 block(0.,1.992,.029,30.23,3.985,.087,FRAME)
 block(0.,.291,.167,30.28,.573,.338,BRONZE.darkened(.28))
 var pitch=30.12/27.
 for j in 27:
  var x=-15.06+pitch*(j+.5)
  var door=j in [18,19,20]
  var room=j in [4,5,6,7,8,9,10,11,12,23,24,25,26]
  block(x,3.345,.128,pitch-.048,1.01,.066,GLINT.darkened(.2+.26*rng.randf()),0)
  if door:
   block(x,1.623,.096,pitch-.064,2.478,.062,Color(.419,.355,.286))
   block(x+.196,1.631,.121,.081,2.335,.042,FRAME)
   block(x+.064,1.932,.152,pitch-.115,.039,.043,CARAMEL)
   block(x,1.623,.186,pitch-.064,2.478,.032,Color(.204,.289,.355,.52),3)
   block(x,1.575,.221,pitch-.096,.083,.01,SIGN)
   if j==19:
    block(x,1.985,.223,.604,.289,.034,INK)
    label(x,1.985,.246,"ŚWIT",.136,.439,SIGN)
   block(x,2.72,.167,pitch-.098,.041,.067,WHITE,4)
   for s in SIDES:
    var px=x+s*.451
    rod(Vector3(px,1.218,.27),Vector3(px,1.787,.27),.016,GLINT,2)
   block(x,1.521,.167,pitch,.033,.036,GOLD)
  elif room:
   block(x,1.637,.113,pitch-.042,2.363,.062,Color(.898,.823,.689))
   var shelves=3+j%3
   for k in shelves:
    var yy=.668+k*(1.949/shelves)
    block(x,yy,.182,pitch-.06,.045,.099,BRONZE)
    for obj in 6:
     if rng.randf()<.19:continue
     var tint=[WHITE,BRONZE,CARAMEL,LILAC,INK,RUSSET][rng.randi_range(0,5)]
     var px=x-.398+obj*.152
     var height=rng.randf_range(.118,1.366/shelves)
     if j%2==0:
      rod(Vector3(px,yy,.187),Vector3(px,yy+height,.187),.043,tint)
      rod(Vector3(px,yy+height,.187),Vector3(px,yy+height+.046,.187),.024,FRAME,2)
     else:block(px,yy+.023+height*.5,.187,.131,height,.081,tint)
   block(x,1.66,.25,pitch-.073,2.326,.023,Color(.393,.471,.501,.493),3)
   block(x,2.736,.211,pitch*.714,.034,.064,WHITE,4)
  else:
   block(x,1.646,.155,pitch-.06,2.33,.092,CREAM)
  if j in [2,3,7,10,16,21,22,25]:
   var palette=[Color(.561,.119,.076),INK,Color(.225,.384,.296),BRONZE]
   block(x,1.653,.277,.756,1.128,.021,palette[j%4])
   var copy=["ŚWIT","MODA","KAWA","URODA"][j%4]
   label(x,1.891,.297,copy,.137,.58,SIGN)
   rod(Vector3(x,1.462,.283),Vector3(x,1.462,.307),.184,CREAM,1,18)
   label(x,1.461,.318,"✶",.139,.182,CARAMEL)
  block(x+pitch*.5,2.16,.272,.058,3.496,.104,FRAME,2)
 for h in [.479,2.848,3.881]:block(0.,h,.25,30.24,.088,.128,FRAME,2)
 for s in SIDES:
  block(15.01*s,1.97,.227,.294,3.93,.464,BRONZE)
  rod(Vector3(s*14.919,.022,.523),Vector3(s*14.919,3.907,.523),.065,GLINT,2)
 for j in 12:
  block(-13.748+j*2.502,3.881,.743,.201,.026,.153,WHITE,4)
 for r in [[-9.809,9.754,WHITE,"ROSSMANN",Color(.641,.058,.103),1.346],[-3.544,2.447,SIGN,"APTEKA",Color(.062,.352,.214),.426],[-.936,2.554,WHITE,"LOTTO",Color(.044,.211,.436),.702],[1.821,2.706,Color(.268,.187,.277),"salon\ngier",WHITE,.671],[5.789,5.117,Color(.073,.092,.132),"Netto",Color(.996,.866,.217),.956],[11.552,5.947,Color(.158,.086,.211),"PLAY",WHITE,.942]]:
  var x=r[0]
  var width=r[1]
  block(x,5.373,1.209,width,2.079,.077,FRAME,2)
  block(x,5.373,1.268,width-.064,2.021,.067,r[2])
  if r[3].begins_with("salon"):
   label(x,5.706,1.318,"salon",.501,1.713,WHITE)
   label(x,5.038,1.318,"gier",.504,1.163,WHITE)
  else:label(x,5.373,1.318,r[3],r[5],width*(.637 if r[3]=="LOTTO" else .895),r[4])
 block(6.76,3.274,.317,2.541,.711,.154,Color(.111,.14,.195))
 label(6.76,3.274,.402,"WEJŚCIE",.361,2.152,WHITE)
 solid(Vector3(0.,1.989,.144),Vector3(30.25,4.0,.38))

func ink_curve(points:Array,radius:float):
 var line=Curve2D.new()
 for j in points.size():
  var p=Vector2(points[j][0],points[j][1])
  var a=points[maxi(j-1,0)]
  var b=points[mini(j+1,points.size()-1)]
  var tangent=Vector2(b[0]-a[0],b[1]-a[1])*.149
  line.add_point(p,-tangent,tangent)
 var samples=line.tessellate_even_length(6,.097)
 for k in samples.size()-1:
  var p=samples[k]
  var q=samples[k+1]
  var tangent=(q-p).normalized()*.012
  rod(Vector3(p.x-tangent.x,p.y-tangent.y,1.433),Vector3(q.x+tangent.x,q.y+tangent.y,1.433),radius,INK,0,10)

func sunrise():
 var center=Vector3(5.971,10.031,1.194)
 for j in 42:
  var t=j*PI/42.
  var u=(j+1)*PI/42.
  var p=center+Vector3(cos(t),sin(t),0.)*2.408
  var q=center+Vector3(cos(u),sin(u),0.)*2.408
  quad(center,p,q,center,Vector3.BACK,Color(.965,.616,.188))
 ink_curve([[3.91,12.549],[3.173,12.263],[2.688,11.791],[2.928,11.411],[3.764,10.976],[3.991,10.725],[3.628,10.464],[2.704,10.173]],.177)
 ink_curve([[3.387,12.916],[3.769,13.053],[4.231,13.306]],.116)
 ink_curve([[3.77,10.481],[4.608,11.095],[4.83,10.203],[5.406,10.608],[5.677,11.101],[5.579,10.174],[6.028,10.252],[6.612,10.853],[6.721,11.333]],.142)
 ink_curve([[6.494,10.302],[7.229,10.941],[7.653,10.46],[8.014,10.463],[8.852,11.006]],.157)
 ink_curve([[7.256,11.714],[7.639,11.971]],.179)
 ink_curve([[9.145,11.998],[8.828,11.178],[8.587,10.139],[8.932,10.189],[9.411,10.515]],.139)
 ink_curve([[8.128,11.692],[8.764,11.598],[9.382,11.667]],.137)
 for j in 31:
  var x=1.62+.284*j
  var yy=9.758+sin(j*PI/31.)*.209
  rod(Vector3(x,yy,1.182),Vector3(x+.284,9.758+sin((j+1)*PI/31.)*.209,1.182),.052,GLINT,0)


func panels():
 # GUGiK front slope rises from 217.23-217.44 to ridge 226.14.
 var slope=atan(.549)
 var tilt=Basis(Vector3.RIGHT,slope)
 for j in 7:
  var total=22-3*j
  for i in total:
   var x=(i-(total-1)*.5)*1.111
   var z=-1.944-j*1.728
   var y=15.129-.549*z+.0066*x
   block(x,y,z,1.083,.062,1.89,FRAME,2,tilt)
   block(x,y+.039,z+.021,1.058,.026,1.847,Color(.117,.163,.244).lightened(.041*rng.randf()),0,tilt)
   for n in 3:
    var t=(n-1)*.416
    block(x,y+.055-.549*t,z+.027+t,1.058,.011,.014,GLINT,2,tilt)
   block(x,y+.051,z+.027,.014,.017,1.843,GLINT,2,tilt)
   if (j*17+i)%5<2:block(x,y-.354,z+.788,1.076,.105,.157,SNOW,6,tilt)
  var e=(total*.5+.039)*1.111
  rod(Vector3(-e,14.618-.549*(-1.944-j*1.728)-e*.0066,-1.082-j*1.728),Vector3(e,14.618-.549*(-1.944-j*1.728)+e*.0066,-1.082-j*1.728),.037,GLINT,2)
 for s in SIDES:
  rod(Vector3(15.*s,15.021+.101*s,-.113),Vector3(.269,23.84,-15.86),.087,GLINT,2)
  block(15.234*s,14.735,.732,.623,.345,.821,CREAM)
  block(15.234*s,14.925,.732,.64,.053,.822,SNOW,6)
  block(13.13*s,17.146,-43.1,1.176,2.846,1.253,BRONZE)
  for step in 5:block(13.13*s,18.469+step*.09,-43.1,1.252,.064,1.349,FRAME,2)
  block(13.13*s,18.92,-43.1,1.285,.095,1.387,SNOW,6)

func span(start:Vector2,finish:Vector2,depth:float,cap:float,tiles:int,loading:bool):
 var delta=finish-start
 var width=delta.length()
 var base=(start+finish)*.5
 matrix=Transform3D(Basis(Vector3.UP,-delta.angle()),Vector3(base.x,0.,base.y))
 fascia(width,depth,cap,tiles)
 if loading:block(0.,3.694,depth*.5,width,.533,depth,BRONZE)
 ribbon(width,int(ceil(width/1.26)),.048)
 block(0.,1.992,.052,width,3.98,.166,FRAME)
 var count=maxi(1,int(round(width/3.84)))
 for j in count:
  var pitch=width/count
  var x=-width*.5+pitch*(j+.5)
  if loading:
   block(x,1.843,.163,pitch-.22,3.488,.139,Color(.203,.215,.257))
   for k in 21:
    block(x,.25+k*.147,.226,pitch-.252,.031,.051,GLINT,2)
   block(x+pitch*.493,3.279,depth*.475,.192,.189,depth*.945,GLINT,2)
   rod(Vector3(x+pitch*.493,.018,depth*.801),Vector3(x+pitch*.493,3.897,depth*.801),.196,Color(.265,.229,.362),1,15)
   block(x,3.88,depth*.494,1.062,.081,.192,WHITE,4)
  else:
   block(x,1.883,.169,pitch-.117,3.739,.151,LILAC)
   block(x,.401,.246,pitch-.081,.814,.039,BRONZE)
   if j%4==1:
    block(x,1.884,.314,1.963,2.654,.136,FRAME)
    for s in SIDES:
     block(x+.464*s,1.891,.386,.847,2.534,.064,GLINT,0)
     block(x+.126*s,1.683,.44,.036,.421,.052,WHITE,2)
    block(x,.529,.479,2.171,.153,.713,GLINT)
    block(x,3.319,.626,2.497,.089,.947,FRAME)
    block(x,3.262,.683,1.394,.036,.192,WHITE,4)
   if j%3==0:
    rod(Vector3(x,.0,.389),Vector3(x,3.883,.389),.084,GLINT,2)
 matrix=Transform3D.IDENTITY

func sides():
 span(Vector2(15.13,.91),Vector2(15.5,-46.48),.98,14.782,8,false)
 span(Vector2(15.5,-46.48),Vector2(8.42,-53.59),1.417,14.866,3,true)
 span(Vector2(8.42,-53.59),Vector2(5.42,-53.61),1.561,14.673,0,true)
 span(Vector2(-4.47,-54.71),Vector2(-15.18,-54.60),1.596,14.371,3,true)
 span(Vector2(-15.17,-54.62),Vector2(-15.76,-35.05),1.172,14.311,5,false)
 span(Vector2(-15.76,-35.05),Vector2(-22.27,-34.91),.901,14.384,2,false)
 span(Vector2(-22.27,-34.91),Vector2(-21.12,-21.37),.68,14.369,2,false)
 span(Vector2(-21.12,-21.37),Vector2(-15.04,-21.53),.53,14.341,0,false)
 span(Vector2(-15.04,-21.53),Vector2(-15.13,1.01),.81,14.78,5,false)
 var last=Vector3.ZERO
 for j in 29:
  var t=-.614+j*1.228/28.
  var arc=Vector3(.564+9.218*sin(t),0.,-47.51-9.218*cos(t))
  if j>0:
   for row in [[-.19,1.324,BRONZE],[1.324,12.137,LILAC],[12.137,12.82,CARAMEL],[12.82,13.292,GOLD],[13.292,13.68,CREAM],[13.68,13.78,FRAME]]:
    var p=Vector3.UP*row[0]
    var q=Vector3.UP*row[1]
    quad(last+p,last+q,arc+q,arc+p,Vector3.FORWARD,row[2])
   quad(last+Vector3.UP*13.78,Vector3(.564,13.78,-53.22),arc+Vector3.UP*13.78,last+Vector3.UP*13.78,Vector3.UP,SNOW,6)
  last=arc
 for s in SIDES:
  var x=.564+s*.933
  block(x,9.668,-56.811,1.347,4.274,.286,FRAME)
  for j in 34:
   block(x,7.698+j*.117,-56.984,1.227,.034,.169,GLINT,2,Basis(Vector3.RIGHT,-.31))
 rod(Vector3(.56,0.,-56.932),Vector3(.56,13.702,-56.932),.071,FRAME,2)
 for n in range(5):block(.56,1.036+2.882*n,-56.922,.231,.062,.214,GLINT,2)
 for i in 12:
  block(-10.512,.148+i*.053,-59.781+i*.272,4.42,.156+i*.106,.298,Color(.412,.406,.405))
 for s in SIDES:
  var x=-10.512+s*2.091
  rod(Vector3(x,1.217,-59.88),Vector3(x,1.816,-56.712),.051,GLINT,2)
  for j in 4:
   var p=Vector3(x,.171+j*.171,-59.851+j*1.035)
   rod(p,p+Vector3.UP*1.049,.045,GLINT,2)
 block(0.,-.178,-54.78,53.42,.372,32.567,Color(.343,.337,.33))
 solid(Vector3(0.,-.178,-54.78),Vector3(53.42,.372,32.567))
 # Keep the eastern service gate open for OSM footway 1036649386.
 for x in [-21.,-15.,-9.,-3.,3.,9.]:
  block(x,1.443,-70.812,6.014,2.941,.398,GLINT)
  block(x,2.971,-70.812,6.021,.151,.495,SNOW,6)
  block(x+2.782,1.453,-70.478,.284,3.019,.351,FRAME)
  for n in 14:
   block(x-2.833+.403*n,1.421,-70.584,.056,2.845,.102,GLINT.darkened(.26))
 solid(Vector3(-6.,1.489,-70.69),Vector3(36.11,3.031,.714))
 solid(Vector3(-10.512,.271,-58.43),Vector3(4.36,.511,3.35))


func plaza():
 var grade=Basis(Vector3.BACK,.0105)
 m.group="Apron"
 block(0.,.159,8.468,31.492,.176,16.911,Color(.421,.423,.419),1,grade)
 m.group="Forecourt"
 solid(Vector3(0.,.159,8.468),Vector3(31.492,.176,16.911),grade)
 for j in 42:
  var x=-15.214+j*.731
  block(x,.277+x*.0105,5.051,.706,.082,.177,GLINT)
  if absf(x)>4.:
   block(x,.315+x*.0105,5.036,.697,.023,.276,SNOW,6)
 # Paneled timber sales kiosk with a recessed display window.
 var previous_group=m.group
 m.group="Kiosk_1036649354"
 # OSM 1036649354. Recessed walls under the surveyed eaves.
 matrix=Transform3D(Basis(Vector3.UP,-.0048).scaled(Vector3(1.288,1.,1.469)),Vector3(3.794,.288,8.305))
 block(0.,1.293,0.,2.856,2.553,2.152,BRONZE)
 for j in 17:
  var shade=RUSSET.darkened(.015+.119*rng.randf())
  block(-.594,.086+j*.145,1.093,1.631,.139,.056,shade)
  for s in SIDES:block(1.438*s,.086+j*.145,0.,.046,.139,2.168,shade)
 block(.811,1.416,1.112,1.107,1.944,.112,FRAME)
 block(.811,1.416,1.176,1.008,1.809,.037,Color(.248,.273,.295),0)
 for j in 4:
  block(.811,.74+.386*j,1.209,1.047,.015,.022,GLINT,2)
  for k in 4:
   var leather=CREAM.darkened(.3*rng.randf())
   var hanger=.428+k*.247
   var shelf=.805+.386*j
   for foot in [-1,1]:
    var center=hanger+.049*foot
    var tilted=Basis(Vector3.BACK,-.127*foot)
    block(center,shelf+.038,1.221,.087,.191,.026,leather,1,tilted)
    block(center,shelf+.01,1.243,.068,.106,.023,FRAME,1,tilted)
    block(center+.005*foot,shelf+.081,1.261,.09,.084,.052,RUSSET.lightened(.11*k),1,tilted)
    block(center,shelf+.051,1.291,.092,.017,.024,CREAM,1,tilted)
 block(-.608,1.541,1.137,1.461,.713,.049,Color(.877,.688,.429))
 label(-.608,1.677,1.17,"PANTOFLE",.159,1.014,FRAME)
 label(-.608,1.429,1.17,"REGIONALNE",.147,1.228,FRAME)
 for s in SIDES:
  var axis=Basis(Vector3.RIGHT,s*.292)
  block(0.,2.731,.662*s,3.259,.141,1.429,FRAME,1,axis)
  block(0.,2.814,.662*s,3.278,.042,1.445,SNOW,6,axis)
  for j in 23:
   block(-1.551+j*.141,2.819,.662*s,.022,.051,1.449,GLINT,2,axis)
  rod(Vector3(-1.631,2.506,s*1.338),Vector3(1.631,2.506,s*1.338),.058,FRAME)
 matrix=Transform3D.IDENTITY
 m.group=previous_group
 solid(Vector3(3.794,1.635,8.305),Vector3(3.816,2.731,3.361))
 for x in [-10.859,11.31]:
  var ground=.245+.0105*x
  rod(Vector3(x,ground,4.677),Vector3(x,ground+3.478,4.677),.042,GLINT,2)
  block(x,ground+3.206,4.659,.69,.759,.044,WHITE)
  block(x,ground+3.206,4.697,.635,.707,.041,INK)
  label(x,ground+3.206,4.726,"P",.521,.319,WHITE)
  block(x,ground+2.641,4.693,.675,.268,.041,SIGN)
  label(x,ground+2.641,4.731,"KLIENCI",.079,.514,FRAME)
  solid(Vector3(x,ground+1.436,4.677),Vector3(.104,2.872,.102))
 var trunk=Vector3(-2.379,.239,4.165)
 block(trunk.x,.399,trunk.z,1.971,.351,1.964,Color(.472,.438,.433))
 block(trunk.x,.596,trunk.z,1.861,.054,1.857,SNOW,6)
 solid(Vector3(trunk.x,.396,trunk.z),Vector3(1.959,.352,1.964))
 solid(Vector3(trunk.x,3.37,trunk.z),Vector3(.474,6.441,.489))
 for j in 17:
  rod(trunk+Vector3.UP*j,trunk+Vector3.UP*(j+1),.212-.011*j,BRONZE,1,12)
 for x in [-10.54,5.967,12.328]:
  var spot=SpotLight3D.new()
  root.add_child(spot)
  spot.position=Vector3(x,7.263,2.046)
  spot.look_at(root.to_global(Vector3(x,11.419,1.203)))
  spot.spot_angle=53.
  spot.spot_range=8.
  spot.light_energy=3.68
  spot.light_color=Color(1.,.844,.682)
  spot.distance_fade_enabled=true
  spot.distance_fade_begin=48.
  spot.distance_fade_length=11.
  rod(Vector3(x,7.166,.053),Vector3(x,7.166,2.142),.031,FRAME,2)
  block(x,7.224,2.107,.306,.105,.224,FRAME,2)
  block(x,7.28,2.074,.243,.015,.175,WHITE,4)
 for x in [-7.8,6.173]:
  var glow=OmniLight3D.new()
  root.add_child(glow)
  glow.position=Vector3(x,2.794,1.371)
  glow.omni_range=5.508
  glow.light_color=Color(1.,.709,.453)
  glow.light_energy=2.803
  glow.distance_fade_enabled=true
  glow.distance_fade_begin=41.
  glow.distance_fade_length=14.
 m.group="Spruce"
 for tier in 34:
  var progress=tier/34.
  var center=trunk+Vector3.UP*(2.451+tier*.45)+Vector3(.126*sin(tier*.3),0.,.079*cos(tier*.296))
  var spread=1.986*(1.-pow(progress,2.31))*rng.randf_range(.932,1.125)
  for j in 12:
   var theta=j*PI/6.+tier*2.39+rng.randf_range(-.154,.154)
   var dir=Vector3(cos(theta),0.,sin(theta))
   var normal=dir.cross(Vector3.UP)
   var tip=center+dir*spread*rng.randf_range(.728,1.19)+Vector3.DOWN*(1.-progress)*rng.randf_range(.612,1.793)
   rod(center,tip,.024,BRONZE,1,4)
   for k in 8:
    var p=center.lerp(tip,k*.124)
    var q=p.lerp(tip,.721)+dir*.196
    var u=normal*spread*(.204-.015*k)*rng.randf_range(.781,1.255)
    var tail=Vector3.DOWN*(.048+spread*.149)*rng.randf_range(.682,1.231)
    var leaf=Color(.112,.233,.188).lightened(.112*rng.randf())
    for s in SIDES:
     var a=p+s*u+tail
     var b=p.lerp(q,.483)+s*u*.566+tail*.692
     quad(p,a,b,q,Vector3.UP,leaf)
     quad(p,a,b,q,Vector3.DOWN,leaf.darkened(.33))
     for needle in 3:
      var t0=needle/3.
      var node=a.lerp(b,t0)
      var end=a.lerp(b,t0+.33)
      var twig=node+dir*rng.randf_range(.104,.319)+tail*rng.randf_range(.46,1.136)+u*.159*s
      var hue=leaf.lightened(.247*rng.randf())
      quad(node,twig,end,node,Vector3.UP,hue)
      quad(node,twig,end,node,Vector3.DOWN,hue.darkened(.178))
     if k%4==0 and rng.randf()<.49:
      var t=Vector3.UP*.021
      quad(p+t,p.lerp(a,.578)+t,p.lerp(b,.623)+t,p.lerp(q,.719)+t,Vector3.UP,SNOW,6)

 m.group="Forecourt"

# Outdoor café tent and poster kiosk on the frontage. The sloped footprint
# follows terrain samples from Krakowska, with clear access to the car bays.
func forecourt_details():
 # OSM 1036649350. Panoramic café rotunda with a ring of glazing.
 var center=Vector3(-14.163,.057,10.974)
 var brown=Color(.164,.106,.102)
 for i in 28:
  var a=i*TAU/28.
  var b=(i+1)*TAU/28.
  var u=Vector3(cos(a),0.,sin(a))
  var v=Vector3(cos(b),0.,sin(b))
  var edge=center+u*4.391
  var next=center+v*4.391
  if i%2==0:rod(edge,edge+Vector3.UP*2.731,.052,brown)
  quad(edge,edge+Vector3.UP*2.713,next+Vector3.UP*2.713,next,u,Color(.219,.249,.255,.72),3)
  for y in [.365,1.598,2.699]:rod(edge+Vector3.UP*y,next+Vector3.UP*y,.038,brown)
  for j in 9:
   var t=j*PI/18.
   var r=(j+1)*PI/18.
   var p=center+Vector3.UP*(2.643+1.754*sin(t))
   var q=center+Vector3.UP*(2.643+1.754*sin(r))
   var z=4.567*cos(t)
   var zz=4.567*cos(r)
   var tint=SNOW if j>5 else brown.lightened(.011*(i%4))
   quad(p+z*u,p+z*v,q+zz*v,q+zz*u,u+Vector3.UP,tint)
   if i%4==0:rod(p+z*u,q+zz*u,.024,FRAME,2)
 for j in 5:
  var a=.1+j*PI*.191
  matrix=Transform3D(Basis(Vector3.UP,PI*.5-a),center+Vector3(cos(a),0.,sin(a))*4.404)
  label(0.,1.293,.022,"KAWA",.175,.855,SIGN)
  matrix=Transform3D.IDENTITY
 # Match the 28 actual glass panels. The outer plane follows each chord
 # and a shallow inward return covers the seams between adjacent boxes.
 for k in 28:
  var theta=(k+.5)*TAU/28.
  var dir=Vector3(cos(theta),0.,sin(theta))
  var p=center+dir*(4.391*cos(PI/28.)-.046)+Vector3.UP*1.358
  solid(p,Vector3(8.782*sin(PI/28.)+.008,2.753,.092),Basis(Vector3.UP,PI*.5-theta))
 for k in 9:
  var theta=k*TAU/9.
  var p=center+Vector3(sin(theta)*3.096,.0,cos(theta)*3.096)
  rod(p,p+Vector3.UP*.764,.043,FRAME,2)
  rod(p+Vector3.UP*.739,p+Vector3.UP*.809,.394,RUSSET,1,16)
  for s in SIDES:
   var seat=p+Vector3(cos(theta)*s,0.,-sin(theta)*s)*.636
   rod(seat,seat+Vector3.UP*.469,.077,FRAME,2)
   rod(seat+Vector3.UP*.421,seat+Vector3.UP*.502,.233,BRONZE,1,12)
 for y in [.017,.096,.159]:
  rod(center+Vector3.UP*(y-.132),center+Vector3.UP*y,4.418,GLINT,1,28)
 center=Vector3(3.802,.296,3.052)
 rod(center,center+Vector3.UP*3.614,.521,GLINT,2,24)
 rod(center+Vector3.UP*3.603,center+Vector3.UP*3.736,.728,Color(.632,.108,.086),0,24)
 for j in 16:
  var p=center+Vector3.UP*(3.73+j*.044)
  rod(p,p+Vector3.UP*.045,.595-sin(j*PI/32.)*.328,Color(.679,.139,.118),0,24)
 for j in 8:
  matrix=Transform3D(Basis(Vector3.UP,j*PI*.25),center)
  for k in 3:
   var y=.841+k*.919
   var tint=[INK,RUSSET,BRONZE,Color(.197,.359,.278)][(j+2*k)%4]
   block(0.,y,.529,.383,.831,.027,tint)
   block(0.,y-.208,.545,.382,.161,.021,GOLD)
   rod(Vector3(0.,y+.073,.543),Vector3(0.,y+.073,.551),.157,CREAM,1,14)
   if j in [0,1,7]:
    label(0.,y+.084,.563,["KINO","JAZZ","TEATR"][k],.066,.262,FRAME)
    label(0.,y-.207,.564,"TARNÓW",.051,.319,INK)
 matrix=Transform3D.IDENTITY
 solid(center+Vector3.UP*1.832,Vector3(.986,3.673,.987))
 for x in [-11.821,9.636]:
  var p=Vector3(x,.23+.0105*x,4.972)
  rod(p,p+Vector3.UP*5.511,.056,GLINT,2)
  rod(p+Vector3.UP*5.419,p+Vector3(0.,5.561,.551),.037,GLINT,2)
  block(x,p.y+5.556,5.614,.431,.129,.791,FRAME,2)
  block(x,p.y+5.49,5.614,.37,.056,.685,WHITE,4)
  solid(p+Vector3.UP*2.,Vector3(.114,4.,.114))
  for j in 9:
   var t=j/9.
   var u=(j+1)/9.
   rod(p+Vector3(0.,5.29-.261*sin(t*PI),-4.1*t),p+Vector3(0.,5.29-.261*sin(u*PI),-4.1*u),.011,FRAME)

# GUGiK faces of the neighbouring blocks. Facade layouts here are proxy
# details for context and need their own independent survey and acceptance.
func neighbor(a:Vector2,b:Vector2,storeys:int,bays:int,tint:Color,balconies:bool):
 var delta=b-a
 var width=delta.length()
 var base=(a+b)*.5
 matrix=Transform3D(Basis(Vector3.UP,-delta.angle()),Vector3(base.x,0.,base.y))
 var height=storeys*3.431+.182
 block(0.,height*.5-.24,.055,width,height+.48,.163,tint)
 # The full registered E191 mesh owns the collisions, including both long walls.
 # Door side from Powstańców Warszawy 6. The courtyard retains balconies.
 var yellow=Color("e9be55")
 var lead=Color("857b74")
 block(0.,1.911,.149,width,3.349,.106,yellow)
 block(0.,-.102,.163,width,1.327,.177,lead)
 for s in SIDES:rod(Vector3(s*(width*.5-.219),-.621,.353),Vector3(s*(width*.5-.219),height,.353),.071,RUSSET,2)
 block(0.,height,.178,width+.164,.166,.423,GLINT,2)
 for level in storeys:
  var y=1.946+level*3.431
  for j in bays:
   var x=width*((j+.5)/bays-.5)
   var open=balconies and j%4 in [1,2] and level>0
   var size=1.914 if open else 1.53
   var lit=rng.randf()<.276
   if not balconies and j in [3,8] and level>0:
    for side in SIDES:
     var sy=y-.478+side*.857
     block(x,sy,.207,1.788,.983,.226,lead)
     block(x,sy,.321,1.605,.844,.104,SIGN)
     block(x,sy,.392,1.481,.752,.073,GLINT,2)
     block(x,sy,.442,.057,.78,.073,SIGN)
     block(x,sy-.449,.441,1.851,.087,.262,BRONZE)
    continue
   if level==0 and j not in [3,8]:
    for s in SIDES:
     block(x+s*.398,.003,.302,.517,.498,.097,FRAME)
     block(x+s*.398,.003,.362,.424,.402,.043,GLINT,2)
   if not balconies and j in [1,2,4,7,9,11]:
    size=2.054
    block(x,y,.193,size+.514,2.214,.149,CREAM if level==0 else yellow)
   block(x,y,.252,size+.12,1.847,.13,FRAME)
   block(x,y,.315,size,1.763,.085,Color(.997,.711,.44) if lit else GLINT.darkened(.341*rng.randf()),0)
   if size>2.:
    for s in SIDES:block(x+s*size/6.,y,.381,.06,1.788,.062,SIGN)
   else:block(x,y,.381,.059,1.784,.053,SIGN)
   if level!=0 or j not in [3,8]:block(x,y-.931,.313,size+.211,.086,.311,SIGN)
   if lit:block(x,y+.701,.37,size*.761,.034,.027,WHITE,4)
   if m.group=="Survey_E191":
    # Recessed reveals, narrow vents and concrete balcony end returns.
    for s in SIDES:
     block(x+s*(size*.5+.057),y,.292,.107,1.862,.211,tint.lightened(.086))
    if balconies:block(x,y+.543,.387,size,.047,.061,FRAME)
    block(x,y+.972,.262,size+.349,.127,.317,tint.lightened(.118))
    if open:
     for k in 16:
      block(x+(k-7.5)*.164,y-.581,1.301,.029,.882,.042,tint.darkened(.29))
     block(x,y-.106,1.326,2.822,.059,.089,GLINT,2)
     block(x,y-1.153,1.236,2.779,.127,.201,tint.darkened(.35))
    elif level==0 and j in [3,8]:
     # Survey has the apartment plinth above the pavement at the store.
     var world_pos=root.transform*matrix*Vector3(x,0.,1.363)
     var street=root.get_parent().height(world_pos.x,world_pos.z)-root.position.y
     var steps=maxi(1,ceili(-street/.138))
     var rise=-street/steps
     var reach=steps*.31+.268
     for k in steps:
      var tread=.478+(steps-1-k)*.31
      var top=street+rise*(k+1)
      var slab=top-street+.183
      block(x,top-slab*.5,tread+.154,1.896,slab,.322,Color("696662"))
      block(x,top-.026,tread+.148,1.932,.057,.379,Color("b8b2a7"))
      for s in SIDES:
       block(x+s*.963,top+.036,tread+.158,.106,.161,.327,FRAME)
       block(x+s*.963,top+.126,tread+.158,.114,.027,.328,SNOW,6)
     block(x,-.119,.343,1.926,.237,.278,FRAME)
     var pitch=atan2(-street,reach)
     var slope=Basis(Vector3.RIGHT,pitch)
     solid(matrix*(Vector3(x,street*.5,.442+reach*.5)-slope.y*.087),Vector3(2.013,.177,reach/cos(pitch)),matrix.basis*slope)
     block(x,1.267,.373,1.454,2.537,.152,FRAME)
     for s in SIDES:
      block(x+s*.311,.265,.471,.569,.416,.055,GLINT,2)
      block(x+s*.311,.109,.503,.539,.106,.032,WHITE,2)
     block(x,1.45,.463,1.198,1.902,.074,GLINT,2)
     block(x,1.516,.514,.054,1.897,.038,SIGN)
     block(x+.453,1.331,.556,.036,.499,.077,WHITE,2)
     block(x,2.747,.802,2.077,.141,1.659,GLINT,2)
     block(x,2.823,.802,2.101,.061,1.661,SNOW,6)
     for s in SIDES:block(x+.896*s,2.509,.717,.049,.043,1.121,GLINT,2,Basis(Vector3.RIGHT,-.32))
     block(x,2.653,1.39,.687,.047,.119,WHITE,4)
   if open:
    block(x,y-1.144,.618,2.712,.171,1.221,CREAM)
    block(x,y-.591,1.227,2.716,.969,.119,tint.darkened(.201))
    block(x,y-.082,1.227,2.741,.054,.139,SNOW,6)
    for s in SIDES:block(x+1.291*s,y-.594,.618,.061,1.057,1.127,GLINT,2)
  if level==1:block(0.,y-1.762,.214,width,.113,.154,tint.darkened(.129))
 matrix=Transform3D.IDENTITY

func service_context():
 # DB2A, DE02 and E190 have walls and openings on the registered
 # footprints via courtyards.gd. Retain the two missing E191 elevations.
 m.group="Survey_E191"
 neighbor(Vector2(5.94,-125.75),Vector2(5.24,-82.92),5,13,Color("ece1c7"),true)
 neighbor(Vector2(15.2,-82.9),Vector2(15.98,-125.04),5,13,Color("ece1c7"),false)
 m.group="Context"
 # The surveyed DBDF / D8E7 yard follows native ground along way 926328141.
 block(-19.525,-.314,-9.434,9.279,.742,23.572,Color(.361,.352,.334))
 solid(Vector3(-19.525,-.314,-9.434),Vector3(9.279,.742,23.572))
 # Continuous crossfall between the service drive and the front apron.
 # OSM footway 1036649387 crosses the full width of this pavement.
 var slope=Basis(Vector3.BACK,.0089)
 block(-16.79,-.077,-9.45,3.54,.331,22.559,Color(.539,.527,.489),1,slope)
 solid(Vector3(-16.79,-.077,-9.45),Vector3(3.54,.331,22.559),slope)
 for j in 17:
  block(-16.79,.095,1.311-j*1.286,3.487,.015,.029,FRAME,1,slope)
 # The OSM street north of the loading apron follows the district surface.
 block(6.5,-.682,-42.181,81.,1.174,53.242,Color(.391,.386,.371))
 solid(Vector3(6.5,-.682,-42.181),Vector3(81.,1.174,53.242))
 # Provide a paved maintenance lane at the east doors.
 m.group="EastDrive"
 block(22.773,.279,-23.001,15.151,.531,46.84,Color(.321,.329,.344))
 solid(Vector3(22.773,.279,-23.001),Vector3(15.151,.531,46.84))
 # The public path (1036649397) is 33 cm below the apron, and
 # Powstańców Warszawy (190219820) up to 44 cm below. Blend both
 # with one continuous plane, letting its low end meet the camber.
 var run=6.4
 var rise=.47
 var slope_x=Basis(Vector3.RIGHT,-atan2(rise,run))
 var top=Vector3(24.447,.5445,-46.419)
 var span=Vector2(run,rise).length()
 var center=top+slope_x*Vector3(0.,-.094,-span*.5)
 var width=11.791
 block(center.x,center.y,center.z,width,.188,span,Color(.321,.329,.344),1,slope_x)
 solid(center,Vector3(width,.188,span),slope_x).name="SwitEastApron"
 m.group="Context"
 for j in range(1,8):
  var seam=top+slope_x*Vector3(4.488,.001,-span*j/8.)
  block(seam.x,seam.y,seam.z,2.802,.003,.012,FRAME,1,slope_x)
 solid(Vector3(16.942,.578,-22.),Vector3(3.12,.08,46.21))
 for j in 24:
  block(16.942,.578,.163-j*1.924,3.11,.079,1.904,Color(.462,.465,.471))
  block(18.488,.595,.163-j*1.924,.115,.104,1.892,GLINT,2)
  if j%2==0:block(27.319,.551,-.533-j*1.924,4.781,.011,.102,SIGN)
 for k in 3:
  var p=Vector3(19.121,.55,-6.27-k*15.)
  rod(p,p+Vector3.UP*5.619,.085,GLINT,2)
  block(p.x,6.113,p.z,.259,.166,1.347,FRAME)
  block(p.x,6.016,p.z,.226,.034,1.201,WHITE,4)
  solid(p+Vector3.UP*2.719,Vector3(.197,5.441,.197))
  var lamp=OmniLight3D.new()
  lamp.position=p+Vector3.UP*5.076
  lamp.light_energy=2.391
  lamp.light_color=Color(1.,.769,.51)
  lamp.omni_range=9.131
  lamp.distance_fade_enabled=true
  lamp.distance_fade_begin=37.
  root.add_child(lamp)
 for k in 8:
  var p=Vector3(-24.311+k*5.409,.141,-66.14)
  var height=rng.randf_range(3.7,6.7)
  rod(p,p+Vector3.UP*height,.169,BRONZE)
  for j in 19:
   var a=j*2.449+k*.291
   var base=p+Vector3.UP*(1.231+height*j*.037)
   var end=base+Vector3(cos(a)*rng.randf_range(.62,2.37),rng.randf_range(1.436,2.939),sin(a)*rng.randf_range(.793,2.237))
   rod(base,end,.047,BRONZE)
   for n in 3:
    var start=base.lerp(end,.391+n*.201)
    var end2=start+Vector3(cos(a+n)*rng.randf_range(.323,1.349),rng.randf_range(.584,1.91),sin(a+n)*rng.randf_range(.497,1.291))
    rod(start,end2,.018,BRONZE,1,5)
    for s in SIDES:
     var twig=end2+Vector3(cos(a+s)*.439,.496+.251*s,sin(a+s)*.459)
     rod(start.lerp(end2,.703),twig,.008,BRONZE,1,4)


# Retain the original triangulation and collision of the Krakowska forecourt.
# Sample the district carriageways directly in its existing ground material.
# No other mesh lies between the tyres and this surface.
# The forecourt slab has its original collision box and no extra overlay.
# Local x,z are measured in metres from the shopfront. The painted bays,
# tread masks and kerb line therefore rotate with the surveyed apron.
func apron_material(shared:ShaderMaterial):
 var out=ShaderMaterial.new()
 var shader=Shader.new()
 shader.code="""
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D slabs : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D stone : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D powder : filter_linear_mipmap_anisotropic,repeat_enable;
uniform bool winter=true;
uniform float water=.04;
varying vec2 p;
void vertex(){p=VERTEX.xz;}
float stripe(float d,float w,float pixel){
 return 1.-smoothstep(w-pixel,w+pixel,abs(d));
}
void fragment(){
 vec4 grain=texture(powder,p/4.8);
 vec4 sand=texture(powder,p/1.26);
 vec4 drift=texture(powder,mat2(vec2(.8,.6),vec2(-.6,.8))*p/12.6);
 float pixel=clamp(.65*max(length(dFdx(p)),length(dFdy(p))),.003,.26);
 float apron=1.-smoothstep(5.04-pixel,5.04+pixel,p.y);
 vec3 walk=texture(slabs,p/2.1).rgb;
 vec3 stoneband=texture(stone,p/2.3).rgb;
 vec3 bitumen=vec3(.078,.079,.081)*(.44+.26*grain.a+.24*drift.a+.55*sand.a+.14*grain.b);
 float seam=stripe(p.y-5.31,.24,pixel);
 vec3 base=mix(mix(bitumen,.65*stoneband,seam),walk,apron);
 float zone=stripe(p.y-8.287,2.435,pixel);
 float lines=stripe((fract((p.x+1.4095)/2.819+.5)-.5)*2.819,.041,pixel);
 lines*=zone*max(stripe(p.x+4.2285,3.146,pixel),stripe(p.x-9.8665,3.146,pixel));
 lines*=smoothstep(.15,.55,grain.a*.64+sand.a*.36);
 base=mix(base,vec3(.694,.667,.593),lines);
 float stalls=max(stripe(p.x+4.2285,2.918,.44),stripe(p.x-9.8665,2.918,.44));
 float ruts=stripe(abs((fract(p.x/2.819+.5)-.5)*2.819)-.777,.117,.086);
 ruts*=stalls*stripe(p.y-10.61,4.055,.33);
 ruts=max(ruts,stripe(abs(p.y-13.63)-.764,.145,.116));
 float pedestrian=max(stripe(p.x+8.38,1.04,.55),stripe(p.x-6.32,1.13,.53));
 float cleared=max(stripe(p.y-2.37,1.32,.56),pedestrian);
 float track=max(ruts,cleared);
 float drip=smoothstep(.243,1.717,p.y);
 float cover=winter?smoothstep(.205,.718,.555+1.545*(grain.a-.5)+1.126*(drift.a-.5)+.2*apron-.38*track):0.;
 cover*=drip*(1.-.535*lines)*(1.-.46*seam);
 float wet=water*(.72+.28*smoothstep(.29,.64,drift.a+.391*seam));
 float pool=wet*smoothstep(.588,.793,drift.a+.078*grain.a+.212*seam);
 base*=(1.-wet*.217-.125*pool)*(.918+.166*drift.a)*(1.-.112*ruts);
 ALBEDO=mix(base,vec3(.75,.81,.89)*(.94-.28*grain.b),cover);
 ROUGHNESS=mix(clamp(.685+.13*grain.a-.423*wet-.163*pool,.116,.919),.879,cover);
 vec2 slope=(grain.rg-.5)*.51+(drift.rg-.5)*.134+(sand.rg-.5)*.22;
 NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(-slope.x,0.,-slope.y)*(1.-.74*pool*(1.-cover)));
}
"""
 out.shader=shader
 for key in ["slabs","stone","powder"]:
  out.set_shader_parameter(key,shared.get_shader_parameter(key))
 return out

func restore_approach(district:Node3D):
 var distances=Image.create(811,701,false,Image.FORMAT_RG8)
 var data:PackedFloat32Array=district.get("data")
 var x0:int=district.get("X")
 var z0:int=district.get("Z")
 var row:int=district.get("W")
 for i in 701:
  for j in 811:
   var index=3*((i-96-z0)*row+j-800-x0)
   var paved=data[index+2]
   if paved<0.:paved=-1.-paved
   distances.set_pixel(j,i,Color(clampf(.5+.1*data[index+1],0.,1.),paved*.5,.0))
 var lanes=ImageTexture.create_from_image(distances)
 var shared:ShaderMaterial=district.get("mat")
 var shader=Shader.new()
 shader.code="""
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D distance_map : filter_linear,repeat_disable;
uniform sampler2D grass : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D slabs : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D stone : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D powder : filter_linear_mipmap_anisotropic,repeat_enable;
uniform vec3 tint;
uniform bool winter=true;
uniform bool road_mesh=false;
uniform bool footway=false;
uniform bool east_drive=false;
uniform float water=.04;
varying vec2 p;
varying vec2 stall;
void vertex(){
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
 stall=VERTEX.xz;
}
void fragment(){
 vec2 sample_point=(p+vec2(800.5,96.5))/vec2(811.,701.);
 vec2 field=texture(distance_map,sample_point).rg;
 float d=10.*(field.r-.5);
 float envelope=smoothstep(-799.,-792.,p.x)*(1.-smoothstep(-8.,8.,p.x))
   *smoothstep(-96.,-90.,p.y)*(1.-smoothstep(600.,604.,p.y));
 vec3 base=texture(grass,UV).rgb*tint;
 vec4 grain=texture(powder,p/4.8);
 vec4 drift=texture(powder,mat2(vec2(.8,.6),vec2(-.6,.8))*p/12.6);
 vec3 sidewalk=texture(slabs,p/2.1).rgb;
 vec3 blocks=texture(stone,p/2.8).rgb;
 vec3 asphalt=vec3(.066,.070,.075)*(.74+.52*grain.a);
 vec3 paving=mix(asphalt,blocks,smoothstep(.625,.875,field.g));
 float road=smoothstep(-.08,.12,d);
 float walk=road_mesh?1.:smoothstep(-1.86,-1.62,d);
 // Attached forecourt paving spans the distance-field gaps between the bus stop and the posts.
 float plaza=smoothstep(-562.,-558.,p.x)*(1.-smoothstep(-513.,-508.,p.x))*smoothstep(228.,232.,p.y)*(1.-smoothstep(257.,261.,p.y));
 walk=max(walk,plaza);
 base=mix(base,sidewalk*(.801+.349*drift.a),plaza);
 float joint=.5+.5*smoothstep(.02,.08,abs(d));
 vec3 ground=mix(base,mix(sidewalk,paving,road)*joint*(.81+.38*drift.a),walk);
 if(footway){
  road=0.;
  envelope=1.;
  ground=sidewalk*(.801+.349*drift.a)*vec3(.931,.925,.934);
 }
 float tracks=1.-smoothstep(.19,.42,abs(d-1.25));
 if(east_drive){
  // The sloped lip inherits the same world-space drift and tracks as
  // the existing road. Blend into two cleared tyre paths past the crest.
  float lane=smoothstep(-48.1,-43.6,stall.y)*(1.-smoothstep(-2.2,.39,stall.y));
  float axle=abs(stall.x-21.92-.26*sin(stall.y*.233));
  float wheel=1.-smoothstep(.105,.337,abs(axle-.793));
  float swept=(1.-smoothstep(1.42,2.38,axle))*.33;
  float bays=smoothstep(24.4,25.9,stall.x)*(1.-smoothstep(29.33,30.19,stall.x));
  float tread=abs(mod(stall.y+.533+1.924,3.848)-1.924);
  float turn=(1.-smoothstep(.136,.394,abs(tread-.784)))*bays;
  tracks=mix(tracks,max(max(wheel,swept),turn*.73),lane);
  road=mix(road,1.,lane);
  ground=mix(ground,asphalt*(.91+.18*drift.a-.087*tracks),lane);
 }
 float cover=winter?smoothstep(.18,.67,.40+1.6*(grain.a-.5)+1.2*(drift.a-.5)+.28*(1.-road)-.31*tracks):0.;
 float wet=water*(.713+.287*smoothstep(.33,.66,drift.a));
 float pool=wet*smoothstep(.579,.794,drift.a+.076*grain.a);
 ground*=1.-wet*.176-pool*.152;
 ground=mix(ground,vec3(.75,.81,.89)*(.94-.28*grain.b),cover);
 ALBEDO=mix(base,ground,envelope);
 ROUGHNESS=mix(.93,clamp(.671+.155*drift.a-.431*wet-.162*pool,.115,.925),envelope*(1.-cover));
 vec2 slope=((grain.rg-.5)*.49+(drift.rg-.5)*.13)*envelope;
 NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(-slope.x,0.,-slope.y));
}
"""
 var materials=[]
 for id in range(1,11):
  var old=district.get_parent().get_node_or_null("Krakowska/ground650650_%d"%id)
  if not old:continue
  var cover=ShaderMaterial.new()
  cover.shader=shader
  cover.set_shader_parameter("distance_map",lanes)
  for key in ["slabs","stone","powder"]:
   cover.set_shader_parameter(key,shared.get_shader_parameter(key))
  var source=old.mesh.surface_get_material(0)
  if source is BaseMaterial3D:
   cover.set_shader_parameter("grass",source.albedo_texture)
   var tone=source.albedo_color.srgb_to_linear()
   cover.set_shader_parameter("tint",Vector3(tone.r,tone.g,tone.b))
  else:
   cover.set_shader_parameter("tint",Vector3(.108,.139,.091))
  cover.set_shader_parameter("winter",district.get("winter"))
  apply_pavement(old,cover)
  materials.append(cover)
 if not materials.is_empty():
  var drive=materials[0].duplicate()
  drive.set_shader_parameter("road_mesh",true)
  drive.set_shader_parameter("east_drive",true)
  root.get_node("EastDrive").mesh.surface_set_material(0,drive)
  materials.append(drive)
  # The sidewalk and gardens share a single source surface. Keep their
  # individual weather materials separate across season changes.
  var walking=materials[0].duplicate()
  walking.set_shader_parameter("footway",true)
  materials.append(walking)
  for id in range(1,11):
   var pavement=district.get_parent().get_node_or_null("Krakowska/sidewalk650_%d"%id)
   if not pavement is MeshInstance3D:continue
   retint_grass(pavement,materials[0])
   if not pavement.has_meta("original_paving"):continue
   pavement.set_meta("district_road",true)
   pavement.mesh.surface_set_material(0,walking)
   for i in pavement.mesh.get_surface_count():
    pavement.set_surface_override_material(i,null)
  # The original asphalt uses the same road network, but the boundary of
  # its individual tiles must not become a hard cut in the winter cover.
  var asphalt=materials[0].duplicate()
  asphalt.set_shader_parameter("tint",Vector3(.069,.075,.082))
  asphalt.set_shader_parameter("road_mesh",true)
  materials.append(asphalt)
  for old in district.get_parent().get_node("Krakowska").find_children("asphalt650_*","MeshInstance3D",true,false):
   apply_pavement(old,asphalt)
  # west_dynamic ray at (-514.663, -11.864, 266.239) intersects a separate
  # inherited grass strip 25 mm above Public_336_672. Restrict its road
  # treatment to the measured tint and horizontal ground faces only.
  # A further three intersections show the same old ground continuing
  # across the sector seam at x=-518, and a bare path north of the church.
  for id in [1194,1195,1293,1294,1295,1494]:
   var strip=district.get_parent().get_node_or_null("Krakowska/render650_%d"%id)
   if strip is MeshInstance3D:retint_grass(strip,asphalt if id==1194 else materials[0],id)
 var apron=apron_material(shared)
 root.get_node("Apron").mesh.surface_set_material(0,apron)
 materials.append(apron)
 var absent=ShaderMaterial.new()
 var invisible=Shader.new()
 invisible.code="shader_type spatial;render_mode unshaded,shadows_disabled;void fragment(){discard;}"
 absent.shader=invisible
 var powder=[]
 for part in root.get_children():
  if part is MeshInstance3D:
   for i in part.mesh.get_surface_count():
    if part.mesh.surface_get_material(i)==Geometry._material(6):
     powder.append([part,i])
 var cached=[-1,-1.]
 var update=func():
  var winter=bool(district.get("winter"))
  var moisture=district.get("surface_water")
  if cached[0]==int(winter) and cached[1]==moisture:return
  for surface in materials:
   surface.set_shader_parameter("winter",winter)
   surface.set_shader_parameter("water",maxf(.04,moisture))
  if cached[0]!=int(winter):
   for patch in powder:
    patch[0].set_surface_override_material(patch[1],null if winter else absent)
  cached[0]=int(winter)
  cached[1]=moisture
 var sync=Timer.new()
 sync.wait_time=.03125
 sync.timeout.connect(update)
 update.call()
 root.add_child(sync)
 sync.start()


func retint_grass(pavement:MeshInstance3D,cover:ShaderMaterial,strip=0):
 # landscape650.py assigns the OSM garden material (#7a895f) to the same
 # mesh as pavement. Keep the original geometry, separate only this colour
 # inside the Krakowska forecourt, then share its surveyed winter road mask.
 var source=pavement.mesh
 if source.get_surface_count()!=1:return
 var arr=source.surface_get_arrays(0)
 var tints=arr[Mesh.ARRAY_COLOR]
 if tints==null:return
 var ink=Color("7a895f")
 if strip:ink=Color(.2157,.2,.1686) if strip==1494 else Color(.2627,.2863,.1843)
 if strip==1194:ink=Color(.1451,.1412,.1294)
 var linear=ink.srgb_to_linear()
 var vertices=arr[Mesh.ARRAY_VERTEX]
 var indices=arr[Mesh.ARRAY_INDEX]
 if indices==null or indices.is_empty():indices=PackedInt32Array(range(vertices.size()))
 var keep=PackedInt32Array()
 var garden=PackedInt32Array()
 for k in range(0,indices.size(),3):
  var match_grass=true
  for j in 3:
   var idx=indices[k+j]
   var p=pavement.global_transform*vertices[idx]
   if strip and (p.x< -621. or p.x> -471. or p.z<215. or p.z>334.):
    match_grass=false
    break
   if strip and (p.y< -13.1 or p.y> -10.6 or absf(arr[Mesh.ARRAY_NORMAL][idx].y)<.904):
    match_grass=false
    break
   var c:Color=tints[idx]
   var a=Vector3(c.r-ink.r,c.g-ink.g,c.b-ink.b)
   var b=Vector3(c.r-linear.r,c.g-linear.g,c.b-linear.b)
   if (strip and a.length_squared()>.00001) or minf(a.length_squared(),b.length_squared())>.000144:
    match_grass=false
    break
  var dst=garden if match_grass else keep
  for j in 3:dst.append(indices[k+j])
 print("SWIT_GARDEN ",pavement.name," ",garden.size()/3,"/",indices.size()/3)
 if garden.is_empty() or keep.is_empty():return
 var mesh=ArrayMesh.new()
 arr[Mesh.ARRAY_INDEX]=keep
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
 mesh.surface_set_material(0,pavement.get_active_material(0))
 arr[Mesh.ARRAY_INDEX]=garden
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
 mesh.surface_set_material(1,cover)
 # Keep the original buffers alive while the render server still has a
 # draw queued for the pre-split mesh.
 pavement.set_meta("original_paving",source)
 pavement.material_override=null
 pavement.mesh=mesh



func apply_pavement(mesh:MeshInstance3D,cover:ShaderMaterial):
 var replacement=ArrayMesh.new()
 var old=mesh.mesh
 for i in old.get_surface_count():
  replacement.add_surface_from_arrays(old.surface_get_primitive_type(i),old.surface_get_arrays(i))
  replacement.surface_set_material(i,cover)
 mesh.set_meta("original_paving",old)
 mesh.set_meta("district_road",true)
 mesh.material_override=null
 mesh.mesh=replacement
 for j in replacement.get_surface_count():mesh.set_surface_override_material(j,null)
