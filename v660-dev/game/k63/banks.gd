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
 trim=plants_material()
 begin(trim)
 for x in [-1.70,3.5]:
  surface.set_uv2(Vector2.ZERO)
  planter(x)
 surface.index()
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

# UV2 separates the timber and the winter planting within the same
# draw call. Only the thin blades and petals receive transmitted light.
var trim:ShaderMaterial
const PLANTING="""
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D strips : source_color, filter_linear_mipmap,repeat_enable;
uniform float skylight=.17;
void fragment(){
    // Separate atlas UVs on the boards from the local coordinates on
    // foliage. Derivatives stay defined even along an uncovered edge.
    vec2 grad=max(fwidth(UV),vec2(.0001));
    ALBEDO=texture(strips,UV).rgb*COLOR.rgb;
    ROUGHNESS=.72;
    SPECULAR=.25;
    if(UV2.x>.1 && UV2.x<.8){
        bool leaf=UV2.x<.4;
        bool dusted=leaf?UV2.x>.29:UV2.x>.59;
        // The middle rib and folds of each petal carry the dusting.
        // Sample on the blade itself, avoiding separate, intersecting
        // polygons that used to flash white along the folded edges.
        float seed=(UV.y-UV2.y)*.217;
        float u=UV2.y;
        float v=UV.x;
        float bend=.16*sin(seed*15.+u*4.3);
        float rib=1.-smoothstep(.0,.072+grad.x,abs(v));
        float vein=.046*cos(23.*u+4.9*abs(v))*(1.-smoothstep(.04,.25,grad.y));
        ALBEDO=COLOR.rgb*(leaf?1.+.129*rib+vein:1.-.065*rib);
        float coverage=.0;
        if(dusted){
            vec2 q=vec2((v-bend-.25*sin(seed*22.))/.78,
                (u-(leaf?.677:.81)-.07*cos(13.*seed))/(leaf?.18:.148));
            float notch=.127*sin(8.7*q.x+seed*9.)*sin(5.*q.y+seed*4.);
            float width=clamp(.65*grad.x+2.6*grad.y,.09,.63);
            coverage=(1.-smoothstep(.86-width,1.+width,length(q)+notch))*
                (.65+.29*smoothstep(.22,.69,u));
            vec3 frost=mix(vec3(.32,.425,.59),vec3(.69,.748,.815),.24+.64*coverage);
            ALBEDO=mix(ALBEDO,frost,coverage);
        }
        vec3 up=mat3(VIEW_MATRIX)*vec3(0.,1.,0.);
        float slope=abs(dot(NORMAL,up));
        // Diffuse sky reflected by the white bed fills the shaded
        // undersides. Retain the distinct cooler tint under each leaf.
        float bounce=skylight*mix(.58,1.,UV2.y)*(1.13-.32*slope);
        vec3 transmitted=leaf?vec3(.85,1.05,1.16):vec3(1.,.86,.79);
        EMISSION=ALBEDO*transmitted*bounce*(1.-.87*coverage);
        ROUGHNESS=mix(leaf?.62:.79,.93,coverage);
        SPECULAR=leaf?.28:.19;
    }else if(UV2.x<.1 && UV.y<.77){
        // Saturated timber catches a broad cool return from the snow bed.
        float water=clamp(.36+.92*ALBEDO.r,.16,.68);
        EMISSION=ALBEDO*vec3(.69,.78,.97)*skylight*water;
        ROUGHNESS=.72-.27*water;
    }else if(UV2.x>.8){
        ROUGHNESS=.89;
        SPECULAR=.21;
    }
}
"""

func plants_material():
 var shader=Shader.new()
 shader.code=PLANTING
 var material=ShaderMaterial.new()
 material.shader=shader
 material.set_shader_parameter("strips",wood_fibre())
 return material

