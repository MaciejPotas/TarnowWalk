extends RefCounted
const G=preload("res://v660/models.gd")
const S=[-1.,1.]
const CLOTH=["344c57","8f4836","677158","614350","a86d3f","2b485f","53505a","475c58"]
static var faces
static var coats={}
# Elliptical sections in joint space, with independent centre offsets for
# the jaw, crown, waist and shoulders. Blend normals around the silhouette.
static func shape(g,rows,tint,n=24):
 for j in range(1,rows.size()):
  var a=rows[j-1]
  var b=rows[j]
  for i in n:
   var p=[]
   var normals=[]
   for pair in [[a,i],[a,i+1],[b,i+1],[b,i]]:
    var r=pair[0]
    var t=TAU*pair[1]/n
    p.append(Vector3(r[1]*cos(t),r[0],r[2]*sin(t)+r[3]))
    var slope=(a[1]-b[1])*cos(t)*cos(t)+(a[2]-b[2])*sin(t)*sin(t)+(a[3]-b[3])*sin(t)
    normals.append(Vector3(cos(t),slope/(b[0]-a[0]),sin(t)*r[1]/r[2]).normalized())
   g.layer(1).quad(p[0],p[1],p[2],p[3],normals[0],tint,normals)

static func portrait(head):
 if not faces:
  var g=G.new()
  var skin=Color("c68e70")
  var hair=Color("432f2a")
  shape(g,[[.012,.045,.054,.003],[.094,.055,.061,.003]],skin)
  shape(g,[[.074,.024,.044,-.047],[.088,.055,.082,-.022],[.116,.074,.096,-.011],[.157,.086,.102,-.006],[.192,.085,.099,-.003],[.229,.088,.104,.0],[.252,.077,.093,.003],[.284,.021,.032,.005]],skin)
  for s in S:
   g.box(Vector3(s*.084,.157,.001),Vector3(.028,.057,.036),skin,1,.013)
   g.box(Vector3(s*.082,.198,.018),Vector3(.022,.061,.089),hair,1,.011)
   var at=Vector3(s*.034,.169,-.1)
   var tilt=Basis(Vector3.UP,-s*.452)
   g.box(at,Vector3(.036,.012,.008),Color("e7d7bd"),1,.004,tilt)
   g.box(at+tilt*Vector3(0,0,-.004),Vector3(.012,.012,.006),Color("293836"),1,.003,tilt)
   g.box(at+tilt*Vector3(-.002,.003,-.008),Vector3(.003,.003,.001),Color("fbecc7"))
   g.tube(at+Vector3(-s*.019,.017,-.008),at+Vector3(s*.004,.021,.0),.004,hair)
   g.tube(at+Vector3(s*.004,.021,.0),at+Vector3(s*.022,.018,.011),.003,hair)
   g.tube(Vector3(0,.115,-.109),Vector3(s*.021,.117,-.105),.0028,Color("713a31"))
   g.tube(Vector3(s*.018,.118,-.106),Vector3(s*.026,.119,-.102),.0026,Color("7b4436"))
  g.box(Vector3(0,.154,-.109),Vector3(.021,.048,.025),skin,1,.01,Basis(Vector3.RIGHT,.32))
  g.box(Vector3(0,.142,-.119),Vector3(.029,.016,.018),Color("c28666"),1,.008)
  shape(g,[[.21,.091,.106,.005],[.246,.094,.108,.013],[.277,.081,.099,.01],[.293,.048,.061,.016],[.30,.001,.001,.014]],hair)
  g.box(Vector3(0,.182,.076),Vector3(.143,.121,.071),hair,1,.035)
  faces=g.bake().shell
 head.mesh=faces
 head.get_node("Nose").hide()
 head.get_node("Hair").hide()

