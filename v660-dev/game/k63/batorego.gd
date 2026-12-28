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
    if(street){
        float grade=y-(.025472*x-.279558);
        float splash=exp(-max(0.,grade-.09*crust-.034*drip)*5.);
        dirt+=(.28+.3*damp)*splash+.26*exp(-abs(x-6.453)*7.)*(1.-smoothstep(.0,10.7,y));
        dirt+=.22*overhang(y,3.25,.78)*(1.-smoothstep(1.05,1.42,abs(x-5.033)));
        dirt+=.21*overhang(y,.364,.13)*(1.-smoothstep(.761,.976,dx));
    }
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
# Return skirting and door reveals. Sample the facade's grain in metres,
# varying capillary staining with the actual pavement instead of local Y.
const RETURN_FINISH="""
shader_type spatial;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float damp=0.;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    vec2 p=wp.xz-vec2(-24.4078,-.0695);
    float x=dot(p,vec2(.87894326,-.47692634));
    float z=dot(p,vec2(.47692634,.87894326));
    float y=wp.y;
    float grade=y-(.025472*x-.016325*z-.279558);
    vec2 uv=vec2(x+.68*z,y-.44*z);
    float fleck=texture(grain,uv*2.49).r-.5;
    float drip=texture(grain,uv*vec2(1.72,.38)).r-.5;
    float broad=texture(grain,uv*.386).r-.5;
    float height=max(.0,grade+.103*drip+.114*broad+.041*fleck);
    float wet=exp(-height*10.)*(.76+.24*damp);
    float salt=exp(-abs(height-.118)*35.)*smoothstep(-.16,.22,drip+fleck);
    float dripline=exp(-max(.0,.326-y)*13.)*(1.-smoothstep(.318,.36,y))*step(6.45,x);
    vec3 surface=OUTPUT_IS_SRGB?COLOR.rgb:COLOR.rgb*COLOR.rgb;
    surface*=.88+.24*broad+.125*fleck+.094*drip-.285*wet-.31*dripline;
    ALBEDO=mix(surface,vec3(.69,.627,.522),.215*salt);
    ROUGHNESS=clamp(.798+.143*fleck-wet*.279,.43,.98);
    SPECULAR=.29;
}
"""
var source:MeshInstance3D
var return_finish:ShaderMaterial
var original:Mesh
var adjusted:ArrayMesh
var details:MeshInstance3D
var caps:MeshInstance3D
var faces=[]
var basis:Transform3D
var work:SurfaceTool
var powder:SurfaceTool
var last=-1.
var cards:StandardMaterial3D

func setup(world):
 if is_instance_valid(details):return
 source=world.get_node("City/Krakowska _ Batorego corner DB25")
 if source.mesh.surface_get_material(17).resource_name!="late gold" or source.mesh.surface_get_material(22).resource_name!="ochre41":
  push_error("Unexpected DB25 plaster surfaces, leaving original facade intact")
  return
 if not fit_frontage():
  push_error("Unexpected DB25 veranda, leaving original facade intact")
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
 joinery()
 basis=STREET.orthonormalized()
 return_wall()
 awning()
 menu_case()
 work.commit(mesh)
 return_finish=ShaderMaterial.new()
 return_finish.shader=Shader.new()
 return_finish.shader.code=RETURN_FINISH
 return_finish.set_shader_parameter("grain",grain)
 work=start(return_finish)
 side_doors()
 skirting()
 work.commit(mesh)
 work=start(finish(.43,.34))
 street_drain()
 canopy_sockets()
 side_pulls()
 basis=SQUARE.orthonormalized()
 flashing()
 work.commit(mesh)
 basis=STREET.orthonormalized()
 menu_sheets(mesh)
 work=start(adjusted.surface_get_material(21))
 var label=Vector3(5.033,3.546,.243)
 work.set_normal(basis.basis.z)
 for uv in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,0),Vector2(1,1),Vector2(0,1)]:
  work.set_uv(uv)
  work.add_vertex(basis*(label+Vector3((uv.x-.5)*1.561,(.5-uv.y)*.243,0.)))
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
 var target=adjusted if active else original
 if source.mesh!=target:
  var saved=[]
  for i in source.mesh.get_surface_count():saved.append(source.get_surface_override_material(i))
  source.mesh=target
  for i in saved.size():source.set_surface_override_material(i,saved[i])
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
 if cards:cards.emission_energy_multiplier=.29*moisture
 return_finish.set_shader_parameter("damp",moisture)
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
 roof()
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

