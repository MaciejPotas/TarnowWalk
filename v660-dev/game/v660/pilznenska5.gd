extends RefCounted

# Brama Pilznenska 5. Work in each original facade's coordinate system.
const A=Vector3(411.39,0.,-118.73)
const B=Vector3(395.77,0.,-116.18)
const C=Vector3(415.57,0.,-90.)
const D=Vector3(414.53,0.,-97.13)
const E=Vector3(414.14,0.,-99.87)
const F=Vector3(405.89,0.,-88.38)
const AXES=[2.783,6.263,9.744,13.224]
const FLANK=[1.877,5.257,8.637,12.017,15.397]
const RIDGE=Color("894836")
const CREAM=Color("eae4cf")
const METAL=Color("4a3830")
var d
var base
var axis
var n
var yaw
var span
var side
var shell=preload("res://v660/models.gd").new()
var bays=[]
var doors=[]
var buff
var ivory
var almond
var stone
var oak
var white
var metal
var dark
var zinc
var brown
var grout
var recess
var clay

func frame(edge,a,b):
 side=edge
 base=a
 axis=a.direction_to(b)
 n=axis.cross(Vector3.UP)
 yaw=atan2(-axis.z,axis.x)
 span=a.distance_to(b)

func at(x,y,z):
 return base+axis*x+Vector3.UP*y+n*z

func level(x,z):
 return preload("res://v660/promenade.gd").floor_sample(d,at(x,0.,z))

func box(x,y,z,w,h,t,mat,roll=0.):
 d.box(at(x,y,z),Vector3(w,h,t),mat,yaw,Color.WHITE,0.,roll)

func bay(k,i,x,y,w,h,entry=false):
 var p=at(x,y,0.)
 bays.append([side,k,i,x,y,w,h,entry])
 if d.measuring:d.survey_bays.append(["E094",side,k,i,entry,p.x,p.z,y,w,h])
 if entry:
  doors.append([side,i,p.x,p.z,y,h])
  d.entrance_points["E094"].append([p,n,axis,h])
  if d.measuring:d.survey_doors.append(["E094",p,n,axis,h,w,side,i])

func lettering(text,x,y,z,size,mat,depth=.038):
 var letters=TextMesh.new()
 letters.font=ThemeDB.fallback_font
 letters.text=text
 letters.depth=depth
 letters.font_size=96
 letters.pixel_size=size/96.
 var node=MeshInstance3D.new()
 node.mesh=letters
 node.material_override=mat
 node.position=at(x,y,z)
 node.rotation.y=yaw
 node.visibility_range_end=56.
 d.add_child(node)

func window(k,i,x,y,w,h,rear=false):
 bay(k,i,x,y,w,h)
 var frame_mat=white if k==2 or i%3==0 else oak
 if side==1 and k==1:frame_mat=white if i%2 else oak
 var z=.147
 box(x,y,z,w+.138,h+.114,.088,recess)
 box(x,y,z+.055,w-.039,h-.061,.036,d.panes[(k+i)%3])
 for dir in [-1,1]:
  box(x+dir*(w*.5-.043),y,z+.111,.084,h,.093,frame_mat)
  box(x,y+dir*(h*.5-.047),z+.11,w,.093,.092,frame_mat)
  box(x+dir*(w*.5+.039),y,z+.104,.078,h+.075,.211,stone)
  if not rear and k==1:
   for j in 3:
    box(x+dir*(w*.5+.093+j*.032),y,z+.168-j*.026,.035,h+.315,.132,ivory if j==1 else stone)
 box(x,y-.15*h,z+.113,.067,h*.684,.086,frame_mat)
 box(x,y+h*.196,z+.112,w,.116,.085,frame_mat)
 box(x,y+h*.5+.058,z+.102,w+.243,.131,.253,stone)
 box(x,y-h*.5-.073,z+.131,w+.399,.158,.281,stone)
 box(x,y-h*.5-.016,z+.213,w+.412,.041,.199,metal)
 if not rear and k==1:
  box(x,y+h*.5+.146,z+.148,w+.379,.046,.169,ivory)
  box(x,y+h*.5+.196,z+.128,w+.357,.044,.182,stone)