static func dress(head,chest,serial,collar,lift,cloth,band):
 var id=serial%8
 var dye=Color(CLOTH[id])
 var scarf=Color(cloth)
 var border=Color(band)
 if not coats.has(serial%24):
  var g=G.new()
  var wide=1.084 if id in [1,3,7] else 1.044
  var hem=-.119 if id%2==0 else -.043
  shape(g,[[hem,.205*wide,.154,0.],[hem+.024,.21*wide,.159,0.],[.084,.191*wide,.144,0.],[.224,.202*wide,.152,0.],[.325,.218*wide,.152,.0],[.379,.223*wide,.134,.0],[.408,.178,.117,.0],[.427,.126,.103,0.]],dye)
  var edge=dye.darkened(.31)
  for s in S:
   g.tube(Vector3(s*.121,.063,.121),Vector3(s*.171,.14,.088),.009,edge)
   g.tube(Vector3(s*.124,.063,.123),Vector3(s*.174,.14,.09),.003,dye.lightened(.23))
  for j in 5:
   var y=.016+j*.074
   g.tube(Vector3(-.029,y,.142),Vector3(-.029,y,.163),.011,edge,1,10)
   if id%2==0:g.box(Vector3(.001,y,.159),Vector3(.069,.008,.01),Color("b38a58"),1,.004)
  g.tube(Vector3(.036,hem,.158),Vector3(.036,.383,.146),.006,edge)
  if id in [1,4,6]:
   g.box(Vector3(-.113,.09,-.161),Vector3(.227,.199,.105),Color("764734"),1,.032)
   g.box(Vector3(-.113,.136,-.218),Vector3(.221,.097,.022),Color("965738"),1,.011)
   g.box(Vector3(-.113,.098,-.234),Vector3(.048,.025,.009),Color("d9a367"),2,.004)
   g.tube(Vector3(-.113,.139,-.201),Vector3(.12,.383,-.108),.016,Color("523428"))
  g.group="wool"
  shape(g,[[-.128,.168,.146,0.],[-.086,.199,.173,.0],[-.064,.193,.162,0.],[-.038,.169,.162,0.],[.0,.141,.135,0.]],scarf)
  var sign0=1. if id%2 else -1.
  var tilt=Basis(Vector3.BACK,sign0*.192)
  var center=Vector3(.075*sign0,-.195,.189)
  g.box(center,Vector3(.116,.277,.047),scarf,1,.022,tilt)
  for j in 3:g.box(center+tilt*Vector3(0,-.108+j*.014,.024),Vector3(.113,.006,.004),border,1,.001,tilt)
  for j in 8:g.tube(center+tilt*Vector3(j*.014-.049,-.129,0),center+tilt*Vector3(j*.014-.046,-.158,.006),.004,scarf,1,5)
  g.group="cap"
  shape(g,[[-.047,.118,.128,0.],[-.019,.119,.133,.0],[.024,.117,.132,0.],[.073,.099,.107,-.009],[.099,.056,.073,-.018],[.109,.002,.003,-.017]],scarf)
  shape(g,[[-.061,.12,.135,0.],[-.055,.128,.139,0.],[-.014,.126,.138,0.],[-.009,.119,.133,0.]],border)
  for i in 28:
   var t=TAU*i/28.
   g.tube(Vector3(.127*cos(t),-.054,.139*sin(t)),Vector3(.125*cos(t),-.015,.138*sin(t)),.0026,border.darkened(.18),1,5)
  if id in [2,5]:g.box(Vector3(0,-.045,.139),Vector3(.193,.024,.102),scarf,1,.012)
  coats[serial%24]=g.bake()
 var kit=coats[serial%24]
 var coat=G._add(chest,"WinterCoat",kit.shell,33.)
 coat.scale=Vector3(1.,collar/.495,1.08)
 G._add(chest,"Wool",kit.wool,33.).position.y=collar
 var cap=G._add(head,"Beanie",kit.cap,33.)
 cap.position.y=minf(.237,lift-.058)
 cap.rotation.z=.074*(id%3-1)
 return cap.position.y
