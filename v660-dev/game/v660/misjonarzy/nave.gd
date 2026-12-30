extends Node3D
# Local metres. The chancel is north (-Z).
const IVORY="e6ccb1"
const RED="be6d53"
const GOLD="c28b42"
const WOOD="48261c"
const OCHRE="e8c99a"
var batches={}
var walls=[]
# Opening at the far end of the shared chapel / sanctuary wall (plate 9).
const LINK_Z=-25.23
const LINK_R=.71
const LINK_CLEAR=LINK_R-.32
const LINK_START=-4.62
const LINK_END=-3.68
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
  for y in [-.077,0.,.077]:
   var b=center+dir.rotated(Vector3.UP,TAU/16.)*.414
   line(a+Vector3.UP*y,b+Vector3.UP*y,.132 if y==0 else .03,"23333a" if y==0 else GOLD)
  if j%2==0:
   box(a+Vector3.UP*.185,Vector3(.051,.094,.051),"fff2bd",Basis.IDENTITY,true,true)
   gem(a+Vector3.UP*.122,Vector3(.078,.06,.078),GOLD)
  line(a-Vector3.UP*.15,a+Vector3.UP*.18,.032,GOLD)
  if j%4==0:line(a,center+Vector3.UP*2.15,.019,WOOD)
  var b2=center+dir.rotated(Vector3.UP,PI/8.)*.414
  for d in [a,b2]:line(d,(a+b2)*.5-Vector3.UP*.104,.018,GOLD)
 line(center+Vector3.UP*2.15,center+Vector3.UP*3.23,.023,GOLD)
 lamp(center-Vector3.UP*.2,3.14,.49,"ffd68e")


func box(p,size,c,rot=Basis.IDENTITY,lit=false,round_form=false):
 var key=[c,lit,round_form]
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
func vault(x,z,h,w,d,star=false,lift=3.1):
 var center=Vector3(x,h,z)
 for side in [-1,1]:
  for flip in [false,true]:
   var axis=Vector3.RIGHT*w if flip else Vector3.BACK*d
   var normal=Vector3.BACK*d if flip else Vector3.RIGHT*w
   for i in 16:
    var t=sin(i*PI/32)
    var s=sin((i+1)*PI/32)
    var a=center+axis*t+Vector3.UP*lift*rise(t)
    var b=center+axis*s+Vector3.UP*lift*rise(s)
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
 boss(center+Vector3.UP*(lift-.2),.26)

func gem(p,size,c):
 box(p,size,c,Basis.IDENTITY,false,true)

func boss(p,r):
 gem(p,Vector3(2*r,.286,2*r),GOLD)
 gem(p-Vector3.UP*.075,Vector3(r*1.63,.213,r*1.63),WOOD if r>.4 else RED)
 for i in 16:
  var dir=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/16.)
  gem(p+dir*r*.78-Vector3.UP*.095,Vector3(r*.321,.106,r*.321),"ffdb86")
 gem(p-Vector3.UP*.151,Vector3(r*.844,.127,r*.844),GOLD if r>.4 else "ae6344")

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
   var uv=Vector2(u,1.-y/(height+crown))
   mesh.set_uv(glazing.pane_uv(id,uv) if glazing.PHOTOS.has(id) else uv)
   mesh.add_vertex(p+side*(u-.5)*width+Vector3.UP*y)
 mesh.generate_normals()
 var pane=MeshInstance3D.new()
 var mat=StandardMaterial3D.new()
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mat.albedo_texture=glazing.texture(id)
 mat.albedo_color=Color(1.09,1.09,1.11) if id==0 else Color(1.24,1.21,1.19) if glazing.PHOTOS.has(id) else Color(.96,.97,1.)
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
 if p.z in [-22.,1.,10.] or (abs(p.x)==6 and p.y==4):
  l.shadow_enabled=true
  l.shadow_bias=.092
  l.shadow_normal_bias=.874
  l.shadow_blur=1.64

func mural(p,yaw,w,h,texture):
 var item=MeshInstance3D.new()
 var mat=StandardMaterial3D.new()
 mat.albedo_texture=texture
 mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
 mat.alpha_scissor_threshold=.43
 mat.roughness=.91
 item.mesh=QuadMesh.new()
 item.mesh.size=Vector2(w,h)
 item.material_override=mat
 item.position=p
 item.rotation.y=yaw
 item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(item)

func aisle_details(side):
 for z in [-2.143,1.43,8.52,12.19]:
  mural(Vector3(side*7.519,4.163,z),-side*PI/2,1.22,3.54,glazing.emblem(z<0 or z>10))
 for z in [2.33,7.67]:
  for dx in [-.16,0,.16]:
   var p=Vector3(side*(7.373+abs(dx)*.45),0,z+dx)
   line(p,p+Vector3.UP*5.25,.148,IVORY if dx else RED)
   for y in [.11,.75,5.19]:
    box(p+Vector3.UP*y,Vector3(.228,.105,.2),GOLD if y>5. else "a29586")
 for z in [2.33,7.67,13.]:
  var p=Vector3(3.479*side,1.968,z)
  box(p+Vector3.RIGHT*.081*side,Vector3(.13,.681,.094),"645043")
  box(p,Vector3(.121,.865,.177),"e0d9c9")
  box(p-Vector3.RIGHT*.064*side,Vector3(.011,.78,.149),"b9b4ac")
  for i in 12:
   box(p+Vector3(-.072*side,.06*i-.33,0),Vector3(.007,.009,.137),"dad4c9")

