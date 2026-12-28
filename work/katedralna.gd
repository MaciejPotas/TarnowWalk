extends "res://k63/stonework.gd"

# City/Katedralna 4 D88B already has three arched doors, three fitted
# panes and the Efes sign. Both planes start at the outer corner. Survey
# coordinates come from the retained mesh, decorative details are
# estimates from hotelgaltarnow.pl/images/cafe-tramwaj.jpg.
const CORNER=Vector3(59.455,0.,-32.258)
const SHORT=Transform3D(Basis(Vector3(.909492,0,-.415722),Vector3.UP,Vector3(-.415722,0,-.909492)),CORNER)
# The longer wall faces the benches. Reverse local x to share the winding
# convention of the palace masonry helpers.
const LONG=Transform3D(Basis(Vector3(-.382979,0,-.923757),Vector3.UP,Vector3(-.923757,0,.382979)),CORNER)
const IVORY=Color(.814,.739,.595)
const MORTAR=Color(.462,.361,.263)
const PLINTH=Color(.312,.214,.171)
const SHALE=Color(.115,.081,.066)
const OXIDE=Color(.331,.094,.047)
const ENAMEL=Color(.154,.021,.022)
const TRIM=Color(.679,.365,.096)
const LED=Color(.996,.779,.457)
const PINK=Color(.716,.373,.257)

# Restrict the limewash to these two faces. The warm stucco material is
# also used on the far side of the block. Sample its original UVs there.
const STUCCO="""
shader_type spatial;
uniform sampler2D plaster : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool upper;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    vec2 p=wp.xz-vec2(59.455,-32.258);
    vec2 along=vec2(dot(p,vec2(.909492,-.415722)),dot(p,vec2(.382979,.923757)));
    float a=abs(dot(p,vec2(-.415722,-.909492)));
    float b=abs(dot(p,vec2(-.923757,.382979)));
    float mask=step(-.01,along.x)*step(along.x,6.28)*step(a,.01);
    mask=max(mask,step(-.01,along.y)*step(along.y,11.73)*step(b,.01));
    float y=wp.y;
    mask*=step(y,12.19);
    float u=a<b?along.x:along.y;
    vec3 base=texture(plaster,UV).rgb;
    float soil=texture(plaster,vec2(u*.53,y*.146)).r;
    float age=.38*(soil-(OUTPUT_IS_SRGB?.81:.61));
    float eave=exp(-max(0.,12.-y)*2.65);
    float band=exp(-abs(y-(a<b?6.72:4.89))*4.1);
    float damp=1.-smoothstep(2.,3.59+age,y);
    vec3 tint=upper?vec3(.994,.777,.692):vec3(1.,.844,.825);
    if(!OUTPUT_IS_SRGB)tint*=tint;
    vec3 finish=base*tint*(1.+age-.21*eave-.19*band-.20*damp);
    ALBEDO=mix(base,finish,mask);
    ROUGHNESS=.85;
    SPECULAR=.21;
}
"""
var source:MeshInstance3D
var layers=[]

func setup(world):
 if is_instance_valid(detail):return
 source=world.get_node_or_null("City/Katedralna 4 D88B")
 if not source or source.mesh.get_surface_count()!=35:return
 if source.mesh.surface_get_material(9).resource_name!="sign62 efes":return
 var shader=Shader.new()
 shader.code=STUCCO
 for i in [0,11]:
  var original=source.mesh.surface_get_material(i)
  var plaster=ShaderMaterial.new()
  plaster.shader=shader
  plaster.set_shader_parameter("upper",i==11)
  plaster.set_shader_parameter("plaster",original.albedo_texture)
  layers.append([i,null,plaster])
 # Use the original texture and lettering. Improve oblique readability.
 var sign=source.mesh.surface_get_material(9).duplicate()
 sign.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 sign.albedo_color=Color(.98,.803,.747)
 sign.roughness=.565
 layers.append([9,null,sign])
 var mesh=ArrayMesh.new()
 var lime=finish(.845,.0)
 begin(lime)
 basis=SHORT
 arches()
 window_heads()
 basis=LONG
 square_wing()
 batch.commit(mesh)
 glow=finish(.492,.173)
 glow.emission_enabled=true
 glow.emission=Color("#ee9349")
 glow.emission_operator=BaseMaterial3D.EMISSION_OP_MULTIPLY
 glow.emission_energy_multiplier=0.
 begin(glow)
 signs()
 batch.commit(mesh)
 batch=null
 detail=MeshInstance3D.new()
 detail.name="TW_Katedralna4"
 detail.mesh=mesh
 detail.hide()
 world.get_node("K63").add_child(detail)

