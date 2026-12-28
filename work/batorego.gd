extends RefCounted

# DB25 has two slightly different pitches along the square. These are
# centres of the existing 1.66 x 2.523 openings in surface 17. The last
# three bays sit 8 mm and 43 mm lower at the two respective levels.
const SQUARE=Transform3D(Basis(Vector3(-.4637,0,-.886),Vector3.UP,Vector3(.886,0,-.4637)),Vector3(-13.525,0,-6.0683))
const STREET=Transform3D(Basis(Vector3(.87895,0,-.47693),Vector3.UP,Vector3(.47693,0,.87895)),Vector3(-24.4078,0,-.0695))
const WINDOWS=[1.706,5.096,8.324,11.621,14.849,18.169,21.375,24.615,28.119,31.233]
const RETURN_WINDOWS=[1.226,3.097,5.033,7.588,9.32,11.112]
const MORTAR=Color(.61,.55,.457)
const CHALK=Color(.79,.741,.628)
const SHADE=Color(.215,.192,.165)
const CLAY=Color(.424,.206,.098)
const FRAME=Color(.487,.405,.306)
const COPPER=Color(.236,.089,.056)
const LEAD=Color(.116,.109,.106)
const LENGTH=32.791

# Localised weathering on the actual ochre plaster meshes. The runoff
# starts under sill ends. Mortar goes darker just under drip mouldings.
# Lighting, shadowing and the underlying openings remain scene-driven.
const RENDER="""
shader_type spatial;
uniform sampler2D plaster : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap_anisotropic;
uniform bool street=false;
uniform float damp=0.;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float overhang(float y,float bottom,float range_m){
    float d=bottom-y;
    return exp(-max(d,0.)/range_m)*smoothstep(-.02,.04,d);
}
void fragment(){
    vec2 p=wp.xz-(street?vec2(-24.4078,-.0695):vec2(-13.525,-6.0683));
    float x=dot(p,street?vec2(.87895,-.47693):vec2(-.4637,-.886));
    float y=wp.y;
    vec2 q=vec2(x,y);
    float broad=texture(grain,q/vec2(13.46,9.81)).r-.5;
    float crust=texture(grain,q/vec2(2.84,2.13)+broad*.19).r-.5;
    float drip=texture(grain,q/vec2(.943,6.27)+.013*crust).r-.5;
    float dust=texture(grain,q*.98).r-.5;
    float bay;
    float base;
    float edge;
    float shelf;
    if(street){
        bool low=x<6.45;
        bay=low?(x<2.16?1.226:(x<4.06?3.097:5.033)):(x<8.46?7.588:(x<10.22?9.32:11.112));
        base=low?(y>6.76?7.578:4.187):(y>8.34?9.945:5.08);
        edge=low?.665:.627;
        shelf=low?10.7:14.;
    }else{
        bay=x<3.41?1.706:(x<6.71?5.096:(x<9.97?8.324:(x<13.23?11.621:(x<16.51?14.849:
            (x<19.77?18.169:(x<23.?21.375:(x<26.34?24.615:(x<29.67?28.119:31.233))))))));
        base=x<23.06?(y>8.43?10.28:5.285):(y>8.43?10.237:5.277);
        edge=.94;
        shelf=x<23.06?13.99:13.925;
    }
    float dx=abs(x-bay);
    float runoff=overhang(y,base-.074,1.21)*exp(-9.4*abs(dx-edge+.071*drip));
    float sill=overhang(y,base-.11,.118)*(1.-smoothstep(edge-.09,edge+.11,dx));
    float dirt=.32*overhang(y,shelf,.368)+.4*sill+.35*runoff*(1.+drip);
    if(!street)dirt+=.24*overhang(y,10.06,.22)+.23*overhang(y,5.053,.21);
    dirt+=.13*exp(-abs(dx-edge)*11.)*smoothstep(-.19,.02,y-base)*(1.-smoothstep(2.54,2.72,y-base));
    vec3 mineral=texture(plaster,UV).rgb;
    vec3 tint=OUTPUT_IS_SRGB?vec3(.764,.631,.438):vec3(.542,.355,.161);
    vec3 pigment=mix(tint,mineral,.43);
    float aging=.92+.22*broad+.125*crust+.066*dust+.073*drip;
    ALBEDO=pigment*aging*(1.-clamp(dirt,.0,.58));
    ROUGHNESS=clamp(.84+.083*crust-damp*(.052+.22*runoff),.6,.98);
    SPECULAR=.24;
    NORMAL_MAP=normalize(vec3(crust*.092,dust*.096,1.))*.5+.5;
}
"""
var source:MeshInstance3D
var details:MeshInstance3D
var caps:MeshInstance3D
var faces=[]
var basis:Transform3D
var work:SurfaceTool
var powder:SurfaceTool
var last=-1.

