extends RefCounted

# A single short-range mesh per street section. Coordinates start on the
# finished sill, at the centre of each bay. The glass sits at z=.52.
const MODELS=preload("res://v660/models.gd")
const CREAM=Color("f6e1ba")
const OAK=Color("835338")
const IRON=Color("273439")
const BRASS=Color("ce9d54")
const RUST=Color("bb5041")
const BLUE=Color("39758c")
const LEAF=Color("568470")
const PALETTE=[CREAM,BRASS,BLUE,RUST,LEAF]
const SIDES=[-1.,1.]
var m=MODELS.new()
var origin:Vector3

func finish(wall):
 var node=MeshInstance3D.new()
 node.mesh=m.bake()["shell"]
 node.name="WalowaDisplay"
 node.transform=wall.f
 node.visibility_range_end=48.
 node.visibility_range_end_margin=6.
 wall.d.add_child(node)

func part(x,y,z,w,h,depth,tone,tilt=0.,radius=0.,kind=1):
 m.box(origin+Vector3(x,y,z),Vector3(w,h,depth),tone,kind,radius,Basis(Vector3.BACK,tilt))

func rod(a,b,r,tone,kind=1):
 m.tube(origin+a,origin+b,r,tone,kind,8)

func window(x,base,w,h,kind):
 origin=Vector3(x,base,0.)
 var width=w-.18
 var tones=[Color("405450"),Color("886359"),Color("542f25"),Color("324558")]
 part(0.,h*.5,.183,width,h,.025,tones[kind])
 part(0.,.04,.345,width,.08,.314,IRON)
 part(0.,h-.08,.345,width,.16,.314,IRON)
 part(0.,h-.164,.359,width*.82,.027,.093,CREAM,0.,0.,MODELS.DIAL_INK)
 match kind:
  0:grocery(width,h,int(x))
  1:atelier(width,int(x))
  2:cafe(width,h)
  3:games(width)

func bottle(x,y,tone):
 rod(Vector3(x,y,.366),Vector3(x,y+.194,.366),.049,tone)
 rod(Vector3(x,y+.18,.366),Vector3(x,y+.266,.366),.023,tone)
 rod(Vector3(x,y+.045,.366),Vector3(x,y+.13,.366),.051,CREAM)
 rod(Vector3(x,y+.255,.366),Vector3(x,y+.28,.366),.027,BRASS)

func grocery(w,h,variant):
 var step=(h-.43)/4.
 var count=floori(w/.18)
 for shelf in 4:
  var y=.21+step*shelf
  part(0.,y,.352,w-.02,.055,.284,CREAM)
  part(0.,y,.496,w-.022,.04,.011,LEAF)
  for j in count:
   var x=((j+.5)/count-.5)*(w-.06)
   var group=floori(j/3.)
   var style=(shelf+variant+group)%4
   var tone=PALETTE[(variant+shelf*3+group)%5]
   if j%3==1:part(x,y,.504,.092,.032,.009,CREAM)
   if style==0:
    bottle(x,y+.028,tone)
   elif style==1:
    for row in 2:
     var level=y+.029+row*.136
     rod(Vector3(x,level,.37),Vector3(x,level+.13,.37),.066,tone)
     part(x,level+.084,.438,.085,.025,.007,CREAM)
   else:
    var height=.267 if style==2 else .187
    part(x,y+.028+.5*height,.354,.146,height,.145,tone)
    part(x,y+.097,.43,.134,.048,.013,IRON if style==2 else CREAM)
    if style==2:part(x,y+.305,.355,.14,.026,.067,CREAM)
 for s in SIDES:part(s*(w*.5-.028),h*.5,.312,.051,h-.18,.176,BRASS)

func atelier(w,variant):
 # Small displays use two stands. The broadest bay gets a central accessory.
 part(0.,.145,.349,w-.025,.154,.263,OAK)
 for s in SIDES:
  var x=s*w*.225
  var look=(variant+int(s+1.))%5
  var fabric=PALETTE[look]
  var shoulder=1.506-.074*(look%3)
  part(x,.251,.354,.355,.061,.2,BRASS)
  rod(Vector3(x,.26,.342),Vector3(x,shoulder+.17,.342),.027,BRASS)
  part(x,shoulder+.265,.342,.185,.238,.172,CREAM,0.,.08)
  part(x,shoulder-.19,.35,.406,.505,.169,fabric,0.,.068)
  for side in SIDES:
   part(x+side*.238,shoulder-.173,.35,.13,.492,.137,fabric,side*.212,.042)
   part(x+side*.061,shoulder-.043,.437,.071,.202,.028,CREAM,side*-.45)
   if look%2==0:
    part(x+side*.098,shoulder-.754,.342,.165,.667,.151,IRON,side*.04,.036)
   else:
    part(x+side*.115,shoulder-.711,.34,.284,.622,.155,fabric,side*.126,.042)
  part(x,shoulder-.401,.386,.421,.047,.142,IRON)
  part(x,shoulder-.401,.465,.083,.061,.019,BRASS)
  if look>1:
   part(x,shoulder+.396,.342,.26,.038,.209,IRON,0.,.015)
   part(x,shoulder+.44,.342,.202,.105,.17,IRON,0.,.046)
 if w>3.4:
  part(0.,.43,.34,.481,.42,.25,CREAM)
  m.ring(origin+Vector3(0.,.821,.34),Vector3.BACK,.096,.014,BRASS,2,14)
  part(0.,.74,.34,.298,.207,.122,RUST,0.,.035)