func sanctuary_carpet():
 var rug=MeshInstance3D.new()
 var mat=StandardMaterial3D.new()
 mat.albedo_texture=glazing.carpet()
 mat.roughness=.97
 rug.mesh=PlaneMesh.new()
 rug.mesh.size=Vector2(4.44,1.47)
 rug.material_override=mat
 rug.position=Vector3(0,.369,-24.497)
 add_child(rug)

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
 sanctuary_carpet()
 for i in 3:
  box(Vector3(0,.06+i*.12,-23.4-i*.2),Vector3(8-i*.32,.12,13.2-i*.4),"47454a" if i!=2 else "747477")
 lamp(Vector3(-3.113,2.91,-26.118),.57,.82,"ff2614")
 var painting=glazing.detail("altar37",331,709,118,149,0.,0)
 painting.generate_mipmaps()
 mural(Vector3(-3.831,3.464,-4.32),PI/2,.546,.789,ImageTexture.create_from_image(painting))
 for side in [-1,1]:
  aisle_details(side)
  var x=side*4.0
  for z in [-17,-3,2.33,7.67,13]:
   block(x,z,1.12,1.12)
   if z>=-3:
    box(Vector3(x,11.04,z),Vector3(.7,2.38,.739),IVORY)
    console_at(Vector3(x,12.05,z))
    for k in [-1,1]:
     line(Vector3(x-.318*side,9.12,z+k*.318),Vector3(x-.318*side,12.05,z+k*.318),.137,RED)
   for part in [[.081,.162,1.228,"877970"],[.382,.45,1.168,"ac9d8d"],[.639,.071,1.208,"c7b9a2"],[.734,.119,1.135,"b7a792"],[.811,.046,1.16,"d9cbb5"],[4,6.4,.85,OCHRE],[6.9,.26,1.1,RED],[7.1,.12,1.2,GOLD],[8.65,3,.74,IVORY]]:
    box(Vector3(x,part[0],z),Vector3(part[2],part[1],part[2]),part[3])
   for dx in [-.4,.4]:
    for dz in [-.4,.4]:line(Vector3(x+dx,.65,z+dz),Vector3(x+dx,10,z+dz),.135,RED)
  for row in 3:
   var mid=[-.335,5.,10.335][row]
   vault(side*5.82,mid,5.25,1.82,2.67)
   arcade(Vector3(x,4.25,mid),Vector3.BACK,2.16,2.74,.51,15.65)
   pendant(x,mid)
   for signum in [-1,1]:
    for k in 6:
     var r=2.16+.077*k
     var tone=["8c8074",IVORY,GOLD,"968675",IVORY,RED][k]
     var base=Vector3(x+signum*(.23+.039*k),4.25,mid)
     arch(base,Vector3.BACK,r,2.74+k*.096,.092,tone)
     for dz in [-r,r]:
      var foot=base+Vector3.BACK*dz
      line(foot,foot-Vector3.UP*4.13,.098,IVORY if k<5 else RED)
      box(foot-Vector3.UP*3.92,Vector3(.151,.128,.139),tone)
   gallery(side,mid)
   if row!=1:glass(Vector3(7.43*side,2.4,mid),Vector3.BACK,2.15,2.4,6+row/2+(2 if side>0 else 0))
   lamp(Vector3(6*side,4,mid),7,1.52 if side<0 else .79,"cbe1ff")
   if side==1:vault(0,mid,12.05,4,2.67)
  vault(side*5.82,15.38,2.23,1.82,2.38)
  for z in [13.,17.76]:
   box(Vector3(side*4.,1.16,z),Vector3(.41,2.32,.42),RED)
   console_at(Vector3(side*4.,2.34,z))
   block(side*4.,z,.41,.42)
  lamp(Vector3(side*5.47,3.69,15.34),4.6,.89,"ffdb98")
  aisle_bay(side)
  for span in [[-.335,5.34],[12.835,10.34]]:
   box(Vector3(side*7.72,5,span[0]),Vector3(.36,10,span[1]),OCHRE)
   for y in [.153,.68]:
    box(Vector3(7.495*side,y,span[0]),Vector3(.114,.077,span[1]),"ac9d8d")
  box(Vector3(side*10.2,8,-3),Vector3(5.2,16,.3),OCHRE)
  box(Vector3(side*12.7,8,-10),Vector3(.36,16,14),OCHRE)
  if side==1:
   box(Vector3(side*8.4,8,-17.25),Vector3(8.9,16,.45),OCHRE)
  else:
   chapel()
  for z in [-6,-14]:
   block(side*7.55,z,1.1,1.1)
   box(Vector3(side*7.55,6,z),Vector3(1.1,12,1.1),OCHRE)
   for y in [4.1,7.8,11.8]:
    box(Vector3(side*7.55,y,z),Vector3(1.27,.196,1.27),RED)
   for dx in [-.48,.48]:
    for dz in [-.48,.48]:
     var foot=Vector3(side*7.55+dx,0,z+dz)
     line(foot,foot+Vector3.UP*11.87,.194,RED)
   for level in [[.1,.2,1.311],[.4,.4,1.229],[.648,.096,1.268],[.732,.072,1.194]]:
    box(Vector3(side*7.55,level[0],z),Vector3(level[2],level[1],level[2]),"a29586")
  for i in [-1,0,1]:
   var art=(1 if side>0 else 2) if i==0 else (3 if i<0 else 4) if side>0 else -5*i
   glass(Vector3(side*12.45,4.75,-10+side*2.*i),Vector3.BACK*side,2.19 if not i else 1.31,7.82 if not i else 6.32,art)
  for j in 9:
   var p=Vector3(side*12.34,3.1,-13.1+.775*j)
   arch(p+Vector3.UP*.61,Vector3.BACK,.36,.48,.091,RED)
   line(p+Vector3.BACK*.36,p+Vector3.BACK*.36+Vector3.UP*.62,.072,RED)
  line(Vector3(side*12.34,3.1,-13.46),Vector3(side*12.34,3.72,-13.46),.072,RED)
  for y in [3.,4.37]:box(Vector3(side*12.36,y,-10),Vector3(.32,.13,7.36),RED)
  lamp(Vector3(side*10,8,-10),10,1.01,"c0e0ff")
  vault(side*9.745,-10,11.9,2.745,4.,true)
  for z in [-4.5,-15.5]:
   vault(side*9.745,z,11.9,2.745,1.5)
  for z in [-6,-14]:
   console_at(Vector3(12.49*side,11.88,z))
   console_at(Vector3(7.08*side,11.88,z))
   line(Vector3(12.44*side,1.53,z),Vector3(12.44*side,11.72,z),.121,RED)
  if side>0:box(Vector3(x,8,-22),Vector3(.55,16,10),IVORY)
  else:chapel_link()
  for z in [-19.25,-23.75]:
   glass(Vector3(side*3.65,4.2,z),Vector3.BACK,2.4,7.7,11)
   arch(Vector3(side*3.52,11.86,z),Vector3.BACK,2.12,2.66,.15,RED)
  var rot=Basis(Vector3.UP,-side*PI/4)
  box(Vector3(side*2.85,7.6,-28.3),Vector3(3.8,15.2,.36),OCHRE,rot)
  glass(Vector3(side*2.62,4.76,-28.01),rot.x,2.207,7.44,11)
  var sill=Vector3(side*2.62,2.02,-28.01)
  box(sill-Vector3.UP*.832-rot.z*.107,Vector3(2.93,1.576,.125),"a65637",rot)
  var heraldry=sill-Vector3.UP*.847+rot.x*side*.831
  box(heraldry-rot.z*.03,Vector3(1.02,1.548,.054),"d0965b",rot)
  box(heraldry+rot.z*.004,Vector3(.961,1.494,.028),"b06a4b",rot)
  mural(heraldry+rot.z*.032,-side*PI/4,.832,1.451,glazing.arms())
  for j in [-1,1]:
   var foot=sill+rot.x*.546*j
   glass(foot,rot.x,.842,1.509,13)
   var cusp=foot+Vector3.UP*1.433+rot.z*.046
   arch(cusp+Vector3.UP*.246,rot.x,.181,.321,.046,IVORY)
   for k in [-1,1]:
    arch(cusp+rot.x*.274*k,rot.x,.13,.246,.044,IVORY)
    line(cusp+rot.x*.274*k+Vector3.UP*.246,cusp+rot.x*.175*k+Vector3.UP*.246,.048,IVORY)
  box(Vector3(side*2.62,4.454,-28.01),Vector3(2.38,.331,.369),IVORY,rot)
  block(side*6.38,-16,3,1.4)
  var niche=Vector3(side*6.28,5.17,-16.975)
  for i in 3:
   var r=1.69+i*.107
   var origin=niche+Vector3.BACK*.056*i
   arch(origin,Vector3.RIGHT,r,2.012+i*.124,.107,[GOLD,IVORY,RED][i])
   for dx in [-r,r]:
    var a=origin+Vector3.RIGHT*dx
    line(a-Vector3.UP*5.06,a,.114,[GOLD,IVORY,RED][i])
  recess(niche-Vector3.BACK*.026,1.66,1.998,"9e754c")
  recess(Vector3(side*6.23,9.21,-16.94),1.76,2.4,"886548",1.14)
  if side<0:
   for j in range(-9,10):
    var z=abs(j)/10.
    var size=.72+2.01*rise(z)
    box(Vector3(side*6.23+j*.155,8.17+size*.5,-16.812),Vector3(.119,size,.153),"989599")
    box(Vector3(side*6.23+j*.155,8.55,-16.724),Vector3(.095,.066,.029),WOOD)
  for s in [-1,1]:
   line(Vector3(side*6.23+s*1.79,8.05,-16.916),Vector3(side*6.23+s*1.79,9.21,-16.916),.136,RED)
  for y in [7.85,8.05]:
   box(Vector3(side*6.22,y,-16.954),Vector3(3.91,.132,.19),RED)
  arch(Vector3(side*6.23,9.21,-16.916),Vector3.RIGHT,1.79,2.43,.136,RED)
  # Deep shadow line and continuous dentil course under the high gallery.
  for y in [7.69,7.815,8.118]:
   box(Vector3(side*6.02,y,-16.77),Vector3(4.09,.075,.27),WOOD if y==7.815 else RED)
  for j in 23:
   var p=Vector3(side*(4.15+j*.172),7.612,-16.69)
   box(p,Vector3(.072,.106,.114),IVORY)
   gem(p-Vector3.UP*.053,Vector3(.068,.063,.078),GOLD)
  for j in range(-6,7):
   var post=Vector3(side*6.23+j*.267,8.113,-16.763)
   line(post,post+Vector3.UP*.402,.044,WOOD)
   gem(post+Vector3.UP*.267,Vector3(.066,.116,.066),GOLD)
   if j<6:arch(post+Vector3(.133,.315,0),Vector3.RIGHT,.131,.147,.034,WOOD)
  for y in [8.44,8.56]:box(Vector3(side*6.23,y,-16.77),Vector3(3.49,.066,.153),WOOD)
  for dir in [-1,1]:
   var jamb=Vector3(side*6.23+dir*1.68,9.21,-16.784)
   line(jamb-Vector3.UP*1.114,jamb,.086,IVORY)
  arch(Vector3(side*6.23,9.21,-16.785),Vector3.RIGHT,1.68,2.266,.091,IVORY)
  if side>0:
   for j in range(-2,3):
    var root=Vector3(6.23+j*.615,8.586,-16.84)
    box(root+Vector3.UP*.42,Vector3(.58,.832,.079),"39282a")
    arch(root+Vector3.UP*.84,Vector3.RIGHT,.287,.345,.054,"633b24")
    line(root+Vector3.RIGHT*.287,root+Vector3.RIGHT*.287+Vector3.UP*.847,.063,"6b432c")
  for k in [-1,1]:
   var floral=MeshInstance3D.new()
   floral.mesh=QuadMesh.new()
   floral.mesh.size=Vector2(.845,3.951)
   floral.position=Vector3(side*10.08+k*1.713,2.104,-3.183)
   floral.rotation.y=PI
   var goldleaf=StandardMaterial3D.new()
   goldleaf.albedo_texture=glazing.lilies()
   goldleaf.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
   floral.material_override=goldleaf
   add_child(floral)
  block(side*10.08,-3.93,3.16,1.13)
  lamp(Vector3(side*10,3.7,-6.14),4.6,1.28,"ffd695")
  confessional(side)
 for z in [-19.25,-23.75]:
  vault(0,z,12.05,4,2.25)
 fan(0,-26.,3.71,1.51,3.43,12.05)
 crossing()
 trim()
 box(Vector3(0,8,-29.65),Vector3(3.6,16,.4),OCHRE)
 box(Vector3(0,8,18),Vector3(22,16,.4),OCHRE)
 for seg in [[7.5,21],[-23.5,13]]:box(Vector3(0,15.9,seg[0]),Vector3(27,.32,seg[1]),IVORY)
 box(Vector3(0,18.6,-10),Vector3(27,.32,14),IVORY)
 choir()
 fittings()
 block(-3.23,-4.32,1.67,1.67)
 block(-3.23,-5.93,.804,1.91)
 block(0,-26,5,1.5)
 block(0,-18.5,2.45,1)
 block(-2.45,-18.4,.65,.65)
 lamp(Vector3(0,6.54,-18.05),8.35,1.66,"ffcf87")
 pendant(0,15.4)
 lamp(Vector3(0,6,1),12,.66,"ffe4c5")
 lamp(Vector3(0,6,10),10,.58,"ffe4cb")
 lamp(Vector3(0,13,-10),8,.34,"ffe0c0")
 for side in [-1,1]:
  lamp(Vector3(side*2.85,7.45,-25.13),9,1.44,"d2eaff")
  lamp(Vector3(side*4.97,4.35,-14),5.45,.84,"ffcd82")
 lamp(Vector3(0,6,-22),12,1.46,"ffe2ac")
 var arches=MeshInstance3D.new()
 masonry.generate_normals()
 arches.mesh=masonry.commit()
 arches.material_override=finish(5,OCHRE)
 add_child(arches)
 var ceiling=MeshInstance3D.new()
 shell.generate_normals()
 ceiling.mesh=shell.commit()
 ceiling.material_override=finish(2,"e4d4c2")
 add_child(ceiling)
 for key in batches:
  var mm=MultiMesh.new()
  if key[2]:
   var ball=SphereMesh.new()
   ball.radial_segments=12
   ball.rings=6
   mm.mesh=ball
  else:mm.mesh=BoxMesh.new()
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
  var c=key[0]
  if key[1]:obj.material_override=material
  elif c==RED:obj.material_override=finish(1,c)
  elif c in [WOOD,"78412b","75402c","865033"]:obj.material_override=finish(3,c)
  elif c in [IVORY,OCHRE]:obj.material_override=finish(5,c)
  elif c==GOLD:obj.material_override=finish(6,c)
  elif c in ["47454a","747477"]:obj.material_override=finish(7,c)
  else:obj.material_override=material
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