func setup(world):
 if is_instance_valid(details):return
 source=world.get_node("City/Krakowska _ Batorego corner DB25")
 if source.mesh.surface_get_material(17).resource_name!="late gold" or source.mesh.surface_get_material(22).resource_name!="ochre41":
  push_error("Unexpected DB25 plaster surfaces, leaving original facade intact")
  return
 var noise=FastNoiseLite.new()
 noise.frequency=.032
 noise.seed=252162
 noise.fractal_octaves=6
 noise.fractal_gain=.59
 var mineral=noise.get_seamless_image(384,384)
 mineral.generate_mipmaps()
 var grain=ImageTexture.create_from_image(mineral)
 var shader=Shader.new()
 shader.code=RENDER
 for index in [17,22]:
  var m=ShaderMaterial.new()
  m.shader=shader
  m.set_shader_parameter("plaster",source.mesh.surface_get_material(index).albedo_texture)
  m.set_shader_parameter("grain",grain)
  m.set_shader_parameter("street",index==22)
  faces.append([index,null,m])
 var mesh=ArrayMesh.new()
 var stone=finish(.845,.0)
 var pixels=mineral.get_data()
 for i in pixels.size():pixels[i]=184+int(pixels[i]*.267)
 mineral.set_data(384,384,true,Image.FORMAT_L8,pixels)
 mineral.convert(Image.FORMAT_RGB8)
 stone.albedo_texture=ImageTexture.create_from_image(mineral)
 stone.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 powder=start(finish(.919,0.))
 work=start(stone)
 basis=SQUARE.orthonormalized()
 front()
 basis=STREET.orthonormalized()
 return_wall()
 work.commit(mesh)
 work=start(finish(.43,.34))
 basis=SQUARE.orthonormalized()
 flashing()
 work.commit(mesh)
 details=MeshInstance3D.new()
 details.mesh=mesh
 details.name="TW_Batorego"
 details.hide()
 world.get_node("K63").add_child(details)
 caps=MeshInstance3D.new()
 caps.name="TW_BatoregoSnow"
 caps.mesh=powder.commit()
 details.add_child(caps)
 work=null
 powder=null

func enable(active:bool,winter:bool):
 if not is_instance_valid(details):return
 details.visible=active
 caps.visible=winter
 for face in faces:
  var live=source.get_surface_override_material(face[0])
  if active and live!=face[2]:
   face[1]=live
   source.set_surface_override_material(face[0],face[2])
  elif not active and live==face[2]:
   source.set_surface_override_material(face[0],face[1])

func light(blue,dark):
 if not is_instance_valid(details) or not details.visible:return
 var moisture=clampf(.62*blue+.38*dark,0.,1.)
 if absf(moisture-last)<.01:return
 last=moisture
 for face in faces:face[2].set_shader_parameter("damp",moisture)

func finish(rough,metal):
 var m=StandardMaterial3D.new()
 m.vertex_color_use_as_albedo=true
 m.roughness=rough
 m.metallic=metal
 return m

func start(mat):
 var tool=SurfaceTool.new()
 tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 tool.set_material(mat)
 return tool

func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,color):
 var normal=(b-a).cross(c-a).normalized()
 work.set_normal(basis.basis*normal)
 work.set_color(color)
 for p in [a,c,b,a,d,c]:
  work.set_uv(Vector2(p.x+p.z,p.y+.54*p.z)*.36)
  work.add_vertex(basis*p)

