extends RefCounted

# Coordinates measured in the coach frame. The pavement rises along X and
# falls across Z. Flower boxes are horizontal, independent of this grade.
const FRAME=Transform3D(Basis(Vector3(.89879,0,-.43837),Vector3.UP,Vector3(.43837,0,.89879)),Vector3(27.983,0,-18.802))
const BOX_Z=-1.723
var details:MeshInstance3D
var street:MeshInstance3D
var apron:MeshInstance3D
var plaza
var original:Material
var absent:Material
var surface:SurfaceTool
var rng:=RandomNumberGenerator.new()
var noise:=FastNoiseLite.new()

func setup(world,flags=null):
 if is_instance_valid(details):return
 var env=world.get_node("CityLife").environment
 if not flags:flags=env.snowfield.flags
 absent=env.absent
 street=world.get_node("City/Benches planters and lanterns")
 original=street.get_surface_override_material(5)
 rng.seed=653217
 noise.seed=6517
 noise.frequency=1.
 noise.fractal_octaves=3
 var mesh=ArrayMesh.new()
 var base=StandardMaterial3D.new()
 base.vertex_color_use_as_albedo=true
 base.roughness=.91
 base.metallic_specular=.22
 # Use the same live and pre-existing impressions on both sides of the lip.
 base.next_pass=flags
 begin(base)
 windrow()
 surface.generate_normals()
 surface.commit(mesh)
 var trim=StandardMaterial3D.new()
 trim.vertex_color_use_as_albedo=true
 trim.albedo_texture=wood_fibre()
 # Petals and frost share the plain strip in this atlas. Their UV
 # footprint has no anisotropy axis, so use ordinary trilinear filtering.
 trim.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 trim.roughness=.72
 trim.metallic_specular=.25
 # Petals and leaves are thin, folded sheets, visible from both sides.
 trim.cull_mode=BaseMaterial3D.CULL_DISABLED
 begin(trim)
 for x in [-3.5,3.5]:
  planter(x)
 var seed_before_grit=rng.state
 broken_crust()
 rng.state=seed_before_grit
 surface.commit(mesh)
 surface=null
 details=MeshInstance3D.new()
 details.name="TW_TramSnowbanks"
 details.mesh=mesh
 details.transform=FRAME.orthonormalized()
 details.hide()
 world.get_node("K63").add_child(details)
 plaza=env.square
 # Draw the displaced centre section only in the winter detail profile.
 # It uses the original snow material, including live player impressions.
 var crust=MeshInstance3D.new()
 crust.name="TW_PressedSnow"
 crust.mesh=footpath(flags)
 crust.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 details.add_child(crust)
 apron=MeshInstance3D.new()
 apron.name="TW_GraniteSetts"
 apron.mesh=stones(plaza.wet)
 apron.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 details.add_child(apron)

func begin(material):
 surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 surface.set_material(material)

func enable(active:bool):
 if not is_instance_valid(details):return
 details.visible=active
 apron.visible=active and plaza.paving.get_active_material(1)==plaza.wet
 # Only surface 5, the two sets of summer flower heads, is replaced.
 # The profile controls the leaf surface independently.
 var current=street.get_surface_override_material(5)
 if active:
  if current!=absent:original=current
  street.set_surface_override_material(5,absent)
 elif current==absent:
  street.set_surface_override_material(5,original)

func light(_blue,_dark):
 # Lit by the actual scene. No animated textures or auxiliary lights.
 pass

# The edge of the snow grid terminates on the flagstones 10 cm short
# of the limestone border. UV2.x distinguishes this mesh from base paving.
func footpath(material):
 const NX=451
 const NZ=135
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 var vertices=PackedVector3Array()
 var normals=PackedVector3Array()
 var mark=PackedVector2Array()
 var ids=PackedInt32Array()
 vertices.resize(NX*NZ)
 normals.resize(NX*NZ)
 mark.resize(NX*NZ)
 ids.resize(6*(NX-1)*(NZ-1))
 mark.fill(Vector2(2.,0.))
 normals.fill(Vector3(-.02473,1.,.01742).normalized())
 var i=0
 for j in NZ:
  var z=-10.+6.50*j/(NZ-1)
  for k in NX:
   var x=-15.+22.*k/(NX-1)
   var pt=Vector3(x,0,z)
   var w=FRAME*pt
   pt.y=.082+.014596*w.x-.026497*w.z
   var a=j*NX+k
   vertices[a]=pt
   if k>0 and j>0:
    ids[i]=a-NX-1
    ids[i+1]=a-NX
    ids[i+2]=a-1
    ids[i+3]=a-1
    ids[i+4]=a-NX
    ids[i+5]=a
    i+=6
 arrays[Mesh.ARRAY_VERTEX]=vertices
 arrays[Mesh.ARRAY_NORMAL]=normals
 arrays[Mesh.ARRAY_TEX_UV2]=mark
 arrays[Mesh.ARRAY_INDEX]=ids
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 mesh.surface_set_material(0,material)
 return mesh

