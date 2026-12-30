extends RefCounted

# E7C8 is the eaves footprint, not an enclosed house. Proportions estimated
# from the axial view and Neshoma's oblique photograph. Dimensions in metres.
const ORIGIN=Vector3(327.576,5.335,-177.61)
const YAW=.0755
var d
var body
var frame=Basis(Vector3.UP,YAW)
var iron
var stone
var brick
var bronze
var st
var ax
var out

func slab(p,size,mat,tint=Color.WHITE):
 d.box(ORIGIN+frame*p,size,mat,YAW,tint)

func collision(p,size):
 var shape=CollisionShape3D.new()
 shape.shape=BoxShape3D.new()
 shape.shape.size=size
 shape.position=p
 body.add_child(shape)

func surface():
 st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)

func quad(a,b,c,e):
 for v in [a,b,c,a,c,e]:st.add_vertex(v)

func finish(label,material):
 st.generate_normals()
 var item=MeshInstance3D.new()
 item.name=label
 item.mesh=st.commit()
 item.material_override=material
 body.add_child(item)

func tube(a,b,r,top=-1.,sides=12):
 var axis=(b-a).normalized()
 var x=axis.cross(Vector3.RIGHT if absf(axis.x)<.8 else Vector3.UP).normalized()
 var y=x.cross(axis)
 if top<0:top=r
 for i in sides:
  var t=TAU*i/sides
  var u=x*cos(t)+y*sin(t)
  var v=x*cos(t+TAU/sides)+y*sin(t+TAU/sides)
  quad(a+r*u,a+r*v,b+top*v,b+top*u)

func point(u,y,z):
 return ax*u+Vector3.UP*y+out*z

func arcades():
 # The soffits, front and rear spandrels are a continuous open mesh.
 surface()
 for sx in [-1,1]:
  for sz in [-1,1]:
   var foot=Vector3(1.09*sx,0.,1.09*sz)
   slab(foot+Vector3.UP*.298,Vector3(.842,.145,.842),stone)
   slab(foot+Vector3.UP*.409,Vector3(.714,.102,.714),stone)
   slab(foot+Vector3.UP*.479,Vector3(.671,.049,.671),stone)
   slab(foot+Vector3.UP*.517,Vector3(.742,.088,.742),stone)
   tube(foot+Vector3.UP*.55,foot+Vector3.UP*2.965,.297,.271,24)
   tube(foot+Vector3.UP*2.938,foot+Vector3.UP*3.097,.293,.375,24)
   collision(foot+Vector3.UP*1.73,Vector3(.59,3.01,.59))
   for band in [[.598,.382,.364,.088],[.68,.342,.305,.078],[2.774,.305,.321,.068],[2.863,.321,.355,.11],[2.948,.357,.372,.088]]:
    tube(foot+Vector3.UP*(band[0]-band[3]*.5),foot+Vector3.UP*(band[0]+band[3]*.5),band[1],band[2],20)
   for j in 13:
    var angle=j*2.399+sx*.7
    var scar=foot+Vector3(sin(angle)*.278,.645+j*.179,cos(angle)*.278)
    d.box(ORIGIN+frame*scar,Vector3(.103+.025*sin(j),.046,.029),brick,YAW+angle)
 var pier=brick.duplicate()
 pier.set_shader_parameter("bima_pier",true)
 finish("PierBrick",pier)
 surface()
 for side in 4:
  ax=Vector3.RIGHT.rotated(Vector3.UP,side*PI*.5)
  out=Vector3.BACK.rotated(Vector3.UP,side*PI*.5)
  for i in 28:
   var a=PI*i/28.
   var b=PI*(i+1)/28.
   var left=.814*cos(a)
   var right=.814*cos(b)
   var low=3.075+.784*sin(a)
   var high=3.075+.784*sin(b)
   quad(point(left,low,.812),point(right,high,.812),point(right,high,1.368),point(left,low,1.368))
   # Individual brick rings along both reveals, including the underside.
   for layer in 3:
    var t=(a+b)*.5
    var u=.807*cos(t)
    var y=3.075+.776*sin(t)
    var pos=point(u,y,.904+.184*layer)
    d.box(ORIGIN+frame*pos,Vector3(.047,.082,.177),stone,YAW+side*PI*.5,Color("7c5444") if (i+layer)%4 else Color("856f58"),0.,t)
   var arc_mid=(a+b)*.5
   var voussoir=point(.911*cos(arc_mid),3.075+.881*sin(arc_mid),1.414)
   var finish_color=Color("a86545") if i%4 else Color("c29a78")
   d.box(ORIGIN+frame*voussoir,Vector3(.169+.037*cos(i*3.),.092,.047),stone,YAW+side*PI*.5,finish_color,0.,arc_mid)
   for z in [.812,1.368]:
    quad(point(left,low,z),point(right,high,z),point(right,4.17,z),point(left,4.17,z))
   var radial=.016+.01*cos(i*2.57)
   quad(point(left,low,1.368+radial),point(right,high,1.368+radial),point(.992*cos(b),3.075+.967*sin(b),1.389),point(.992*cos(a),3.075+.967*sin(a),1.389))
  for signum in [-1,1]:
   var x=signum*1.091
   var corner=point(x,3.602,1.09)
   if side%2==0:
    slab(corner,Vector3(.565,1.131,.565),brick)
    slab(point(x,3.076,1.09),Vector3(.718,.137,.716),brick)
  # The hollow crown surrounds the vault opening.
  for band in [[4.134,.124,1.414],[4.243,.086,1.467],[4.876,1.183,1.349],[5.485,.097,1.398],[5.601,.152,1.433]]:
   var reach=band[2]
   var center=point(0.,band[0],reach-.242)
   d.box(ORIGIN+frame*center,Vector3(2.*reach-(.968 if side%2 else 0.),band[1],.484),brick,YAW+side*PI*.5)
  for j in 12:
   var block=point((j-5.5)*.238,4.064,1.383)
   d.box(ORIGIN+frame*block,Vector3(.126,.143+.042*cos(j*2.7),.092),brick,YAW+side*PI*.5)
  for j in 9:
   var x=-1.173+j*.293
   var h=.091+.141*absf(sin(side+j*2.5))
   d.box(ORIGIN+frame*point(x,5.654+h*.5,1.119),Vector3(.282,h,.42),brick,YAW+side*PI*.5)
  for j in [-1,1]:
   for k in 6:
    var pos=point(j*1.105,4.42+.175*k,1.352)
    d.box(ORIGIN+frame*pos,Vector3(.245-.018*k,.143,.095),stone,YAW+side*PI*.5,Color("bc9b7a"))
 finish("RuinedArcades",brick)

