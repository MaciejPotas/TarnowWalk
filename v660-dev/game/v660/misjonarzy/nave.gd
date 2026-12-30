extends Node3D
# Local metres. The chancel is north (-Z).
const IVORY="e6ccb1"
const RED="be6d53"
const GOLD="c28b42"
const WOOD="48261c"
const OCHRE="e8c99a"
var batches={}
var walls=[]
var shell=SurfaceTool.new()
var masonry=SurfaceTool.new()

func quad(a,b,c,d):
 for vertex in [a,b,c,a,c,d]:masonry.add_vertex(vertex)

# Extrude the curved reveal between the two spandrel faces.
func arcade(p,axis,r,h,depth,top):
 var normal=axis.cross(Vector3.UP)*depth*.5
 for signum in [-1,1]:
  var a=p+axis*r*signum
  for i in range(1,25):
   var u=i/24.
   var b=p+axis*r*signum*(1-u*u)+Vector3.UP*h*(1.55*u-.55*u*u)
   for k in [-1,1]:
    var offset=normal*k
    quad(a+offset,b+offset,Vector3(b.x,top,b.z)+offset,Vector3(a.x,top,a.z)+offset)
   quad(a-normal,a+normal,b+normal,b-normal)
   a=b

func pendant(x,z):
 var center=Vector3(x,3.98,z)
 for j in 16:
  var dir=Vector3.RIGHT.rotated(Vector3.UP,j*TAU/16.)
  var a=center+dir*.414
  for y in [-.09,0.,.09]:
   var b=center+dir.rotated(Vector3.UP,TAU/16.)*.414
   line(a+Vector3.UP*y,b+Vector3.UP*y,.058 if y==0 else .03,WOOD if y==0 else GOLD)
  line(a-Vector3.UP*.15,a+Vector3.UP*.18,.032,GOLD)
  if j%4==0:line(a,center+Vector3.UP*2.15,.019,WOOD)
  if j%2==0:
   box(a-Vector3.UP*.172,Vector3(.069,.099,.069),"ffe6bc",Basis(Vector3.BACK,PI/4),true)
 line(center+Vector3.UP*2.15,center+Vector3.UP*3.23,.023,GOLD)
 lamp(center-Vector3.UP*.2,3.14,.49,"ffd68e")


func box(p,size,c,rot=Basis.IDENTITY,lit=false):
 var key=[c,lit]
 if not batches.has(key):batches[key]=[]
 batches[key].append(Transform3D(rot.scaled_local(size),p))

func line(a,b,w,c):
 var d=b-a
 if d.length()<0.001:return
 box((a+b)*.5,Vector3(w,d.length()+.018,w),c,Basis(Quaternion(Vector3.UP,d.normalized())))

func block(x,z,w,d):
 walls.append(Rect2(x-w*.5,z-d*.5,w,d).grow(.24))

func arch(p,axis,r,h,w,c):
 for side in [-1,1]:
  var last=p+side*axis*r
  for i in range(1,17):
   var u=float(i)/16
   var pt=p+side*axis*r*(1-u*u)+Vector3.UP*h*(1.55*u-.55*u*u)
   line(last,pt,w,c)
   last=pt

func rise(u):
 return sqrt(max(0.,1.-u*u))*(1.-.18*abs(u))

func finish(mode,color):
 var m=ShaderMaterial.new()
 m.shader=preload("res://v660/misjonarzy/finish.gdshader")
 m.set_shader_parameter("mode",mode)
 m.set_shader_parameter("paint",Color(color))
 return m

# Each web spans two diagonal ribs. Sample across it as well as along it.
func vault(x,z,h,w,d,star=false):
 var center=Vector3(x,h,z)
 for side in [-1,1]:
  for flip in [false,true]:
   var axis=Vector3.RIGHT*w if flip else Vector3.BACK*d
   var normal=Vector3.BACK*d if flip else Vector3.RIGHT*w
   for i in 16:
    var t=sin(i*PI/32)
    var s=sin((i+1)*PI/32)
    var a=center+axis*t+Vector3.UP*3.1*rise(t)
    var b=center+axis*s+Vector3.UP*3.1*rise(s)
    for k in [-1,1]:
     var c=center+(a-center)*Vector3(k,1,k)
     var e=center+(b-center)*Vector3(k,1,k)
     var pts=[c+normal*side*t,c+normal*side,e+normal*side,e+normal*side*s]
     for j in [0,1,2,2,3,0]:shell.add_vertex(pts[j])
     if flip:
      line(pts[0]-Vector3.UP*.075,pts[3]-Vector3.UP*.075,.154,RED)
      line(pts[0]-Vector3.UP*.161,pts[3]-Vector3.UP*.161,.036,GOLD)
     if side==1 or star:
      line(pts[1]-Vector3.UP*.06,pts[2]-Vector3.UP*.06,.155,RED)
     if star and not flip and k==1:
      line(center+normal*side*t+Vector3.UP*(3.02-.1*t),center+normal*side*s+Vector3.UP*(3.02-.1*s),.115,RED)
 boss(center+Vector3.UP*2.9,.26)