func drain(x):
 var foot=level(x,.378)
 var start=at(x,foot+.18,.327)
 var end=at(x,14.028,.327)
 shell.tube(start,end,.091,METAL,1,9)
 shell.tube(start,at(x,foot+.087,.522),.103,METAL,1,9)
 var elbow=at(x,14.386,.708)
 shell.tube(end,elbow,.091,METAL,1,9)
 shell.tube(elbow,at(x,14.789,.643),.091,METAL,1,9)
 for y in [4.149,6.713,9.378,12.017,14.216]:
  box(x,y,.328,.221,.053,.182,dark)

func belt(y,z,h,t,mat):
 var corner=z+t*.5
 var left=corner if side==1 else .018
 var right=corner if side==0 else .018
 box((span+right-left)*.5,y,z,span+left+right,h,t,mat)

func ornament():
 var count=roundi(span/.488)
 for i in count:
  var x=span*(i+.5)/count
  box(x,14.248,.279,.163,.227,.259,stone)
  box(x,14.341,.281,.191,.069,.271,ivory)
  box(x,14.179,.408,.132,.093,.033,ivory)
 belt(14.029,.249,.052,.194,white)
 belt(14.393,.285,.063,.331,ivory)
 belt(14.503,.298,.159,.417,stone)
 belt(14.636,.364,.113,.484,ivory)
 belt(14.733,.489,.108,.379,metal)
 var start=at(-.032,14.796,.598)
 var end=at(span+.032,14.796,.598)
 var n1=A.direction_to(B).cross(Vector3.UP)
 var n2=E.direction_to(A).cross(Vector3.UP)
 var corner=A+(n1+n2)*.598/(1.+n1.dot(n2))+Vector3.UP*14.796
 if side==1:start=corner
 if side==0:end=corner
 shell.tube(start,end,.097,METAL,1,8)
 belt(14.78,.197,.093,.717,metal)
 if side==1:
  for i in 4:
   var x=AXES[i]
   box(x,13.717,.208,1.56,.493,.104,stone)
   box(x,13.717,.272,1.446,.387,.073,almond)
  for i in 5:
   var x=1.043+i*3.48
   shell.tube(at(x,13.722,.186),at(x,13.722,.285),.284,CREAM,1,20)
   shell.tube(at(x,13.722,.284),at(x,13.722,.312),.215,Color("d4cdbd"),1,20)
   for j in 8:
    var angle=j*PI*.25
    shell.tube(at(x,13.722,.321),at(x+.153*cos(angle),13.722+.153*sin(angle),.323),.039,CREAM,1,6)
 belt(13.357,.233,.061,.215,ivory)
 belt(13.257,.244,.124,.223,stone)

func fascia():
 belt(8.165,.107,13.274,.078,buff)
 belt(10.636,.209,.154,.243,stone)
 belt(10.772,.225,.093,.304,ivory)
 belt(10.859,.314,.087,.288,dark)
 belt(6.512,.213,.122,.228,stone)
 belt(6.611,.256,.068,.282,ivory)
 belt(6.719,.29,.145,.331,stone)
 belt(6.846,.356,.074,.331,dark)
 ornament()
 var count=ceili(span/.321)
 for i in count:
  var x=span*(i+.5)/count
  if side==1 and (absf(x-9.411)<1.041 or absf(x-12.971)<.817 or absf(x-6.263)<.976):continue
  if side in [0,22] and absf(x-5.257)<.885:continue
  var lo=level(x,.371)
  var top=snappedf(lo,.209)+.438
  var w=span/count
  box(x,top-.548,.189,w,1.096,.092,grout)
  for j in 5:
   box(x,top-.108-j*.213,.236,w-.008,.205,.046,brown)