func chapel_link():
 var center=Vector3(-4.,2.55,LINK_Z)
 var depth=.55
 for edge in [[-27.,LINK_Z-LINK_R],[LINK_Z+LINK_R,-17.]]:
  box(Vector3(-4.,8.,(edge[0]+edge[1])*.5),Vector3(depth,16.,edge[1]-edge[0]),IVORY)
 arcade(center,Vector3.BACK,LINK_R,.946,depth,16.)
 for side in [-1,1]:
  for j in 3:
   var p=center+Vector3.RIGHT*side*(.292+.032*j)
   var r=LINK_R+j*.066
   var c=[IVORY,"a67747",RED][j]
   arch(p,Vector3.BACK,r,.946+j*.076,.077,c)
   for k in [-1,1]:
    var a=p+Vector3.BACK*r*k
    var y=.36 if side>0 else 0.
    line(Vector3(a.x,y,a.z),a,.071,c)
    box(Vector3(a.x,2.543,a.z),Vector3(.137,.091,.092),IVORY)
    box(Vector3(a.x,y+.137,a.z),Vector3(.144,.274,.087),"747477")
 for j in 3:
  var left=lerpf(LINK_START,LINK_END,j/3.)
  var right=lerpf(LINK_START,LINK_END,(j+1)/3.)
  var h=(j+1)*.12
  box(Vector3((left+right)*.5,h*.5,LINK_Z),Vector3(right-left,h,1.416),"47454a" if j<2 else "747477")
  box(Vector3(left,h-.019,LINK_Z),Vector3(.036,.036,1.415),"747477")
 lamp(Vector3(-4.52,2.12,LINK_Z),3.2,.772,"ffdfa3")