func boss(p,r):
 for i in 8:
  var dir=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/8)
  box(p+dir*r*.76,Vector3(r*.47,.11,r*.47),GOLD,Basis(Vector3.UP,i*TAU/8))
 for i in 2:
  box(p,Vector3(r*1.35,.17,r*1.35),WOOD,Basis(Vector3.UP,i*PI/4))
 box(p-Vector3.UP*.091,Vector3(r*.75,.04,r*.75),GOLD,Basis(Vector3.UP,PI/4))

var glazing=preload("res://v660/misjonarzy/glass.gd").new()

func glass(p,axis,width,height,id=0):
 var mesh=SurfaceTool.new()
 mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
 var crown=min(width*.71,1.58)
 var side=axis.normalized()
 for i in 32:
  for j in [0,1,2,2,3,0]:
   var u=(i+int(j==1 or j==2))/32.
   var y=height+crown*rise(2*u-1) if j>=2 else 0.
   mesh.set_uv(Vector2(u,1.-y/(height+crown)))
   mesh.add_vertex(p+side*(u-.5)*width+Vector3.UP*y)
 mesh.generate_normals()
 var pane=MeshInstance3D.new()
 var mat=StandardMaterial3D.new()
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mat.albedo_texture=glazing.texture(id)
 mat.albedo_color=Color(1.48,1.48,1.48) if id==0 else Color(1.17,1.17,1.17)
 pane.mesh=mesh.commit()
 pane.material_override=mat
 add_child(pane)
 for k in [-1,1]:
  var a=p+side*k*width*.5
  line(a,a+Vector3.UP*height,.099,RED)
 box(p-Vector3.UP*.068,Vector3(width+.31,.117,.24),IVORY,Basis(side,Vector3.UP,side.cross(Vector3.UP)))
 arch(p+Vector3.UP*height,side,width*.5,crown,.116,RED)

func lamp(p,r,energy,col):
 var l=OmniLight3D.new()
 add_child(l)
 l.position=p
 l.omni_range=r
 l.light_color=Color(col)
 l.light_energy=energy
 l.omni_attenuation=.85
 if p.z==-22 or p.z==1:l.shadow_enabled=true

func chandelier(z):
 var top=Vector3(0,15.7,z)
 line(top,top-Vector3.UP*9.1,.045,GOLD)
 for tier in 3:
  var r=[.59,1.19,.67][tier]
  var center=Vector3(0,6.65+tier*.69,z)
  for i in 16:
   var dir=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/16)
   var a=center+dir*r
   line(a,center+dir.rotated(Vector3.UP,TAU/16)*r,.065,GOLD)
   line(a,center+Vector3.UP*(1.05 if tier else -.58),.028,GOLD)
   box(a+Vector3.UP*.16,Vector3(.075,.29,.075),"ffda85",Basis.IDENTITY,true)
   box(a-Vector3.UP*.17,Vector3(.05,.24,.05),GOLD)
   var other=center+dir.rotated(Vector3.UP,TAU/16)*r
   var low=(a+other)*.5-Vector3.UP*.235
   line(a,low,.018,GOLD)
   line(other,low,.018,GOLD)
   box(low-Vector3.UP*.063,Vector3(.052,.09,.052),"ecd294",Basis(Vector3.BACK,PI/4))
   if i%4==0:line(a,top-Vector3.UP*5.77,.018,GOLD)
 lamp(Vector3(0,6.3,z),9,1.26,"ffd597")