# DB25 has a 0.0167 m/m rise along the square. Keep the shop glass and
# the corresponding CityLife room cards in place. Fit the outer joinery
# around those measured planes and clear the first bay for twin doors.
const POSTS=[0.,3.294,6.588,9.882,13.176,16.47,19.764,23.058,26.303,29.547,LENGTH]
const LACQUER=Color(.875,.838,.727)
const REBATE=Color(.427,.367,.288)
const PLINTH=Color(.342,.206,.154)
const OAK=Color(.254,.15,.089)
const BRASS=Color(.851,.626,.295)
const ENTRY=1.647
const TEAL=Color(.079,.316,.329)

# The seven imported stays crossed the ochre fascia and ended short of
# the wall. Seat the very same rods in cleats underneath the canopy.
const STAYS=[-4.169,-7.043,-9.917,-12.791,-15.665,-18.539,-21.413]

func canopy_sockets():
 for x in STAYS:
  block(x,2.426,.121,.194,-.119,-.048,.008,LEAD)
  block(x,3.027,.149,.044,.319,.469,.006,LEAD)
  for y in [2.361,2.491]:
   block(x,y,.031,.031,-.052,-.037,.005,COPPER*.64)

func seat_stays(data:Array)->bool:
 var transform=STREET.orthonormalized().affine_inverse()*source.global_transform
 var inv=transform.affine_inverse()
 var points=data[Mesh.ARRAY_VERTEX]
 var normals=data[Mesh.ARRAY_NORMAL]
 var old=Vector3(0.,.892,.620)
 var new_axis=Vector3(0.,.612,.478)
 var turn=Basis(Quaternion(old.normalized(),new_axis.normalized()))
 var rotation=inv.basis*turn*transform.basis
 var moved=0
 for i in points.size():
  var p=transform*points[i]
  if p.z<-.062 or p.z>.628 or p.y>3.327 or p.y<2.39 or p.x> -4. or p.x< -21.46:continue
  var j=roundi((-p.x-4.169)/2.874)
  if j<0 or j>=STAYS.size() or absf(p.x-STAYS[j])>.026:continue
  var top=p.y>2.9
  var base=Vector3(STAYS[j],2.414,-.031-.00029*STAYS[j])
  var centre=Vector3(STAYS[j],2.426,-.086)
  points[i]=inv*(centre+(new_axis if top else Vector3.ZERO)+turn*(p-base-(old if top else Vector3.ZERO)))
  normals[i]=(rotation*normals[i]).normalized()
  moved+=1
 if moved!=48*STAYS.size():return false
 data[Mesh.ARRAY_VERTEX]=points
 data[Mesh.ARRAY_NORMAL]=normals
 return true