func canopy():
 var under=d.material("996443",.85)
 var copper=d.material("97afa1",.65,.21)
 var seams=[]
 copper.cull_mode=BaseMaterial3D.CULL_DISABLED
 for i in 62:
  slab(Vector3(-3.66+i*.12,6.182,0.),Vector3(.117,.088,7.21),under,Color.WHITE.darkened(.07*(i%4)))
 for j in [-1,1]:
  slab(Vector3(0.,6.065,2.54*j),Vector3(7.434,.162,.126),under)
  slab(Vector3(2.54*j,6.067,0.),Vector3(.124,.16,7.21),under)
 surface()
 for side in 4:
  ax=Vector3.RIGHT.rotated(Vector3.UP,side*PI*.5)
  out=Vector3.BACK.rotated(Vector3.UP,side*PI*.5)
  var width=3.775 if side%2==0 else 3.667
  var depth=3.667 if side%2==0 else 3.775
  var crest=1.172 if side%2==0 else .19
  var tip=.19 if side%2==0 else 1.172
  var rim=point(0.,6.233,depth)
  d.box(ORIGIN+frame*rim,Vector3(width*2.,.13,.089),iron,YAW+side*PI*.5)
  for j in 4:
   var t=j*.25
   var u=t+.25
   var a=point(lerpf(width,crest,t),6.276+1.414*pow(t,1.22),lerpf(depth,tip,t))
   var b=point(lerpf(width,crest,u),6.276+1.414*pow(u,1.22),lerpf(depth,tip,u))
   var left=a-2.*a.dot(ax)*ax
   var upper=b-2.*b.dot(ax)*ax
   quad(a,left,upper,b)
   for k in 15:
    seams.append([a.lerp(left,k/15.),b.lerp(upper,k/15.)])
 quad(Vector3(-1.172,7.69,-.19),Vector3(1.172,7.69,-.19),Vector3(1.172,7.69,.19),Vector3(-1.172,7.69,.19))
 tube(Vector3.UP*7.68,Vector3.UP*7.95,.191,.049)
 tube(Vector3.UP*8.01,Vector3.UP*8.875,.071,.007)
 finish("StandingSeam",copper)
 surface()
 for seam in seams:
  tube(seam[0]+Vector3.UP*.024,seam[1]+Vector3.UP*.024,.026,.026,8)
 finish("FoldedCopper",d.material("455a51",.57,.14))
 surface()
 for j in 12:
  var a=PI*j/12.
  var b=PI*(j+1)/12.
  tube(Vector3.UP*(8.022-.149*cos(a)),Vector3.UP*(8.022-.149*cos(b)),.157*sin(a),.157*sin(b))
 finish("Finial",bronze)

func enclosure():
 surface()
 for side in 4:
  ax=Vector3.RIGHT.rotated(Vector3.UP,side*PI*.5)
  out=Vector3.BACK.rotated(Vector3.UP,side*PI*.5)
  var post=point(2.54,0.,2.54)
  collision(post+Vector3.UP*3.,Vector3(.219,6.,.219))
  for ring in [[.0,.21,.157,.157],[.21,4.36,.091,.073],[4.36,4.47,.085,.134],[4.47,4.57,.137,.086],[4.57,5.782,.086,.091],[5.782,6.033,.11,.235]]:
   tube(post+Vector3.UP*ring[0],post+Vector3.UP*ring[1],ring[2],ring[3],16)
  for arm in [ax,-ax,out,-out]:
   var last=post+Vector3.UP*6.055
   for i in range(1,17):
    var ang=i*TAU/16.
    var p=post+arm*(.31-.237*cos(ang))+Vector3.UP*(5.83+.206*sin(ang))
    tube(last,p,.027,.027,6)
    last=p
  for i in 4:
   var x=i-2.
   var peg=point(x,0.,2.)
   tube(peg,peg+Vector3.UP*.12,.085)
   tube(peg+Vector3.UP*.12,peg+Vector3.UP*.84,.041)
   tube(peg+Vector3.UP*.816,peg+Vector3.UP*.888,.078,.031)
   for j in 10:
    var a=j*.1
    var b=a+.1
    tube(point(x+a,.749-.226*sin(a*PI),2.),point(x+b,.749-.226*sin(b*PI),2.),.012,.012,6)
  collision(point(0.,.401,2.),Vector3(4.09,.8,.078) if side%2==0 else Vector3(.078,.8,4.09))
 finish("CanopySupportsAndChains",iron)