func door(i,x,w,top,shop=false):
 var low=level(x,.332)
 var h=top-low
 var y=(low+top)*.5
 bay(0,i,x,y,w,h,true)
 box(x,y,.158,w+.144,h+.05,.113,recess)
 if side==1:
  for sign_x in [-1,1]:box(x+sign_x*(w*.5+.108),y,.327,.218,h+.134,.429,ivory if shop else buff)
  box(x,top+.128,.327,w+.351,.143,.428,ivory if shop else buff)
 box(x,y,.213,w-.049,h-.079,.058,oak)
 box(x,top-.319,.247,w-.142,.489,.049,d.panes[1])
 for dir in [-1,1]:
  if side!=1:box(x+dir*(w*.5+.048),y,.205,.119,h+.019,.233,ivory)
  box(x+dir*(w*.5-.037),y,.27,.078,h,.104,oak)
  box(x+dir*w*.223,y-.359,.265,w*.391,h-1.071,.058,d.panes[i%3] if shop else dark)
  if not shop:
   for j in 2:
    box(x+dir*w*.223,low+.653+1.013*j,.299,w*.337,.916,.046,oak)
 box(x,top-.617,.274,w,.102,.107,oak)
 box(x,y-.308,.283,.078,h-.612,.083,oak)
 box(x+.123,low+1.162,.359,.032,.311,.069,zinc)
 for sign_x in [-1,1]:
  box(x+sign_x*(w*.5+.087),low+.163,.239,.155,.439,.184,stone)
 box(x,low-.045,.309,w+.127,.133,.562,stone)
 box(x,top+.022,.218,w+.139,.081,.224,ivory)

func display(i,x,w,mat):
 var low=level(x,.32)+.463
 var top=5.768
 var h=top-low
 var y=(low+top)*.5
 bay(0,i,x,y,w,h)
 box(x,y,.186,w+.168,h+.172,.152,mat)
 box(x,y,.265,w-.142,h-.129,.066,d.panes[(i+2)%3])
 for sign_x in [-1,1]:
  var xx=x+sign_x*w*.226
  box(xx,low+.171,.319,w*.399,.353,.059,stone)
  box(xx,low+.354,.337,w*.405,.039,.096,metal)
  for j in range(-1,2):
   var px=xx+j*.209
   var h1=.227+.072*((j+i+3)%3)
   box(px,low+.371+h1*.5,.334,.14,h1,.052,oak if j==0 else brown)
   if side!=1:
    var hh=.193+.054*((j+i+7)%3)
    box(px,low+.37+hh*.5,.373,.122,hh,.044,ivory if i%2 else stone)
    box(px,low+.37+hh,.378,.15,.044,.061,metal)
    if i%2:box(px,low+.405+hh,.377,.035,.109,.046,zinc)
    continue
   var m=at(px,low+.375+h1,.348)
   shell.tube(m,m+n*.052,.095,METAL,1,12)
   shell.tube(m+n*.053,m+n*.062,.078,CREAM,1,12)
   box(px,low+.386+h1,.416,.011,.081,.013,dark,.676+.492*j+.249*sign_x)
 for j in 3:box(x+(j-1)*w*.487,y,.298,.082,h,.077,metal)
 box(x,top-.389,.303,w,.078,.082,metal)
 box(x,low-.074,.276,w+.239,.169,.341,stone)

func shutter(i,x,w):
 var bottom=level(x,.339)+.019
 var h=5.697-bottom
 bay(0,i,x,bottom+h*.5,w,h)
 box(x,bottom+h*.5,.204,w+.18,h+.082,.169,metal)
 for j in 29:box(x,bottom+(j+.5)*h/29.,.292,w,h/29.-.009,.068,zinc)
 box(x,5.824,.325,w+.104,.265,.321,stone)