func enable(active:bool):
 if not is_instance_valid(detail):return
 detail.visible=active
 for layer in layers:
  var current=source.get_surface_override_material(layer[0])
  if active and current!=layer[2]:
   layer[1]=current
   source.set_surface_override_material(layer[0],layer[2])
  elif not active and current==layer[2]:
   source.set_surface_override_material(layer[0],layer[1])

func light(blue,dark):
 if glow:glow.emission_energy_multiplier=.205*maxf(blue,dark)

func skirting(x,width,top):
 var courses=ceili((top-1.715)/.215)
 var h=(top-1.715)/courses
 for i in courses:
  tile(x,1.715+(i+.5)*h,width,h-.006,-.012,.076,.008,PLINTH*(.865+.102*sin(i+x)))
 tile(x,top+.035,width,.079,-.008,.111,.011,MORTAR)

func arches():
 # Low terracotta cladding terminates on each of the stone jambs.
 for interval in [[.002,.613],[1.834,2.593],[3.81,4.569],[5.789,6.277]]:
  skirting((interval[0]+interval[1])*.5,interval[1]-interval[0],3.071)
 # Retain the original .555 m semicircles. The new archivolt begins
 # beyond the existing limestone trim, leaving the full reveal clear.
 for x in [1.224,3.202,5.18]:
  for side in [-1.,1.]:
   tile(x+.641*side,4.198,.071,2.14,-.005,.074,.009,IVORY)
   tile(x+.649*side,5.23,.143,.088,-.005,.118,.008,IVORY)
   tile(x+.649*side,3.15,.122,.103,-.005,.105,.009,IVORY)
  var rise=Vector3(x,5.261,0.)
  for i in 28:
   var a=Vector3(cos(PI*i/28.),sin(PI*i/28.),0.)
   var b=Vector3(cos(PI*(i+1)/28.),sin(PI*(i+1)/28.),0.)
   var section=[Vector2(.613,-.007),Vector2(.613,.063),Vector2(.638,.09),Vector2(.677,.087),Vector2(.696,-.008)]
   for j in 4:
    var s=section[j]
    var t=section[j+1]
    var lo=rise+Vector3.BACK*s.y
    var hi=rise+Vector3.BACK*t.y
    quad(lo+a*s.x,hi+a*t.x,hi+b*t.x,lo+b*s.x,IVORY*[.68,.94,1.,.77][j])
 tile(3.139,7.097,6.28,.129,-.006,.169,.018,IVORY)
 tile(3.139,11.829,6.28,.135,-.005,.202,.019,IVORY)
 tile(3.139,11.977,6.28,.089,-.007,.268,.012,MORTAR)

func window_heads():
 for x in [1.318,2.888,4.144,5.462]:
  tile(x,11.408,1.185,.118,-.009,.231,.016,IVORY)
  tile(x,11.481,1.211,.045,.009,.265,.008,MORTAR)
  tile(x,7.32,1.109,.089,-.009,.191,.011,IVORY)
  for s in [-1.,1.]:
   tile(x+.524*s,7.565,.081,.372,-.013,.216,.009,IVORY)
 # Raised salmon-coloured piers follow the free spaces between frames.
 for row in [[.355,.575],[2.104,.346]]:
  pier(row[0],row[1],7.177)

func pier(x,w,low):
 tile(x,(low+11.788)*.5,w,11.788-low,-.012,.107,.016,PINK)
 tile(x,low+.105,w+.051,.184,-.011,.168,.017,MORTAR)
 tile(x,low+.228,w+.067,.072,-.009,.185,.011,IVORY)
 tile(x,11.644,w+.037,.172,-.009,.158,.018,MORTAR)
 tile(x,11.756,w+.092,.071,-.009,.203,.01,IVORY)

