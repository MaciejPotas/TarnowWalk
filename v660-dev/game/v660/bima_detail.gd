extends RefCounted

# A separate weathering surface follows the cylindrical shafts and the
# soffits. Each fragment has its own broken edge. Distances are in metres.
var h
var pale
var foliage
var noise=RandomNumberGenerator.new()

func build(host):
 h=host
 noise.seed=719073
 pale=h.d.material("ebe1cc",.94)
 foliage=h.d.material("ffffff",.91)
 capitals()
 spandrels()
 court()
 planting()
 if "--historic" in OS.get_cmdline_user_args():
  print("TW_BIMA_COURT ",JSON.stringify([EDGE,THROAT,COURSES,SHRUBS.size()+18,h.body.get_child_count()]))

func face(a,b,c,tint):
 for p in [a,b,c]:
  h.st.set_color(tint)
  h.st.add_vertex(p)

func capitals():
 h.surface()
 for sx in [-1,1]:
  for sz in [-1,1]:
   var foot=Vector3(sx*1.09,0.,sz*1.09)
   # Partially lost leaves under the square abacus and worn astragal.
   for i in 12:
    var angle=TAU*i/12.
    var up=Vector3.UP
    var u=Vector3(sin(angle),0.,cos(angle))
    var v=u.cross(up)
    var base=foot+u*.285+up*2.661
    var crown=foot+u*.393+up*(2.946-noise.randf_range(.0,.062))
    var keel=foot+u*.38+up*2.822
    for s in [-1,1]:
     var fold=foot+u*.328+up*2.776+v*s*.051
     var crest=crown+v*s*.067+up*.036
     var clay=Color("dfc5a0") if i%4 else Color("b18c6b")
     face(base,fold,keel,clay.darkened(.11))
     face(fold,crest,keel,clay)
     face(crest,crown,keel,clay.lightened(.08))
   # Flaked render, fitted to the taper. Repeated isolates vary by shaft.
   for k in 74:
    var a=noise.randf()*TAU
    var y=noise.randf_range(.93,2.52)
    var w=noise.randf_range(.061,.247)
    var height=noise.randf_range(.018,.084)
    var centre=shaft(foot,a,y)
    var left=shaft(foot,a+w,y)
    var tint=Color(["8a8378","c3ae8a","624438","55504a","826857","a78a6d"][k%6]).darkened(noise.randf()*.24)
    for i in range(1,13):
     var theta=TAU*i/12.
     var reach=noise.randf_range(.54,1.) if i!=12 else 1.
     var right=shaft(foot,a+w*reach*cos(theta),y+height*reach*sin(theta))
     face(centre,left,right,tint.darkened(.08*noise.randf()))
     left=right
   h.slab(foot+Vector3.UP*3.018,Vector3(.774,.074,.774),pale,Color("d3bd9e"))
   h.slab(foot+Vector3.UP*.466,Vector3(.731,.047,.731),pale,Color("c9b498"))
 h.finish("SurvivingCapitalLeaves",pale)

func shaft(foot,angle,y):
 var radius=.306-(y-.55)*.0108
 return foot+Vector3(sin(angle)*radius,y,cos(angle)*radius)