func north():
 frame(1,A,B)
 fascia()
 box(12.92,4.582,.146,5.722,3.795,.073,ivory)
 for i in 4:
  window(1,i,AXES[i],8.492,1.44,2.214)
  window(2,i,AXES[i],12.027,1.354,1.953)
 box(11.484,7.303,.249,1.736,.158,.296,stone)
 box(11.484,7.369,.36,1.736,.041,.198,metal)
 display(0,2.783,2.354,oak)
 shutter(1,6.263,1.782)
 door(2,9.411,1.734,6.133)
 door(3,12.971,1.326,5.626,true)
 box(12.971,5.986,.466,1.719,.664,.233,dark)
 box(12.971,5.986,.585,1.626,.587,.041,ivory)
 lettering("ZEGARMISTRZ",12.971,5.986,.621,.183,dark,.018)
 box(10.928,4.089,.241,.726,.876,.17,metal)
 box(10.928,4.884,.269,.356,.611,.156,zinc)
 box(10.922,4.942,.362,.207,.324,.064,dark)
 box(8.193,6.032,.22,.306,.417,.093,white)
 lettering("5",8.193,6.032,.276,.239,metal,.017)
 # Brackets and the vent of the unit above the shutter.
 box(6.563,6.019,.546,1.038,.691,.655,stone)
 shell.tube(at(6.408,6.019,.874),at(6.408,6.019,.91),.271,Color("5c5952"),1,21)
 for j in range(-4,5):
  box(6.408,6.019+.052*j,.931,.531-.017*absf(j),.018,.027,zinc)
 for x in [6.143,6.983]:box(x,5.641,.53,.053,.084,.813,metal)
 var top=snappedf(level(0.,.371),.209)+.438
 box(-.121,top-.548,.127,.256,1.096,.254,brown)
 drain(span-.218)
 drain(.224)

func east():
 for run in [[22,C,D,[1.886,5.257]],[23,D,E,[1.368]],[0,E,A,FLANK]]:
  frame(run[0],run[1],run[2])
  fascia()
  for i in run[3].size():
   var x=run[3][i]
   window(1,i,x,8.492,1.326,2.184)
   window(2,i,x,12.027,1.254,1.953)
   if (side==22 and i==1) or (side==0 and i==1):
    door(i,x,1.414,5.636,true)
   elif side==0 and i>=2 or side==23:display(i,x,2.094 if side==0 else 1.941,metal)
   else:window(0,i,x,4.516,1.391,2.056)
  if side==0:
   drain(.26)
   belt(6.357,.241,.194,.197,dark)
   for i in 4:
    var x=FLANK[i+1]
    box(x,6.033,.274,2.46,.154,.327,stone)
    box(x,6.126,.31,2.568,.066,.401,ivory)
  if side==22:
   drain(.239)
   box(5.257,6.073,.241,1.786,.165,.312,stone)
   box(5.257,6.179,.298,1.91,.068,.362,ivory)

func southern():
 frame(21,F,C)
 belt(8.412,.101,13.132,.056,ivory)
 var layer=shell.layer(1)
 for pr in [[11,7],[7,23],[23,22]]:
  var l=P[pr[0]]+n*.126
  var r=P[pr[1]]+n*.126
  layer.quad(l,r,Vector3(r.x,14.586,r.z),Vector3(l.x,14.586,l.z),n,CREAM)
  shell.tube(l,r,.069,METAL,1,7)
 var g=C+C.direction_to(D).cross(Vector3.UP)*.598+Vector3.UP*14.796
 shell.tube(P[22]+n*.126,g,.097,METAL,1,8)
 for y in [12.649,13.041]:
  box(7.325,y,.32,.052,.054,.519,zinc)
 box(7.325,12.981,.531,.063,1.042,.084,metal)
 var center=at(7.325,13.282,.648)
 shell.tube(at(7.325,13.282,.531),center+n*.025,.055,METAL,1,8)
 var right=(axis*.86+n*.51).normalized()
 var up=(Vector3.UP*.94-n*.26).normalized()
 var dir=right.cross(up).normalized()
 for k in 20:
  var a=k*PI*.1
  var b=a+PI*.1
  var u=center+(right*cos(a)+up*sin(a))*.439+dir*.131
  var v=center+(right*cos(b)+up*sin(b))*.439+dir*.131
  shell.layer(1).quad(center,u,v,center,dir,Color("71706b"))
  shell.tube(u,v,.018,METAL,1,5,false)
  if k==15:shell.tube(u,center+dir*.432,.026,METAL,1,6)