func furnish():
 masonry.begin(Mesh.PRIMITIVE_TRIANGLES)
 masonry.set_smooth_group(-1)
 shell.begin(Mesh.PRIMITIVE_TRIANGLES)
 shell.set_smooth_group(-1)
 var floor_mesh=MeshInstance3D.new()
 floor_mesh.mesh=PlaneMesh.new()
 floor_mesh.mesh.size=Vector2(26,48)
 floor_mesh.position.z=-6
 floor_mesh.material_override=finish(0,IVORY)
 add_child(floor_mesh)
 for i in 3:
  box(Vector3(0,.06+i*.12,-23.4-i*.2),Vector3(8-i*.32,.12,13.2-i*.4),IVORY)
 for side in [-1,1]:
  var x=side*4.0
  for z in [-17,-3,2.33,7.67,13]:
   block(x,z,1.12,1.12)
   for part in [[.4,.8,1.2,RED],[4,6.4,.85,OCHRE],[6.9,.26,1.1,RED],[7.1,.12,1.2,GOLD],[8.65,3,.74,IVORY]]:
    box(Vector3(x,part[0],z),Vector3(part[2],part[1],part[2]),part[3])
   for dx in [-.4,.4]:
    for dz in [-.4,.4]:line(Vector3(x+dx,.65,z+dz),Vector3(x+dx,10,z+dz),.135,RED)
  for row in 3:
   var mid=[-.335,5.,10.335][row]
   var half=2.67
   vault(side*5.82,mid,5.25,1.82,half)
   arcade(Vector3(x,4.25,mid),Vector3.BACK,2.32,2.9,.63,15.65)
   pendant(x,mid)
   for dx in [-.37,.37]:
    for k in 3:arch(Vector3(x+dx,4.25,mid),Vector3.BACK,half-.39+k*.13,2.88+k*.1,.125,[RED,IVORY,RED][k])
   gallery(side,mid)
   glass(Vector3(7.43*side,2.4,mid),Vector3.BACK,2.15,2.4,6+row)
   lamp(Vector3(6*side,4,mid),6,1.02,"b7dcff")
   if side==1:vault(0,mid,12.05,4,half)
  vault(side*5.82,15.38,2.23,1.82,2.38)
  for z in [13.,17.76]:
   box(Vector3(side*4.,1.16,z),Vector3(.41,2.32,.42),RED)
   console_at(Vector3(side*4.,2.34,z))
   block(side*4.,z,.41,.42)
  lamp(Vector3(side*5.47,3.69,15.34),4.6,.89,"ffdb98")
  box(Vector3(side*7.72,5,7.5),Vector3(.36,10,21),OCHRE)
  box(Vector3(side*10.2,8,-3),Vector3(5.2,16,.3),OCHRE)
  box(Vector3(side*12.7,8,-10),Vector3(.36,16,14),OCHRE)
  if side==1:
   box(Vector3(side*8.4,8,-17.25),Vector3(8.9,16,.45),OCHRE)
  else:
   chapel()
  for z in [-6,-14]:
   block(side*7.55,z,1.1,1.1)
   box(Vector3(side*7.55,6,z),Vector3(1.1,12,1.1),OCHRE)
   for y in [.6,4.1,7.8,11.8]:
    box(Vector3(side*7.55,y,z),Vector3(1.34,.27,1.34),RED)
  for i in [-1,0,1]:
   var art=(1 if side>0 else 2) if i==0 else (3 if i<0 else 4) if side>0 else 5
   glass(Vector3(side*12.45,4.75,-10+2.17*i),Vector3.BACK,2.38 if not i else 1.53,7.1 if not i else 5.62,art)
  for j in 9:
   var p=Vector3(side*12.34,3.1,-13.1+.775*j)
   arch(p+Vector3.UP*.61,Vector3.BACK,.36,.48,.091,RED)
   line(p+Vector3.BACK*.36,p+Vector3.BACK*.36+Vector3.UP*.62,.072,RED)
  line(Vector3(side*12.34,3.1,-13.46),Vector3(side*12.34,3.72,-13.46),.072,RED)
  for y in [3.,4.37]:box(Vector3(side*12.36,y,-10),Vector3(.32,.13,7.36),RED)
  lamp(Vector3(side*10,8,-10),9,1.48,"c0e0ff")
  vault(side*9.745,-10,11.9,2.745,4.,true)
  for z in [-4.5,-15.5]:
   vault(side*9.745,z,11.9,2.745,1.5)
  for z in [-6,-14]:
   console_at(Vector3(12.49*side,11.88,z))
   console_at(Vector3(7.08*side,11.88,z))
   line(Vector3(12.44*side,1.53,z),Vector3(12.44*side,11.72,z),.121,RED)
  box(Vector3(x,8,-22),Vector3(.55,16,10),IVORY)
  for z in [-19.25,-23.75]:
   glass(Vector3(side*3.65,4.2,z),Vector3.BACK,2.4,7.7)
   arch(Vector3(side*3.52,11.86,z),Vector3.BACK,2.12,2.66,.15,RED)
  var rot=Basis(Vector3.UP,-side*PI/4)
  box(Vector3(side*2.85,7.6,-28.3),Vector3(3.8,15.2,.36),OCHRE,rot)
  glass(Vector3(side*2.62,3.8,-28.01),rot.x,2.45,8.35)
  block(side*7,-16,3,1.4)
  var niche=Vector3(side*6.28,5.17,-16.975)
  for i in 3:
   var r=1.69+i*.107
   var origin=niche+Vector3.BACK*.056*i
   arch(origin,Vector3.RIGHT,r,2.012+i*.124,.107,[GOLD,IVORY,RED][i])
   for dx in [-r,r]:
    var a=origin+Vector3.RIGHT*dx
    line(a-Vector3.UP*5.06,a,.114,[GOLD,IVORY,RED][i])
  for j in 35:
   var u=(j-17)/17.5
   var h=4.9+1.93*rise(u)
   box(Vector3(side*6.28+u*1.63,h*.5,-16.999),Vector3(.095,h,.031),"b88b60")
  for y in [7.85,8.05]:
   box(Vector3(side*6.22,y,-16.954),Vector3(3.91,.132,.19),RED)
  arch(Vector3(side*6.23,9.21,-16.916),Vector3.RIGHT,1.79,2.43,.136,RED)
  block(side*10.08,-3.93,3.16,1.13)
  lamp(Vector3(side*10,3.7,-6.14),4.6,1.28,"ffd695")
  confessional(side)
 for z in [-19.25,-23.75,-28.]:
  vault(0,z,12.05,4,2.25)
 crossing()
 trim()
 box(Vector3(0,8,-29.65),Vector3(3.6,16,.4),OCHRE)
 box(Vector3(0,8,18),Vector3(22,16,.4),OCHRE)
 for seg in [[7.5,21],[-23.5,13]]:box(Vector3(0,15.9,seg[0]),Vector3(27,.32,seg[1]),IVORY)
 box(Vector3(0,18.6,-10),Vector3(27,.32,14),IVORY)
 choir()
 fittings()
 block(0,-26,5,1.5)
 block(0,-18.5,2.45,1)
 block(-2.45,-18.4,.65,.65)
 chandelier(-18.05)
 lamp(Vector3(0,6,1),12,1.05,"fff1dc")
 lamp(Vector3(0,6,10),10,.9,"fff1dc")
 lamp(Vector3(0,13,-10),8,.71,"ffdfa8")
 lamp(Vector3(0,6,-22),12,2.18,"ffe2ac")
 var arches=MeshInstance3D.new()
 masonry.generate_normals()
 arches.mesh=masonry.commit()
 var plaster=StandardMaterial3D.new()
 plaster.cull_mode=BaseMaterial3D.CULL_DISABLED
 plaster.albedo_color=Color(OCHRE)
 arches.material_override=plaster
 add_child(arches)
 var ceiling=MeshInstance3D.new()
 shell.generate_normals()
 ceiling.mesh=shell.commit()
 ceiling.material_override=finish(2,"e4d4c2")
 add_child(ceiling)
 for key in batches:
  var mm=MultiMesh.new()
  mm.mesh=BoxMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.instance_count=batches[key].size()
  for i in mm.instance_count:mm.set_instance_transform(i,batches[key][i])
  var obj=MultiMeshInstance3D.new()
  obj.multimesh=mm
  var material=StandardMaterial3D.new()
  material.albedo_color=Color(key[0])
  if key[1]:
   material.emission_enabled=true
   material.emission=material.albedo_color
   material.emission_energy_multiplier=1.05
  obj.material_override=finish(1,RED) if key[0]==RED else material
  add_child(obj)
 batches.clear()
 for path in ["pews","altar"]:
  var item=load("res://v660/misjonarzy/"+path+".gd").new()
  add_child(item)
  item.furnish()
 for shape in find_children("*","CollisionShape3D",true,false):
  if shape.shape is BoxShape3D:
   var size=shape.shape.size
   var pos=shape.global_position
   block(pos.x,pos.z,size.x,size.z)