func eye_height(p):
 if p.x<LINK_END and abs(p.z-LINK_Z)<LINK_R:
  return 1.66+.36*smoothstep(LINK_START,LINK_END,p.x)
 return 1.66+.36*smoothstep(16.8,17.42,-p.z) if abs(p.x)<4 else 1.66

func clear_at(p):
 if abs(p.x)>12.02 or p.z>17.15 or p.z< -28.15:return false
 if p.z> -3.4 and abs(p.x)>7.1:
  var offset=abs(p.z-5.)
  if offset>2.31 or abs(p.x)>min(9.43,10.09-offset*1.25):return false
 if p.z< -16.65:
  if p.x>3.36:return false
  if p.x< -4.67:
   if p.x< -10.35 or p.z< -26.54:return false
   if p.z> -17.9 and (p.x> -8.67 or p.x< -10.05):return false
   if p.z< -24.8 and abs(p.x+7.5)<2.06:return false
  elif p.x< -3.36 and abs(p.z-LINK_Z)>LINK_CLEAR:return false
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
   painting.set_uv(Vector2(u,1.))
   painting.add_vertex(p-Vector3.UP*.022)
   painting.set_uv(Vector2(v,1.))
   painting.add_vertex(q-Vector3.UP*.022)
   painting.set_uv(Vector2(.5,.053))
   painting.add_vertex(peak-Vector3.UP*.022)
  painting.generate_normals()
  var fresco=MeshInstance3D.new()
  fresco.mesh=painting.commit()
  var mat=StandardMaterial3D.new()
  mat.cull_mode=BaseMaterial3D.CULL_DISABLED
  mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
  mat.texture_repeat=false
  mat.albedo_texture=glazing.painted_pair(i)
  fresco.material_override=mat
  add_child(fresco)
  for vertex in [a,peak,inner[i],b,inner[j],peak,center,inner[i],peak,center,peak,inner[j]]:shell.add_vertex(vertex)
  for pair in [[a,inner[i]],[inner[i],peak],[peak,inner[j]],[peak,center],[center,inner[i]]]:
   line(pair[0]-Vector3.UP*.085,pair[1]-Vector3.UP*.085,.15,RED)
   line(pair[0]-Vector3.UP*.17,pair[1]-Vector3.UP*.17,.041,GOLD)
   var n=ceili(pair[0].distance_to(pair[1])/.138)
   for bead in n:
    var at=pair[0].lerp(pair[1],(bead+.5)/n)
    gem(at-Vector3.UP*.183,Vector3(.058,.048,.058),"ffdb86")
   var axis=(pair[1]-pair[0]).normalized().cross(Vector3.UP).normalized()
   for s in [-1,1]:
    var offset=axis*.091*s-Vector3.UP*.111
    line(pair[0]+offset,pair[1]+offset,.029,GOLD)
  var split=inner[i].lerp(center,.62)
  var node=peak.lerp(center,.71)
  line(split-Vector3.UP*.15,node-Vector3.UP*.15,.109,GOLD)
  line(node-Vector3.UP*.15,inner[j].lerp(center,.62)-Vector3.UP*.15,.109,GOLD)
  var start=inner[i].lerp(center,.369)
  for other in [peak, (inner[i]+inner[(i+7)%8])*.5+Vector3.UP*.34]:
   var knot=other.lerp(center,.26)
   line(start-Vector3.UP*.137,knot-Vector3.UP*.137,.105,RED)
   line(start-Vector3.UP*.196,knot-Vector3.UP*.196,.038,GOLD)
   boss(knot-Vector3.UP*.14,.151)
  var medallion=inner[i].lerp(center,.449).lerp(peak.lerp(center,.421),.53)
  var icon=MeshInstance3D.new()
  icon.mesh=QuadMesh.new()
  icon.mesh.size=Vector2(.579,.61)
  icon.position=medallion-Vector3.UP*.186
  icon.basis=Basis(Vector3.UP,-(i+.75)*PI/4)*Basis(Vector3.RIGHT,PI/2)
  var tint=StandardMaterial3D.new()
  tint.albedo_texture=glazing.medallion(i)
  tint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
  tint.cull_mode=BaseMaterial3D.CULL_DISABLED
  icon.material_override=tint
  add_child(icon)
  boss(start-Vector3.UP*.17,.234)
  boss(split-Vector3.UP*.155,.174)
  boss(peak-Vector3.UP*.155,.17)
  boss(inner[i]-Vector3.UP*.18,.29)
 boss(center-Vector3.UP*.22,.59)