func fit_frontage()->bool:
 original=source.mesh
 var local=SQUARE.orthonormalized().affine_inverse()*source.global_transform
 var inv=local.affine_inverse()
 adjusted=ArrayMesh.new()
 for i in original.get_surface_count():
  var data=original.surface_get_arrays(i)
  if i==3 and not seat_stays(data):return false
  if i==5:
   # The inner wall behind the long veranda protruded through the side
   # doorway. Shorten its end behind both the room card (z=-.217) and
   # the unlit backing pane (z=-.702). Keep the existing wall thickness.
   var street=STREET.orthonormalized().affine_inverse()*source.global_transform
   var back=street.affine_inverse()
   var vertices=data[Mesh.ARRAY_VERTEX]
   var moved=0
   for j in vertices.size():
    var p=street*vertices[j]
    if p.x>10.81 and p.x<11. and absf(p.z+.11)<.009 and p.y<4.11:
     vertices[j]=back*(p+Vector3(.0102,0.,-.68))
     moved+=1
   if moved!=12:return false
   data[Mesh.ARRAY_VERTEX]=vertices
  elif i==22:
   # The render formerly stopped at a constant -.164 m, leaving the
   # inset backing visible below the joinery at the downhill end.
   var street=STREET.orthonormalized().affine_inverse()*source.global_transform
   var back=street.affine_inverse()
   var vertices=data[Mesh.ARRAY_VERTEX]
   for j in vertices.size():
    var p=street*vertices[j]
    if absf(p.y+.164)<.003:
     p.y=minf(p.y,.025472*p.x-.016325*p.z-.304558)
     vertices[j]=back*p
   data[Mesh.ARRAY_VERTEX]=vertices
  elif i in [7,11,12]:
   var vertices=local*data[Mesh.ARRAY_VERTEX]
   var ids=data[Mesh.ARRAY_INDEX]
   var keep=PackedInt32Array()
   for j in range(0,ids.size(),3):
    var p=vertices[ids[j]]
    var q=vertices[ids[j+1]]
    var r=vertices[ids[j+2]]
    var cut=minf(p.z,minf(q.z,r.z))>.02 and (i!=12 or maxf(p.y,maxf(q.y,r.y))<.45)
    if not cut:keep.append_array(ids.slice(j,j+3))
   if ids.size()-keep.size()!=3*{7:480,11:504,12:144}[i]:return false
   data[Mesh.ARRAY_INDEX]=keep
  elif i in [9,13,21]:
   var vertices=data[Mesh.ARRAY_VERTEX]
   for j in vertices.size():
    var p=local*vertices[j]
    if i==9:
     # Dark continuous stone skirt. A low threshold replaces only the
     # first section, in the same footprint, inside the old collision.
     if p.y>.45:p.y=.186 if p.x<3.25 else .673+.009*p.x
    elif i==13:
     # Reuse the underside behind the new roof.
     p.y=3.423+(p.y-3.826)*.12
    else:
     # Original lettering above the first bay, below the sill moulding.
     p=Vector3(ENTRY+(p.x-11.529)*.791,4.737+(p.y-3.936)*1.17,.515)
    vertices[j]=inv*p
   data[Mesh.ARRAY_VERTEX]=vertices
  adjusted.add_surface_from_arrays(original.surface_get_primitive_type(i),data)
  adjusted.surface_set_material(i,original.surface_get_material(i))
  adjusted.surface_set_name(i,original.surface_get_name(i))
 # Reuse the game's existing wordmark, screened onto blue-green enamel.
 var sign=ShaderMaterial.new()
 var shader=Shader.new()
 shader.code="""
shader_type spatial;
uniform sampler2D label : filter_linear_mipmap_anisotropic;
void fragment(){
    float ink=smoothstep(.31,.77,texture(label,UV).r);
    vec3 tint=mix(vec3(.079,.316,.329),vec3(.978,.932,.795),ink);
    ALBEDO=OUTPUT_IS_SRGB?tint:tint*tint;
    EMISSION=ALBEDO*(.08+.36*ink);
    ROUGHNESS=.52;
}
"""
 sign.shader=shader
 sign.set_shader_parameter("label",original.surface_get_material(21).albedo_texture)
 adjusted.surface_set_material(21,sign)
 return true