func eye_height(p):
 return 1.66+.36*smoothstep(16.8,17.42,-p.z) if abs(p.x)<4 else 1.66

func clear_at(p):
 if abs(p.x)>12.02 or p.z>17.15 or p.z< -28.15:return false
 if p.z> -3.4 and abs(p.x)>7.1:return false
 if p.z< -16.65 and p.x< -3.36:
  if p.x> -4.67 or p.x< -10.35 or p.z< -26.54:return false
  if p.z> -17.9 and (p.x> -8.67 or p.x< -10.05):return false
  if p.z< -24.8 and abs(p.x+7.5)<2.06:return false
 elif p.z< -16.65 and abs(p.x)>3.36:return false
 if p.z< -26 and p.x> -4.67 and abs(p.x)>2.6:return false
 for rect in walls:
  if rect.has_point(Vector2(p.x,p.z)):return false
 return true

# Architekt VI, plate 9. Eight corners and an inner star of sixteen ribs.
func crossing():
 var center=Vector3(0,18.3,-10)
 var ring=[]
 var inner=[]
 for i in 8:
  var dir=Vector3.RIGHT.rotated(Vector3.UP,(i+.5)*PI/4)
  ring.append(center+Vector3(clamp(dir.x*10.45,-7.,7.),-6.25,clamp(dir.z*10.45,-7.,7.)))
  inner.append(center+dir*4.85-Vector3.UP*1.28)
 for i in 8:
  var j=(i+1)%8
  var a=ring[i]
  var b=ring[j]
  var peak=(inner[i]+inner[j])*.5+Vector3.UP*.34
  var painting=SurfaceTool.new()
  painting.begin(Mesh.PRIMITIVE_TRIANGLES)
  for k in 12:
   var u=k/12.
   var v=(k+1)/12.
   var p=a.lerp(b,u)+Vector3.UP*3.1*rise(2*u-1)
   var q=a.lerp(b,v)+Vector3.UP*3.1*rise(2*v-1)
   line(p-Vector3.UP*.12,q-Vector3.UP*.12,.218,RED)
   line(p-Vector3.UP*.235,q-Vector3.UP*.235,.047,GOLD)
   for vertex in [p,q,peak]:shell.add_vertex(vertex)
   if i%2==0:
    # Each diagonal arch also springs into a short corner web.
    var corner=Vector3(sign(a.x)*7.,12.05,-10.+sign(a.z+10.)*7.)
    for vertex in [p,corner,q]:shell.add_vertex(vertex)
    if k==5:
     line(corner-Vector3.UP*.09,q-Vector3.UP*.09,.14,RED)
     line(corner-Vector3.UP*.17,q-Vector3.UP*.17,.038,GOLD)
     console_at(corner)
   var span=2.41 if i%2 else 1.36
   painting.set_uv(Vector2((u-.5)*span+.5,1.04))
   painting.add_vertex(p-Vector3.UP*.022)
   painting.set_uv(Vector2((v-.5)*span+.5,1.04))
   painting.add_vertex(q-Vector3.UP*.022)
   painting.set_uv(Vector2(.5,-.38))
   painting.add_vertex(peak-Vector3.UP*.022)
  painting.generate_normals()
  var fresco=MeshInstance3D.new()
  fresco.mesh=painting.commit()
  var mat=StandardMaterial3D.new()
  mat.cull_mode=BaseMaterial3D.CULL_DISABLED
  mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
  mat.texture_repeat=false
  mat.albedo_texture=glazing.angel()
  fresco.material_override=mat
  add_child(fresco)
  for vertex in [a,peak,inner[i],b,inner[j],peak,center,inner[i],peak,center,peak,inner[j]]:shell.add_vertex(vertex)
  for pair in [[a,inner[i]],[inner[i],peak],[peak,inner[j]],[peak,center],[center,inner[i]]]:
   line(pair[0]-Vector3.UP*.085,pair[1]-Vector3.UP*.085,.15,RED)
   line(pair[0]-Vector3.UP*.17,pair[1]-Vector3.UP*.17,.041,GOLD)
  var split=inner[i].lerp(center,.62)
  var node=peak.lerp(center,.71)
  line(split-Vector3.UP*.15,node-Vector3.UP*.15,.109,GOLD)
  line(node-Vector3.UP*.15,inner[j].lerp(center,.62)-Vector3.UP*.15,.109,GOLD)
  boss(split-Vector3.UP*.155,.174)
  boss(peak-Vector3.UP*.155,.17)
  boss(inner[i]-Vector3.UP*.18,.29)
 boss(center-Vector3.UP*.22,.59)