func light(blue,dark):
 if trim:trim.set_shader_parameter("skylight",.088+.133*blue+.034*dark)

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
   # Broad troughs and crosswind ribs are geometry. Anchor both
   # to square coordinates and land on the exact imported perimeter.
   var fade=smoothstep(.0,.48,minf(minf(x+15.,7.-x),minf(z+10.,-3.5-z)))
   var swell=noise.get_noise_2d(.85*x,.97*z)
   var fold=noise.get_noise_2d(1.81*x+.71*z,4.14*z-.72*x+.61*swell)
   var rib=noise.get_noise_2d(3.13*x-1.11*z,6.45*z+1.12*fold)
   var drift=clampf(.026*swell+.020*fold+.012*rib,-.012,.027)
   pt.y=.082+.014596*w.x-.026497*w.z+fade*drift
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
   var lift=.0051+.0046*grain
   var tilt=Vector2(rng.randf_range(-.008,.008),rng.randf_range(-.010,.010))
   var normal=Vector3(-.02473-tilt.x,1.,.01742-tilt.y).normalized()
   var bevel=rng.randf_range(.003,.008)
   var start=Vector2(rng.randf(),rng.randf())
   var centre=Vector2(x+width*.5,z+depth*.5)
   var size=Vector2(width,depth)*.5
   var top=bed_point(centre.x,centre.y)
   var wear=noise.get_noise_2d(top.x*1.77,top.y*2.7)
   var crown=clampf(.0021+.0018*wear+.0011*(grain-.5),.0005,.0039)
   stone_vertex(top,lift+crown,normal,start,1.,grain)
   # Cut each corner twice and move one point along each long edge.
   # The two concentric contours give a worn bevel, then a shallow
   # crown. Distinct heights feed water retention in the material.
   for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
    var cut=Vector2(rng.randf_range(.0015,.0044),rng.randf_range(.0015,.0044))
    var along_x=corner.x==corner.y
    var u=Vector2(-corner.x,0.) if along_x else Vector2(0.,-corner.y)
    var v=Vector2(0.,-corner.y) if along_x else Vector2(-corner.x,0.)
    var corner_pt=corner*(size-cut)
    var erosion=noise.get_noise_2d((centre.x+corner_pt.x)*7.4,(centre.y+corner_pt.y)*6.8)
    var nick=.004+.012*smoothstep(-.51,.59,erosion)+.015*smoothstep(.38,.67,erosion)
    var gap=.0015+.0072*smoothstep(-.15,.59,wear+.74*erosion)
    var points=[corner_pt+v*nick,corner_pt+u*nick*(1.+.39*wear),
        corner_pt+u*(size.dot(u.abs())*(1.+.36*erosion))+v*gap]
    for j in 3:
     var inward=(u+v).normalized() if j<2 else v
     var lean=Vector3(-inward.x,0.,-inward.y)
     var offset:Vector2=points[j]
     var q=centre+offset
     # Adjacent courses share a broad deviation from the string line.
     var bed=bed_point(q.x,q.y+.013*noise.get_noise_2d(q.x*.68,q.y*.76))
     var drop=bevel*(1.+.41*erosion)
     var slope=normal+lean*(.34+.16*erosion)
     stone_vertex(bed,-.001,slope.normalized(),start+offset*.22,.03,grain)
     # Pull the ring towards this particular stone centre so even
     # the sheared end courses keep a consistent triangle winding.
     var inset=(top-bed).normalized()*drop*1.25
     var level=lift+tilt.dot(offset)-.0018*maxf(.0,erosion)
     stone_vertex(bed+inset,level,(normal+lean*.024).normalized(),start+(offset+inset)*.22,.96,grain)
   for i in 12:
    var k=index+1+i*2
    var n=index+1+((i+1)%12)*2
    for v in [index,k+1,n+1,k,n,n+1,k,n+1,k+1]:surface.add_index(v)
   index+=25
   x+=width
  z+=depth
 surface.commit(mesh)
 surface=null
 return mesh

func stone_vertex(bed:Vector2,lift:float,normal:Vector3,uv:Vector2,face:float,grain:float):
 var p=Vector3(bed.x,0.,bed.y)
 var world=FRAME*p
 p.y=.091+.014596*world.x-.026497*world.z+lift
 surface.set_normal(normal)
 surface.set_uv(uv)
 surface.set_uv2(Vector2(face,grain))
 surface.add_vertex(p)

