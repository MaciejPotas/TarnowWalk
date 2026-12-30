extends Node3D
# Local metres. The chancel is north (-Z).
const IVORY="e6ccb1"
const RED="8e4232"
const GOLD="c28b42"
const WOOD="48261c"
const OCHRE="d8a565"
var batches={}
var walls=[]
var shell=SurfaceTool.new()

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

func vaultpoint(x,z,h,w,d,u,v):
 var m=min(abs(u),abs(v))
 return Vector3(x+w*u,h+3.1*sqrt(max(0.,1.-m*m)),z+d*v)

func vault(x,z,h,w,d,star=false):
 for side in [-1,1]:
  for flip in [false,true]:
   for i in 16:
    var t=sin(i*PI/32)
    var s=sin((i+1)*PI/32)
    var ps=[]
    for q in [Vector2(t,-t),Vector2(t,t),Vector2(s,s),Vector2(s,-s)]:
     ps.append(vaultpoint(x,z,h,w,d,side*q.y if flip else side*q.x,q.x*side if flip else q.y))
    for k in [0,1,2,2,3,0]:shell.add_vertex(ps[k])
    line(ps[1]-Vector3.UP*.08,ps[2]-Vector3.UP*.08,.16,RED)
    line(ps[1]-Vector3.UP*.17,ps[2]-Vector3.UP*.17,.045,GOLD)
    if star:
     line((ps[0]+ps[1])*.5-Vector3.UP*.1,(ps[2]+ps[3])*.5-Vector3.UP*.1,.12,RED)
 for a in [-1,1]:
  arch(Vector3(x,h,z+a*d),Vector3.RIGHT,w,3.04,.21,RED)
 box(Vector3(x,h+2.94,z),Vector3(.44,.23,.44),GOLD,Basis(Vector3.UP,PI/4))

func glass(p,axis,width,height):
 var palette=["294b99","60b9db","f8dfa3","aa3246","3e779f","ddeaf0","468580"]
 var rot=Basis(Vector3.UP,PI/2) if axis.z else Basis.IDENTITY
 var step=width/12.
 for j in 12:
  var offset=(j-5.5)*step
  var top=height+1.6*sqrt(1-abs(offset)/(width*.5))
  for k in 24:
   var idx=(j if j<6 else 11-j)
   var shade=palette[(idx*3+k/3)%7] if idx in [0,2,5] or k%6==0 else palette[5 if k%3 else 1]
   box(p+axis*offset+Vector3.UP*(k+.5)*top/24,Vector3(step*.94,top/24-.016,.055),shade,rot,true)
 for i in range(-2,3):
  var b=p+axis*i*width/4.
  line(b,b+Vector3.UP*height,.095,WOOD)
 arch(p+Vector3.UP*height,axis,width*.5,1.6,.15,RED)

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
 var top=Vector3(0,15.5,z)
 line(top,top-Vector3.UP*8.5,.045,GOLD)
 for tier in 3:
  var r=[.52,1.04,.67][tier]
  var center=Vector3(0,6.65+tier*.69,z)
  for i in 16:
   var dir=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/16)
   var a=center+dir*r
   line(a,center+dir.rotated(Vector3.UP,TAU/16)*r,.065,GOLD)
   line(a,center+Vector3.UP*(1.05 if tier else -.58),.028,GOLD)
   box(a+Vector3.UP*.16,Vector3(.075,.29,.075),"ffda85",Basis.IDENTITY,true)
   box(a-Vector3.UP*.17,Vector3(.05,.24,.05),GOLD)
 lamp(Vector3(0,6.3,z),11,1.72,"ffd597")

