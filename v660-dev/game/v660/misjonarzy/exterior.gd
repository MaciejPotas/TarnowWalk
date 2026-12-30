extends Node3D
# Dimensions are in metres in the coordinates of the baked city mesh.
const BRICK="803a2c"
const TRIM="ad583e"
const SHADE="481f1c"
const STONE="bfa383"
const GLASS="172337"
const COPPER="447268"
const OAK="492519"
const BRASS="d79c48"
var parts={}

func box(p,size,c,basis=Basis.IDENTITY):
 if not parts.has(c):parts[c]=[]
 parts[c].append(Transform3D(basis.scaled_local(size),p))

func bar(a,b,w,c):
 var v=b-a
 box((a+b)*.5,Vector3(w,v.length()+.01,w),c,Basis(Quaternion(Vector3.UP,v.normalized())))

# Blind arches and tower lights, in the YZ plane.
func lancet(p,side,r,h,depth,c):
 var front=p+Vector3.RIGHT*side*depth
 var spring=front+Vector3.UP*h
 box(p+Vector3(side*depth*.5,h*.5,0),Vector3(depth,h,2*r),c)
 for k in [-1,1]:
  var a=spring+Vector3.BACK*r*k
  bar(a-Vector3.UP*h,a,.092,TRIM)
  for i in range(1,9):
   var u=i/8.
   var b=spring+Vector3(0,r*1.52*(1.55*u-.55*u*u),k*r*(1-u*u))
   bar(a,b,.098,TRIM)
   a=b
  for i in 6:
   var u=(i+.5)/6.
   var dy=r*1.52*sqrt(1-u*u)*(1-.18*u)
   box(spring+Vector3(-side*depth*.5,dy*.5,k*r*u),Vector3(depth,dy,r/6.),c)
 box(front,Vector3(.19,.109,2*r+.26),STONE)

func tower(s):
 var x=.055+11.055*s
 var z=-5.626
 var face=Vector3(x,0,z)
 box(face+Vector3(-.32*s,8.85,0),Vector3(.64,17.1,7.18),BRICK)
 for y in [1.32,7.98,8.28,13.71,17.16,17.48]:
  box(Vector3(x,y,z),Vector3(.39,.17,7.36),TRIM)
  box(Vector3(x,y+.105,z),Vector3(.43,.066,7.46),STONE)
 for k in [-1,1]:
  var edge=z+3.31*k
  for t in [[.28,4.61,.91],[4.61,8.74,.72],[8.74,13.2,.51],[13.2,17.33,.32]]:
   var p=Vector3(x+s*(t[2]*.5-.16),(t[0]+t[1])*.5,edge)
   box(p,Vector3(t[2]+.32,t[1]-t[0],.83),BRICK)
   box(Vector3(p.x,t[1],edge),Vector3(t[2]+.42,.22,.93),STONE,Basis(Vector3.BACK,-s*.18))
  lancet(face+Vector3(0,8.92,k*.39),s,.332,1.31,.1,GLASS)
  for i in 6:
   box(Vector3(x+s*.115,9.04+i*.21,z+k*.39),Vector3(.068,.056,.61),SHADE)
 lancet(face+Vector3.UP*2.52,s,.69,2.38,.085,GLASS)
 bar(Vector3(x+s*.1,2.55,z),Vector3(x+s*.1,5.81,z),.086,TRIM)
 for i in range(-4,5):
  var dz=z+i*.638
  lancet(Vector3(x,14.79,dz),s,.265,1.5,.075,SHADE)
  box(Vector3(x+s*.135,16.98,dz),Vector3(.34,.32,.27),TRIM)
 for j in 17:
  box(Vector3(x+s*.102,12.67,z+(j-8)*.349),Vector3(.08,.234,.234),STONE if j%2 else TRIM,Basis(Vector3.RIGHT,PI/4))

 # Square side stair turret. Roof panels converge at the copper finial.
 var foot=Vector3(x+s*.36,0,-8.55)
 box(foot+Vector3.UP*7.26,Vector3(1.46,13.96,1.58),BRICK)
 for y in [1.32,7.99,13.85,14.24]:
  box(foot+Vector3.UP*y,Vector3(1.62,.16,1.77),TRIM)
 for y in [3.18,7.11,10.68]:
  lancet(foot+Vector3(s*.727,y,0),s,.153,1.02,.08,SHADE)
 var roof=SurfaceTool.new()
 roof.begin(Mesh.PRIMITIVE_TRIANGLES)
 var top=foot+Vector3.UP*16.84
 for j in 4:
  var a=foot+Vector3(.94,14.34,.94).rotated(Vector3.UP,j*PI*.5)
  var b=foot+Vector3(.94,14.34,.94).rotated(Vector3.UP,(j+1)*PI*.5)
  for v in [a,top,b]:roof.add_vertex(v)
  bar(a,top,.061,COPPER)
  bar(a,b,.12,COPPER)
 bar(top,top+Vector3.UP*.58,.07,BRASS)
 var mesh=MeshInstance3D.new()
 roof.generate_normals()
 mesh.mesh=roof.commit()
 var mat=StandardMaterial3D.new()
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mat.albedo_color=Color(COPPER)
 mesh.material_override=mat
 mesh.visibility_range_end=186
 add_child(mesh)