func joinery():
 # The white-painted sashes sit 2 cm in front of the room cards.
 # Each group has three upright lights, a deep sill and shaded reveals.
 for i in range(1,POSTS.size()-1):
  var l=POSTS[i]
  var r=POSTS[i+1]
  var m=(l+r)*.5
  var w=r-l
  var y=.707+.009*m
  block(m,y*.5,w-.111,y+.027,.417,.541,.012,PLINTH*(.968+.054*cos(i*4.)))
  block(m,y-.073,w-.097,.053,.51,.575,.006,OAK)
  block(m,y+.022,w-.089,.068,.362,.621,.009,REBATE)
  block(m,y+.076,w-.122,.052,.363,.523,.006,LACQUER*.9)
  var height=3.181-y
  for j in [1,2]:
   var x=l+.149+(w-.298)*j/3.
   block(x,y+.096+height*.5,.1,height,.35,.467,.007,REBATE)
   block(x,y+.096+height*.5,.081,height,.439,.501,.007,LACQUER)
  block(m,2.911,w-.191,.089,.348,.477,.008,REBATE)
  block(m,2.925,w-.212,.067,.451,.509,.007,LACQUER)
  for s in [-1.,1.]:
   block(m+s*(w*.5-.183),y+.096+height*.5,.084,height,.362,.495,.008,LACQUER*.91)
  snow(m,w-.246,y+.056,.618,.024)
 for x in POSTS:
  var entrance=x<=POSTS[1]
  var tint=LACQUER if entrance else MORTAR
  var face=.788 if entrance else .612
  block(x,1.628,.247,3.389,-.012,face,.019,tint)
  block(x,1.676,.149,3.092,face-.038,face+.024,.013,tint*1.07)
  block(x,3.252,.319,.142,.27,face+.078,.016,CHALK)
  block(x,3.162,.269,.055,.309,face+.051,.011,REBATE)
  var y=.685+.009*x
  block(x,y*.5-.016,.292,y+.044,.18,face+.031,.014,PLINTH*.78)
  block(x,y,.315,.071,.202,face+.05,.012,PLINTH*1.23)
 block(LENGTH*.5,3.355,LENGTH+.16,.174,-.088,.639,.014,OAK)
 block(LENGTH*.5,3.277,LENGTH+.11,.057,.367,.557,.009,LACQUER*.74)
 doorway()

func doorway():
 # The photographed entrance is beneath the left hip. The opening
 # recedes between its two pale piers, with the pulls kept off the glass.
 var x=ENTRY
 block(x,.117,3.042,.174,.385,.66,.012,REBATE*.78)
 block(x,.223,2.964,.044,.351,.584,.006,BRASS*.59)
 block(x,.381,2.989,.323,.349,.491,.014,OAK)
 block(x,2.738,2.998,.149,.348,.552,.01,OAK)
 block(x,2.795,2.996,.034,.496,.573,.005,BRASS*.63)
 block(x,3.021,.067,.401,.347,.479,.006,OAK)
 for s in [-1.,1.]:
  var m=x+s*.546
  block(x+s*1.461,1.717,.091,3.058,.308,.611,.013,LACQUER*.84)
  block(x+s*1.097,1.478,.136,2.51,.335,.576,.012,OAK)
  block(x+s*1.097,1.49,.045,2.436,.562,.596,.006,BRASS*.68)
  block(m,.636,1.054,.764,.385,.536,.013,OAK*1.18)
  block(m,.61,.848,.5,.518,.569,.022,PLINTH)
  block(m,.611,.723,.391,.55,.586,.015,OAK*.88)
  block(m,1.016,1.046,.064,.378,.568,.006,REBATE)
  block(m,2.632,1.033,.079,.364,.514,.006,REBATE)
  block(x+s*.045,1.501,.086,2.428,.335,.531,.009,OAK)
  block(x+s*.145,1.342,.04,.557,.602,.649,.008,BRASS)
  for y in [1.124,1.56]:
   block(x+s*.144,y,.061,.063,.5,.616,.007,BRASS*.84)
   block(x+s*.102,y,.156,.079,.398,.531,.007,OAK)
 # Dark turquoise plate with a stepped outline and a narrow brass bead.
 for plaque in [[2.585,.424],[2.312,.522],[1.748,.59]]:
  var z=.46+.01*(2.62-plaque[0])
  block(x,4.737,plaque[0],plaque[1],.296,z,.014,BRASS*.86)
  block(x,4.737,plaque[0]-.048,plaque[1]-.041,z-.021,z+.026,.009,TEAL)