func trim():
 for side in [-1,1]:
  for z in [-17.,-3.]:
   box(Vector3(6.5*side,17,z),Vector3(13,3,.32),IVORY)
  box(Vector3(12.65*side,17,-10),Vector3(.34,3,14),IVORY)
  var chairs=11 if side<0 else 14
  var stop=-17.233-.602*chairs
  var length=-17.09-stop
  var middle=(stop-17.09)*.5
  for y in [.24,1.42,1.54]:
   box(Vector3(3.62*side,y,middle),Vector3(.16,.12,length),WOOD)
   box(Vector3(12.41*side,y,-10),Vector3(.16,.12,14),RED)
  for j in chairs:
   var z=-17.534-j*.602
   box(Vector3(side*3.65,1.17,z),Vector3(.085,1.63,.55),WOOD)
   box(Vector3(side*3.58,1.14,z),Vector3(.09,1.34,.44),"78412b")
   arch(Vector3(side*3.52,1.51,z),Vector3.BACK,.2,.29,.035,GOLD)
   box(Vector3(side*3.28,.815,z),Vector3(.59,.105,.578),WOOD)
   box(Vector3(side*3.26,.883,z),Vector3(.522,.063,.527),"63172a")
   box(Vector3(side*3.27,.684,z-.28),Vector3(.551,.701,.049),WOOD)
   box(Vector3(side*3.21,1.08,z-.28),Vector3(.66,.079,.084),"78412b")
   line(Vector3(side*2.99,.864,z-.28),Vector3(side*2.99,1.1,z-.28),.056,GOLD)
   for dz in [-.227,.227]:
    box(Vector3(side*3.49,1.47,z+dz),Vector3(.117,1.03,.054),WOOD)
    box(Vector3(side*3.49,1.926,z+dz),Vector3(.151,.065,.09),GOLD)
   for i in [-1,0,1]:
    box(Vector3(side*3.489,1.295,z+.118*i),Vector3(.036,.57,.037),"935f36")
   block(side*3.27,z,.622,.61)
  for y in [1.971,2.08,2.878,3.019]:
   box(Vector3(side*3.48,y,middle),Vector3(.372,.098,length),WOOD)
   box(Vector3(side*3.29,y+.036,middle),Vector3(.034,.026,length),GOLD if y>2.9 else "865033")
  for j in chairs:
   var z=-17.534-j*.602
   var p=Vector3(side*3.421,2.595,z)
   box(p-Vector3.UP*.096,Vector3(.145,.832,.595),"78412b")
   box(p-Vector3(.084*side,.112,0),Vector3(.046,.681,.476),WOOD)
   arch(p-Vector3.RIGHT*.129*side,Vector3.BACK,.211,.242,.043,"865033")
   for k in [-1,1]:
    var col=p+Vector3(-side*.177,0,k*.274)
    line(col-Vector3.UP*.631,col+Vector3.UP*.598,.061,WOOD)
    for h in [.303,.503,.623]:
     box(col+Vector3.UP*h,Vector3(.107,.048,.086),GOLD if h==.503 else "78412b")
    line(col+Vector3.UP*.435,p+Vector3(-.177*side,.79,0),.064,"78412b")
    line(col+Vector3.UP*.365,p+Vector3(-.181*side,.699,0),.029,GOLD)
   gem(p+Vector3(-side*.177,.459,0),Vector3(.066,.082,.084),GOLD)
  for z in [-17.19,stop]:
   box(Vector3(side*3.55,1.57,z),Vector3(.25,2.42,.122),WOOD)
   box(Vector3(side*3.27,.867,z),Vector3(.73,1.013,.126),WOOD)
   box(Vector3(side*3.26,1.412,z),Vector3(.766,.087,.162),"865033")
  box(Vector3(side*3.54,4,-21.5),Vector3(.25,.15,9.02),GOLD)
  for k in 7:
   # Some stations face the aisle from the compound piers.
   var pier=k in [0,2,6]
   var z=[-3.,-.365,2.33,8.487,9.87,11.55,13.][k]
   var x=side*(4.559 if pier else 7.38)
   var facing=side if pier else -side
   if pier:
    box(Vector3(x-side*.081,1.706,z),Vector3(.116,1.036,.645),WOOD)
   else:
    # Backboard overlaps both the wall face (7.54) and the frame back (7.425).
    box(Vector3(side*7.482,1.706,z),Vector3(.138,1.036,.645),WOOD)
   for y in [1.21,2.18]:box(Vector3(x+facing*.02,y,z),Vector3(.12,.06,.77),GOLD)
   box(Vector3(x,1.706,z),Vector3(.09,1.04,.74),WOOD)
   var number=Label3D.new()
   var index=k if side<0 else 13-k
   var icon=MeshInstance3D.new()
   icon.mesh=QuadMesh.new()
   icon.mesh.size=Vector2(.556,.637)
   icon.position=Vector3(x+facing*.076,1.807,z)
   icon.rotation.y=facing*PI/2
   var paint=StandardMaterial3D.new()
   paint.albedo_texture=glazing.station(index)
   paint.roughness=.74
   icon.material_override=paint
   add_child(icon)
   for u in [-1,1]:
    box(icon.position+Vector3(0,0,.285*u),Vector3(.039,.682,.022),GOLD)
    box(icon.position+Vector3(0,.325*u,0),Vector3(.039,.023,.592),GOLD)
   number.text=["I","II","III","IV","V","VI","VII","VIII","IX","X","XI","XII","XIII","XIV"][index]
   number.font_size=42
   number.outline_size=0
   number.pixel_size=.0031
   number.position=Vector3(x+facing*.086,1.365,z)
   number.rotation.y=facing*PI/2
   number.modulate=Color("f7ce8a")
   add_child(number)
   var crown=Vector3(x+facing*.087,2.142,z)
   for j in range(-6,7):
    var d=.047*j
    var h=.072+.123*rise(d/.321)
    box(crown+Vector3(0,h*.5,d),Vector3(.048,h,.053),WOOD)
    gem(crown+Vector3(facing*.034,h-.039,d),Vector3(.044,.045,.047),GOLD)
   line(crown+Vector3.UP*.143,crown+Vector3.UP*.332,.036,"78412b")
   line(crown+Vector3(0,.282,-.065),crown+Vector3(0,.282,.065),.035,"78412b")
   arch(Vector3(x+facing*.07,2.18,z),Vector3.BACK,.35,.167,.063,WOOD)
   for dz in [-.337,.337]:
    box(Vector3(x+facing*.067,1.71,z+dz),Vector3(.09,1,.053),"78412b")
  for x in [.053,.581,1.128,1.68]:
   box(Vector3(x*side,1.11,17.44),Vector3(.079,2.22,.16),WOOD)
  for y in [.08,.798,1.512,2.19]:
   box(Vector3(.85*side,y,17.448),Vector3(1.7,.094,.166),WOOD)
  for i in 3:
   for j in 3:
    var p=Vector3(side*(.311+i*.552),.44+j*.706,17.468)
    box(p,Vector3(.535,.686,.108),"758785" if j else WOOD)
    box(p-Vector3.BACK*.056,Vector3(.423,.565,.025),"84968f" if j else "78412b")
  box(Vector3(side*1.798,1.105,17.59),Vector3(.135,2.21,.43),RED)
  box(Vector3(side*.923,.04,17.5),Vector3(1.85,.08,.654),"47454a")
  box(Vector3(side*.16,1.15,17.325),Vector3(.09,.26,.1),GOLD)


func gallery(side,z):
 var x=side*3.61
 for i in range(-2,3):
  var p=Vector3(x,8.04,z+i*.88)
  recess_wall(p+Vector3(side*.074,0,0))
  for y in [.07,.99,1.08]:
   box(p+Vector3(side*.04,y,0),Vector3(.13,.041,.88),"5d4132")
  arch(p+Vector3.UP*1.15,Vector3.BACK,.44,.62,.107,RED)
  for dz in [-.44,.44]:
   box(p+Vector3(0,.57,dz),Vector3(.21,1.2,.15),RED)
   for y in [.08,1.04,1.16]:
    box(p+Vector3(0,y,dz),Vector3(.28,.067,.25),IVORY)
   for k in [-1,0,1]:
    box(p+Vector3(-side*.108,.923,dz+k*.066),Vector3(.038,.133,.035),GOLD)
 for k in range(-10,11):
  box(Vector3(x-.087*side,7.79,z+.243*k),Vector3(.19,.132,.101),IVORY)
 box(Vector3(x,7.93,z),Vector3(.41,.18,5.34),RED)
 box(Vector3(x,8.03,z),Vector3(.47,.062,5.34),GOLD)
 glass(Vector3(x,10.45,z),Vector3.BACK,1.63,2.14)
 for k in [-1,1]:
  var t=Vector3(side*3.692,10.6,z+k*1.644)
  line(t-Vector3.UP*.357-Vector3.BACK*.458,t-Vector3.UP*.357+Vector3.BACK*.458,.045,"a28668")
  for d in [-1,1]:
   line(t+Vector3.BACK*d*.458-Vector3.UP*.357,t+Vector3.BACK*d*.458+Vector3.UP*.462,.046,"a28668")
   arch(t+Vector3.BACK*.307*d+Vector3.UP*.462,Vector3.BACK,.152,.184,.044,"a28668")
  arch(t+Vector3.UP*.644,Vector3.BACK,.21,.272,.048,"a28668")
 lamp(Vector3(side*2.92,11.8,z),7.5,1.67 if side<0 else 1.04,"dceeff")