var glazing=preload("res://v660/misjonarzy/glass.gd").new()

func transept_glass(s):
 for i in [-1,0,1]:
  var id=(1 if s>0 else 2) if i==0 else (3 if i<0 else 4) if s>0 else 5
  var x=s*14.811+(.531 if s>0 else 0.)
  var z=-33.058+i*2.099
  var w=.955 if i==0 else .667
  var h=14.603 if i==0 else 13.176
  var mesh=SurfaceTool.new()
  mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
  for j in 28:
   for k in [0,1,2,2,3,0]:
    var u=(j+int(k==1 or k==2))/28.
    var crown=sqrt(max(0.,1.-pow(2.*u-1.,2.)))*(1.-.18*abs(2.*u-1.))
    var y=h+1.63*w*crown if k>1 else 6.08
    mesh.set_uv(Vector2(u,1.-(y-6.08)/(h+1.63*w-6.08)))
    mesh.add_vertex(Vector3(x,y,z+(u*2-1)*w))
  mesh.generate_normals()
  var pane=MeshInstance3D.new()
  pane.mesh=mesh.commit()
  var mat=StandardMaterial3D.new()
  mat.cull_mode=BaseMaterial3D.CULL_DISABLED
  mat.albedo_texture=glazing.texture(id)
  mat.albedo_color=Color("657386")
  mat.emission_enabled=true
  mat.emission_texture=mat.albedo_texture
  mat.emission=Color("8996a9")
  mat.emission_energy_multiplier=.095
  pane.material_override=mat
  pane.visibility_range_end=186
  add_child(pane)
  for j in (14 if i==0 else 11):
   box(Vector3(x+.023*s,6.45+.634*j,z),Vector3(.034,.037,w*2.),"263238")

func gable(s):
 var z=-33.058
 var x=15.035*s+(.531 if s>0 else 0.)
 for k in [-1,1]:
  for i in 7:
   var p=Vector3(x,17.91+i*.84,z+k*(3.18-.46*i))
   box(p+Vector3(0,.64,0),Vector3(.38,1.41,.145),SHADE)
   box(p+Vector3(0,1.33,0),Vector3(.44,.135,.269),TRIM)
  bar(Vector3(x,17.68,z+k*3.28),Vector3(x,22.64,z),.208,BRICK)
  var bx=[15.81,15.59,15.36]
  for j in 3:
   var pos=Vector3(s*bx[j]+(.21 if k<0 else .52) * float(s>0),[5.26,10.37,14.44][j],z+4.105*k)
   box(pos+Vector3(-s*.23,.17,0),Vector3(.77,.27,1.155),STONE,Basis(Vector3.BACK,-s*.55))
   box(pos+Vector3(-s*.19,.39,0),Vector3(.71,.059,1.16),COPPER,Basis(Vector3.BACK,-s*.55))
 for j in range(-7,8):
  var offset=.53 if s>0 else 0.
  var p=Vector3(s*14.79+offset,5.88,z+j*.37)
  box(p,Vector3(.42,.43,.179),TRIM)
  box(p+Vector3.UP*.15,Vector3(.53,.128,.28),BRICK)