func side_doors():
 # Two glazed leaves already exist on the Batorego return. Retain the
 # original panes, offsets and brass pulls, frame their clear openings.
 for d in [[5.033,1.616,3.123],[11.112,1.496,3.57]]:
  var x=d[0]
  var w=d[1]
  var y=d[2]
  for s in [-1.,1.]:
   block(x+s*(w*.5-.036),y*.5,.082,y+.052,-.217,-.082,.009,LACQUER)
   block(x+s*(w*.5-.087),y*.5,.026,y+.042,-.193,-.127,.005,REBATE)
   block(x+s*(w*.5+.053),(y-.025)*.5,.064,y+.091,-.096,.076,.008,CHALK)
   block(x+s*(w*.5+.041),.116,.112,.355,-.092,.078,.01,MORTAR)
   block(x+s*(w*.5+.041),.289,.12,.038,-.049,.081,.006,CHALK*.87)
  block(x,y-.025,w,.094,-.217,-.077,.009,LACQUER)
  block(x,y*.7845,w-.108,.088,-.197,-.101,.008,LACQUER*.86)
  block(x,.261,w-.117,.552,-.199,-.096,.013,OAK)
  block(x,.315,w-.292,.29,-.114,-.067,.012,PLINTH*1.23)
  block(x,.315,w-.352,.238,-.078,-.059,.009,OAK*1.27)
  block(x,.522,w-.127,.036,-.168,-.072,.005,PLINTH)
  # Carry the threshold down through the old sill, below the low end
  # of the pavement (-.1745). Its nose stays at the original z=.083.
  block(x,-.098,w+.094,.213,-.207,.062,.007,REBATE*.85)
  block(x,.046,w+.094,.102,-.207,.083,.012,Color(.662,.599,.499))

# The side photograph shows a terracotta skirt beneath the two windows
# immediately to the right of the awning, ending at the corner. Keep
# the lower wing and the adjoining pavement clear of raised cladding.
func skirting():
 for run in [[6.447,10.286,10],[11.942,12.424,1]]:
  var a=run[0]
  var b=run[1]
  var width=(b-a)/run[2]
  var mid=(a+b)*.5
  block(mid,.079,b-a,.518,-.009,.019,.004,PLINTH*.78)
  for j in run[2]:
   var x=a+width*(j+.5)
   var base=.025472*(x-width*.5)-.312
   var tint=Color(.581,.315,.207)*(.968+.066*cos(11.45*x))
   block(x,(.318+base)*.5,width-.005,.318-base,.013,.038,.004,tint)
  block(mid,.335,b-a,.043,-.004,.057,.006,Color(.436,.221,.142))
 for x in [7.588,9.32]:
  block(x,.378,1.658,.055,-.092,.078,.007,CHALK)
  for s in [-1.,1.]:
   block(x+s*.785,1.993,.101,3.187,-.139,.083,.011,LACQUER)
   block(x+s*.728,1.995,.029,3.19,-.141,.053,.005,CHALK*.75)

# Wood-framed display mounted between the door and the downpipe.
# Keep the entire box below the canopy bracket.
func menu_case():
 var x=6.166
 block(x,1.521,.361,.762,-.011,.088,.013,OAK)
 block(x,1.519,.318,.709,.073,.099,.009,LEAD)
 for y in [1.357,1.683]:
  block(x,y,.259,.289,.086,.109,.003,Color(.95,.887,.751))
 block(x,1.905,.393,.043,.013,.137,.008,PLINTH)
 block(x,1.135,.391,.039,.013,.122,.007,PLINTH)

func menu_sheets(mesh:ArrayMesh):
 # Two printed cards, four millimetres clear of their backing boards.
 var page=Image.new()
 var error=page.load_png_from_buffer(FileAccess.get_file_as_bytes("res://k63/menu_cards.dat"))
 if error!=OK:
  push_error("Could not load DB25 menu cards")
  return
 page.generate_mipmaps()
 var texture=ImageTexture.create_from_image(page)
 cards=StandardMaterial3D.new()
 cards.albedo_texture=texture
 cards.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 cards.roughness=.91
 cards.emission_enabled=true
 cards.emission=Color("#ffce93")
 cards.emission_texture=texture
 cards.emission_energy_multiplier=0.
 cards.cull_mode=BaseMaterial3D.CULL_DISABLED
 work=start(cards)
 work.set_normal(basis.basis.z)
 for sheet in 2:
  var centre=Vector3(6.166,1.683-.326*sheet,.113)
  for uv in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,0),Vector2(1,1),Vector2(0,1)]:
   work.set_uv(Vector2(uv.x,(sheet+uv.y)*.5))
   work.add_vertex(basis*(centre+Vector3((uv.x-.5)*.255,(.5-uv.y)*.285,0.)))
 work.commit(mesh)