# Boundaries in tram space, sampled from the underlying paving mesh.
# Cross sections rotate at either end of the square, along the curved kerb.
const FRONT=[Vector2(-34.592,-3.556),Vector2(-30.789,-3.369),Vector2(-21.841,-3.085),Vector2(-12.452,-3.327),Vector2(-3.581,-3.265),Vector2(5.29,-3.204),Vector2(13.116,-3.281),Vector2(18.548,-4.154),Vector2(22.410,-5.609),Vector2(25.223,-7.574)]
const REAR=[Vector2(-32.784,-1.561),Vector2(-30.463,-.615),Vector2(-27.402,-.049),Vector2(-21.586,.192),Vector2(-13.61,.188),Vector2(-4.962,.326),Vector2(3.014,.322),Vector2(8.976,.263),Vector2(14.263,-.31),Vector2(17.682,-1.239),Vector2(20.799,-2.686),Vector2(23.166,-4.498)]

func along(edge,x):
 for i in range(1,edge.size()):
  if edge[i].x>=x:
   var a=edge[i-1]
   var b=edge[i]
   return a.lerp(b,clampf((x-a.x)/(b.x-a.x),0.,1.))
 return edge[-1]

func bed_point(x,z):
 var skew=1.808*(1.-smoothstep(-34.592,-29.,x))-2.057*smoothstep(12.,25.223,x)
 var a=along(FRONT,x)
 var b=along(REAR,x+skew)
 return a.lerp(b,.032+.936*z/3.2)

# Each course has independently cut granite heads. Their chamfers descend
# into the imported paving, which is retained in the joints. Height and
# pitch are small enough that the existing walk collision remains valid.
func stones(material):
 begin(material)
 var mesh=ArrayMesh.new()
 var index=0
 var z=.0
 while z<3.19:
  var depth=rng.randf_range(.19,.27)
  if z+depth>3.08:depth=3.2-z
  var x=-34.47
  while x<25.086:
   var width=rng.randf_range(.285,.496)
   if x+width>24.91:width=25.09-x
   var grain=rng.randf()
   var lift=.0053+.0041*grain
   var tilt=Vector2(rng.randf_range(-.008,.008),rng.randf_range(-.010,.010))
   var normal=Vector3(-.02473-tilt.x,1.,.01742-tilt.y).normalized()
   var bevel=rng.randf_range(.004,.012)
   var start=Vector2(rng.randf(),rng.randf())
   for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
    var cut=Vector2(rng.randf_range(.002,.005),rng.randf_range(.002,.005))
    for ring in 2:
     var offset=corner*(Vector2(width,depth)*.5-cut-Vector2.ONE*ring*bevel)
     var bed=bed_point(x+width*.5+offset.x,z+depth*.5+offset.y)
     var pt=Vector3(bed.x,0,bed.y)
     var w=FRAME*pt
     pt.y=.091+.014596*w.x-.026497*w.z
     pt.y+=lift+tilt.dot(offset) if ring else -.001
     var lean=Vector3(corner.x,0,corner.y)*.25
     surface.set_normal(normal if ring else (normal+lean).normalized())
     surface.set_uv(start+offset*.22)
     surface.set_uv2(Vector2(.03 if not ring else 1.,grain))
     surface.add_vertex(pt)
   for k in [1,3,5,1,5,7]:surface.add_index(index+k)
   for k in [0,2,4,6]:
    var n=(k+2)%8
    for v in [k,n,n+1,k,n+1,k+1]:surface.add_index(index+v)
   index+=8
   x+=width
  z+=depth
 surface.commit(mesh)
 surface=null
 return mesh

