extends RefCounted

# A separate weathering surface follows the cylindrical shafts and the
# soffits. Each fragment has its own broken edge. Distances are in metres.
var h
var pale
var noise=RandomNumberGenerator.new()

func build(host):
 h=host
 noise.seed=719073
 pale=h.d.material("ebe1cc",.94)
 capitals()
 spandrels()
 court()
 preload("res://v660/bima_court.gd").new().build(h)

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
func court():
 var grey=h.d.material("978b7a",.95)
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