func trim():
 for side in [-1,1]:
  for z in [-17.,-3.]:
   box(Vector3(6.5*side,17,z),Vector3(13,3,.32),IVORY)
  box(Vector3(12.65*side,17,-10),Vector3(.34,3,14),IVORY)
  for y in [.24,1.42,1.54]:
   box(Vector3(7.46*side,y,7.5),Vector3(.14,.12,21),RED)
   box(Vector3(3.62*side,y,-22),Vector3(.16,.12,10),WOOD)
   box(Vector3(12.41*side,y,-10),Vector3(.16,.12,14),RED)
  for j in 17:
   var z=-17.4-j*.56
   box(Vector3(side*3.65,1.17,z),Vector3(.085,1.63,.55),WOOD)
   box(Vector3(side*3.58,1.14,z),Vector3(.09,1.34,.44),"78412b")
   arch(Vector3(side*3.52,1.51,z),Vector3.BACK,.2,.29,.035,GOLD)
  for z in [-19.25,-23.75]:
   for dz in [-1.6,-.8,0.,.8,1.6]:
    arch(Vector3(side*3.51,3.2,z+dz),Vector3.BACK,.39,.61,.09,RED)
    line(Vector3(side*3.51,1.98,z+dz-.39),Vector3(side*3.51,3.2,z+dz-.39),.075,RED)
   box(Vector3(side*3.54,4,z),Vector3(.25,.15,4.52),GOLD)
  for k in 7:
   var z=1.95*k+.12
   for y in [1.21,2.18]:box(Vector3(side*7.36,y,z),Vector3(.12,.06,.77),GOLD)
   box(Vector3(side*7.38,1.706,z),Vector3(.09,1.04,.74),WOOD)
   line(Vector3(side*7.31,1.52,z),Vector3(side*7.31,2.066,z),.055,GOLD)
   line(Vector3(side*7.31,1.897,z-.21),Vector3(side*7.31,1.897,z+.21),.055,GOLD)
   var number=Label3D.new()
   var index=k if side<0 else 13-k
   number.text=["I","II","III","IV","V","VI","VII","VIII","IX","X","XI","XII","XIII","XIV"][index]
   number.font_size=42
   number.outline_size=0
   number.pixel_size=.0031
   number.position=Vector3(side*7.294,1.365,z)
   number.rotation.y=-side*PI/2
   number.modulate=Color("f7ce8a")
   add_child(number)
   arch(Vector3(side*7.31,2.18,z),Vector3.BACK,.35,.167,.063,WOOD)
   for dz in [-.337,.337]:
    box(Vector3(side*7.313,1.71,z+dz),Vector3(.09,1,.053),"78412b")
  for i in 3:
   for j in 3:
    box(Vector3(side*(.3+i*.51),.45+j*.75,17.56),Vector3(.44,.67,.08),"18362e")
  box(Vector3(side*.16,1.15,17.46),Vector3(.09,.26,.1),GOLD)