func furnish():
 shell.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in range(-26,26):
  for j in range(-60,36):
   box(Vector3(i*.5+.25,-.06,j*.5+.25),Vector3(.496,.12,.496),"dbccae" if (i+j)%2 else "ac9680")
   box(Vector3(i*.5,.002,j*.5),Vector3(.115,.006,.115),"493b39",Basis(Vector3.UP,PI/4))
 box(Vector3(0,.01,-1),Vector3(1.43,.014,35),"7c2223")
 for signum in [-1,1]:
  box(Vector3(signum*.65,.02,-1),Vector3(.03,.006,35),GOLD)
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
   for k in 44:
    var u=(k+.5)/22.-1
    var y=4.25+3.0*sqrt(1-abs(u))
    box(Vector3(x,(y+15.65)*.5,mid+u*half),Vector3(.63,15.65-y,half/22+.002),OCHRE)
   for dx in [-.37,.37]:
    for k in 3:arch(Vector3(x+dx,4.25,mid),Vector3.BACK,half-.39+k*.13,2.88+k*.1,.125,[RED,IVORY,RED][k])
   for k in range(-1,2):
    var p=Vector3(x-side*.327,10.2,mid+k*1.49)
    box(p,Vector3(.045,3.8,1.27),"674437")
    arch(p+Vector3.UP*1.9,Vector3.BACK,.68,1.33,.08,RED)
   box(Vector3(x,7.85,mid),Vector3(.94,.16,half*2),RED)
   glass(Vector3(side*3.614,10.3,mid),Vector3.BACK,1.22,2.2)
   glass(Vector3(7.43*side,2.4,mid),Vector3.BACK,2.15,2.4)
   lamp(Vector3(6*side,4,mid),6,1.25,"b7dcff")
   vault(0,mid,12.05,4,half)
  box(Vector3(side*7.72,5,7.5),Vector3(.36,10,21),OCHRE)
  box(Vector3(side*10.2,8,-3),Vector3(5.2,16,.3),OCHRE)
  box(Vector3(side*12.7,8,-10),Vector3(.36,16,14),OCHRE)
  box(Vector3(side*8.4,8,-17.25),Vector3(8.9,16,.45),OCHRE)
  for z in [-6,-14]:
   block(side*7.55,z,1.1,1.1)
   box(Vector3(side*7.55,6,z),Vector3(1.1,12,1.1),OCHRE)
   for y in [.6,4.1,7.8,11.8]:
    box(Vector3(side*7.55,y,z),Vector3(1.34,.27,1.34),RED)
  for z in [-7.8,-10.,-12.2]:
   glass(Vector3(side*12.45,5.6,z),Vector3.BACK,1.85,5.6 if z==-10 else 4.6)
  lamp(Vector3(side*10,8,-10),11,2.2,"c0e0ff")
  vault(side*10.05,-10,11.9,2.5,4.)
  box(Vector3(x,8,-22),Vector3(.55,16,10),IVORY)
  for z in [-19.25,-23.75]:
   glass(Vector3(side*3.65,4.2,z),Vector3.BACK,2.4,7.7)
   arch(Vector3(side*3.52,6,z),Vector3.BACK,2.12,3,.18,RED)
  var rot=Basis(Vector3.UP,side*PI/4)
  box(Vector3(side*2.85,8,-28.3),Vector3(3.9,16,.36),OCHRE,rot)
  glass(Vector3(side*2.64,4.2,-28.08),rot.x,2.35,7.7)
  block(side*7,-16,3,1.4)
 for z in [-19.25,-23.75,-28.]:
  vault(0,z,12.05,4,2.25)
 crossing()
 trim()
 box(Vector3(0,8,-29.65),Vector3(3.6,16,.4),OCHRE)
 box(Vector3(0,8,18),Vector3(22,16,.4),OCHRE)
 for seg in [[7.5,21],[-23.5,13]]:box(Vector3(0,15.9,seg[0]),Vector3(27,.32,seg[1]),IVORY)
 box(Vector3(0,18.6,-10),Vector3(27,.32,14),IVORY)
 box(Vector3(0,4.7,16),Vector3(21,.48,4),WOOD)
 box(Vector3(0,2,17.72),Vector3(3.2,4,.2),"29423c")
 glass(Vector3(0,6.1,17.58),Vector3.RIGHT,7,4.8)
 for i in range(-32,33):
  var h=1.5+2.4*pow(abs(i)/32.,2)+.62*cos(i*.54)
  box(Vector3(i*.133,5.4+h/2,15.3),Vector3(.11,h,.16),"928c80")
  box(Vector3(i*.143,5.15,14),Vector3(.07,1,.1),GOLD)
 box(Vector3(0,5.66,14),Vector3(10,.12,.26),WOOD)
 for i in [-1,0,1]:arch(Vector3(i*3.2,2.7,14),Vector3.RIGHT,1.6,1.82,.22,RED)
 for x in [-1.6,1.6]:
  box(Vector3(x,1.4,14),Vector3(.38,2.8,.38),IVORY)
  block(x,14,.38,.38)
 block(0,-26,5,1.5)
 block(0,-18.5,2.45,1)
 block(-2.45,-18.4,.65,.65)
 for z in [-10,1,11]:chandelier(z)
 lamp(Vector3(0,6,-22),12,2.75,"ffe2ac")
 var ceiling=MeshInstance3D.new()
 shell.generate_normals()
 ceiling.mesh=shell.commit()
 var mat=StandardMaterial3D.new()
 mat.albedo_color=Color(IVORY)
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 ceiling.material_override=mat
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
  obj.material_override=material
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