func back():
 # Leave the common walls at DC94, the hotel and Szeroka 3 solid.
 for run in [[3,398.34,-100.81,404.41,-101.55,2],[5,406.47,-101.8,407.04,-97.64,1],
             [7,405.68,-97.71,406.17,-94.08,1],[10,407.61,-93.4,403.99,-92.94,1],
             [15,399.21,-97.02,393.35,-96.51,2],[18,394.76,-90.03,399.97,-90.53,2],
             [20,400.22,-87.43,405.89,-88.38,2]]:
  frame(run[0],Vector3(run[1],0.,run[2]),Vector3(run[3],0.,run[4]))
  belt(8.136,.101,13.081,.051,almond)
  belt(6.657,.178,.137,.194,stone)
  belt(14.381,.194,.238,.273,stone)
  for i in run[5]:
   var x=span*(i+.5)/run[5]
   for k in 3:
    if k==0 and i==1 and side in [3,20]:
     door(i,x,1.279,5.659)
    else:window(k,i,x,4.639+3.713*k,1.137,1.929,true)
  if side in [3,18,20]:
   belt(14.638,.279,.296,.599,stone)
   shell.tube(at(0.,14.796,.598),at(span,14.796,.598),.097,METAL,1,8)
   drain(.221)

const P=[
 Vector3(411.32,14.784,-118.7205),
 Vector3(395.7698,14.8539,-116.1801),
 Vector3(411.3898,14.7541,-118.73),
 Vector3(402.6998,15.104,-92.73),
 Vector3(399.7398,14.8941,-94.0301),
 Vector3(402.4598,14.8141,-94.3501),
 Vector3(399.9697,15.5141,-90.5302),
 Vector3(409.9898,15.6841,-89.0701),
 Vector3(403.9899,15.054,-92.9402),
 Vector3(407.43,14.9441,-93.38),
 Vector3(400.22,16.0641,-87.43),
 Vector3(405.89,15.8441,-88.38039),
 Vector3(406.1497,15.0641,-101.7601),
 Vector3(409.15,16.3441,-105.9101),
 Vector3(406.4399,15.054,-101.8003),
 Vector3(405.3397,17.0041,-106.9503),
 Vector3(404.7399,17.7841,-108.9902),
 Vector3(400.3098,17.8341,-108.2804),
 Vector3(400.6797,16.984,-105.9402),
 Vector3(414.1399,14.8241,-99.8702),
 Vector3(411.32,14.7841,-118.7205),
 Vector3(414.5298,14.8441,-97.1302),
 Vector3(415.57,14.8641,-90.0),
 Vector3(411.6899,16.3541,-89.35049),
 Vector3(399.2099,15.0041,-97.0204),
 Vector3(393.8298,15.5441,-94.3004),
 Vector3(393.35,14.7341,-96.5103),
 Vector3(399.7398,16.0941,-94.0301),
 Vector3(394.7598,17.1141,-90.0301),
 Vector3(399.9697,17.3441,-90.5302),
 Vector3(405.6798,14.5141,-97.71),
 Vector3(407.4998,15.0241,-94.2603),
 Vector3(406.1697,14.4941,-94.0802),
 Vector3(407.0397,15.0441,-97.6403),
 Vector3(407.6097,15.0141,-93.4001),
 Vector3(406.4698,15.0641,-101.8003),
 Vector3(404.41,16.4141,-101.5505),
 Vector3(406.1497,16.3941,-101.7601),
 Vector3(401.6199,16.4441,-101.2104),
 Vector3(395.7698,14.8541,-116.1801),
 Vector3(397.1698,17.8241,-107.8105),
 Vector3(398.3399,16.8241,-100.8102),
 Vector3(400.6797,17.4841,-105.9402),
 Vector3(401.6199,16.7941,-101.2104)]
const PLAN=[[0,1,2],[3,4,5],[3,6,4],[7,8,9],[7,3,8],[7,6,3],[7,10,6],[11,10,7],[12,13,14],[15,13,12],[15,16,13],[17,15,18],[17,16,15],[19,20,2],[19,13,20],[13,16,20],[21,13,19],[22,13,21],[23,13,22],[24,25,26],[27,25,24],[27,28,25],[29,28,27],[30,31,32],[33,31,30],[34,7,9],[31,7,34],[33,7,31],[35,7,33],[13,35,14],[13,7,35],[13,23,7],[36,15,37],[38,15,36],[18,15,38],[16,39,20],[16,40,39],[17,40,16],[41,42,43],[40,42,41],[40,17,42]]