func choir():
 # The narrow threshold opens into a ribbed vestibule below the organ gallery.
 vault(0,15.88,2.733,1.66,1.88,false,2.417)
 for side in [-1,1]:
  vault(side*2.81,15.88,2.73,1.13,1.88,false,1.965)
  var x=side*2.832
  var p=Vector3(x,2.25,17.683)
  recess(p,.769,1.057,"533021",2.22)
  arch(p,Vector3.RIGHT,.798,1.116,.107,RED)
  for k in [-1,1]:
   var edge=p+Vector3.RIGHT*k*.798
   line(edge,edge-Vector3.UP*2.24,.104,RED)
   for y in [.38,1.39,2.028]:
    box(Vector3(x+.364*k,y,17.632),Vector3(.661,.524,.058),WOOD)
  var end=Vector3(side*1.657,2.729,15.88)
  arch(end,Vector3.BACK,1.88,2.32,.132,RED)
  box(Vector3(side*1.66,1.376,17.684),Vector3(.39,2.752,.41),RED)
  var stem=Vector3(side*.865,2.216,17.324)
  for j in [-1,1]:
   var mid=stem+Vector3.RIGHT*j*.401
   arch(mid,Vector3.RIGHT,.401,.373,.046,WOOD)
   line(mid-Vector3.RIGHT*.396,mid-Vector3.RIGHT*.396-Vector3.UP*1.422,.038,WOOD)
  arch(stem,Vector3.RIGHT,.825,.988,.047,WOOD)
  line(stem+Vector3.UP*.329,stem+Vector3.UP*.923,.054,WOOD)
  for j in range(1,8):
   var v=Vector3(j*.103,0,0)
   var h=.969*rise(j*.124)
   line(stem+v,stem+v+Vector3.UP*h,.017,WOOD)
   line(stem-v,stem-v+Vector3.UP*h,.017,WOOD)
  for j in 3:
   var base=Vector3(side*(.311+j*.552),.811,17.382)
   for k in [-1,1]:
    line(base+Vector3.RIGHT*.218*k,base+Vector3.UP*.622-Vector3.RIGHT*.218*k,.022,WOOD)
    line(base+Vector3.UP*.692+Vector3.RIGHT*.218*k,base+Vector3.UP*1.342-Vector3.RIGHT*.218*k,.022,WOOD)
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
 box(Vector3(0,7.04,15.4),Vector3(7.7,1.88,1.27),"1e1314")
 for k in range(-3,4):
  var x=k*1.055
  var h=[3.516,1.987,2.879,1.858][abs(k)]
  var z=14.45+.16*(abs(k)%2)
  box(Vector3(x,7.68+h*.46,z+.24),Vector3(1.09,h,.31),WOOD)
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
 for side in [-1,1]:
  for j in 3:
   var p=Vector3(side*(1.71+.448*j),4.565,13.665)
   arch(p,Vector3.RIGHT,.209,.191,.051,IVORY)
  for k in [-1,1]:
   var p=Vector3(2.838*side+k*.384,4.537,13.63)
   arch(p,Vector3.RIGHT,.345,.328,.084,RED)
  arch(Vector3(side*2.838,4.866,13.63),Vector3.RIGHT,.327,.278,.091,RED)
  for j in 4:
   box(Vector3(side*(.4+j*.91),7.011,14.61),Vector3(.084,.943,.111),WOOD)
 lamp(Vector3(0,10.35,13.16),6,2.61,"628cff")
 lamp(Vector3(0,2.4,16),5,.77,"e0ebff")

func fittings():
 for side in [-1,1]:
  for z in [-17.,-3.,2.33,7.67,13.]:
   var p=Vector3(3.42*side,2.96,z)
   lamp(p-Vector3.RIGHT*side*.4,2.3,.52,"ffcc83")
  for z in [-3.,2.33,7.67,13.]:
   var q=Vector3(side*3.406,6.807,z)
   box(q+Vector3(.046*side,-.194,0),Vector3(.324,.616,.53),RED)
   for h in [-.487,-.367,-.292]:
    box(q+Vector3(.027*side,h,0),Vector3(.371,.047,.601),IVORY if h<-.4 else RED)
   var foot=q+Vector3(-side*.107,-.048,0)
   arch(foot+Vector3.UP*.036,Vector3.BACK,.264,.307,.084,IVORY)
   arch(foot+Vector3.UP*.036-Vector3.RIGHT*side*.043,Vector3.BACK,.238,.243,.027,GOLD)
   for k in [-1,1]:
    var a=foot+Vector3.BACK*k*.279
    line(a-Vector3.UP*.27,a+Vector3.UP*.695,.056,IVORY)
    for i in range(1,6):
     gem(a+Vector3.UP*i*.15,Vector3(.056,.097,.068),GOLD)
    line(a+Vector3.UP*.203,foot+Vector3.UP*.774,.069,IVORY)
    for i in range(1,5):
     gem(a.lerp(foot,i/5.)+Vector3.UP*(.203+.571*i/5.),Vector3(.074,.097,.066),GOLD)
   line(foot+Vector3.UP*.324,foot+Vector3.UP*.771,.064,GOLD)
   gem(foot+Vector3.UP*.801,Vector3(.144,.153,.144),GOLD)
   line(foot+Vector3.UP*.638,foot+Vector3.UP*1.126,.067,IVORY)
   line(foot+Vector3.UP*1.029-Vector3.BACK*.103,foot+Vector3.UP*1.029+Vector3.BACK*.103,.044,GOLD)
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

  for j in range(1,6):
   var center=end+Vector3(-s*(.033+j*.209),.482+.065*j,.061)
   var radius=.192-.021*j
   line(center+Vector3.UP*radius,center+Vector3.UP*(.442-.076*j),.044,WOOD)
   for k in 12:
    var a=k*TAU/12
    var b=(k+1)*TAU/12
    line(center+Vector3(sin(a),cos(a),0)*radius,center+Vector3(sin(b),cos(b),0)*radius,.029,"865033")
   gem(center,Vector3(.041,.041,.035),GOLD)
  for j in 28:
   var u=j/28.
   var a=Vector3(s*3.95*(1-u*u),-1.26+1.23*(1.55*u-.55*u*u),.094)
   gem(p+a,Vector3(.061,.049,.043),GOLD)
 box(p+Vector3.UP*1.14,Vector3(.175,4.5,.165),WOOD)
 box(p+Vector3.UP*2.28,Vector3(2.44,.157,.17),WOOD)
 box(Vector3(3.21,3.5,-16.3),Vector3(1.39,.86,.13),WOOD)
 box(Vector3(3.21,3.5,-16.22),Vector3(1.32,.788,.04),"1d1b20")

func console_at(p):
 gem(p-Vector3.UP*.427,Vector3(.186,.23,.186),GOLD)
 for k in 8:
  var dir=Vector3.RIGHT.rotated(Vector3.UP,k*PI/4.)
  line(p-Vector3.UP*.416+dir*.054,p-Vector3.UP*.169+dir*.168,.049,RED)
  gem(p-Vector3.UP*.21+dir*.141,Vector3(.081,.138,.081),GOLD)
 for i in 4:
  var r=.246+.073*i
  box(p+Vector3.UP*(-.281+i*.067),Vector3(r,.074,r),GOLD if i==1 else RED,Basis(Vector3.UP,PI/4 if i<2 else 0.))