# The opaque underside meets the granite in dark, saturated slush.
# UV2 marks this as a real volume. The snow pass then follows its skin
# within a millimetre rather than extruding a second detached shell.
func bank_vertex(x:float,z:float,height:float,tone:float,exposure:float=1.):
 var p=Vector3(x,0.,z)
 var world=FRAME*p
 p.y=.082+.014596*world.x-.026497*world.z+height
 var dry=lerpf(.97,smoothstep(.011,.055,height),exposure)
 var value=tone*(.56+.44*dry)
 surface.set_uv2(Vector2(-1.,dry))
 surface.set_color(Color(.92*value,.97*value,value))
 surface.add_vertex(p)

# Variable spacing across X keeps a fine, continuous margin below the
# steps without tessellating the whole street at the same density.
const BX=682
const BZ=105
const FEET=[Vector2(9.328,.077),Vector2(10.660,-2.017),Vector2(18.745,-1.878),Vector2(-25.031,-1.347)]

func bank_x(i:int):
 if i<=256:return lerpf(-15.46,-5.22,i/256.)
 if i<=456:return lerpf(-5.22,-1.58,(i-256)/200.)
 return lerpf(-1.58,7.40,(i-456)/225.)

func windrow():
 for iz in BZ:
  var z=lerpf(-3.74,-.93,float(iz)/(BZ-1))
  for ix in BX:
   var x=bank_x(ix)
   var broad:=noise.get_noise_2d(x*.93,z*.78)
   var grit:=noise.get_noise_2d(x*4.7,z*4.1)
   var flake:=noise.get_noise_2d(x*11.,z*10.)
   var width=lerpf(2.42,1.65,smoothstep(3.65,5.67,absf(x)))
   width-=.31*(1.-smoothstep(1.31,2.88,absf(x)))
   # Keep the cleared approach in the height field, including both
   # shoulders of the sweep, instead of subtracting a square hole.
   var swept=1.-smoothstep(.50,1.06,absf(x+3.302+.056*grit))
   var edge=z+width+.61*swept+.184*broad+.089*grit+.035*flake
   var box_x=minf(absf(x+1.70),absf(x-3.5))
   var dist:=Vector2(maxf(0.,box_x-.893),maxf(0.,absf(z-BOX_Z)-.423)).length()
   var heap=1.-smoothstep(.0,.50+.13*broad,dist)
   var front=(1.-smoothstep(.0,.4,absf(z+1.23)))*(1.-smoothstep(.53,1.08,box_x))
   # The blade leaves overlapping folds and a broken second lip.
   # Let worn sections taper away; keep the approach itself swept.
   var run=noise.get_noise_2d(x*.68,z*.92+2.17)
   var flow=noise.get_noise_2d(x*2.44+z*.87,z*5.19+run*.76)
   var catchment=smoothstep(-.34,.57,run+.53*flow)
   var wind=1.-smoothstep(.0,.39+.09*broad+.12*catchment,absf(edge+.124+.072*flow))
   var envelope=smoothstep(.0,.65,minf(x+15.46,7.40-x))*smoothstep(-3.74,-3.39,z)*(1.-smoothstep(-1.24,-.93,z))
   var shape=maxf((.79-.19*swept)*wind,maxf(heap,front*.62))
   var roll=(.105+.071*catchment+.039*broad+.045*grit+.019*flake)*shape-.040
   var ridge=1.-smoothstep(.018,.165,absf(edge-.043+.065*flow-.064*grit))
   var crest=(.031+.065*catchment+.022*flake)*ridge-.018
   roll=maxf(roll,crest*(1.-swept))
   # A scalloped toe of damp snow shares its vertices with the bank.
   # It descends through the stone heads and below the recessed mortar.
   var rim=1.-smoothstep(-.097,.204+.134*catchment,edge+.072*grit+.039*flake+.075*flow)
   var toe=(.073+.024*broad+.021*grit+.011*flake)*rim-.017
   # The back falls gently into the continuous snow on the footpath.
   # Only the face against exposed granite is dark from meltwater.
   var exposure=smoothstep(-.185,.08,edge)
   var back=1.-smoothstep(.125,.60,-z-width-.61*swept-.13*broad-.042*grit)
   toe=lerpf(-.021+back*(.070+.018*broad+.011*grit),toe,exposure)
   var clear=1.-swept*smoothstep(-2.87,-2.62,z)
   var height=lerpf(-.04,maxf(roll,toe),envelope*clear)
   var shadow=(1.-.70*heap)*(1.-.74*front)
   bank_vertex(x,z,height,(.61+.08*broad+.12*grit)*shadow,exposure)
   if ix>0 and iz>0:
    var k:=iz*BX+ix
    for i in [k-BX-1,k-BX,k-1,k-1,k-BX,k]:surface.add_index(i)

 var offset=BX*BZ
 for mid in FEET:offset=bench_bank(offset,mid)
 surface.set_uv2(Vector2.ZERO)
 # The 75 mm pavement step drops towards the roadway on opposite
 # sides. Follow its surveyed bend, without changing player collision.
 offset=kerb_bank(offset,1.)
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