func roof():
 var skin=shell.layer(1)
 var up=Vector3.UP*.079
 for tri in PLAN:
  var corners=[P[tri[0]]+up,P[tri[1]]+up,P[tri[2]]+up]
  var normal=(corners[1]-corners[0]).cross(corners[2]-corners[0]).normalized()
  skin.quad(corners[0],corners[1],corners[2],corners[2],Vector3.UP,RIDGE.lightened(.104*absf(normal.z)))
  for j in 17:
   var y=14.492+.221*j
   var cuts=[]
   for k in 3:
    var a=corners[k-1]
    var b=corners[k]
    if (a.y<=y)==(b.y<=y):continue
    cuts.append(a.lerp(b,(y-a.y)/(b.y-a.y)))
   if cuts.size()==2 and cuts[0].distance_to(cuts[1])>.014:
    shell.tube(cuts[0],cuts[1],.031,Color("a75e49"),1,6,false)
 for pair in [[2,16],[16,40],[16,13],[13,23],[27,29],[0,1],[2,19],[19,21],[21,22]]:
  shell.tube(P[pair[0]]+up,P[pair[1]]+up,.106,RIDGE,1,8)
 for v in [[399.481,18.481,-108.171],[406.071,18.064,-110.458],[410.065,17.634,-99.034],[411.224,17.441,-93.961]]:
  var p=Vector3(v[0],v[1],v[2])
  d.box(p-Vector3.UP*1.186,Vector3(1.047,2.372,.689),clay,.159)
  d.box(p,Vector3(1.176,.115,.814),dark,.159)
  for sign_x in [-1,1]:
   var pt=p+Vector3(.289*sign_x,.037,-.047*sign_x)
   shell.tube(pt,pt+Vector3.UP*.395,.097,METAL,1,8)

func install(scene):
 d=scene
 d.entrance_points["E094"]=[]
 buff=d.material("eae1c9",.939)
 ivory=d.material("eeeadf",.967)
 almond=d.material("d6cfbf",.956)
 stone=d.material("d1caba",.968)
 oak=d.material("684536",.779)
 white=d.material("eeeae2",.681)
 metal=d.material("453934",.639,.248)
 dark=d.material("322d2a",.859)
 zinc=d.material("96958f",.626,.178)
 brown=d.material("805c50",.923)
 grout=d.material("594844",.934)
 recess=d.material("302e29",.944)
 clay=d.material("ab6952",.948)
 north()
 east()
 southern()
 back()
 roof()
 var model=MeshInstance3D.new()
 model.mesh=shell.bake()["shell"]
 model.name="Pilznenska5"
 model.visibility_range_end=156.
 d.add_child(model)
 if d.measuring:print("TW_BP5 ",JSON.stringify([bays,doors]))

static func probes(space):
 var tracks=[]
 var capsule=CapsuleShape3D.new()
 capsule.radius=.348
 capsule.height=1.77
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=capsule
 q.collision_mask=1
 var northward=A.direction_to(B).cross(Vector3.UP)
 var eastward=E.direction_to(A).cross(Vector3.UP)
 var pivot=A+(northward+eastward)*1.117/(1.+northward.dot(eastward))
 var end=C+C.direction_to(D).cross(Vector3.UP)*1.117
 var routes=[[B+northward*1.117,pivot,139],[pivot,end,245]]
 for v in [[A,B,9.411],[A,B,12.971],[C,D,5.257],[E,A,5.257],
           [Vector3(398.34,0.,-100.81),Vector3(404.41,0.,-101.55),4.586],
           [Vector3(400.22,0.,-87.43),F,4.312]]:
  var along=v[0].direction_to(v[1])
  var front=along.cross(Vector3.UP)
  for offset in [-.364,0.,.364]:
   var p=v[0]+along*(v[2]+offset)
   routes.append([p+front*.753,p+front*1.518,11])
 for route in routes:
  var track=[]
  for j in route[2]:
   var pos=route[0].lerp(route[1],float(j)/(route[2]-1))
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*5.602,pos+Vector3.UP*.875,1))
   if not hit:return false
   q.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.931)
   var blockers=space.intersect_shape(q,1)
   if not blockers.is_empty():
    print("BP5 obstruction ",pos," ",blockers[0].collider.name)
    return false
   track.append(hit.position.y)
  tracks.append(track)
 print("TW_BP5_FOOT ",JSON.stringify(tracks))
 return true