func cafe(w,h):
 # Different bays hold a drinks counter and a window table.
 var wide=w>1.8
 for side in SIDES:
  var x=side*w*.251
  var y=h-.923+side*.113
  rod(Vector3(x,h-.12,.33),Vector3(x,y,.33),.012,IRON)
  rod(Vector3(x,y,.33),Vector3(x,y-.092,.33),.086,BRASS)
  part(x,y-.143,.33,.138,.114,.138,CREAM,0.,.052,MODELS.BEAM)
 if wide:
  for row in 2:
   var at=1.133+.42*row
   part(0.,at,.313,w*.81,.05,.214,OAK)
   for j in 10:
    bottle((j-4.5)*w*.076,at+.025,[LEAF,OAK,RUST][(row+j)%3])
  part(0.,.482,.29,w-.044,.793,.15,OAK)
  for j in 13:part((j-6)*w*.074,.474,.374,.049,.714,.04,BRASS)
  part(0.,.904,.337,w-.017,.08,.287,CREAM)
 else:
  rod(Vector3(.0,.08,.358),Vector3(.0,.762,.358),.035,IRON)
  part(0.,.756,.356,.824,.061,.281,OAK,0.,.026)
  for side in SIDES:
   var seat=side*w*.35
   part(seat,.49,.351,.317,.059,.243,RUST,0.,.025)
   for direction in SIDES:
    part(seat+direction*.108,.286,.35,.031,.424,.036,BRASS,direction*.084)
   rod(Vector3(side*.218,.79,.373),Vector3(side*.218,.895,.373),.061,CREAM)
   m.ring(origin+Vector3(side*.279,.846,.373),Vector3.BACK,.034,.009,CREAM,1,10)

func games(w):
 if w<2.:
  # Narrow entrance display. Reserve the large card fan for the wide bay.
  for j in 3:
   var y=.36+j*.493
   part(0.,y,.318,w-.055,.049,.233,OAK)
   for i in 4:
    var height=.219+.036*((i+j)%4)
    part((i-1.5)*.341,y+.026+height*.5,.34,.312,height,.133,PALETTE[(2*i+j)%5],0.,.013)
    part((i-1.5)*.341,y+.082+height*.5,.416,.213,.041,.023,CREAM)
  return
 # Dice, oversized card suits and an upright chessboard.
 part(0.,.285,.351,w-.033,.412,.267,OAK)
 part(0.,.507,.365,w-.021,.053,.29,BRASS)
 var cell=.144
 for i in 8:
  for j in 8:
   part(-w*.24+(i-3.5)*cell,.704+cell*j,.243,cell,cell,.056,CREAM if (i+j)%2==0 else OAK)
 for i in 3:
  var x=(i-1)*.348+w*.234
  var angle=(1-i)*.171
  var y=1.311-.107*absf(angle)*5.
  part(x,y,.274+.041*i,.416,.652,.036,CREAM,angle,.016)
  part(x,y,.299+.041*i,.18,.18,.022,RUST if i!=1 else IRON,.785+angle)
 for i in 2:
  var x=.37+i*.369
  part(x,.686,.35,.29,.29,.23,RUST if i else BLUE,0.,.04)
  for point in [Vector2.ZERO,Vector2(.074,.074),Vector2(-.074,-.074),Vector2(.074,-.074),Vector2(-.074,.074)].slice(0,3+i*2):
   rod(Vector3(x+point.x,.686+point.y,.465),Vector3(x+point.x,.686+point.y,.481),.022,CREAM)
 for j in 4:
  part(-.821+.037*j,.585+j*.098,.389,.512,.093,.173,PALETTE[j])
  part(-.821+.037*j,.585+j*.098,.478,.138,.028,.012,IRON)