# Cut stone with actual returns and a bevel on the exposed arris.
func block(x,y,w,h,back,face,bevel,tint):
 var p=Vector3(x-w*.5,y-h*.5,back)
 var u=Vector3.RIGHT*w
 var v=Vector3.UP*h
 var d=Vector3.BACK*(face-back-bevel)
 var a=p+d
 var b=a+u
 var c=b+v
 var e=a+v
 quad(p,p+u,b,a,tint*.54)
 quad(p+u,p+u+v,c,b,tint*.73)
 quad(p+u+v,p+v,e,c,tint*.95)
 quad(p+v,p,a,e,tint*.79)
 var l=a+Vector3(1,1,1)*bevel
 var r=b+Vector3(-1,1,1)*bevel
 var t=c+Vector3(-1,-1,1)*bevel
 var f=e+Vector3(1,-1,1)*bevel
 quad(l,r,t,f,tint)
 quad(a,b,r,l,tint*.72)
 quad(b,c,t,r,tint*.86)
 quad(c,e,f,t,tint*1.04)
 quad(e,a,l,f,tint*.91)

func front():
 for x in WINDOWS:
  var step=x>23.06
  opening(x,5.277 if step else 5.285,1.66,2.523,.31,true)
  opening(x,10.237 if step else 10.28,1.66,2.523,.31,false)
 # Patinated ochre storey band and raised ledges stop above the shop signs.
 block(16.395,4.804,LENGTH,.653,-.018,.325,.025,CLAY)
 block(16.395,4.624,LENGTH,.055,.307,.361,.013,CLAY*.73)
 block(16.395,4.981,LENGTH,.066,.308,.373,.012,CLAY*1.12)
 block(16.395,5.106,LENGTH,.071,.134,.401,.014,MORTAR*.75)
 for run in [[.0,23.058,10.28,14.176],[23.058,LENGTH,10.237,14.106]]:
  var x=(run[0]+run[1])*.5
  var w=run[1]-run[0]
  block(x,run[2]-.196,w,.095,-.014,.104,.016,MORTAR)
  block(x,run[2]-.121,w,.069,.025,.18,.012,CHALK)
  block(x,run[3]-.427,w,.061,-.024,.133,.012,CHALK*.84)
  block(x,run[3]+.19,w,.082,.296,.485,.016,CHALK)
  snow(x,w,run[3]+.232,.482,.082)
 for x in [.12,23.038,LENGTH-.116]:
  block(x,9.431,.154,8.515,-.019,.05,.014,MORTAR*.75)

func opening(x,bottom,w,h,depth,capped):
 var big=w>1.45
 var head=bottom+h
 var mid=bottom+h*.5
 var ext=.091 if big else .099
 var trim=.138 if big else .122
 var lip=.25 if big else .193
 var reveal=-depth+.025
 for s in [-1.,1.]:
  var jamb=x+s*w*.5
  block(jamb+s*.023,mid,.064,h,reveal,.02,.004,MORTAR*.86)
  block(jamb+s*.057,mid,ext+.036,h+.064,.007,trim,.014,CHALK)
  block(jamb+s*.118,mid,.026,h+.084,.012,trim+.019,.006,MORTAR)
  block(jamb+s*.012,mid,.032,h,.025,trim+.015,.006,CHALK*1.03)
  block(jamb-s*.029,mid,.055,h-.02,reveal,-depth+.089,.006,FRAME)
 block(x,head+.017,w,.055,reveal,.047,.005,MORTAR*.63)
 block(x,bottom-.068,w+.296,.087,-.029,lip,.011,MORTAR)
 block(x,bottom-.009,w+.279,.043,-.021,lip+.022,.009,CHALK)
 block(x,bottom-.131,w+.197,.042,.008,.145,.008,SHADE*1.43)
 block(x,head+.065,w+.282,.131,.011,trim+.034,.013,CHALK)
 if capped:
  # Stronger rectangular first-floor lintels on the square.
  block(x,head+.264,w+.339,.328,.016,.205,.018,MORTAR)
  block(x,head+.247,w+.205,.171,.188,.225,.011,CHALK*.93)
  block(x,head+.431,w+.401,.077,.04,.32,.015,CHALK)
  block(x,head+.491,w+.471,.057,.135,.355,.012,CHALK)
  snow(x,w+.445,head+.52,.35,.047)
 else:
  block(x,head+.144,w+.331,.055,.019,trim+.078,.008,MORTAR)
  snow(x,w+.341,head+.175,trim+.077,.033)
 snow(x,w+.277,bottom+.013,lip+.022,.038)
 if big:
  # Joinery reaches the measured sash faces, leaving glass untouched.
  block(x,mid,.066,h-.054,-.264,-.184,.007,FRAME)
  block(x,bottom+1.559,w-.067,.087,-.257,-.169,.007,FRAME)
  block(x,bottom+.026,w-.063,.058,-.274,-.189,.006,FRAME)

