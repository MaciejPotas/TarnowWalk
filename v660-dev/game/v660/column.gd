extends RefCounted

# Plac Katedralny, OSM 10960982470. The stone figure is a fixed sculpture.
const STONE=Color(.762,.712,.625)
const VEIL=Color(.798,.775,.697)
const PALE=Color(.839,.82,.746)
var mesh=preload("res://v660/models.gd").new()
var base:Transform3D
func point(theta,y,r,wave,offset):
 var rad=r+wave*(sin(11.*theta+y*.46)+.41*sin(17.*theta-y))*.61
 return base*Vector3(rad*cos(theta)+offset,y,rad*sin(theta))
func carve(profile,shade,folds=false):
 var batch=mesh.layer(1)
 for j in range(1,profile.size()):
  var u=profile[j-1]
  var v=profile[j]
  var d=Vector2(v[0]-u[0],u[1]-v[1]).normalized()
  for i in 32:
   var a=TAU*i/32.
   var b=TAU*(i+1)/32.
   var normal=base.basis*Vector3(d.x*cos(a+.098),d.y,d.x*sin(a+.098))
   var p=point(a,u[0],u[1],u[2] if folds else 0.,u[3] if folds else 0.)
   var q=point(b,u[0],u[1],u[2] if folds else 0.,u[3] if folds else 0.)
   var r=point(b,v[0],v[1],v[2] if folds else 0.,v[3] if folds else 0.)
   var t=point(a,v[0],v[1],v[2] if folds else 0.,v[3] if folds else 0.)
   if folds:normal=(t-p).cross(q-p).normalized()
   batch.quad(p,q,r,t,normal,shade)
func build(d):
 var pos=Vector3(162.56,d.height(162.56,-116.59),-116.59)
 base=Transform3D(Basis(Vector3.UP,.27),pos)
 mesh.group="Kolumna_NMP"
 for course in [[-.161,2.685,.641],[.192,2.438,.176],[.364,2.125,.185],[.552,1.614,.197],[1.191,1.297,1.122],[1.781,1.455,.118],[1.894,1.53,.129],[1.999,1.162,.109]]:
  var size=Vector3(course[1],course[2],course[1])
  var center=base*Vector3(0,course[0],0)
  mesh.box(center,size,STONE,1,.022,base.basis)
  if course[0]<1.4:d.barrier(center,size).rotation.y=.27
 carve([[2.03,.531],[2.12,.54],[2.19,.425],[2.29,.418],[2.344,.355],[5.599,.303],[5.717,.365],[5.826,.364],[6.084,.492],[6.141,.507],[6.174,.388],[6.282,.419],[6.37,.35]],STONE)
 d.barrier(pos+Vector3.UP*3.86,Vector3(.651,3.98,.651))
 for i in 12:
  var theta=i*TAU/12.
  mesh.tube(point(theta,5.831,.351,0,0),point(theta,6.077,.462,0,0),.077,PALE,1,7)
  mesh.ring(point(theta,6.047,.434,0,0),base.basis*Vector3(cos(theta),0,sin(theta)),.084,.036,STONE,1,10)
 figure()
 attach(d)

func niche(d,t):
 base=t
 mesh.group="Portal_sculpture"
 figure()
 attach(d)

func figure():
 carve([[6.301,.21,.03,.0],[6.413,.333,.077,.0],[6.55,.286,.043,-.021],[6.936,.212,.059,-.073],[7.176,.192,.053,-.045],[7.441,.239,.038,-.012],[7.587,.225,.033,.0],[7.701,.101,.023,.023]],VEIL,true)
 carve([[7.643,.127,.019,.012],[7.734,.166,.024,.021],[7.899,.139,.016,.028],[7.979,.068,.014,.032],[7.996,.0,0.,.032]],PALE,true)
 mesh.box(base*Vector3(.042,7.784,.125),Vector3(.202,.25,.123),STONE,1,.059,base.basis)
 for side in [-1,1]:
  var shoulder=base*Vector3(.182*side,7.514,.067)
  var elbow=base*Vector3(.25*side,7.207,.186)
  var wrist=base*Vector3(.021*side,7.428,.262)
  mesh.tube(shoulder,elbow,.092,VEIL,1,10)
  mesh.tube(elbow,wrist,.069,PALE,1,10)
  mesh.tube(wrist,wrist+base.basis*Vector3(0,.154,-.025),.04,STONE,1,9)

func attach(d):
 var result=mesh.bake()
 for item in result:
  var n=MeshInstance3D.new()
  n.name=item
  n.mesh=result[item]
  d.add_child(n)