func gallery(side,z):
 var x=side*3.61
 for i in range(-2,3):
  var p=Vector3(x,8.04,z+i*.88)
  for j in 13:
   var u=(j-6)/6.5
   var h=1.15+.62*rise(u)
   box(p+Vector3(side*.06,h/2,.44*u),Vector3(.07,h,.069),"503a32")
  arch(p+Vector3.UP*1.15,Vector3.BACK,.44,.62,.107,RED)
  for dz in [-.44,.44]:
   box(p+Vector3(0,.57,dz),Vector3(.21,1.2,.15),RED)
   for y in [.08,1.04,1.16]:
    box(p+Vector3(0,y,dz),Vector3(.28,.067,.25),IVORY)
 box(Vector3(x,7.93,z),Vector3(.41,.18,5.34),RED)
 box(Vector3(x,8.03,z),Vector3(.47,.062,5.34),GOLD)
 glass(Vector3(x,10.45,z),Vector3.BACK,1.63,2.14)
 lamp(Vector3(side*2.92,11.8,z),6.5,1.38,"dceeff")

func choir():
 box(Vector3(0,5.56,16),Vector3(15.3,.52,4.35),WOOD)
 box(Vector3(0,6,14),Vector3(8,1.25,.44),OCHRE)
 for y in [5.36,5.72,6.53]:
  box(Vector3(0,y,13.71),Vector3(8,.128,.26),RED)
 for col in range(-13,14):
  box(Vector3(col*.28,6.15,13.764),Vector3(.134,.46,.076),WOOD)
 for i in [-1,0,1]:
  var x=i*2.82
  var r=1.56 if not i else 1.09
  var h=1.97 if not i else 1.6
  arcade(Vector3(x,2.73,14),Vector3.RIGHT,r,h,.46,5.51)
  for j in 2:
   arch(Vector3(x,2.73,13.71-j*.042),Vector3.RIGHT,r+j*.092,h+j*.108,.102,[IVORY,RED][j])
  # Short blind arches above the central opening, larger cusps to either side.
  var count=7 if i==0 else 2
  var step=1.89*r/count
  for k in count:
   var p=Vector3(x+(k-(count-1)*.5)*step,5.08 if i==0 else 4.85,13.69)
   arch(p,Vector3.RIGHT,step*.46,.19 if i==0 else .42,.079,RED)
   for edge in [-1,1]:
    var root=p+Vector3.RIGHT*edge*step*.46
    line(root-Vector3.UP*.226,root,.068,RED)
    box(root-Vector3.UP*.216,Vector3(.09,.068,.106),IVORY)
 for x in [-3.88,-1.66,1.66,3.88]:
  box(Vector3(x,5.48,13.63),Vector3(.19,2.09,.22),RED)
  for y in [5.4,6.47]:box(Vector3(x,y,13.6),Vector3(.26,.1,.24),IVORY)
 for x in [-1.66,1.66]:
  box(Vector3(x,1.36,14),Vector3(.42,2.72,.47),RED)
  block(x,14,.42,.47)
  box(Vector3(x,4.17,14.01),Vector3(.241,3.,.46),RED)
  for y in [.16,2.5,2.68]:
   box(Vector3(x,y,14),Vector3(.58,.14,.62),IVORY)
 for signum in [-1,1]:
  glass(Vector3(signum*.87,.15,17.55),Vector3.RIGHT,1.72,2.05)
 vault(0,15.5,12.05,3.8,2.25)
 for s in [-1,1]:console_at(Vector3(s*3.8,12.05,17.74))
 glass(Vector3(0,7.12,17.53),Vector3.RIGHT,6.6,5.21)
 box(Vector3(0,7.04,15.4),Vector3(7.7,1.88,1.27),WOOD)
 for k in range(-3,4):
  var x=k*1.055
  var h=[3.05,2.27,2.64,1.91][abs(k)]
  var z=14.45+.16*(abs(k)%2)
  box(Vector3(x,7.68+h*.46,z+.24),Vector3(1.09,h,.31),WOOD)
  for j in range(-4,5):
   var length=h-.18-abs(j)*.117
   box(Vector3(x+j*.111,7.73+length/2,z),Vector3(.094,length,.14),"c6c3b9")
   box(Vector3(x+j*.111,8.11+.045*abs(j),z-.078),Vector3(.083,.064,.022),WOOD)
  # Openwork gable, finial and crockets on the organ case.
  var peak=Vector3(x,7.81+h,z-.16)
  box(peak+Vector3.UP*.15,Vector3(.065,.42,.092),GOLD)
  box(peak+Vector3.UP*.23,Vector3(.168,.065,.09),GOLD)
  for side in [-1,1]:
   var col=x+side*.519
   box(Vector3(col,7.71+h*.48,z),Vector3(.09,h+.25,.32),GOLD)
   var corner=Vector3(col,7.7+h-.51,z-.16)
   line(corner,peak,.12,WOOD)
   line(corner+Vector3.FORWARD*.064,peak+Vector3.FORWARD*.064,.051,GOLD)
   for u in [.22,.48,.74]:
    box(corner.lerp(peak,u)+Vector3(side*.034,.06,0),Vector3(.076,.108,.103),GOLD,Basis(Vector3.BACK,-side*.61))
   for y in [7.88,7.7+h-.53,7.7+h+.32]:
    box(Vector3(col,y,z),Vector3(.151,.073,.384),WOOD)
   line(Vector3(col,7.7+h,z),Vector3(col,7.7+h+.55,z),.059,GOLD)
  for y in [7.6,7.74]:box(Vector3(x,y,z),Vector3(1.12,.086,.37),GOLD)
 lamp(Vector3(0,10.35,13.16),6,2.6,"9bb5ff")
 lamp(Vector3(0,2.4,16),6,1.85,"fff3e7")