func windrow():
 # One height field, including the two banks against the timber boxes.
 # Its skirt ends below the original paving, away from the walking route.
 const NX=510
 const NZ=73
 const PITCH=.045
 const DEPTH=.0375
 for iz in NZ:
  var z=-3.63+iz*DEPTH
  for ix in NX:
   var x=-15.46+ix*PITCH
   var p:=Vector3(x,0.,z)
   var world:=FRAME*p
   var grade=.082+.014596*world.x-.026497*world.z
   var broad:=noise.get_noise_2d(x*.93,z*.78)
   var grit:=noise.get_noise_2d(x*4.7,z*4.1)
   var width=lerpf(2.42,1.65,smoothstep(3.65,5.67,absf(x)))
   width-=.31*(1.-smoothstep(1.31,2.88,absf(x)))
   var edge=z+width+.23*broad+.093*grit
   var crest=1.-smoothstep(.0,.47+.10*broad,absf(edge+.15))
   var dist:=Vector2(maxf(0.,absf(absf(x)-3.5)-.893),maxf(0.,absf(z-BOX_Z)-.423)).length()
   var heap=1.-smoothstep(.0,.50+.13*broad,dist)
   # The rails beneath the running gear are kept clear. Snow accumulates
   # only near the two projecting corners where the planter cuts the wind.
   var front=(1.-smoothstep(.0,.4,absf(z+1.23)))*(1.-smoothstep(3.9,4.7,absf(x)))*smoothstep(2.4,3.2,absf(x))
   var shape=maxf(.79*crest,maxf(heap,front*.62))
   var envelope=smoothstep(.0,.65,minf(x+15.46,7.40-x))*smoothstep(-3.63,-3.15,z)*(1.-smoothstep(-1.24,-.93,z))
   var height=(.121+.048*broad+.040*grit)*shape*envelope-.042
   p.y=grade+height
   var shadow=(1.-.70*heap)*(1.-.74*front)
   var tone=(.61+.08*broad+.12*grit)*shadow
   surface.set_color(Color(.92*tone,.97*tone,tone))
   surface.add_vertex(p)
   if ix>0 and iz>0:
    var k:=iz*NX+ix
    for i in [k-NX-1,k-NX,k-1,k-1,k-NX,k]:surface.add_index(i)

 # The 75 mm pavement step drops towards the roadway on opposite
 # sides. Follow its surveyed bend, without changing player collision.
 var offset=kerb_bank(NX*NZ,1.)
 kerb_bank(offset,-1.)

func kerb_bank(offset:int,side:float):
 const N=584
 const PROFILE=[[-.264,.038],[-.119,.075],[-.038,.095],[.038,.104],[.101,.078],[.198,.029],[.372,-.041]]
 var stride=PROFILE.size()
 for i in N:
  var x=-26.+45.*i/(N-1)
  var edge=(2.604 if side>0 else 8.198)+.00365*x-.069*maxf(.0,x-14.)
  var drift=noise.get_noise_2d(x*.53,12.*side)
  var gaps=noise.get_noise_2d(x*.23,4.*side)
  var ends=smoothstep(-26.,-24.,x)*(1.-smoothstep(17.,19.,x))
  var crust=ends*smoothstep(-.40,.15,gaps+.25*drift)
  for j in stride:
   var section=PROFILE[j if side>0 else stride-1-j]
   var z=edge+side*section[0]*(1.+.42*drift+.21*gaps)
   var grit=noise.get_noise_2d(x*5.4,z*6.7)
   var lump=(.017*drift+.034*grit+.035*gaps)*crust
   var pt=Vector3(x,0.,z)
   var w=FRAME*pt
   pt.y=.014596*w.x-.026497*w.z+section[1]+lump-.163*(1.-crust)
   surface.set_color(Color(.57,.63,.77)*(.93+.19*grit+.08*drift))
   surface.add_vertex(pt)
   if i>0 and j>0:
    var k=offset+i*stride+j
    for v in [k-stride-1,k-1,k-stride,k-stride,k-1,k]:surface.add_index(v)
 return offset+N*stride