# The back rail is a windbreak. A low drift runs along it, thickening
# against one iron bracket. The opposite side is scuffed by shoes. The
# envelope sinks below mortar before the boundary of the grid.
func bench_bank(offset:int,mid:Vector2):
 const NX=66
 const NZ=37
 for iz in NZ:
  for ix in NX:
   var p=Vector2(2.16*(float(ix)/(NX-1)-.5),1.2*(float(iz)/(NZ-1)-.5))
   var pos=mid+p.rotated(-.008)
   var grit=noise.get_noise_2d(pos.x*7.7,pos.y*6.4)
   var crust=noise.get_noise_2d(pos.x*13.4,pos.y*15.)
   var drift=noise.get_noise_2d(pos.x*1.73,pos.y*2.56)
   var post=(p+Vector2(0.,.013)).abs()-Vector2(.62,.189)
   var depth=p.y+.204+.105*drift+.063*grit+.018*crust
   var span=absf(p.x-.073*drift)+.072*grit
   var back=1.-smoothstep(.026,.301+.101*drift,absf(depth))
   var tail=1.-smoothstep(.66,1.005,span)
   var lee=1.-smoothstep(.01,.295,absf(p.x-.607-.28*p.y+.071*grit))
   var snag=lee*(1.-smoothstep(-.025,.39,p.y+.061*grit))
   var scuff=smoothstep(-.10,.185,p.y+.069*crust)*(1.-lee)
   var peak=(.068+.038*drift+.022*grit+.017*crust)*back*tail
   var ridge=(.076+.037*grit+.016*crust)*snag
   var deposit=maxf(peak,ridge)+.36*minf(peak,ridge)-.018*scuff
   var edge=(1.-smoothstep(.92,1.066,absf(p.x)))*(1.-smoothstep(.49,.593,absf(p.y)))
   var h=deposit*edge-.019
   var shade=(.56+.44*smoothstep(.036,.16,post.length()))*(.85+.15*tail)
   bank_vertex(pos.x,pos.y,h,(.62+.14*grit)*shade)
   if ix>0 and iz>0:
    var k=offset+iz*NX+ix
    for i in [k-NX-1,k-NX,k-1,k-1,k-NX,k]:surface.add_index(i)
 return offset+NX*NZ