func fittings():
 for side in [-1,1]:
  for z in [-17.,-3.,2.33,7.67,13.]:
   var p=Vector3(3.42*side,2.96,z)
   line(p,p-Vector3.RIGHT*side*.3,.052,GOLD)
   for i in [-1,1]:
    var a=p+Vector3(-side*.28,.14,i*.139)
    line(p-Vector3.RIGHT*side*.3,a,.038,GOLD)
    box(a,Vector3(.119,.177,.126),"ffe3ac",Basis(Vector3.UP,PI/4),true)
   lamp(p-Vector3.RIGHT*side*.4,2.3,.52,"ffcc83")
  var p=Vector3(1.21*side,.802,12.337)
  box(p,Vector3(.431,.324,.14),WOOD)
  box(p+Vector3.BACK*.075,Vector3(.396,.286,.018),IVORY)
  var label=Label3D.new()
  label.text="OFIARA\nNA UBOGICH" if side==1 else "OFIARA\nNA POTRZEBY\nKOŚCIOŁA"
  label.position=p+Vector3.BACK*.087
  label.modulate=Color("2a201c")
  label.font_size=42 if side==1 else 34
  label.pixel_size=.00135
  label.outline_size=0
  add_child(label)
  for z in [-17.,-3.]:
   if side==1:
    for i in 3:arch(Vector3(0,10.26,z+.1*i),Vector3.RIGHT,3.64+i*.14,4.19+i*.12,.181,RED)
   box(Vector3(4*side,11,z),Vector3(.91,2.15,.88),RED)
 var p=Vector3(0,9.44,-16.88)
 arch(p-Vector3.UP*1.26,Vector3.RIGHT,3.95,1.23,.174,WOOD)
 for s in [-1,1]:
  var end=p+Vector3(s*3.84,-1.26,0)
  line(end,end+Vector3.UP*.93,.17,WOOD)
  line(end+Vector3.UP*.93,p+Vector3(s*1.58,-.33,0),.151,WOOD)
  for j in 5:
   line(end+Vector3(-s*(.23+j*.27),.89,0),end+Vector3(-s*(.23+j*.27),.24+j*.118,0),.057,WOOD)
 box(p+Vector3.UP*1.14,Vector3(.175,4.5,.165),WOOD)
 box(p+Vector3.UP*2.28,Vector3(2.44,.157,.17),WOOD)
 box(p+Vector3(0,1.67,.17),Vector3(.33,.86,.216),"b4875f")
 box(p+Vector3(0,2.27,.23),Vector3(.241,.33,.238),"a57553",Basis(Vector3.BACK,.26))
 for s in [-1,1]:
  line(p+Vector3(0,1.98,.17),p+Vector3(s*1.06,2.29,.17),.103,"b4875f")
  line(p+Vector3(.093*s,1.33,.16),p+Vector3(0,.16,.18),.137,"b4875f")
 box(p+Vector3(0,1.18,.18),Vector3(.43,.32,.28),IVORY)
 box(Vector3(3.21,3.5,-16.3),Vector3(1.39,.86,.13),WOOD)
 box(Vector3(3.21,3.5,-16.22),Vector3(1.32,.788,.04),"1d1b20")

func console_at(p):
 for i in 3:
  var r=.24+.118*i
  box(p+Vector3.UP*(-.37+i*.116),Vector3(r,.13,r),GOLD if i==1 else RED)