func chapel():
 # Western Rosary Chapel, connected via the passage beside the side altar.
 box(Vector3(-6.19,7.95,-17.25),Vector3(4.65,15.9,.45),OCHRE)
 box(Vector3(-11.56,7.95,-17.25),Vector3(2.62,15.9,.45),OCHRE)
 arcade(Vector3(-9.38,3.15,-17.25),Vector3.RIGHT,.894,1.22,.442,4.44)
 box(Vector3(-9.38,10.15,-17.25),Vector3(1.81,11.5,.45),OCHRE)
 arch(Vector3(-9.38,3.15,-16.96),Vector3.RIGHT,.9,1.23,.135,RED)
 for side in [-1,1]:
  if side<0:box(Vector3(-7.5+3.41*side,5,-21.96),Vector3(.32,10.,9.26),IVORY)
  var rot=Basis(Vector3.UP,-side*PI/4)
  box(Vector3(-7.5+side*2.35,5,-27.38),Vector3(3.08,10,.35),OCHRE,rot)
  glass(Vector3(-7.5+side*2.09,2.07,-27.14),rot.x,1.41,4.4,10 if side==1 else 12)
  for z in [-19.69,-23.97]:
   arch(Vector3(-7.5+side*3.14,5.33,z),Vector3.BACK,2.14,2.65,.145,RED)
   if side<0:glass(Vector3(-10.68,1.91,z),Vector3.BACK,1.45,3.71,10 if z<-21 else 12)
 box(Vector3(-7.5,5,-28.35),Vector3(3.1,10,.36),OCHRE)
 for side in [-1,1]:
  for z in [-17.62,-21.76,-26.18]:
   console_at(Vector3(-7.5+side*3.23,6.14,z))
   var p=Vector3(-7.5+side*3.14,5.33,z)
   line(p-Vector3.UP*5.22,p+Vector3.UP*.66,.134,RED)
   console_at(p)
  box(Vector3(-9.38+side*.9,1.63,-16.96),Vector3(.158,3.26,.185),RED)
 fan(-7.5,-26.18,3.21,1.32,1.92,6.15)
 for z in [-19.65,-24.]:
  vault(-7.5,z,6.15,3.32,2.25 if z> -26 else 1.26,true)
 for k in [-1,0,1]:
  var fresco=MeshInstance3D.new()
  fresco.position=Vector3(-7.5+2.068*k,7.925+.165*(1-abs(k)),-28.098+abs(k)*1.012)
  fresco.rotation.y=-k*PI/4
  fresco.mesh=QuadMesh.new()
  fresco.mesh.size=Vector2(1.102,.542) if k else Vector2(1.82,.794)
  var mat=StandardMaterial3D.new()
  mat.albedo_texture=glazing.fresco(k+2)
  mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
  fresco.material_override=mat
  add_child(fresco)
 var icon=MeshInstance3D.new()
 icon.mesh=QuadMesh.new()
 icon.mesh.size=Vector2(.935,1.67)
 icon.rotation.y=-PI/2
 icon.position=Vector3(-4.336,2.62,-23.593)
 var painting=StandardMaterial3D.new()
 painting.albedo_texture=glazing.portrait()
 icon.material_override=painting
 add_child(icon)
 for k in [-1,1]:
  box(icon.position+Vector3(.018,0,k*.526),Vector3(.12,1.89,.111),WOOD)
  box(icon.position+Vector3(.018,k*.886,0),Vector3(.12,.111,1.04),WOOD)
  box(icon.position+Vector3(-.016,0,k*.462),Vector3(.059,1.71,.045),GOLD)
  box(icon.position+Vector3(-.016,k*.846,0),Vector3(.059,.045,.926),GOLD)
 # Organ in the Rosary chapel. The entrance passage remains open on the west.
 var base=Vector3(-6.652,0,-17.953)
 block(base.x,base.z,2.91,.754)
 box(base+Vector3.UP*1.152,Vector3(2.91,2.304,.728),WOOD)
 for band in [.133,.939,1.628,1.726,2.279]:
  box(base+Vector3.UP*band,Vector3(3.043,.078,.833),"865033")
 for j in range(-2,3):
  var p=base+Vector3(j*.554,2.272,-.252)
  var h=1.644-.234*abs(j)
  box(p+Vector3(0,h*.5,.087),Vector3(.553,h,.248),WOOD)
  for i in range(-2,3):
   var l=h-.103*abs(i)
   box(p+Vector3(i*.092,l*.5,-.106),Vector3(.081,l,.103),"b7b1a6")
   box(p+Vector3(i*.092,.234,-.163),Vector3(.081,.052,.025),"402a1e")
  for k in [-1,1]:
   var foot=p+Vector3(.27*k,-.078,-.169)
   line(foot,foot+Vector3.UP*(h+.2),.052,"78412b")
   line(foot+Vector3.UP*(h-.142),p+Vector3(0,h+.191,-.169),.062,GOLD)
   var col=base+Vector3(.554*j+k*.25,1.23,-.369)
   line(col-Vector3.UP*1.072,col+Vector3.UP*.994,.078,"78412b")
 box(base+Vector3(0,.944,-.443),Vector3(1.69,.06,.298),IVORY)
 for k in range(-19,20):
  if abs(k)%7 in [1,2,4,5,6]:box(base+Vector3(.041*k,1.,-.411),Vector3(.023,.043,.115),WOOD)
 pendant(-6.48,-23.86)
 line(Vector3(-6.48,7.17,-23.86),Vector3(-6.48,9.24,-23.86),.031,GOLD)
 lamp(Vector3(-8.68,4.92,-23.53),7,1.51,"ffdda3")
 lamp(Vector3(-7.5,3,-19),6,1.25,"f0efff")
 for i in 3:
  box(Vector3(-7.5,.04+i*.08,-26.886-i*.149),Vector3(4.29-i*.261,.08,3.456-i*.298),"781c26")
 for j in 5:
  var z=-19.12-j*.92
  box(Vector3(-6.43,.57,z),Vector3(3.46,.86,.098),WOOD)
  for side in [-1,1]:
   box(Vector3(-6.43+side*1.713,.333,z-.175),Vector3(.08,.676,.488),WOOD)
   box(Vector3(-6.43+side*1.716,.72,z-.175),Vector3(.127,.079,.539),"78412b")
  box(Vector3(-6.43,.985,z),Vector3(3.55,.078,.164),"78412b")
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
  var lip=q+Vector3(-.111*side,h,0)
  arch(lip,Vector3.BACK,.375,.431,.046,"865033")
  for k in [-1,1]:
   var foot=lip+Vector3.BACK*.352*k
   arch(foot-Vector3.BACK*.113*k,Vector3.BACK,.111,.115,.033,"865033")
   line(foot,foot-Vector3.UP*(h-.29),.059,"865033")
   line(foot+Vector3.UP*.181,lip+Vector3.UP*.518,.047,"78412b")
   for dy in [-.11,-.048,.052]:
    box(foot+Vector3.UP*dy,Vector3(.096,.028,.091),"935f36")
  for t in range(-2,3):
   gem(lip+Vector3(0,.521-.051*abs(t),.063*t),Vector3(.049,.058,.051),GOLD)
  if i:
   box(q+Vector3(0,.215,0),Vector3(.73,.151,.702),"865033")
   box(q+Vector3(-.117*side,.317,0),Vector3(.597,.125,.661),"781c26")
   box(q+Vector3(.183*side,1.051,0),Vector3(.176,.079,.684),"865033")
   var grill=q+Vector3(.359*side,1.394,0)
   box(grill,Vector3(.088,.609,.657),"281718")
   for j in range(-3,4):
    for k in [-1,1]:
     var local=grill-Vector3.RIGHT*.051*side
     var reach=.277-.039*abs(j)
     var a=Vector3(0,.039*j,-.039*j*k)
     var b=Vector3(0,reach,reach*k)
     line(local+a-b,local+a+b,.013,GOLD)
   for k in [-1,1]:
    box(grill+Vector3(-.06*side,.293*k,0),Vector3(.084,.049,.662),"865033")
  if i==0:
   box(q+Vector3(side*.1,.89,0),Vector3(.12,1.82,.74),"5c1822")
   for k in range(-5,6):
    box(q+Vector3(side*.028,.965,k*.061),Vector3(.092,1.534,.064),"881d2a" if k%2 else "661824",Basis(Vector3.UP,.27 if k%2 else -.27))
    box(q+Vector3(-side*.033,.203,k*.061),Vector3(.032,.067,.067),GOLD)
   for k in [-1,1]:
    var top=q+Vector3(-side*.067,1.884,.176*k)
    gem(top,Vector3(.114,.23,.391),"781c26")
    gem(top-Vector3.UP*.116,Vector3(.064,.046,.273),GOLD)
  else:
   box(q+Vector3(.14*side,.35,0),Vector3(.54,.156,.79),WOOD)
   box(q+Vector3(.55*side,.61,0),Vector3(.11,.88,.81),WOOD)
 for j in [-1.23,-.41,.41,1.23]:
  var q=p+Vector3(0,0,j)
  if abs(j)<1.:
   box(q+Vector3(0,.629,0),Vector3(1.08,1.042,.092),WOOD)
   box(q+Vector3(0,2.06,0),Vector3(1.08,.801,.092),WOOD)
   for end in [-1,1]:
    box(q+Vector3(end*.405,1.405,0),Vector3(.263,.523,.092),WOOD)
   for i in range(-3,4):
    box(q+Vector3(0,1.408+i*.072,0),Vector3(.556,.017,.041),GOLD)
    box(q+Vector3(i*.077,1.404,0),Vector3(.016,.518,.055),GOLD)
  else:
   box(q+Vector3(0,1.31,0),Vector3(1.08,2.33,.092),WOOD)
  box(q+Vector3(-side*.56,1.37,0),Vector3(.139,2.58,.12),"75402c")
  for y in [.24,1.63,2.38]:
   box(q+Vector3(-side*.56,y,0),Vector3(.177,.065,.17),GOLD)
  for y in [2.474,2.554]:
   box(p+Vector3(-side*.586,y,j*.82),Vector3(.135,.076,.941),WOOD)
  if abs(j)<1.:
   for s in [-1,1]:
    var a=q+Vector3(-side*.574,2.464,0)
    line(a+Vector3.BACK*s*.348,a+Vector3.UP*.311,.061,GOLD)
   box(q+Vector3(-side*.574,2.78,0),Vector3(.061,.32,.053),WOOD)
   box(q+Vector3(-side*.574,2.835,0),Vector3(.062,.04,.235),WOOD)