# Shared grain map with a solid white strip for non-wood geometry.
func wood_fibre():
 var image=Image.create(512,192,false,Image.FORMAT_RGB8)
 image.fill(Color.WHITE)
 # Recessed knots deflect the fibres over the board. The last quarter
 # of the atlas stays neutral for the leaf, flower and snow geometry.
 for y in 144:
  for x in 512:
   var u=x/512.
   var v=y/144.
   var offset=sin(u*6.283+v*7.)*1.05+noise.get_noise_2d(u*3.,v*9.)
   var grain=noise.get_noise_2d(u*9.,v*54.)
   var dx=fposmod(u+.21+floor(v*2.)*.33,1.)-.5
   var dy=fposmod(v+.036,.5)-.25
   var radius=Vector2(dx*1.52,dy*4.53).length()
   var swell=exp(-radius*7.)
   var veins=sin(v*97.+offset*1.43+dy*swell*103.)+.45*sin(v*166.+offset)
   var shade=clampf(.817+.083*veins+.173*grain-.34*swell,.39,1.)
   image.set_pixel(x,y,Color(shade,shade*(1.-.084*swell),shade*(1.-.15*swell)))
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
   var wood=Color(.422,.272,.191)*rng.randf_range(.91,1.17)
   var uv=Vector2(rng.randf_range(.02,.34),rng.randf_range(.02,.49))
   # Joined strips give each board a bevel and a darker lower edge.
   for j in 4:
    var origin=base+Vector3.UP*(j*.025)
    var a=origin-tangent*span
    var b=origin+tangent*span
    var col=wood*rng.randf_range(.96,1.04)*(.91+.036*j)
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
 var roots=PackedVector3Array()
 for i in 10:
  for j in 4:
   var dx=(i-4.5)*.167+rng.randf_range(-.055,.055)
   var dz=(j-1.5)*.173+rng.randf_range(-.063,.063)
   var h=1.685+.093*(1.-absf(dz)*2.8)+rng.randf_range(-.056,.059)
   roots.append(centre+Vector3(dx,h,dz))
   sprig(roots[-1],rng.randf_range(.64,1.32))
 soil_cover(centre,roots)

# The imported soil ends at 1.632 m. Keep a continuous snow cushion
# over its four corners, rolling down only above the outer timber.
const SOIL_X=57
const SOIL_Z=29

func soil_cover(centre:Vector3,roots:PackedVector3Array):
 var points=PackedVector3Array()
 var tints=PackedColorArray()
 for j in SOIL_Z:
  for i in SOIL_X:
   var x=.895*(2.*i/(SOIL_X-1)-1.)
   var z=.435*(2.*j/(SOIL_Z-1)-1.)
   var wave=noise.get_noise_2d((centre.x+x)*3.3,z*3.1)
   var grit=noise.get_noise_2d((centre.x+x)*16.,z*14.)
   var margin=minf(.895-absf(x),.435-absf(z))
   var sheet=smoothstep(.04,.137,margin)
   var nearest=.05
   for root in roots:
    var dx=centre.x+x-root.x
    var dz=centre.z+z-root.z
    nearest=minf(nearest,dx*dx+dz*dz)
   var shadow=sheet*(1.-smoothstep(.0,.015,nearest))
   var h=1.601+.044*smoothstep(.0,.035,margin)
   h+=sheet*(.031+.025*wave+.013*grit-.012*shadow)+.006*grit
   var shade=clampf(.96+.12*grit+.13*wave-.32*shadow,.54,1.)
   points.append(centre+Vector3(x,h,z))
   tints.append(Color(.78,.854,.966)*shade)
 surface.set_uv2(Vector2(1.,0.))
 for j in range(1,SOIL_Z):
  for i in range(1,SOIL_X):
   var k=j*SOIL_X+i
   for idx in [k-SOIL_X-1,k-SOIL_X,k-1,k-1,k-SOIL_X,k]:
    var x=idx%SOIL_X
    var a=points[idx+1 if x<SOIL_X-1 else idx]-points[idx-1 if x>0 else idx]
    var b=points[idx+SOIL_X if idx+SOIL_X<points.size() else idx]-points[idx-SOIL_X if idx>=SOIL_X else idx]
    surface.set_normal(b.cross(a).normalized())
    surface.set_color(tints[idx])
    surface.set_uv(Vector2(.5,.91))
    surface.add_vertex(points[idx])