func clear_at(p):
 if abs(p.x)>12.02 or p.z>17.15 or p.z< -28.15:return false
 if p.z> -3.4 and abs(p.x)>7.1:return false
 if p.z< -16.65 and abs(p.x)>3.36:return false
 if p.z< -26 and abs(p.x)>2.6:return false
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
  ring.append(center+dir*7.58-Vector3.UP*6.4)
  inner.append(center+dir*4.85-Vector3.UP*1.28)
 for i in 8:
  var j=(i+1)%8
  var a=ring[i]
  var b=ring[j]
  var peak=(inner[i]+inner[j])*.5+Vector3.UP*.34
  var spring=(a+b)*.5
  arch(spring,(b-a).normalized(),a.distance_to(b)*.5,3.15,.28,RED)
  for k in 12:
   var u=k/12.
   var v=(k+1)/12.
   var p=a.lerp(b,u)+Vector3.UP*3.15*sqrt(1-abs(2*u-1))
   var q=a.lerp(b,v)+Vector3.UP*3.15*sqrt(1-abs(2*v-1))
   for vertex in [p,q,peak]:shell.add_vertex(vertex)
  for vertex in [a,peak,inner[i],b,inner[j],peak,center,inner[i],peak,center,peak,inner[j]]:shell.add_vertex(vertex)
  for pair in [[a,inner[i]],[inner[i],peak],[peak,inner[j]],[peak,center],[center,inner[i]]]:
   line(pair[0]-Vector3.UP*.11,pair[1]-Vector3.UP*.11,.22,RED)
  box(inner[i]-Vector3.UP*.18,Vector3(.41,.19,.41),GOLD)
 box(center-Vector3.UP*.2,Vector3(.85,.35,.85),GOLD)
 line(center,Vector3(0,15,-10),.07,GOLD)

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
  for k in 6:
   var z=1.95*k+1
   for y in [1.32,2.38]:box(Vector3(side*7.36,y,z),Vector3(.12,.06,.77),GOLD)
   box(Vector3(side*7.38,1.85,z),Vector3(.09,1.04,.74),WOOD)
   line(Vector3(side*7.31,1.48,z),Vector3(side*7.31,2.21,z),.055,GOLD)
   line(Vector3(side*7.31,1.96,z-.21),Vector3(side*7.31,1.96,z+.21),.055,GOLD)
  for i in 3:
   for j in 5:
    box(Vector3(side*(.3+i*.51),.45+j*.75,17.56),Vector3(.44,.67,.08),"18362e")
  box(Vector3(side*.16,1.15,17.46),Vector3(.09,.26,.1),GOLD)