func doors():
 for cx in [-.932,1.228]:
  for s in [-1,1]:
   var x=cx+s*.431
   box(Vector3(x,2.43,.178),Vector3(.848,3.44,.05),OAK)
   for y in [1.14,2.33,3.56]:
    box(Vector3(x,y,.213),Vector3(.786,.11,.041),SHADE)
    for k in [-1,1]:
     box(Vector3(x+k*.292,y,.242),Vector3(.052,.052,.044),BRASS,Basis(Vector3.BACK,PI/4))
   for j in range(-2,3):
    box(Vector3(x+j*.154,2.43,.209),Vector3(.021,3.44,.028),SHADE)
   for k in [-1,1]:
    box(Vector3(x+k*.376,2.43,.214),Vector3(.059,3.44,.066),TRIM)
   box(Vector3(cx+s*.116,2.26,.27),Vector3(.091,.3,.091),BRASS)
   bar(Vector3(cx,4.21,.17),Vector3(cx+.77*s,4.21,.17),.062,BRASS)
   for i in 5:
    var a=i*PI/10.
    bar(Vector3(cx,4.21,.174),Vector3(cx+.73*s*sin(a),4.21+.73*cos(a),.174),.045,OAK)
 # Gilded tesserae and haloes around the existing Holy Family.
 for i in [-1,0,1]:
  var p=Vector3(.155+i*.405,6.37 if i else 6.09,.28)
  for j in 20:
   var a=j*TAU/20.
   box(p+Vector3(sin(a),cos(a),0)*.168,Vector3(.046,.044,.024),BRASS,Basis(Vector3.BACK,-a))

# The two stock clerestory decals continue below a sloping annex roof.
# Build the brick upstand and its flashing on the exposed side of that joint.
func sacristy():
 box(Vector3(5.43,15.92,-44.55),Vector3(.51,2.52,3.04),BRICK)
 # Replace the cut-off lower sash with a complete clerestory light and sill.
 box(Vector3(5.43,14.75,-49.27),Vector3(.53,4.36,2.64),BRICK)
 box(Vector3(5.52,14.93,-49.27),Vector3(.62,.142,2.52),STONE)
 for k in [-1,1]:
  lancet(Vector3(5.695,15.07,-49.27+.418*k),1,.344,.805,.066,GLASS)
  for y in [15.43,15.8]:
   box(Vector3(5.772,y,-49.27+.418*k),Vector3(.031,.035,.68),"36434a")
 for i in 12:
  box(Vector3(5.54,16.98,-50.5+i*.222),Vector3(.43,.139,.118),TRIM)
 for i in 6:
  var y=14.32+.33*i
  box(Vector3(5.61,y,-46.58+.424*i),Vector3(.24,.125,.64),COPPER,Basis(Vector3.RIGHT,-.65))
 # Support the oversailing roof seams with a continuous fascia and corbels.
 for part in [[-46.55,9.64,5.46,17.29],[-54.14,5.65,5.22,17.22]]:
  var p=Vector3(part[2],part[3],part[0])
  box(p,Vector3(.64,.36,part[1]),BRICK)
  box(p+Vector3.UP*.14,Vector3(.78,.117,part[1]+.06),COPPER)
  for i in int(part[1]/.36):
   box(p+Vector3(.171,-.236,.2+i*.36-part[1]*.5),Vector3(.27,.196,.181),TRIM)
 # Carry the sloping copper apron continuously over the projecting buttress heads.
 var a=Vector3(4.68,18.89,-51.22)
 var b=Vector3(5.69,17.29,-51.22)
 var center=(a+b)*.5
 var slope=Basis(Vector3.BACK,atan2(b.y-a.y,b.x-a.x))
 box(center+Vector3.FORWARD*2.589,Vector3(a.distance_to(b),.105,5.19),"76908b",slope)
 for j in 13:
  var offset=slope.y*.061+Vector3.FORWARD*.417*j
  bar(a+offset,b+offset,.035,"40585a")
 for z in [-51.24,-53.,-56.36]:
  box(Vector3(5.37,16.98,z),Vector3(.64,.32,.76),STONE)
  box(Vector3(5.61,17.29,z),Vector3(.42,.22,.78),COPPER,Basis(Vector3.BACK,-.64))

func build():
 position=Vector3(-610,-12.5,365.5)
 rotation.y=.6299
 for s in [-1,1]:
  tower(s)
  gable(s)
  transept_glass(s)
 doors()
 sacristy()
 for tint in parts:
  var mm=MultiMesh.new()
  mm.mesh=BoxMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.instance_count=parts[tint].size()
  for i in mm.instance_count:mm.set_instance_transform(i,parts[tint][i])
  var obj=MultiMeshInstance3D.new()
  obj.multimesh=mm
  var mat=StandardMaterial3D.new()
  mat.albedo_color=Color(tint)
  obj.material_override=mat
  if tint==BRICK:
   var m=ShaderMaterial.new()
   m.shader=preload("res://v660/misjonarzy/finish.gdshader")
   m.set_shader_parameter("mode",1)
   m.set_shader_parameter("paint",Color(tint))
   obj.material_override=m
  obj.visibility_range_end=186
  obj.visibility_range_end_margin=12
  add_child(obj)
 parts.clear()