func side_pulls():
 for d in [[5.529,1.133],[11.572,1.283]]:
  var handle=d[0]
  var centre=d[1]
  # A dark backplate separates the brass from the lit plant behind it.
  block(handle,centre,.119,.403,-.209,-.122,.011,OAK*.76)
  block(handle,centre,.093,.379,-.141,-.109,.008,LEAD)
  for y0 in [centre-.136,centre+.136]:
   block(handle,y0,.079,.062,-.117,-.038,.009,BRASS*.91)
  round_run(handle,-.036,centre-.175,centre+.175,.029,Color(.989,.803,.487))
  block(handle,centre-.251,.056,.059,-.211,-.113,.011,BRASS*.83)
  block(handle,centre-.251,.009,.026,-.125,-.108,.002,LEAD)
 for d in [[5.033,1.369],[11.112,1.249]]:
  # Rubbed kick strip, fastened clear of the glass.
  block(d[0],.139,d[1],.066,-.099,-.078,.005,BRASS*.68)
  for s in [-1.,1.]:
   block(d[0]+s*(d[1]*.5-.029),.139,.013,.013,-.089,-.074,.003,BRASS*.9)

# The side facade rises in two distinct stages. Keep the existing storey
# courses at 3.70 and 4.16 m. A copper downpipe masks the exposed ends
# and terminates under the lower cornice at the junction of the wings.
func street_drain():
 var x=6.453
 block(x,5.27,.116,10.821,-.028,.116,.008,LEAD*.83)
 round_run(x,.152,-.073,10.704,.071,Color(.438,.217,.132))
 round_run(x,.152,-.148,.731,.085,LEAD*1.25)
 for y in [.728,2.067,3.719,4.157,7.088,9.026,10.442]:
  block(x,y,.173,.047,.021,.153,.008,LEAD)
  round_run(x,.152,y-.032,y+.032,.086,Color(.328,.155,.095))
 round_run(x,.152,10.558,10.717,.101,LEAD*1.67)

func round_run(x,z,bottom,top,radius,tint):
 var rise=Vector3.UP*(top-bottom)
 for j in 12:
  var t=TAU*j/12.
  var u=TAU*(j+1)/12.
  var a=Vector3(x+radius*cos(t),bottom,z+radius*sin(t))
  var b=Vector3(x+radius*cos(u),bottom,z+radius*sin(u))
  quad(a,a+rise,b+rise,b,tint*(.927+.13*sin(t+.275)))
  var centre=Vector3(x,bottom,z)
  work.set_color(tint)
  work.set_uv(Vector2(.5,.5))
  work.set_normal(basis.basis.y)
  for pt in [centre,a,b]:work.add_vertex(basis*(pt+rise))
  work.set_normal(-basis.basis.y)
  for pt in [centre,b,a]:work.add_vertex(basis*pt)