func return_wall():
 for x in RETURN_WINDOWS:
  var tall=x>6.45
  var w=1.037 if tall else 1.12
  var h=2.53 if tall else 2.085
  opening(x,5.08 if tall else 4.187,w,h,.213,false)
  opening(x,9.945 if tall else 7.578,w,h,.213,false)
  var low=.386 if x<4. else -.071
  if tall and x<10.:low=.39
  var high=3.616 if tall else 3.163
  for s in [-1.,1.]:
   block(x+s*(.803 if tall else .862),(low+high)*.5,.088,high-low,-.211,.064,.009,MORTAR*.83)
  block(x,high+.075,1.76,.141,-.09,.135,.012,MORTAR)
 for row in [[.0,6.453,10.876],[6.453,12.432,14.265]]:
  block((row[0]+row[1])*.5,row[2],row[1]-row[0],.083,-.018,.261,.017,CHALK)
  snow((row[0]+row[1])*.5,row[1]-row[0],row[2]+.043,.255,.077)

func flashing():
 # Bridge both open runs between the original lintel (3.551),
 # the projecting fascia (3.801..4.031) and the copper drip at 4.100.
 # Keep the new returns behind the face of the sign (z=.894).
 var mid=LENGTH*.5
 var bronze=Color(.255,.193,.161)
 block(mid,3.825,LENGTH,.59,-.068,.527,.008,bronze*.79)
 block(mid,3.558,LENGTH,.049,.491,.57,.007,bronze*1.21)
 block(mid,3.744,LENGTH,.063,.496,.611,.011,bronze)
 block(mid,3.792,LENGTH,.076,.476,.866,.012,bronze*.88)
 block(mid,4.063,LENGTH,.118,.461,.857,.008,bronze*.91)
 # The final three bays on the square have a shorter pitch.
 for x in [.087,3.294,6.588,9.882,13.176,16.47,19.764,23.058,26.303,29.547,LENGTH-.087]:
  block(x,3.628,.16,.135,.501,.605,.009,bronze)
  block(x,3.712,.162,.09,.499,.694,.012,bronze*1.12)
 # The shallow copper shop roof meets the existing sign at y=4.09 m.
 for j in 71:
  var a=LENGTH*j/71.
  var b=LENGTH*(j+1)/71.
  var l=Vector3(a,4.563,.303)
  var r=Vector3(b,4.563,.303)
  var e=Vector3(0,-.403,.601)
  var tint=COPPER*(.87+.107*sin(8.7*j))
  quad(l,l+e,r+e,r,tint)
  quad(l,l+Vector3.UP*.021,l+e+Vector3.UP*.021,l+e,LEAD)
  quad(l+e,l+e+Vector3.UP*.021,l+Vector3.UP*.021,l,COPPER)
  quad(l,r,r+e,l+e,COPPER*.43)
 block(LENGTH*.5,4.131,LENGTH,.063,.825,.936,.009,LEAD)
 snow(LENGTH*.5,LENGTH,4.167,.935,.052)
 for x in [.216,23.052,32.57]:
  block(x,9.48,.093,8.756,.047,.163,.021,COPPER*.67)
  for y in [5.479,7.732,9.802,11.642,13.512]:
   block(x,y,.147,.079,.014,.194,.013,LEAD)

func snow(x,w,y,z,h):
 var n=ceili(w/.224)
 var prev=[]
 for j in range(n+1):
  var u=x+w*(float(j)/n-.5)
  var lift=h*(.85+.163*sin(u*3.82+y)+.119*sin(u*11.215-y)+.065*cos(u*21.56))
  var parts=[Vector3(u,y-.004,z-.108),Vector3(u,y+lift,z-.049),Vector3(u,y+lift*.74,z+.004),Vector3(u,y-.007,z+.017)]
  if j>0:
   for i in 3:
    var normal=Vector3(0,cos(.18+i*.541),sin(.18+i*.541))
    powder.set_normal(basis.basis*normal)
    powder.set_color(Color(.793,.867,.945)*(1.-i*.099))
    for p in [prev[i],parts[i],parts[i+1],prev[i],parts[i+1],prev[i+1]]:powder.add_vertex(basis*p)
  prev=parts