func spandrels():
 h.surface()
 for side in 4:
  h.ax=Vector3.RIGHT.rotated(Vector3.UP,side*PI*.5)
  h.out=Vector3.BACK.rotated(Vector3.UP,side*PI*.5)
  # Tie at the springing line, including the square anchor plates.
  var rot=h.YAW+side*PI*.5
  h.d.box(h.ORIGIN+h.frame*h.point(0.,3.057,1.093),Vector3(1.678,.028,.034),h.iron,rot)
  for s in [-1,1]:
   h.d.box(h.ORIGIN+h.frame*h.point(s*.716,3.057,1.093),Vector3(.048,.094,.084),h.iron,rot)
  # Pale render survives in broken patches under the band of brick.
  for j in 44:
   var u=noise.randf_range(-1.14,1.14)
   var y=noise.randf_range(4.41,5.34)
   var w=noise.randf_range(.024,.147)
   var r=noise.randf_range(.035,.106)
   var mid=h.point(u,y,1.361)
   var last=h.point(u+w,y,1.358)
   var lime=Color(["b29675","796a59","504939","8d6850"][j%4])
   for k in range(1,13):
    var theta=k*TAU/12.
    var f=noise.randf_range(.43,1.) if k!=12 else 1.
    var p=h.point(u+w*f*cos(theta),y+r*f*sin(theta),1.358)
    face(mid,last,p,lime)
    last=p
  for i in 19:
   var u=(i-9)*.148
   var height=noise.randf_range(.046,.124)
   var centre=h.point(u,4.269,1.471)
   h.d.box(h.ORIGIN+h.frame*centre,Vector3(.142,height,.048),pale,h.YAW+side*PI*.5,Color("d4b28b") if i%5 else Color("9b7052"))
  # Offset inside the curve of the vault to avoid coplanar faces.
  for j in 22:
   var theta=.11+(PI-.22)*j/21.
   var width=.047+noise.randf()*.044
   var tint=Color("856b59").darkened(.52*noise.randf())
   for layer in 3:
    var x=.817+layer*.183
    var a=soffit(theta-width,x)
    var b=soffit(theta+width,x)
    var c=soffit(theta+width*.93,x+.174)
    var e=soffit(theta-width*.94,x+.174)
    if noise.randf()>.33:
     face(a,b,c,tint)
     face(a,c,e,tint)
 h.finish("LimeAndExposedVault",pale)

func soffit(theta,z):
 return h.point(.778*cos(theta),3.075+.736*sin(theta),z)

const EDGE=6.18
const THROAT=1.36
const COURSES=6
const TREAD=.46
const SHRUBS=[-4.91,-4.06,-3.22,-2.36,2.31,3.17,4.02,4.89]

func court():
 var grey=h.d.material("978b7a",.95)
 var rust=h.d.material("b86742",.91)
 var granite=h.d.material("a48f78",.89)
 # A lower ring of flagstones under the existing four intermediate steps.
 h.slab(Vector3(0.,-.391,0.),Vector3(EDGE*2.,.209,EDGE*2.),grey)
 h.collision(Vector3(0.,-.375,0.),Vector3(EDGE*2.,.25,EDGE*2.))
 for side in 4:
  h.ax=Vector3.RIGHT.rotated(Vector3.UP,side*PI*.5)
  h.out=Vector3.BACK.rotated(Vector3.UP,side*PI*.5)
  var run=EDGE*2. if side%2==0 else 9.736
  for row in 3:
   var cols=18+row%2 if side%2==0 else 14+row%2
   var w=run/cols
   for j in cols:
    var p=h.point(w*(j+.5)-run*.5,-.281,4.868+(row+.5)*.437)
    var tint=Color.WHITE.darkened(noise.randf()*.22)
    h.d.box(h.ORIGIN+h.frame*p,Vector3(w-.009,.061,.428),grey,h.YAW+side*PI*.5,tint)
 # Connect the landing right down to grade behind the retaining wall.
 h.slab(Vector3(0.,-.786,-5.431),Vector3(12.342,1.016,1.461),granite)
 h.surface()
 for s in [-1,1]:
  var run=EDGE-THROAT
  var x=s*(THROAT+run*.5)
  h.slab(Vector3(x,-.693,-6.07),Vector3(run,1.153,.438),grey)
  h.slab(Vector3(x,.119,-6.07),Vector3(run,.53,.441),h.brick)
  for tier in 4:
   var reach=run*.25
   var cx=s*(THROAT+(tier+.5)*reach)
   h.collision(Vector3(cx,-.39+.0415*tier,-6.07),Vector3(reach,1.673+.083*tier,.49))
  for j in 20:
   var a=s*(THROAT+(j+.5)*run/20.)
   var top=.411+.083*floorf(j*.2)
   var extra=top-.404
   if extra>.02:
    h.slab(Vector3(a,.381+extra*.5,-6.07),Vector3(run/20.,extra+.009,.44),h.brick)
   h.slab(Vector3(a,top+noise.randf_range(-.007,.007),-6.07),Vector3(run/20.-.009,.083,.50),rust,Color.WHITE.darkened(.24*noise.randf()))
  for row in 6:
   var n=[13,16,12,17,14,16][row]
   for k in n:
    var px=s*(THROAT+(k+.5)*run/n)
    var py=-1.05+.188*row+noise.randf_range(-.026,.026)
    fieldstone(Vector3(px,py,-6.272),run/n,.192)
  # Stepped returns enclose the ends of the terrace.
  for j in 3:
   var depth=.92-j*.155
   var center=Vector3(s*5.976,-.61,-5.842+j*.31)
   h.slab(center,Vector3(.34,depth,.302),h.brick)
   h.slab(center+Vector3.UP*(depth*.5),Vector3(.386,.079,.304),rust)
  for n in 3:
   var end=Vector3(s*1.433,-.786,-6.48-.442*n)
   var height=1.073-.265*n
   h.slab(end,Vector3(.146,height,.445),granite)
   h.slab(end+Vector3.UP*height*.5,Vector3(.168,.065,.445),pale,Color("d4c7ac"))
 h.finish("SplitFoundationStones",foliage)
 for j in COURSES:
  var y=-.254-.124*(j+1)
  var z=-EDGE-(j+.5)*TREAD
  var depth=y+1.328
  var p=Vector3(0.,y-depth*.5,z)
  var size=Vector3(THROAT*2.,depth,TREAD)
  h.slab(p,size,grey)
  # Separate tread, nosing and vertical shadow band.
  var count=3+j%2
  for i in count:
   var w=2.*THROAT/count
   var x=(i+.5)*w-THROAT
   h.slab(Vector3(x,y-.014,z-.021),Vector3(w-.007,.049,TREAD+.021),pale,Color("d8cdbb") if i%2 else Color("bfb4a6"))
  h.slab(Vector3(0.,y-.053,z-.232),Vector3(THROAT*2.-.02,.024,.021),granite,Color("615345"))
  h.collision(p,size)