func chapel():
 # Western Rosary Chapel, connected via the passage beside the side altar.
 box(Vector3(-6.19,7.95,-17.25),Vector3(4.65,15.9,.45),OCHRE)
 box(Vector3(-11.56,7.95,-17.25),Vector3(2.62,15.9,.45),OCHRE)
 arcade(Vector3(-9.38,3.15,-17.25),Vector3.RIGHT,.894,1.22,.442,4.44)
 box(Vector3(-9.38,10.15,-17.25),Vector3(1.81,11.5,.45),OCHRE)
 arch(Vector3(-9.38,3.15,-16.96),Vector3.RIGHT,.9,1.23,.135,RED)
 for side in [-1,1]:
  box(Vector3(-7.5+3.41*side,5,-21.96),Vector3(.32,10.,9.26),IVORY)
  var rot=Basis(Vector3.UP,-side*PI/4)
  box(Vector3(-7.5+side*2.35,5,-27.38),Vector3(3.08,10,.35),OCHRE,rot)
  glass(Vector3(-7.5+side*2.09,2.07,-27.14),rot.x,1.41,4.4,7 if side==1 else 8)
  for z in [-19.69,-23.97]:
   arch(Vector3(-7.5+side*3.14,5.33,z),Vector3.BACK,2.14,2.65,.145,RED)
   if side<0:glass(Vector3(-10.68,1.91,z),Vector3.BACK,1.45,3.71,6)
 box(Vector3(-7.5,5,-28.35),Vector3(3.1,10,.36),OCHRE)
 for side in [-1,1]:
  for z in [-17.62,-21.76,-26.18]:
   console_at(Vector3(-7.5+side*3.23,6.14,z))
   var p=Vector3(-7.5+side*3.14,5.33,z)
   line(p-Vector3.UP*5.22,p+Vector3.UP*.66,.134,RED)
   console_at(p)
  box(Vector3(-9.38+side*.9,1.63,-16.96),Vector3(.158,3.26,.185),RED)
 for z in [-19.65,-24.,-27.48]:
  vault(-7.5,z,6.15,3.32,2.25 if z> -26 else 1.26,true)
 var icon=MeshInstance3D.new()
 icon.mesh=QuadMesh.new()
 icon.mesh.size=Vector2(.935,1.67)
 icon.rotation.y=-PI/2
 icon.position=Vector3(-4.336,2.62,-24.27)
 var painting=StandardMaterial3D.new()
 painting.albedo_texture=glazing.portrait()
 icon.material_override=painting
 add_child(icon)
 for k in [-1,1]:
  box(icon.position+Vector3(.018,0,k*.526),Vector3(.12,1.89,.111),WOOD)
  box(icon.position+Vector3(.018,k*.886,0),Vector3(.12,.111,1.04),WOOD)
  box(icon.position+Vector3(-.016,0,k*.462),Vector3(.059,1.71,.045),GOLD)
  box(icon.position+Vector3(-.016,k*.846,0),Vector3(.059,.045,.926),GOLD)
 pendant(-6.48,-23.86)
 line(Vector3(-6.48,7.17,-23.86),Vector3(-6.48,9.24,-23.86),.031,GOLD)
 lamp(Vector3(-8.68,4.92,-23.53),7,1.51,"ffdda3")
 lamp(Vector3(-7.5,3,-19),6,1.25,"f0efff")
 for j in 5:
  var z=-19.12-j*.92
  box(Vector3(-6.43,.57,z),Vector3(3.46,.86,.098),WOOD)
  box(Vector3(-6.43,.46,z-.21),Vector3(3.46,.11,.44),"865033")
  block(-6.43,z-.15,3.46,.53)

func confessional(side):
 var p=Vector3(side*6.67,0,15.24)
 block(p.x,p.z,1.22,2.52)
 box(p+Vector3(.51*side,1.25,0),Vector3(.13,2.49,2.57),WOOD)
 box(p+Vector3(0,.08,0),Vector3(1.13,.16,2.62),WOOD)
 box(p+Vector3(0,2.43,0),Vector3(1.14,.16,2.65),WOOD)
 for i in [-1,0,1]:
  var q=p+Vector3(-.5*side,0,.814*i)
  var h=1.86 if not i else 1.68
  arch(q+Vector3.UP*h,Vector3.BACK,.39,.45,.091,WOOD)
  if i==0:
   box(q+Vector3(side*.1,.89,0),Vector3(.12,1.82,.74),"5c1822")
   for k in range(-3,4):
    box(q+Vector3(side*.02,.89,k*.095),Vector3(.062,1.78,.036),"781c26")
  else:
   box(q+Vector3(.14*side,.35,0),Vector3(.54,.156,.79),WOOD)
   box(q+Vector3(.55*side,.61,0),Vector3(.11,.88,.81),WOOD)
 for j in [-1.23,-.41,.41,1.23]:
  var q=p+Vector3(0,0,j)
  box(q+Vector3(0,1.31,0),Vector3(1.08,2.33,.092),WOOD)
  box(q+Vector3(-side*.56,1.37,0),Vector3(.139,2.58,.12),"75402c")
  for y in [.24,1.63,2.38]:
   box(q+Vector3(-side*.56,y,0),Vector3(.177,.065,.17),GOLD)
  for k in range(-3,4):
   box(q+Vector3(k*.073,1.36,0),Vector3(.027,.47,.104),GOLD)