# Snow pushed against each bench foot and the edges of the cleared
# strip. The cap and apron are separate contours, to vary the lean and
# expose patches of the slushy stone between the settled clumps.
func clump(at:Vector2,radius:Vector2,rise:float,tone:float):
 var n=8
 var centre=Vector3(at.x,0.,at.y)
 var world=FRAME*centre
 centre.y=.092+.014596*world.x-.026497*world.z
 var top=centre+Vector3(radius.x*.12,rise,radius.y*.08)
 var inner=PackedVector3Array()
 var outer=PackedVector3Array()
 for i in n:
  var a=TAU*(i+rng.randf_range(-.19,.19))/n
  var offset=Vector3(cos(a)*radius.x,0.,sin(a)*radius.y)
  var edge=centre+offset*rng.randf_range(.79,1.21)-Vector3.UP*.013
  var ridge=centre+offset*rng.randf_range(.31,.77)
  ridge.y+=rise*rng.randf_range(.44,.89)
  inner.append(ridge)
  outer.append(edge)
 var colour=Color(.73,.80,.935)*tone
 surface.set_uv(Vector2(.5,.91))
 for i in n:
  var j=(i+1)%n
  for k in [0,1,2,2,1,3,2,3,4]:
   var pt=top
   var value=1.
   if k<4:
    var idx=i if k%2==0 else j
    pt=outer[idx] if k<2 else inner[idx]
    value=.63 if k<2 else .90
   var radial=Vector3(pt.x-centre.x,0.,pt.z-centre.z)
   var lean=.0 if k==4 else (.46 if k>=2 else .91)
   surface.set_normal((Vector3.UP+radial.normalized()*lean).normalized())
   surface.set_color(colour*value)
   surface.add_vertex(pt)

func broken_crust():
 # Measured foot centres on the four imported benches.
 for mid in [Vector2(9.328,.077),Vector2(10.660,-2.017),Vector2(18.745,-1.878),Vector2(-25.031,-1.347)]:
  for x in [-.62,.62]:
   for z in [-.202,.176]:
    var base=mid+Vector2(x,z).rotated(-.008)
    clump(base,Vector2(.18,.15),rng.randf_range(.045,.085),.49)
    for i in 4:
     var at=base+Vector2(rng.randf_range(-.24,.24),rng.randf_range(-.16,.16))
     var scale=rng.randf_range(.44,1.1)
     clump(at,Vector2(.118,.087)*scale,.057*scale,rng.randf_range(.55,.78))
 # Ragged arc of loose crust at the edge of the sweep, in short clusters
 # with a few satellites farther out into the thaw. Avoid the rail bed.
 for i in 68:
  var x=rng.randf_range(-14.6,6.9)
  var width=lerpf(2.42,1.65,smoothstep(3.65,5.67,absf(x)))
  width-=.31*(1.-smoothstep(1.31,2.88,absf(x)))
  var z=-width+rng.randf_range(-.135,.24)
  for j in rng.randi_range(2,6):
   var at=Vector2(x+rng.randf_range(-.21,.21),z+rng.randf_range(-.12,.12))
   var scale=rng.randf_range(.35,1.16)
   clump(at,Vector2(.093,.067)*scale,.040*scale,rng.randf_range(.47,.80))

# Shared grain map with a solid white strip for non-wood geometry.
func wood_fibre():
 var image=Image.create(256,96,false,Image.FORMAT_RGB8)
 image.fill(Color.WHITE)
 for y in 72:
  for x in 256:
   var u=x/256.
   var v=y/72.
   var offset=sin(u*6.283+v*7.)*1.05+noise.get_noise_2d(u*3.,v*9.)
   var veins=sin(v*93.+offset*1.6)+.45*sin(v*166.+offset)
   var shade=clampf(.905+.048*veins+.076*noise.get_noise_2d(u*5.,v*37.),.69,1.)
   image.set_pixel(x,y,Color(shade,shade,shade))
 image.generate_mipmaps()
 return ImageTexture.create_from_image(image)

func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,colour:Color,normal:Vector3):
 surface.set_normal(normal.normalized())
 surface.set_color(colour.clamp())
 for p in [a,b,c,a,c,d]:
  surface.set_uv(Vector2(.5+p.x*.027,.908+p.z*.016))
  surface.add_vertex(p)

func grain_strip(a:Vector3,b:Vector3,normal:Vector3,col:Color,uv:Vector2):
 var step=Vector3.UP*.025
 surface.set_color(col.clamp())
 surface.set_normal(normal)
 for k in [0,1,2,0,2,3]:
  var up=k>=2
  var far_end=k==1 or k==2
  surface.set_uv(uv+Vector2(.64 if far_end else 0.,.052 if up else 0.))
  surface.add_vertex((b if far_end else a)+(step if up else Vector3.ZERO))