func fieldstone(p,w,height):
 # Rough limestone and river stones set in recessed mortar.
 var tint=Color(["a69679","908779","b1a78f","8e7c66","c0b59b","7f786b"][noise.randi_range(0,5)])
 var points=[]
 var front=[]
 var centre=p+Vector3(noise.randf_range(-.035,.035),noise.randf_range(-.021,.021),-.111)
 for j in 7:
  var a=TAU*(j+noise.randf_range(-.11,.11))/7.
  var edge=Vector3(w*.531*cos(a),height*noise.randf_range(.495,.678)*sin(a),0.)
  points.append(p+edge)
  front.append(p+.716*edge+Vector3.FORWARD*noise.randf_range(.055,.108))
 for j in 7:
  var k=(j+1)%7
  face(points[j],points[k],front[k],tint.darkened(.18))
  face(points[j],front[k],front[j],tint.darkened(.095))
  face(front[j],front[k],centre,tint)

func planting():
 # Keep a generous aisle in the centre and the SW side free for the spawn.
 h.surface()
 for z in SHRUBS:
  var foot=Vector3(5.732,-.252,z)
  var height=noise.randf_range(1.217,1.736)
  conifer(foot,height,.357)
 for side in [-1,1]:
  for j in 5:
   var x=side*(2.474+j*.634)
   var z=-5.447+noise.randf_range(-.094,.046)
   conifer(Vector3(x,-.249,z),noise.randf_range(.71,1.28),.311)
  for j in 4:
   var low=Vector3(side*(2.74+j*.62),-1.11,-6.81+noise.randf_range(-.12,.03))
   conifer(low,noise.randf_range(.37,.644),.289)
 h.finish("BimaJunipers",foliage)

func conifer(foot,height,r):
 h.slab(foot+Vector3.UP*.11,Vector3(.074,.236,.075),pale,Color("514137"))
 for j in 6:
  var f=j/6.
  var radius=r*(1.-f*.77)
  var base=foot+Vector3.UP*(.108+f*height*.91)
  var point_on_axis=base+Vector3.UP*(height*(.438-.259*f))
  var dark=Color("3a5746").lightened(f*.109)
  for k in 11:
   var theta=k*TAU/11.+j*.413
   var next=theta+TAU/11.
   var a=base+radius*Vector3(cos(theta),0.,sin(theta))
   var b=base+radius*Vector3(cos(next),0.,sin(next))
   var tip=base+radius*noise.randf_range(.89,1.23)*Vector3(1.13*cos(theta+.29),-.24,1.13*sin(theta+.29))
   var tint=dark.darkened(.38*noise.randf())
   face(point_on_axis,a,tip,tint)
   face(point_on_axis,tip,b,tint.lightened(.063))