# Shared cross-sections, smooth normals and a raised centre rib. A broad
# curved end closes each blade without a fan of pointed triangles.
func blade(base:Vector3,axis:Vector3,span:float,lift:float,width:float,twist:float,tint:Color,petal:bool,dusted:bool,tilt:=Vector3.ZERO):
 var side=axis.cross(Vector3.UP)
 var steps=4 if petal else 7
 var rows=PackedVector3Array()
 var normals=PackedVector3Array()
 var colours=PackedColorArray()
 for j in range(steps+1):
  var u=float(j)/steps
  if petal and j==steps-1:u=.86
  var s=sin(u*PI*.5)
  var bulge=sin(PI*u)
  var dx=u if not petal else u*(.48+.52*u)
  # Thin outside petals fold backwards. Each tilted cup opens around
  # its own axis, with the smaller inner spirals still upright.
  var bend=span*smoothstep(.72,1.,u)*(.185+twist*.42) if petal else 0.
  var sweep=sin(9.2*axis.x+base.x*4.1+axis.z*16.)
  var curl=(2.18+.26*sweep+.18*twist)
  var y=lift*(sin(curl*u) if not petal else s)
  var mid=base+axis*(dx*span)+Vector3.UP*(y-bend)+side*(twist*span*u*u)
  mid+=tilt*y-Vector3.UP*(tilt.dot(axis)*span*dx)
  var half=width*(.064+.936*pow(maxf(.0,bulge),.83))
  if petal:half=width*(.13+.73*pow(maxf(.0,bulge),.6)+.33*u)
  var tangent=axis*span+side*(2.*twist*span*u)
  tangent+=Vector3.UP*lift*(cos(curl*u)*curl if not petal else cos(u*PI*.5)*1.57)
  tangent-=Vector3.UP*(tilt.dot(axis)*span+bend*3.)
  var across=side+Vector3.UP*(twist-tilt.dot(side)+.19*sweep*u)
  var normal=across.cross(tangent).normalized()
  for k in [-1.,0.,1.]:
   var edge=absf(k)
   var vein=(1.-edge)*half*(.17 if not petal else -.14)
   var lip=smoothstep(.57,1.,u)*span
   var point=mid+across*(half*k)+Vector3.UP*vein
   point+=lip*(axis*(.036-.046*edge)+Vector3.UP*(.036*edge-.014))
   if not petal:
    point+=side*(.21*sweep*span*sin(PI*u)*u)
    point-=axis*(edge*half*.17)
   if petal:
    point-=axis*edge*half*.31
    point+=Vector3.UP*(.0028*k*sin(axis.x*5.+axis.z*3.+u*4.3)*u)
   var lean=.31 if not petal else -.31
   var tone=tint*(.61+.47*u)*(1.+(.16 if not petal else -.09)*(1.-edge))
   rows.append(point)
   normals.append((normal+side*(k*lean)+axis*(.21*u)).normalized())
   if petal:
    tone=tone.lerp(Color(1.,.51,.49),.084*u*u*(1.+.62*edge))
   colours.append(tone.clamp())
 var code=(.55 if petal else .25)+(.08 if dusted else 0.)
 var phase=fposmod(base.x*7.31+base.z*4.8+axis.x*5.31+axis.z*3.23,4.59)
 for j in steps:
  for k in 2:
   var idx=3*j+k
   for offset in [0,3,1,1,3,4]:
    var i=idx+offset
    var relative=float(j+(1 if offset>=3 else 0))/steps
    surface.set_uv(Vector2(float(i%3)-1.,phase+relative))
    surface.set_uv2(Vector2(code,relative))
    surface.set_normal(normals[i])
    surface.set_color(colours[i])
    surface.add_vertex(rows[i])
# Small snow patches follow the flower cup. Their rolled shoulders
# narrow below the lip and intersect the petals to avoid a floating cap.
func frost_cap(p:Vector3,r:float,h:float,phase:float):
 const N=14
 var points=PackedVector3Array()
 var ns=PackedVector3Array()
 var tint=Color(.78,.846,.955)*rng.randf_range(.81,.94)
 for j in N:
  var a=phase+TAU*j/N
  var dir=Vector3(cos(a),0.,sin(a))
  var wind=cos(a-.91)
  var reach=r*rng.randf_range(.86,1.07)*(.72+.28*wind*wind)
  var bend=rng.randf_range(-.16,.22)
  for shape in [Vector3(.72,-1.69,1.42),Vector3(1.,-.16,.89),Vector3(.85,.51,.49),Vector3(.38,.947,.21)]:
   points.append(p+dir*reach*shape.x+Vector3.UP*h*(shape.y+shape.x*bend))
   ns.append((Vector3.UP+dir*shape.z).normalized())
 surface.set_uv2(Vector2(.95,1.))
 surface.set_uv(Vector2(.5,.91))
 points.append(p+Vector3.UP*h)
 ns.append(Vector3.UP)
 for j in N:
  var a=j*4
  var b=((j+1)%N)*4
  for k in 4:
   var tri=[a+k,b+k,a+k+1,b+k,b+k+1,a+k+1] if k<3 else [a+3,b+3,N*4]
   for idx in tri:
    surface.set_color(tint*(.70+.30*ns[idx].y))
    surface.set_normal(ns[idx])
    surface.add_vertex(points[idx])