func planter(x):
 var centre:=Vector3(x,0.,BOX_Z)
 for normal in [Vector3.FORWARD,Vector3.BACK,Vector3.LEFT,Vector3.RIGHT]:
  var tangent:Vector3=normal.cross(Vector3.UP)
  var long_side=normal.z!=0.
  var span=.871 if long_side else .368
  var rail=centre+normal*(.440 if long_side else .902)
  # A recessed footing bridges the 8 cm gap between the level box and
  # the descending pavement at the west end of the coach.
  if x<0.:
   var foot=rail-normal*.057+Vector3.UP*.891
   var length=tangent*(span-.028)
   quad(foot-length,foot+length,foot+length+Vector3.UP*.191,foot-length+Vector3.UP*.191,Color(.056,.026,.014),normal)
  for level in 4:
   var base=rail+Vector3.UP*(1.076+level*.14)
   var wood=Color(.302,.143,.078)*rng.randf_range(.91,1.17)
   var uv=Vector2(rng.randf_range(.02,.34),rng.randf_range(.02,.45))
   # Joined strips give each board a bevel and a darker lower edge.
   for j in 4:
    var origin=base+Vector3.UP*(j*.025)
    var a=origin-tangent*span
    var b=origin+tangent*span
    var col=wood*rng.randf_range(.93,1.08)*(.82+.07*j)
    grain_strip(a,b,normal,col,uv+Vector2(0.,j*.052))
   var low=base-normal*.043+Vector3.DOWN*.004
   quad(low-tangent*span,low+tangent*span,base+tangent*span,base-tangent*span,wood*.38,Vector3.DOWN)
   for direction in [-1.,1.]:
    var end=base+tangent*span*direction
    var back=end-normal*.044
    var a=end if direction>0 else back
    var b=back if direction>0 else end
    quad(a,b,b+Vector3.UP*.10,a+Vector3.UP*.10,wood*.84,tangent*direction)
   var top=base+Vector3.UP*.1
   var bevel=Vector3.UP*.008-normal*.022
   quad(top-tangent*span,top+tangent*span,top+tangent*span+bevel,top-tangent*span+bevel,wood*1.16,normal+Vector3.UP)
  for side in [-1.,1.]:
   var foot=rail+tangent*side*(span-.04)+normal*(.016 if long_side else .005)+Vector3.UP*1.059
   var strip=tangent*(.028 if long_side else .018)
   quad(foot-strip,foot+strip,foot+strip+Vector3.UP*.54,foot-strip+Vector3.UP*.54,Color(.032,.036,.038),normal)
   for y in [.07,.21,.35,.49]:
    var pin=foot+Vector3.UP*y+normal*.005
    var r=tangent*.009
    var h=Vector3.UP*.009
    quad(pin-r-h,pin+r-h,pin+r+h,pin-r+h,Color(.36,.245,.149),normal+.3*Vector3.UP)
 soil_cover(centre)
 for i in 10:
  for j in 4:
   var dx=(i-4.5)*.167+rng.randf_range(-.055,.055)
   var dz=(j-1.5)*.173+rng.randf_range(-.063,.063)
   var h=1.685+.093*(1.-absf(dz)*2.8)+rng.randf_range(-.056,.059)
   sprig(centre+Vector3(dx,h,dz),rng.randf_range(.64,1.32))

# A connected cap replaces isolated polygons around individual stems.
# The buried skirt follows the inside lip of each measured planter.
func soil_cover(centre:Vector3):
 const NX=37
 const NZ=17
 var points=PackedVector3Array()
 var tints=PackedColorArray()
 for j in NZ:
  for i in NX:
   var x=.87*(2.*i/(NX-1)-1.)
   var z=.397*(2.*j/(NZ-1)-1.)
   var wave=noise.get_noise_2d((centre.x+x)*3.3,z*3.1)
   var grit=noise.get_noise_2d((centre.x+x)*16.,z*14.)
   var margin=minf(.87-absf(x),.397-absf(z))
   var y=1.667+.030*wave+.015*grit-.078*(1.-smoothstep(.0,.051,margin))
   var shade=clampf(.78+.14*grit+.18*wave+.14*smoothstep(.15,.38,absf(z)),.52,1.)
   points.append(centre+Vector3(x,y,z))
   tints.append(Color(.73,.82,.96)*shade)
   if i==0 or j==0:continue
   var k=j*NX+i
   for idx in [k-NX-1,k-NX,k-1,k-1,k-NX,k]:
    var point=points[idx]
    surface.set_color(tints[idx])
    surface.set_uv(Vector2(.5+point.x*.027,.908+point.z*.016))
    var sx=noise.get_noise_2d(point.x*5.,point.z*6.)
    var sz=noise.get_noise_2d(point.x*6.,point.z*7.+5.)
    surface.set_normal(Vector3(.33*sx,1.,.33*sz).normalized())
    surface.add_vertex(point)

