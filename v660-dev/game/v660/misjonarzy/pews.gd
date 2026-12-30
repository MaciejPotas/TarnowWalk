extends Node3D
# Dark panelled backs, tall carved ends and two uninterrupted banks.
# M. Sztorc, tarnowskiekoscioly.net, tarnow_kosciol_misjonarzy18.jpg.
# Row spacing and the individual visitors are estimates.
const OAK = Color("603421")
const EDGE = Color("7b482b")
const DARK = Color("3c2119")
const COATS = ["283242","63333b","3c4843","4c3b39","293034","674a39","484457"]
const HAIR = ["322323","7c6756","b5aba1","4d3427","252120","96643e"]
const SCARVES = ["934840","746552","354658","887a69","524456"]
var batches = [[],[],[],[]]
var anchor = Vector3.ZERO

func part(kind:int, at:Vector3, size:Vector3, tint:Color, rot:=Basis.IDENTITY):
 batches[kind].append([Transform3D(rot.scaled_local(size*Vector3(.845,1,1)),at*Vector3(.845,1,1)+anchor),tint])

func beam(kind:int, a:Vector3, b:Vector3, w:float, tint:Color):
 var d=b-a
 part(kind,(a+b)*.5,Vector3(w,d.length(),w),tint,Basis(Quaternion(Vector3.UP,d.normalized())))

func wood(x,y,z,w,h,d,c:=OAK):
 part(0,Vector3(x,y,z),Vector3(w,h,d),c)

func rail():
 wood(0,.51,0,2.77,.84,.05)
 for y in [.11,.43,.84,.93]:
  wood(0,y,0,2.79,.055,.091,DARK)
  wood(0,y+.024,0,2.79,.018,.104,EDGE)
 wood(0,.978,0,2.8,.046,.16,EDGE)
 for x in [-1.34,-.67,0.,.67,1.34]:
  wood(x,.485,0,.063,.87,.084,DARK)
 for x in [-1.005,-.335,.335,1.005]:
  for y in [.27,.636]:
   wood(x,y,0,.525,.227,.063,EDGE)
   wood(x,y,0,.491,.198,.071,OAK)
 for side in [-1,1]:
  var x=side*1.37
  wood(x,.475,0,.089,.95,.199,DARK)
  wood(x,.082,0,.11,.14,.27,OAK)
  wood(x,.484,0,.105,.052,.25,EDGE)
  wood(x,.741,0,.098,.438,.17,OAK)
  wood(x,.952,0,.108,.053,.233,EDGE)
  for signum in [-1,1]:
   beam(0,Vector3(x,.961,.111*signum),Vector3(x,1.105,0),.074,EDGE)
   beam(0,Vector3(x,.929,.116*signum),Vector3(x,1.062,0),.068,DARK)
   var at=Vector3(x+side*.053,.502,.087*signum)
   beam(0,at,at+Vector3.UP*.343,.021,EDGE)
   beam(0,at+Vector3.UP*.338,Vector3(x+side*.053,.923,0),.021,EDGE)
   for k in 6:
    part(1,at+Vector3.UP*(.021+.019*k),Vector3(.026,.017,.024),DARK)
   for y in [.161,.776]:
    part(1,Vector3(x+side*.056,y,.042*signum),Vector3(.022,.022,.022),Color("b09062"))
   if side<0:continue
   for xx in [-1.005,-.335,.335,1.005]:
    for level in [.267,.637]:
     var foot=Vector3(xx+signum*.212,level-.079,.045)
     var tip=Vector3(xx,level+.098,.045)
     beam(0,foot,foot+Vector3.UP*.098,.017,DARK)
     var spring=foot+Vector3.UP*.097
     for i in range(1,6):
      var u=i*.2
      var point=spring.lerp(tip,u)+Vector3.UP*.016*sin(TAU*u)
      var prev=spring.lerp(tip,u-.2)+Vector3.UP*.016*sin(TAU*(u-.2))
      beam(0,prev,point,.019,DARK)
     var knot=Vector3(xx+signum*.141,level+.052,.043)
     for angle in [0.,TAU/3.,TAU*2./3.]:
      part(1,knot+Vector3(.018*cos(angle),.018*sin(angle),0),Vector3(.029,.031,.018),EDGE)
  for angle in [0.,TAU/3.,TAU*2./3.]:
   part(1,Vector3(x+side*.046,1.01+.031*cos(angle),.031*sin(angle)),Vector3(.02,.052,.052),DARK)
  for k in [-1,1]:
   beam(0,Vector3(x,.774,k*.064),Vector3(x,.865,0),.026,EDGE)
   wood(x,.659,k*.064,.106,.236,.024,EDGE)

func bench():
 for x in [-1.34,0.,1.34]:
  wood(x,.217,-.129,.066,.42,.33)
  wood(x,.047,-.134,.084,.085,.418,DARK)
  wood(x,.056,-.69,.06,.105,.16,DARK)
 wood(0,.424,-.213,2.76,.054,.369,EDGE)
 wood(0,.39,-.377,2.76,.029,.04,DARK)
 wood(0,.116,-.69,2.7,.045,.147,OAK)
 wood(0,.148,-.69,2.68,.027,.134,Color("552729"))
 for x in [-1.37,1.37]:
  wood(x,.32,-.206,.08,.56,.297,OAK)
  wood(x,.599,-.183,.097,.045,.367,EDGE)
  var face=x+.044*sign(x)
  for k in [-1,1]:
   var p=Vector3(face,.129,-.208+.104*k)
   beam(0,p,p+Vector3.UP*.247,.024,DARK)
   beam(0,p+Vector3.UP*.239,Vector3(face,.466,-.208),.023,DARK)
   for j in 3:
    part(1,Vector3(face,.37+j*.019,-.208+k*.021),Vector3(.027,.031,.028),EDGE)
  part(1,Vector3(x,.568,-.369),Vector3(.104,.126,.118),OAK)

