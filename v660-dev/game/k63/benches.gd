extends RefCounted

# Surveyed centres of the middle seat boards on the two ends of the square.
# Build over the imported timber and iron without touching the shared mesh,
# which also carries lamps, the tram planters and seasonal flower overrides.
const CENTRES=[
 Vector3(36.68034,1.75558,-25.28781),Vector3(36.40098,1.68618,-22.82160),
 Vector3(44.00751,1.95315,-28.7068),Vector3(4.89515,.86114,-9.03960)]
const SIDES=[-1.,1.]
const IRON=Color("#333b3d")
const EDGE=Color("#616261")
const PIN=Color("#ac9169")
const HONEY=[Color("#bd713a"),Color("#bc7848"),Color("#ae6437"),Color("#b27440"),Color("#a56134")]
var detail:MeshInstance3D
var snow:MeshInstance3D
var frame:Transform3D
var batch:SurfaceTool
var count=0

func setup(world):
 if is_instance_valid(detail):return
 var mesh=ArrayMesh.new()
 var timber=material(.49,0.)
 timber.albedo_texture=grain()
 timber.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 begin(timber)
 for i in CENTRES.size():
  set_frame(i)
  for j in 5:board(Vector3(0,0,(j-2)*.106),.0395,.045,i*8+j)
  for j in 3:board(Vector3(0,.18+.115*j,-.254),.0465,.035,i*8+5+j)
 batch.commit(mesh)
 begin(material(.37,.54))
 for i in CENTRES.size():
  set_frame(i)
  for side in SIDES:bracket(side)
 batch.commit(mesh)
 detail=MeshInstance3D.new()
 detail.mesh=mesh
 detail.name="TW_SquareBenches"
 detail.hide()
 world.get_node("K63").add_child(detail)
 begin(material(.93,0.))
 for i in CENTRES.size():
  set_frame(i)
  var seed=13.77*i
  # The top rail catches a longer drift. Used parts of each seat remain bare.
  cap(-.859,.859,.456,-.254,.035,.048,seed)
  for j in 5:
   var z=(j-2)*.106
   var u=sin(seed+1.32*j)
   var extent=.16+.18*u+.085*j
   cap(-.853,-.853+maxf(.135,extent),.039,z,.042,.024+.009*u,seed+j)
   cap(.317+.255*u,.859,.039,z,.045,.026-.009*u,seed+j+.53)
  for side in SIDES:
   cap(.61*side-.053,.61*side+.053,.228,-.21,.016,.018,seed*side)
 snow=MeshInstance3D.new()
 snow.mesh=batch.commit()
 snow.name="TW_BenchCaps"
 detail.add_child(snow)
 batch=null

func enable(active:bool,winter:bool):
 if not is_instance_valid(detail):return
 detail.visible=active
 snow.visible=winter

func light(_blue,_dark):
 # The same scene lights illuminate both the old and new bench parts.
 pass

func material(rough,metal):
 var m=StandardMaterial3D.new()
 m.vertex_color_use_as_albedo=true
 m.vertex_color_is_srgb=true
 m.roughness=rough
 m.metallic=metal
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 return m

func begin(m):
 count=0
 batch=SurfaceTool.new()
 batch.begin(Mesh.PRIMITIVE_TRIANGLES)
 batch.set_material(m)

func set_frame(i):
 var axis=Vector3(.89523,0,-.44561).normalized()
 frame=Transform3D(Basis(axis,Vector3.UP,axis.cross(Vector3.UP)),CENTRES[i])

func grain():
 # One mipmapped strip for every board. Shift its starting point in both
 # directions so the knots and figure turn differently around each edge.
 var surface=Image.create(384,160,false,Image.FORMAT_RGB8)
 var noise=FastNoiseLite.new()
 noise.frequency=1.
 noise.seed=705
 noise.fractal_octaves=3
 for y in 160:
  for x in 384:
   var u=x/384.
   var v=y/160.
   var d=Vector2((u-.38)*2.1,(v-.35)*4.).length()
   var wave=.65*sin(9.*u+4.*v)+1.4*exp(-7.*d)+noise.get_noise_2d(u*3.4,v*6.)*.77
   var stripe=sin(v*163.+wave*3.)+.4*cos(v*361.+wave*4.6)
   var g=clampf(.912+.043*stripe+.095*noise.get_noise_2d(u*11.,v*93.)-.25*exp(-46.*d),.56,1.)
   surface.set_pixel(x,y,Color(g,g,g))
 surface.generate_mipmaps()
 return ImageTexture.create_from_image(surface)

func vertex(p:Vector3,n:Vector3,c:Color,uv=Vector2.ZERO):
 batch.set_normal(frame.basis*n)
 batch.set_color(c)
 batch.set_uv(uv)
 batch.add_vertex(frame*p)
 count+=1

func quad(a,b,c,d):
 for k in [a,b,c,a,c,d]:batch.add_index(k)