func square_wing():
 # Tall casements above the plinth windows are original, including the
 # room layer. Their seven centres form one single bay and three pairs.
 for r in [[.002,.938],[1.01,2.972],[3.999,5.046],[5.105,7.318],[7.388,8.435],[8.506,10.957],[11.03,11.72]]:
  skirting(-(r[0]+r[1])*.5,r[1]-r[0],2.485)
 for r in [[.996,2.989],[5.10,7.327],[8.5,10.96]]:
  var x=-(r[0]+r[1])*.5
  tile(x,2.571,r[1]-r[0]+.117,.089,-.034,.149,.011,IVORY)
 for r in [[.41,1.582],[2.274,4.631],[5.287,7.679],[8.441,10.774]]:
  var x=-(r[0]+r[1])*.5
  var w=r[1]-r[0]
  tile(x,8.197,w+.041,.151,-.009,.147,.014,IVORY*.81)
  tile(x,8.712,w+.019,.103,-.009,.197,.012,IVORY)
  tile(x,9.061,w-.244,.104,.126,.184,.011,MORTAR)
  tile(x,11.728,w+.095,.106,-.009,.245,.016,IVORY)
  for s in [-1.,1.]:
   tile(x+s*(w*.5-.062),8.948,.094,.34,-.009,.203,.011,IVORY)
 for r in [[.194,.291],[1.927,.523],[4.961,.485],[8.059,.541],[11.249,.724]]:
  pier(-r[0],r[1],8.662)
 tile(-5.862,8.416,11.724,.217,-.008,.226,.018,IVORY)
 tile(-5.862,8.561,11.724,.082,-.007,.307,.016,MORTAR)
 tile(-5.862,11.875,11.724,.125,-.006,.206,.014,IVORY)
 tile(-5.862,11.988,11.724,.069,-.009,.243,.012,MORTAR)

func roundel(x,y,r,z,tint):
 var p=Vector3(x,y,z)
 for k in 32:
  var a=Vector3(cos(TAU*k/32.),sin(TAU*k/32.),0.)*r
  var b=Vector3(cos(TAU*(k+1)/32.),sin(TAU*(k+1)/32.),0.)*r
  batch.set_normal(basis.basis.z)
  batch.set_color(tint)
  for q in [p,p+a,p+b]:
   batch.set_uv(Vector2(q.x,q.y))
   batch.add_vertex(basis*q)

func signs():
 basis=SHORT
 # Frame the existing lettering on surface 9 without a second sign.
 for x in [.789,5.363]:tile(x,6.495,.052,.538,-.007,.132,.007,SHALE)
 tile(3.076,6.219,4.631,.058,-.003,.128,.008,SHALE)
 tile(3.076,6.762,4.631,.032,.124,.166,.006,SHALE)
 # Small black address plaque below the shop sign, with a brass 4.
 tile(3.202,6.061,.841,.192,-.011,.099,.009,IRON)
 tile(3.239,6.061,.022,.129,.072,.118,.002,LED)
 tile(3.199,6.047,.139,.017,.089,.123,.002,LED)
 tile(3.149,6.091,.02,.081,.087,.119,.002,LED)
 for x in [2.841,3.564]:roundel(x,6.06,.013,.105,TRIM)
 basis=LONG
 # The small circular projecting emblem occupies the blind pier between
 # the first sash and the first double sash, clear of the glass.
 var x=-1.928
 var y=6.757
 var p=Vector3(x,y,.173)
 for k in 32:
  var a=Vector3(cos(TAU*k/32.),sin(TAU*k/32.),0.)*.328
  var b=Vector3(cos(TAU*(k+1)/32.),sin(TAU*(k+1)/32.),0.)*.328
  var inner=p-Vector3.BACK*.179
  quad(inner+a,inner+b,p+b,p+a,SHALE)
 roundel(x,y,.328,.173,SHALE)
 roundel(x,y,.302,.179,TRIM)
 roundel(x,y,.283,.185,ENAMEL)
 roundel(x,y,.247,.19,IRON)
 tile(x,y,.014,.429,.186,.202,.002,LED)
 for k in 6:
  tile(x,y+.13-.048*k,.211-.017*k,.046,.191,.211,.005,TRIM if k%2==0 else OXIDE)
 tile(x,y-.162,.196,.016,.195,.214,.003,LED)