static func landing(town,saved):
 # Fit the DEM below the salvaged paving. Limit the transition to the square.
 for z in range(-189,-167):
  for x in range(317,339):
   var at=3*((z-town.Z)*town.W+x-town.X)
   var pt=(Vector3(x,0.,z)-ORIGIN).rotated(Vector3.UP,-YAW)
   var reach=maxf(absf(pt.x),absf(pt.z))
   if reach>8.94 or saved.has(at):continue
   saved[at]=town.data[at]
   var target=ORIGIN.y-.323
   var apron=lerpf(target,saved[at],smoothstep(6.51,8.94,reach))
   # Retaining edge at the lower path. Let the stones carry the court
   # instead of raising the snow on the downhill side over the whole wall.
   if pt.z< -5.05 and absf(pt.x)<6.71:
    var cut=smoothstep(5.05,6.12,-pt.z)*(1.-smoothstep(8.13,9.12,-pt.z))
    var verge=1.-smoothstep(5.21,6.71,absf(pt.x))
    apron=lerpf(apron,minf(apron,ORIGIN.y-1.11),cut*verge)
   town.data[at]=apron

func plaza():
 var pavers=d.material("b2a89a",.9)
 var burnt=d.material("c0784d",.86)
 var bed=d.material("885c47",.95)
 slab(Vector3(0.,-.23,0.),Vector3(9.73,.386,9.73),bed)
 collision(Vector3(0.,-.211,0.),Vector3(9.73,.422,9.73))
 for i in 16:
  for j in 16:
   var p=Vector3((i-7.5)*.608,-.025,(j-7.5)*.608)
   slab(p,Vector3(.603,.05,.603),pavers,Color.WHITE.darkened(.04+.12*absf(sin(i*12.+j*17.))))
 # Low discontinuous brick course around the platform. Each two metre
 # opening has an intermediate tread, the ground outside is sloped.
 for side in 4:
  ax=Vector3.RIGHT.rotated(Vector3.UP,side*PI*.5)
  out=Vector3.BACK.rotated(Vector3.UP,side*PI*.5)
  var turn=YAW+side*PI*.5
  for s in [-1,1]:
   var run=3.831 if side%2==0 else 3.285
   var x=s*(1.+run*.5)
   var base=point(x,.008,4.59)
   d.box(ORIGIN+frame*base,Vector3(run,.028,.54),bed,turn)
   for i in 2:
    for j in 14:
     var pos=point(x+run*((j+.5)/14.-.5),.03,4.456+.266*i)
     d.box(ORIGIN+frame*pos,Vector3(run/14.-.009,.052,.258),burnt,turn,Color.WHITE.darkened(.29*absf(sin(j*11.+i+side))))
   var toe=point(x,-.139,4.861)
   d.box(ORIGIN+frame*toe,Vector3(run,.271,.024),brick,turn)
  var step=point(0.,-.229,5.057)
  var size=Vector3(2.,.22,.398)
  d.box(ORIGIN+frame*step,size,pavers,turn)
  collision(step,size if side%2==0 else Vector3(size.z,size.y,size.x))

func build(district):
 d=district
 stone=d.material("c2b5a3",.86)
 iron=d.material("322f2d",.53,.61)
 bronze=d.material("b68d4d",.44,.72)
 brick=ShaderMaterial.new()
 brick.shader=preload("res://v660/masonry.gdshader")
 brick.set_shader_parameter("powder",d.a.detail.fields.powder)
 brick.set_shader_parameter("weathered_front",true)
 body=StaticBody3D.new()
 body.name="Lot_E7C8"
 body.position=ORIGIN
 body.rotation.y=YAW
 d.add_child(body)
 # Level the small island only. Outside the chain the old house is walkable.
 plaza()
 for tier in [[.063,.118,3.644],[.159,.076,3.297],[.207,.034,3.352]]:
  var center=Vector3.UP*tier[0]
  var size=Vector3(tier[2],tier[1],tier[2])
  slab(center,size,stone,Color("bfb8ad") if tier[0]<-.1 else Color.WHITE)
  collision(center,size)
 arcades()
 canopy()
 enclosure()
 preload("res://v660/bima_detail.gd").new().build(self)
 print("TW_BIMA E7C8 ",body.get_child_count()," components at ",ORIGIN)