# Two hipped ends seen from the square. Each tile course laps the one
# below. The narrow scallops in the silhouette are actual clay folds.
const RIDGE=Vector3(2.528,4.418,.269)
const EAVE=Vector3(-.109,3.54,1.966)
const TILE=Color(.704,.304,.183)
func roof():
 block(LENGTH*.5,3.421,LENGTH+.204,.147,.469,1.949,.012,OAK)
 block(LENGTH*.5,3.479,LENGTH+.274,.102,1.901,2.025,.013,PLINTH*.78)
 block(LENGTH*.5,3.513,LENGTH+.277,.045,2.001,2.061,.008,LEAD)
 snow(LENGTH*.5,LENGTH+.19,3.538,2.052,.049)
 var rear=RIDGE
 var edge=EAVE
 var opposite=Vector3(LENGTH-EAVE.x,EAVE.y,EAVE.z)
 var other=Vector3(LENGTH-RIDGE.x,RIDGE.y,RIDGE.z)
 # One continuous deck, including the shallow return planes.
 quad(rear,edge,opposite,other,TILE*.66)
 quad(other,opposite,edge,rear,OAK*.56)
 for s in [-1.,1.]:
  var a=rear if s<0. else other
  var b=edge if s<0. else opposite
  var c=Vector3(b.x,b.y,.034)
  var d=Vector3(a.x,a.y,.034)
  if s<0.:
   quad(d,c,b,a,TILE*.89)
   quad(a,b,c,d,OAK*.76)
  else:
   quad(d,a,b,c,TILE*.89)
   quad(c,b,a,d,OAK*.76)
  # Rounded ridge tiles at both junctions.
  var u=(b-a).normalized()
  var across=u.cross(Vector3.UP).normalized()
  var up=across.cross(u)
  for j in 10:
   var p=a.lerp(b,j*.1)
   var q=a.lerp(b,(j+1)*.1)
   for k in 6:
    var lo=across*cos(k*PI/6.)+up*sin(k*PI/6.)
    var hi=across*cos((k+1)*PI/6.)+up*sin((k+1)*PI/6.)
    quad(p+lo*.066,p+hi*.066,q+hi*.084,q+lo*.084,TILE*(1.1-.055*cos(j)))
 var count=125
 for j in 6:
  var a=rear.lerp(edge,j/6.)
  var b=rear.lerp(edge,(j+1)/6.)
  var span_a=(LENGTH-a.x*2.)/count
  var span_b=(LENGTH-b.x*2.)/count
  for k in count:
   var tint=TILE*(.892+.122*absf(sin(k*8.371+j*21.05)))
   var p=a+Vector3.RIGHT*k*span_a
   var q=b+Vector3.RIGHT*k*span_b
   var mid=Vector3.UP*.043
   var lip=Vector3.UP*.024
   var c=p+Vector3.RIGHT*span_a*.5+mid
   var d=q+Vector3.RIGHT*span_b*.5+mid+lip
   var r=p+Vector3.RIGHT*span_a
   var t=q+Vector3.RIGHT*span_b
   quad(p,q+lip,d,c,tint)
   quad(c,d,t+lip,r,tint*.953)
   quad(q,q+Vector3.RIGHT*span_b*.5,d,q+lip,tint*.54)
   quad(q+Vector3.RIGHT*span_b*.5,t,t+lip,d,tint*.56)

# Street-side entry, photographed from Batorego by Dariusz Sieczkowski
# (flickr.com/photos/sieczu/15358195579). Keep the valance above the
# horizontal transom and the arched cover clear of the upper sill.
func awning():
 var x=5.033
 var centre=Vector3(x,2.638,.028)
 var along=Vector3(1.181,0.,0.)
 for i in 12:
  var a=PI*i/24.
  var b=PI*(i+1)/24.
  var start_pt=centre+Vector3(0.,cos(a)*.632,sin(a)*.967)
  var end_pt=centre+Vector3(0.,cos(b)*.632,sin(b)*.967)
  var color=TEAL*(.938+.082*cos(a*3.))
  quad(start_pt-along,end_pt-along,end_pt+along,start_pt+along,color)
  quad(start_pt+along,end_pt+along,end_pt-along,start_pt-along,color*.59)
  for s in [-1.,1.]:
   var p=centre+s*along
   var u=start_pt+s*along
   var v=end_pt+s*along
   var t=(p+u)*.5
   var r=(p+v)*.5
   if s>0.:quad(t,u,v,r,color*.84)
   else:quad(t,r,v,u,color*.84)
   # Complete each fan with one triangle.
   work.set_normal(basis.basis.x*s)
   work.set_color(color*.84)
   for q in ([p,r,t] if s>0. else [p,t,r]):
    work.set_uv(Vector2(q.z,q.y))
    work.add_vertex(basis*q)
 block(x,2.578,2.37,.144,.947,1.008,.008,TEAL*.83)
 for s in [-1.,1.]:
  block(x+s*1.163,2.615,.032,.066,-.03,.984,.005,LEAD)
 block(x,3.546,1.664,.377,-.03,.208,.016,BRASS*.72)
 block(x,3.546,1.619,.34,.188,.228,.011,TEAL)