func recess(p,r,h,tint,drop=0.):
 var surf=SurfaceTool.new()
 surf.begin(Mesh.PRIMITIVE_TRIANGLES)
 var start=p-Vector3.UP*(drop if drop>0 else p.y)
 for k in [-1,1]:
  var a=p+Vector3.RIGHT*k*r
  for i in range(1,25):
   var u=i/24.
   var b=p+Vector3.RIGHT*k*r*(1-u*u)+Vector3.UP*h*(1.55*u-.55*u*u)
   for v in ([a,b,start] if k>0 else [a,start,b]):surf.add_vertex(v)
   if i==1:
    var foot=start+Vector3.RIGHT*k*r
    for v in ([a,start,foot] if k>0 else [a,foot,start]):surf.add_vertex(v)
   a=b
 surf.generate_normals()
 var item=MeshInstance3D.new()
 item.mesh=surf.commit()
 var paint=StandardMaterial3D.new()
 paint.albedo_color=Color(tint)
 paint.cull_mode=BaseMaterial3D.CULL_DISABLED
 item.material_override=paint
 add_child(item)

func recess_wall(p):
 box(p+Vector3.UP*.562,Vector3(.034,1.124,.861),"41302a")
 var part=SurfaceTool.new()
 part.begin(Mesh.PRIMITIVE_TRIANGLES)
 var c=p+Vector3.UP*1.12
 for k in [-1,1]:
  var a=c+Vector3.BACK*k*.439
  for i in range(1,17):
   var u=float(i)/16
   var b=c+Vector3.BACK*k*.439*(1-u*u)+Vector3.UP*.654*(1.55*u-.55*u*u)
   for v in ([c,a,b] if k>0 else [c,b,a]):part.add_vertex(v)
   a=b
 part.generate_normals()
 var item=MeshInstance3D.new()
 item.mesh=part.commit()
 var dark=StandardMaterial3D.new()
 dark.roughness=1.
 dark.metallic_specular=0.
 dark.albedo_color=Color("41302a")
 dark.cull_mode=BaseMaterial3D.CULL_DISABLED
 item.material_override=dark
 add_child(item)

func aisle_bay(side):
 # Three sides of a shallow octagonal chapel in the middle bay.
 box(Vector3(side*9.97,4.23,5),Vector3(.31,8.46,2.54),OCHRE)
 box(Vector3(side*8.78,8.35,5),Vector3(2.84,.26,5.38),IVORY)
 var center=Vector3(side*7.64,8.316,5.)
 for k in [-1,1]:
  var a=Vector3(side*7.59,0,5+k*2.67)
  var b=Vector3(side*9.97,0,5+k*1.18)
  var axis=(b-a).normalized()
  var rot=Basis(axis,Vector3.UP,axis.cross(Vector3.UP))
  box((a+b)*.5+Vector3.UP*4.245,Vector3(a.distance_to(b)+.12,8.49,.33),OCHRE,rot)
  var pane=(a+b)*.5+Vector3.UP*2.28+Vector3(-side*.147,0,-k*.216)
  glass(pane-axis*.342,axis,1.136,2.59,(6 if side<0 else 8)+(1 if k>0 else 0))
  for foot in [a,b]:
   foot+=Vector3(-side*.215,0,-k*.246)
   var p=foot+Vector3.UP*5.25
   console_at(p)
   line(foot,p,.125,RED)
   rib(p,center)
 block(9.38*side,5,.97,2.55)
 arch(Vector3(side*7.43,5.25,5.),Vector3.BACK,2.66,3.06,.144,RED)
 lamp(Vector3(side*8.03,3.4,5.),3.61,1.22,"ffd188")

func rib(p,q):
 var previous=p
 for i in range(1,21):
  var u=float(i)/20.
  var v=p.lerp(q,u*u)
  v.y=lerpf(p.y,q.y,1.-pow(1.-u,2.))
  line(previous,v,.139,RED)
  line(previous-Vector3.UP*.078,v-Vector3.UP*.078,.04,GOLD)
  previous=v

func fan(x,z,w,tip,depth,height):
 var center=Vector3(x,height+3.066,z)
 var ends=[Vector3(x-w,height,z),Vector3(x-tip,height,z-depth),Vector3(x+tip,height,z-depth),Vector3(x+w,height,z)]
 for p in ends:
  console_at(p)
  rib(p,center)
  line(Vector3(p.x,height-2.,p.z),p,.084,RED)
 shell.set_smooth_group(4)
 for i in 3:
  var a=ends[i]
  var b=ends[i+1]
  var mid=(a+b)*.5
  arch(mid,(b-a).normalized(),a.distance_to(b)*.5,2.63,.151,RED)
  for k in [-1,1]:
   var last=[]
   for ix in 17:
    var u=ix/16.
    var base=mid+(b-a)*.5*k*(1.-u*u)+Vector3.UP*2.63*(1.55*u-.55*u*u)
    var arc=[]
    for j in 21:
     var t=j/20.
     var v=base.lerp(center,t*t)
     v.y=lerpf(base.y,center.y,1.-pow(1.-t,2.))
     arc.append(v+Vector3.UP*.075)
    if ix:
     for j in 20:
      var points=[last[j],arc[j],last[j+1],arc[j],arc[j+1],last[j+1]]
      if k<0:points.reverse()
      for point in points:shell.add_vertex(point)
    last=arc
 shell.set_smooth_group(-1)
 boss(center-Vector3.UP*.087,.246)