func visitor(id:int):
 var coat=Color(COATS[id%COATS.size()])
 var hair=Color(HAIR[(id*5)%HAIR.size()])
 var skin=Color("dfad8c").darkened((id%4)*.045)
 var scarf=Color(SCARVES[id%SCARVES.size()])
 var pants=Color("29282c")
 var lift=.029*(id%5-2)
 var bow=.048*(id%4)
 var shoulder=Vector3(0,.942+lift,-.175-bow)
 var head=shoulder+Vector3(0,.17,-.045-bow*.25)
 var face=Basis(Vector3.UP,.085*(id%5-2))*Basis(Vector3.RIGHT,-.06-bow*2.)
 var hip=Vector3(0,.534,-.156)
 part(3,hip,Vector3(.402,.202,.275),coat)
 part(3,(hip+shoulder)*.5,Vector3(.407,.611+lift,.284),coat,Basis(Vector3.RIGHT,-bow*2.15))
 part(3,shoulder,Vector3(.459,.173,.238),coat)
 part(3,shoulder+Vector3(0,.056,-.015),Vector3(.281,.124,.258),scarf)
 part(3,head,Vector3(.174,.236,.204),skin,face)
 part(3,head+face*Vector3(0,.061,.013),Vector3(.19,.149,.209),hair,face)
 part(3,head+face*Vector3(0,.009,.061),Vector3(.182,.211,.125),hair,face)
 if id%3==1:
  part(3,head+face*Vector3(0,.042,.122),Vector3(.105,.092,.101),hair)
 part(3,head+face*Vector3(0,-.021,-.098),Vector3(.031,.047,.03),skin,face)
 part(3,head+face*Vector3(0,-.062,-.083),Vector3(.053,.006,.009),Color("8f574e"),face)
 for s in [-1,1]:
  part(3,head+face*Vector3(.083*s,-.013,.003),Vector3(.03,.055,.032),skin,face)
  part(3,head+face*Vector3(.035*s,.003,-.093),Vector3(.032,.008,.009),DARK,face)
  part(3,head+face*Vector3(.037*s,.027,-.091),Vector3(.045,.009,.01),hair,face)
  var knee=Vector3(.092*s,.502,-.514)
  var ankle=Vector3(.107*s,.102,-.475)
  beam(2,hip+Vector3(.091*s,0,0),knee,.154,pants)
  part(3,knee,Vector3(.155,.153,.151),pants)
  beam(2,knee,ankle,.126,pants)
  part(3,ankle+Vector3(0,-.04,-.055),Vector3(.126,.116,.242),Color("231e1d"))
  var arm=shoulder+Vector3(.192*s,-.013,.007)
  var elbow=Vector3(.212*s,.685,-.229-bow*.5)
  var hand=Vector3(.031*s,.628+(id%2)*.159,-.473)
  beam(2,arm,elbow,.126,coat)
  beam(2,elbow,hand,.107,coat)
  part(3,arm,Vector3(.136,.136,.135),coat)
  part(3,elbow,Vector3(.131,.128,.132),coat)
  part(3,hand+Vector3(0,.012,-.041),Vector3(.075,.085,.141),skin,Basis(Vector3.RIGHT,.96*(id%2)))

func furnish():
 var body=StaticBody3D.new()
 add_child(body)
 var bounds=BoxShape3D.new()
 bounds.size=Vector3(2.42,1.05,16.3)
 for side in [-1,1]:
  var x=2.14*side
  var collider=CollisionShape3D.new()
  collider.shape=bounds
  collider.position=Vector3(x,.525,4.25)
  body.add_child(collider)
  for row in 19:
   anchor=Vector3(x,0,-3.78+.89*row)
   rail()
   if row>0:bench()
 for seat in [[-1,2,-.44],[1,3,.22],[1,3,.91],[-1,5,1.],[1,7,-.98],[-1,8,.35],[-1,8,-.4],[1,10,.56],[-1,13,-.78],[1,14,-.43],[-1,16,.91]]:
  anchor=Vector3(2.14*seat[0]+seat[2],0,-3.78+.89*seat[1])
  visitor(12+seat[1]+int(10*seat[2]))
 for kind in 4:
  var mesh:PrimitiveMesh
  if kind==0:
   mesh=BoxMesh.new()
  elif kind==2:
   mesh=CylinderMesh.new()
   mesh.height=1.
   mesh.radial_segments=10
  else:
   mesh=SphereMesh.new()
   mesh.radial_segments=12
   mesh.rings=7
  var mat=StandardMaterial3D.new()
  mat.vertex_color_use_as_albedo=true
  mat.vertex_color_is_srgb=true
  mat.roughness=.41 if kind<2 else .87
  if kind<2:
   var oak=ShaderMaterial.new()
   oak.shader=preload("res://v660/misjonarzy/finish.gdshader")
   oak.set_shader_parameter("mode",4)
   mesh.material=oak
  else:mesh.material=mat
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.use_colors=true
  mm.mesh=mesh
  mm.instance_count=batches[kind].size()
  for i in mm.instance_count:
   mm.set_instance_transform(i,batches[kind][i][0])
   mm.set_instance_color(i,batches[kind][i][1])
  var instance=MultiMeshInstance3D.new()
  instance.multimesh=mm
  add_child(instance)
 batches.clear()