# Snow is caught on upturned rosettes in patches. Vary the overhang and
# the broken edges independently, with a darker sheltered underside.
func frost_cap(p:Vector3,r:float,h:float,phase:float):
 var tint=Color(.84,.9,.99)*rng.randf_range(.8,1.05)
 var last=Vector3.ZERO
 var first=Vector3.ZERO
 var crown=p+Vector3.UP*h
 for j in 9:
  var a=phase+TAU*j/8.
  var edge=Vector3(cos(a),0.,sin(a))*r*rng.randf_range(.78,1.20)
  edge.y=rng.randf_range(-.29,.21)*h
  if j==0:first=edge
  elif j==8:edge=first
  if j>0:
   var direction=Vector3(edge.x+last.x,0.,edge.z+last.z).normalized()
   var shoulder=p+(edge+last)*.30+Vector3.UP*h*.82
   var a1=p+last
   var b1=p+edge
   var lower=Vector3.DOWN*h*.64
   surface.set_uv(Vector2(.5,.91))
   surface.set_color(tint.clamp())
   for point in [a1,b1,shoulder,shoulder,b1,crown,a1,shoulder,crown]:
    var lean=.0 if point==crown else (.23 if point==shoulder else .58)
    surface.set_normal((Vector3.UP+direction*lean).normalized())
    surface.add_vertex(point)
   quad(a1,b1,b1+lower,a1+lower,tint*.74,direction+Vector3.UP*.12)
  last=edge

func sprig(p:Vector3,size:float):
 var phase=rng.randf_range(0.,TAU)
 var green=Color(.088,.169,.104)*rng.randf_range(.55,1.15)
 # Low evergreen needles and curled winter rosettes.
 for i in 8:
  var theta=phase+i*2.39996
  var axis=Vector3(cos(theta),0.,sin(theta))
  var side=axis.cross(Vector3.UP)
  var foot=Vector3(p.x,1.627,p.z)
  var tip=foot+axis*(size*rng.randf_range(.079,.148))+Vector3.UP*(p.y-foot.y+rng.randf_range(-.033,.022))
  var mid=foot.lerp(tip,.60)
  var width=side*.032*size
  var tint=green*rng.randf_range(.63,1.16)
  quad(foot,mid-width,tip,mid+width,tint,Vector3.UP-axis*.67)
  if i%3==0:
   var cap=Vector3.UP*.007
   quad(mid-width*.74+cap,tip.lerp(mid,.22)-width*.36+cap,tip+cap,mid+width*.77+cap,Color(.64,.74,.92),Vector3.UP-axis*.67)
 var red=Color(.63,.064,.073).lerp(Color(.96,.225,.173),rng.randf())
 var centre=p+Vector3.UP*.045
 var stem=Vector3(p.x,1.615,p.z)
 for axis in [Vector3.LEFT,Vector3.FORWARD]:
  var edge=axis*.008
  quad(stem-edge,stem+edge,centre+edge,centre-edge,green,Vector3.UP.cross(axis))
 for ring in 2:
  var radius=.071*size*(1.-.36*ring)
  for i in 7:
   var theta=phase+TAU*i/7.+.44*ring
   var axis=Vector3(cos(theta),0.,sin(theta))
   var side=axis.cross(Vector3.UP)
   var mid=centre+axis*(radius*.58)+Vector3.UP*(.009*ring)
   var end=centre+axis*radius+Vector3.UP*rng.randf_range(.008,.025)
   var edge=side*radius*.32
   var col=red*rng.randf_range(.70,1.24)
   if i%4==0 and ring==0:col=Color(.84,.9,.98)
   quad(centre-Vector3.UP*.025,mid-edge,end,mid+edge,col,Vector3.UP-axis*.46)
 # Thin caps bridge only some blossoms, leaving dark curled foliage
 # between them. The second offset lobe catches light at the rim.
 var cap_seed=rng.state
 if rng.randf()<.59:
  var radial=Vector3(cos(phase),0.,sin(phase))
  var cap=centre+radial*.018+Vector3.UP*.024
  frost_cap(cap,.052*size,.021*size,phase)
  if rng.randf()<.41:
   frost_cap(cap+radial*.043-Vector3.UP*.008,.032*size,.014*size,phase+.36)
 rng.state=cap_seed
