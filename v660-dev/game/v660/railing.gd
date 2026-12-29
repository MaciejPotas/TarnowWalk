extends RefCounted

# Local bronze ornaments face across the walkway. Shapes are modelled in metres.
const Model=preload("res://v660/models.gd")
const CAST=Color("7d6a57")
const TARNISH=Color("544c40")
const PATINA=Color("53635a")
const POLISH=Color("aa9068")
const RECESS=Color("2b251e")
var m=Model.new()
var turn=Basis.IDENTITY
var offset=Vector3.ZERO
func form(p,size,c,basis=Basis.IDENTITY):
 var part=m.layer(Model.METAL)
 var n=14
 for j in 9:
  var ring=[]
  for t in [j,j+1]:
   var phi=(t/9.-.5)*PI
   var row=[]
   for i in n:
    var angle=i*TAU/n
    var u=Vector3(cos(phi)*cos(angle),sin(phi),cos(phi)*sin(angle))
    var hammer=1.+.037*sin(31.*u.x+17.*u.y+5.*u.z)
    row.append([offset+turn*(p+basis*(size*u*hammer)),turn*basis*(u/size).normalized()])
   ring.append(row)
  for i in n:
   var a=ring[0][i]
   var b=ring[1][i]
   var q=ring[1][(i+1)%n]
   var r=ring[0][(i+1)%n]
   var normal=(a[1]+b[1]+q[1]+r[1]).normalized()
   part.quad(a[0],b[0],q[0],r[0],normal,c,[a[1],b[1],q[1],r[1]])
func stroke(a,b,width,col):
 m.tube(offset+turn*a,offset+turn*b,width,col,Model.METAL,9)
func arc(c,rx,ry,r,begin,span,col):
 var prev
 for j in 13:
  var a=begin+span*j/12.
  var p=c+Vector3(rx*cos(a),ry*sin(a),0.)
  if j:stroke(prev,p,r,col)
  prev=p
func mask(s):
 offset=Vector3(s*.195,.018,0.)
 turn=Basis(Vector3.UP,.242 if s<0. else -.793)*Basis(Vector3.BACK,.043*s)
 form(Vector3(0.,.078,0.),Vector3(.058,.096,.052),TARNISH)
 form(Vector3(0.,.162,0.),Vector3(.078,.059,.068),PATINA)
 for sign in [-1,1]:
  # Fluted drapery runs past the knees and curls under the rail.
  for j in 5:
   var flare=1.48 if s>0. and sign>0 else 1.
   var x=(j+.37)*.0171*sign*flare
   var z=.09-.036*(j/4.)*(j/4.)
   var fall=.119+.028*cos(1.7*j+s)
   var fold=Basis(Vector3.RIGHT,-.39)*Basis(Vector3.BACK,.099*sign*flare)
   form(Vector3(x,-.027,z),Vector3(.021,fall,.033),TARNISH if j%2 else CAST,fold)
   form(Vector3(x,.033,z*.56),Vector3(.024,.031,.067),CAST)
   form(Vector3(x,-.105,z+.043),Vector3(.019,.032,.031),PATINA)
  var elbow=Vector3(.077*sign,.087,.048)
  var hand=Vector3(.018*sign,.074+.006*sign,.103)
  for finger in 3:stroke(hand+Vector3(.002,.006*finger,.007),hand+Vector3(-.026*sign,.006*finger,.019),.004,POLISH)
  stroke(Vector3(.045*sign,.149,.006),elbow,.021,CAST)
  stroke(elbow,hand,.018,CAST)
  form(hand,Vector3(.021,.024,.021),POLISH)
 turn=turn*Basis(Vector3.UP,-s*.229)*Basis(Vector3.BACK,-.304 if s<0. else .114)
 var h=Vector3(0.,.258,.019)
 form(h,Vector3(.088,.098,.083),CAST)
 form(h+Vector3(0.,-.05,.038),Vector3(.065,.061,.061),CAST)
 form(h+Vector3(.001,-.003,.094),Vector3(.02,.031,.039),POLISH)
 for sign in [-1,1]:
  var eye=h+Vector3(.038*sign,.026,.076)
  form(eye,Vector3(.027,.027,.014),RECESS)
  form(eye+Vector3(0.,.001,.008),Vector3(.019,.017,.011),TARNISH)
  form(eye+Vector3(-s*.004,0.,.019),Vector3(.011,.013,.007),RECESS)
  arc(eye+Vector3(0.,.003,.006),.028,.028,.007,.13,2.85,CAST)
  form(h+Vector3(.083*sign,-.002,0.),Vector3(.021,.033,.019),TARNISH)
  arc(h+Vector3(.086*sign,0.,.016),.021,.028,.006,0.,TAU,CAST)
  form(h+Vector3(.044*sign,-.02,.067),Vector3(.03,.024,.021),CAST)
  if s<0.:arc(h+Vector3(.04*sign,-.042,.109),.041,.014,.009,-.2,PI+.5,TARNISH)
  else:
   for j in 3:arc(h+Vector3(.071*sign,-.031*j,.027),.028,.034,.012,-1.7,TAU-.35,CAST)
 form(h+Vector3(0.,-.057,.094),Vector3(.046,.015,.008),RECESS)
 arc(h+Vector3(0.,-.041,.102),.052,.032,.005,3.55,2.325,POLISH)
 for i in range(-3,4):
  var hair=h+Vector3(.022*i,.079-.003*i*i,.012)
  form(hair,Vector3(.023,.055,.057),TARNISH,Basis(Vector3.BACK,-.221*i))
  arc(hair+Vector3(0.,.01,.049),.015,.026,.006,.56,4.87,CAST)
func build(d,origin):
 m.group="BronzePair"
 mask(-1.)
 mask(1.)
 var ornament=m.bake()[m.group]
 var casting=ShaderMaterial.new()
 casting.shader=preload("res://v660/casting.gdshader")
 casting.set_shader_parameter("powder",d.a.detail.fields.powder)
 ornament.surface_set_material(0,casting)
 var statue=Model._add(d,m.group,ornament,46.)
 statue.position=origin+Vector3(1.065,1.109,.913)
 statue.rotation.y=-PI*.5
 statue.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 var light=OmniLight3D.new()
 light.position=statue.position+Vector3(-.69,.872,-.307)
 light.light_color=Color("fdd6aa")
 light.light_energy=.487
 light.omni_range=1.77
 light.distance_fade_enabled=true
 light.distance_fade_begin=27.
 d.add_child(light)