func sprig(p:Vector3,size:float):
 var phase=rng.randf_range(0.,TAU)
 var radial=Vector3(cos(phase),0.,sin(phase))
 var tilt=radial*(.11+.30*absf(sin(phase*3.31+p.x*4.)))
 var age=.5+.5*cos(p.z*31.+phase*2.9)
 var green=Color(.123,.249,.149)*rng.randf_range(.77,1.19)
 var foot=Vector3(p.x,1.627,p.z)
 # Keep the existing draw order of random parameters so that roots,
 # timber and the later paving courses retain their surveyed locations.
 for i in 10:
  var theta=phase+i*2.39996
  var axis=Vector3(cos(theta),0.,sin(theta))
  var span=size*rng.randf_range(.074,.141)
  var lift=p.y-foot.y+rng.randf_range(-.025,.031)
  var twist=rng.randf_range(-.39,.39)
  var tint=green*rng.randf_range(.92,1.31)
  var snow=lift>.057 and cos(theta*2.62+phase)>.02
  blade(foot,axis,span*(1.06+.13*age),lift,.026*size,twist,tint,false,snow)
 var red=Color(.491,.058,.099).lerp(Color(.921,.221,.204),rng.randf())
 var lean=Vector3(cos(phase),0.,sin(phase))*rng.randf_range(.007,.044)
 var centre=p+Vector3.UP*(.042+.037*age)+lean*1.35
 var stem=Vector3(p.x,1.615,p.z)
 surface.set_uv2(Vector2(.25,.36))
 for axis in [Vector3.LEFT,Vector3.FORWARD]:
  var edge=axis*.005
  quad(stem-edge,stem+edge,centre+edge,centre-edge,green,Vector3.UP.cross(axis))
 var open=rng.randf_range(.51,1.14)*(.86+.27*age)
 for ring in 3:
  var count=8-ring
  var radius=.059*size*(1.-.33*ring)*open
  for i in count:
   var theta=phase+TAU*i/count+.44*ring+rng.randf_range(-.15,.15)
   var axis=Vector3(cos(theta),0.,sin(theta))
   var span=radius*rng.randf_range(.82,1.18)
   var lift=rng.randf_range(.014,.028)*size+.016*(1.-age)+.002*ring
   var col=red*rng.randf_range(.84,1.08)*(1.-.071*ring)
   var twist=rng.randf_range(-.213,.213)
   var base=centre-Vector3.UP*(.026-.008*ring)
   var wind=axis.dot(Vector3(.62,0.,-.785))
   var caught=ring<2 and wind>.08 and sin(phase*7.3+theta*1.6+ring*7.)>.23
   blade(base,axis,span,lift+.018,span*.52,twist,col,true,caught,tilt)
 var cap_seed=rng.state
 if rng.randf()<.62:
  # Offset caps towards the upwind lip. The white shoulders meet
  # the innermost petal ring even on tall, nearly closed buds.
  var sweep=Vector3(-radial.z,0.,radial.x)*sin(phase*7.)
  var cap=centre+tilt*.028+sweep*.013+Vector3.UP*(.009+.017*size+.016*(1.-age)+.002*cos(phase*4.))
  var width=clampf(.031*size*open*(.94+.16*sin(phase*3.)),.011,.037)
  frost_cap(cap,width,.0058*size,phase)
  if rng.randf()<.46:
   frost_cap(cap-radial*(.91*width)-Vector3.UP*.003,.019*size,.005*size,phase+.36)
 rng.state=cap_seed