# Sweep a rounded rectangular profile with a smaller, dark end-grain ring.
func board(centre,hy,hz,index):
 var tint=HONEY[(index*3+index/8)%HONEY.size()]
 var shift=Vector2(fposmod(index*.382,1.),fposmod(index*.174,1.))
 var root=count
 var rings=[-.866,-.862,-.77,-.644,-.596,-.38,.38,.596,.644,.77,.862,.866]
 for j in rings.size():
  var x=rings[j]
  var end=absf(x)>.863
  var bevel=.009
  var shade=.80 if end else (.89 if absf(absf(x)-.62)<.04 else 1.)
  for q in 4:
   var ysign=1. if q==0 or q==3 else -1.
   var zsign=1. if q<2 else -1.
   for i in 4:
    var angle=(q+i/3.)*PI*.5
    var radial=Vector3(0,cos(angle),sin(angle))
    var p=Vector3(x,ysign*(hy-bevel),zsign*(hz-bevel))+radial*(.005 if end else bevel)
    var normal=radial if not end else (radial+Vector3.RIGHT*signf(x)).normalized()
    var uv=shift+Vector2(x*.49,(q*4+i)/16.)
    var c=tint*shade*(.86+.14*radial.y)
    c.a=1.
    vertex(centre+p,normal,c,uv)
  if j>0:
   for i in 16:
    var a=root+16*(j-1)+i
    var b=root+16*(j-1)+(i+1)%16
    quad(a,a+16,b+16,b)
 for side in SIDES:
  var face=count
  var edge=root if side<0. else root+16*(rings.size()-1)
  vertex(centre+Vector3(side*.866,0,0),side*Vector3.RIGHT,tint.darkened(.22),shift)
  for i in 16:
   var a=edge+i
   var b=edge+(i+1)%16
   for k in ([face,a,b] if side<0. else [face,b,a]):batch.add_index(k)

func bracket(side):
 var x=.62*side
 # Anchor the angled castings on the local street grade at each foot.
 for z in [-.203,.176]:
  var p=frame*Vector3(x,0,z)
  var grade=.014596*p.x-.026497*p.z+.091-p.y
  var base=Vector3(x,grade,z)
  pin(base-Vector3.UP*.054,base+Vector3.UP*.017,.066,.056,IRON,12)
  pin(base+Vector3.UP*.017,base+Vector3.UP*.064,.04,.031,IRON,12)
  pin(base+Vector3.UP*.028,base+Vector3.UP*.034,.044,.044,EDGE,12)
  for s in SIDES:
   var bolt=base+Vector3(s*.047,.016,0)
   pin(bolt,bolt+Vector3.UP*.009,.008,.008,EDGE,6)
  pin(base+Vector3.UP*.037,Vector3(x,-.069,z*.82),.031,.029,IRON,12)
  pin(Vector3(x,-.077,z*.82),Vector3(x,-.037,z*.82),.041,.039,IRON,12)
 box(Vector3(x,-.057,0),Vector3(.073,.043,.483),IRON)
 box(Vector3(x,-.079,0),Vector3(.049,.016,.439),EDGE)
 pin(Vector3(x,-.06,-.198),Vector3(x,.48,-.272),.029,.025,IRON,12)
 pin(Vector3(x,.461,-.27),Vector3(x,.493,-.272),.035,.029,EDGE,12)
 pin(Vector3(x,.493,-.272),Vector3(x,.502,-.272),.026,.009,IRON,12)
 # Cast arch between the leg and the underside of the timber.
 for sign_z in SIDES:
  var last=Vector3(x,-.219,sign_z*.176)
  for i in range(1,8):
   var a=PI*.5*i/7.
   var next=Vector3(x,-.219+.144*sin(a),sign_z*(.038+.138*cos(a)))
   pin(last,next,.013,.013,IRON,8)
   last=next
 for j in 5:bolt(Vector3(x,.039,(j-2)*.106),Vector3.UP)
 for j in 3:
  var y=.18+.115*j
  bolt(Vector3(x,y,-.219),Vector3.BACK)
  bolt(Vector3(x,y,-.299),Vector3.FORWARD)
  pin(Vector3(x,y,-.301),Vector3(x,y,-.283),.023,.024,IRON,10)
 for z in [.165,-.208]:
  var y=.048 if z>0. else .214
  var axis=Vector3.RIGHT*side
  var point=Vector3(x,y,z)
  pin(point,point+axis*.035,.034,.031,IRON,12)
  bolt(point+axis*.035,axis)

func bolt(p,n):
 pin(p-n*.002,p+n*.004,.015,.015,IRON,12)
 pin(p+n*.004,p+n*.009,.010,.008,PIN,8)

func pin(a:Vector3,b:Vector3,r0,r1,color,steps):
 var m=CylinderMesh.new()
 m.bottom_radius=r0
 m.top_radius=r1
 m.height=a.distance_to(b)
 m.rings=0
 m.radial_segments=steps
 append(m,(a+b)*.5,Basis(Quaternion(Vector3.UP,(b-a).normalized())),color)

func box(p,size,color):
 var m=BoxMesh.new()
 m.size=size
 append(m,p,Basis.IDENTITY,color)

func append(m:PrimitiveMesh,p,rot,color):
 var a=m.get_mesh_arrays()
 var start=count
 for i in a[Mesh.ARRAY_VERTEX].size():
  vertex(p+rot*a[Mesh.ARRAY_VERTEX][i],rot*a[Mesh.ARRAY_NORMAL][i],color)
 for k in a[Mesh.ARRAY_INDEX]:batch.add_index(start+k)

func cap(start,end,y,z,radius,depth,seed):
 var steps=maxi(4,ceili((end-start)/.047))
 for i in range(steps+1):
  var x=lerpf(start,end,float(i)/steps)
  var wind=.78+.15*sin(seed+12.*x)+.09*cos(seed+29.*x)+.06*sin(52.*x+seed*3.)
  var falloff=.06+.94*smoothstep(.0,.091,minf(x-start,end-x))
  var h=depth*wind*falloff
  var half_width=radius*(.89+.10*sin(seed+17.*x)+.36*falloff)
  var first=count
  for k in 9:
   var angle=PI*(k/8.-.5)
   var p=Vector3(x,y+h*cos(angle)-.004,z+half_width*sin(angle))
   var normal=Vector3(.12*sin(x*26.),cos(angle),sin(angle)).normalized()
   var tint=Color("#e2ecf6").lerp(Color("#7589a3"),.74*absf(sin(angle)))
   vertex(p,normal,tint)
  if i>0:
   for k in range(first,first+8):quad(k-9,k,k+1,k-8)
