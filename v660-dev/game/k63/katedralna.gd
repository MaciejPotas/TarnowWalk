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
    float eave=exp(-max(0.,10.65-y)*2.65);
    float band=exp(-abs(y-(a<b?6.72:4.16))*4.1);
    float damp=1.-smoothstep(2.,3.59+age,y);
    vec3 tint=upper?vec3(.994,.777,.692):vec3(1.,.844,.825);
    if(!OUTPUT_IS_SRGB)tint*=tint;
    vec3 finish=base*tint*(1.+age-.21*eave-.114*band-.20*damp);
    ALBEDO=mix(base,finish,mask);
    ROUGHNESS=.85;
    SPECULAR=.21;
}
"""
var source:MeshInstance3D
var layers=[]

func setup(world,room=null):
 if is_instance_valid(detail):return
 source=world.get_node_or_null("City/Katedralna 4 D88B")
 if not source or source.mesh.get_surface_count()!=35:return
 if source.mesh.surface_get_material(9).resource_name!="sign62 efes":return
 if not room:return
 windows=room.find_child("Katedralna 4 D88B",true,false)
 if not windows:return
 shell=source.mesh
 rooms=windows.mesh
 fitted=fit_mesh(source,false)
 adjusted=fit_mesh(windows,true)
 fit_entry_collision(world)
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
 upper_wing()
 batch.commit(mesh)
 glow=finish(.492,.173)
 glow.emission_enabled=true
 glow.emission=Color("#ee9349")
 glow.emission_operator=BaseMaterial3D.EMISSION_OP_MULTIPLY
 glow.emission_energy_multiplier=0.
 begin(glow)
 signs()
 batch.commit(mesh)
 var lining=Shader.new()
 lining.code=ENTRY_FINISH
 reveal_material=ShaderMaterial.new()
 reveal_material.shader=lining
 reveal_material.set_shader_parameter("mineral",source.mesh.surface_get_material(0).albedo_texture)
 begin(reveal_material)
 entrance()
 inner_lining()
 batch.commit(mesh)
 batch=null
 detail=MeshInstance3D.new()
 detail.name="TW_Katedralna4"
 detail.mesh=mesh
 detail.hide()
 world.get_node("K63").add_child(detail)

func enable(active:bool):
 if not is_instance_valid(detail):return
 if cut and is_instance_valid(barrier):
  var shape=cut if active else whole
  if barrier.shape!=shape:barrier.shape=shape
 swap_mesh(source,fitted if active else shell)
 swap_mesh(windows,adjusted if active else rooms)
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
 if reveal_material:
  var glazing=windows.get_active_material(0)
  var lit=windows.is_visible_in_tree() and glazing is ShaderMaterial and glazing.get_shader_parameter("winter_glass") and roundi(glazing.get_shader_parameter("density")*100.)>=24
  reveal_material.set_shader_parameter("room_light",blue if lit else 0.)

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
 for x in NEW_AXIS:
  if x!=NEW_AXIS[2]:
   var group=x==NEW_AXIS[1]
   var center=3.206 if group else x
   var w=2.363 if group else 1.185
   tile(center,11.408,w,.118,-.009,.231,.016,IVORY)
   tile(center,11.481,w+.026,.045,.009,.265,.008,MORTAR)
  tile(x,7.32,1.109,.089,-.009,.191,.011,IVORY)
  for s in [-1.,1.]:
   tile(x+.524*s,7.565,.081,.372,-.013,.216,.009,IVORY)
 # Raised salmon-coloured piers follow the free spaces between frames.
 for row in [[.252,.362],[1.857,.291],[4.555,.29],[6.06,.271]]:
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
 # Only the foot of the wall has a stone course. The plaster descends
 # to the squat basement openings, as on the approach past the benches.
 for r in [[.002,3.133],[4.023,11.72]]:
  tile(-(r[0]+r[1])*.5,1.928,r[1]-r[0],.461,-.011,.052,.009,MORTAR*.75)
 for x in [.996,2.861,4.045,5.873,7.093,9.027,10.187]:
  tile(-x,5.613,1.063,.093,-.012,.238,.011,IVORY*.76)
  tile(-x,7.991,1.038,.106,-.009,.143,.009,IVORY)
 for r in [[.996,2.989],[5.10,7.327],[8.5,10.96]]:
  var x=-(r[0]+r[1])*.5
  tile(x,2.539,r[1]-r[0]+.103,.122,-.034,.114,.009,MORTAR)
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
   q.y=floor_y(q.y,basis==SHORT)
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

# Coordinate changes are applied to the two coincident source meshes:
# static masonry/joinery and the addressable room surfaces. Preserve all
# original surfaces, indices, room IDs, UVs and independent lighting.
const DOOR_X=3.2019
const RECESS=.924
const OLD_AXIS=[1.318,2.888,4.144,5.462]
const NEW_AXIS=[1.097,2.617,3.795,5.315]
const OLD_SIDE=[2.626,4.746,5.036,5.185,5.678,7.927,8.606,9.248,11.497,12.036]
const NEW_SIDE=[2.363,3.478,4.229,4.382,4.727,6.658,7.108,7.62,9.825,10.686]
var shell:Mesh
var fitted:Mesh
var windows:MeshInstance3D
var rooms:Mesh
var adjusted:Mesh
var moved_panes=0

func floor_y(y:float,short:bool)->float:
 if y>=12.035:return y-1.35
 if short:
  if y<7.16:return y
  if y<=7.823:return remap(y,7.16,7.823,7.16,7.62)
  if y<11.175:return remap(y,7.823,11.175,7.62,9.825)
  return y-1.35
 if y<=2.056:return y
 if y<=2.626:return remap(y,2.056,2.626,2.056,NEW_SIDE[0])
 for i in range(1,OLD_SIDE.size()):
  if y<OLD_SIDE[i]:
   return remap(y,OLD_SIDE[i-1],OLD_SIDE[i],NEW_SIDE[i-1],NEW_SIDE[i])
 return y-1.35

func move_point(p:Vector3,surface:int)->Vector3:
 var a=SHORT.basis.transposed()*(p-CORNER)
 var b=LONG.basis.transposed()*(p-CORNER)
 var upper=p.y>7.16 and p.y<12.035
 # The back edges of the entrance cornice lie within the side wall's
 # tolerance at the shared corner. Keep its three courses horizontal.
 if surface==1 and absf(a.x)<.004 and p.y>6.70 and p.y<7.04:
  return p
 # Surface 11 has full-height piers. Their corner vertices lie at the
 # floor and roof lines, outside the shorter lintel and sill interval.
 var pier_vertex=surface==11 and absf(a.z)<.004 and p.y>=6.86 and p.y<12.20
 if (upper or pier_vertex) and a.x>.688 and a.x<6.082 and a.z>-.37 and a.z<.25:
  var id=0
  for i in range(1,4):
   if absf(a.x-OLD_AXIS[i])<absf(a.x-OLD_AXIS[id]):id=i
  p+=SHORT.basis.x*(NEW_AXIS[id]-OLD_AXIS[id])
  p.y=floor_y(p.y,true)
  return p
 # Lower both cornices, also taking down their shared roof vertices.
 if p.y>12.035 and p.y<12.4 and a.x>-.92 and a.x<6.56 and a.z> -12. and a.z<.48:
  p.y-=1.35
  return p
 if a.x>.566 and a.x<5.844 and a.z>-.546 and a.z<.082 and p.y>2.086 and p.y<5.906:
  var door=absf(a.x-DOOR_X)<.68
  if surface==1 and door and a.z<-.40:
   # Extend the actual limestone returns and the vault all the way
   # behind the door, keeping their outer edge flush with the plaster.
   return p-SHORT.basis.z*RECESS
  if surface in [-1,2,3,4,5,6,7,8]:
   if door:p-=SHORT.basis.z*RECESS
   var sill=2.617 if door else 2.824
   if p.y<5.26:p.y=remap(p.y,2.110754,5.260714,sill,5.260714)
   if surface==7:
    # Brass grip on the active leaf, small stops on the flanking sills.
    if door:
     p+=SHORT.basis.x*.17
     p.y+=.19
    else:p.y=2.86+.057*(p.y-3.54)
   return p
 # The plinth on the long wall has low basement windows. Keep the
 # narrow doorway at its original threshold, with 2.08 m clear height.
 # Surface 1 also carries a projecting cornice. Bring that shelf back
 # to a short drip above the door, not a third full-size storey.
 if -b.x>-.016 and -b.x<11.744 and b.z>-.624 and b.z<.37 and p.y<12.035:
  if absf(b.x)<.03 and absf(p.y-6.866)<.01:return p
  if surface==1 and p.y>=4.88 and p.y<=5.2:
   p-=LONG.basis.z*maxf(0.,b.z*.795)
   p.y=remap(p.y,4.89,5.185,4.19,4.26)
  elif -b.x>3.134 and -b.x<4.018 and p.y<4.82:
   p.y=remap(p.y,2.056,4.746,2.056,4.136)
  else:
   p.y=floor_y(p.y,false)
 return p

func fit_mesh(node:MeshInstance3D,room:bool)->ArrayMesh:
 var old=node.mesh
 var replacement=ArrayMesh.new()
 var transform=node.global_transform
 var inv=transform.affine_inverse()
 for i in old.get_surface_count():
  var data=old.surface_get_arrays(i)
  if i<=14 or i==23 or room:
   var vertices=data[Mesh.ARRAY_VERTEX]
   for j in vertices.size():
    var p=transform*vertices[j]
    var q=move_point(p,-1 if room else i)
    if p==q:continue
    vertices[j]=inv*q
    if room:moved_panes+=1
   data[Mesh.ARRAY_VERTEX]=vertices
  replacement.add_surface_from_arrays(old.surface_get_primitive_type(i),data)
  replacement.surface_set_material(i,old.surface_get_material(i))
  replacement.surface_set_name(i,old.surface_get_name(i))
 return replacement

func swap_mesh(node:MeshInstance3D,target:Mesh):
 if node.mesh==target:return
 var saved=[]
 for i in node.mesh.get_surface_count():saved.append(node.get_surface_override_material(i))
 node.mesh=target
 for i in saved.size():node.set_surface_override_material(i,saved[i])

# Apply the same height correction to the profiled plaster details.
func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color):
 if basis==ATTIC:
  super.quad(a,b,c,d,tint)
  return
 var short=basis==SHORT
 a.y=floor_y(a.y,short)
 b.y=floor_y(b.y,short)
 c.y=floor_y(c.y,short)
 d.y=floor_y(d.y,short)
 super.quad(a,b,c,d,tint)

# The lining, treads, threshold and pull have their own light response.
# Keep the original trim, stone arches, shell and collision hull intact.
const ENTRY_FINISH="""
shader_type spatial;
uniform float room_light=0.;
uniform sampler2D mineral : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 local_entry;
void vertex(){
    vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    vec2 p=world.xz-vec2(59.455,-32.258);
    local_entry=vec3(dot(p,vec2(.909492,-.415722))-3.2019,world.y,
                     dot(p,vec2(.415722,.909492)));
}
void fragment(){
    vec3 p=local_entry;
    float x=abs(p.x);
    float depth=clamp(p.z,0.,1.05);
    // Only the curved lining has a zero tag. Do not select by height:
    // the side walls overlap the stepped treads and door frame.
    float vault=1.-step(.05,COLOR.a);
    // Let each tread cast a shallow contact shadow ahead of its nose.
    float tread=2.113+.168*(smoothstep(.078,.175,p.z)
        +smoothstep(.346,.443,p.z)+smoothstep(.614,.711,p.z));
    float u=p.z+.118*p.x;
    float grain=texture(mineral,vec2(.829*u,.311*(p.y+p.x*.87))).r;
    float rough=texture(mineral,vec2(2.07*p.x+1.23*p.z,1.717*(p.y-p.z))).g;
    float mottling=(grain+rough)*.5-(OUTPUT_IS_SRGB?.816:.631);
    // Cold ambient light at the mouth, shaded by the return and lintel.
    float fold=1.-smoothstep(.0,.204,p.y-tread);
    float bevel=smoothstep(.002,.063,p.z);
    float attenuation=.96-.46*smoothstep(.015,.982,depth);
    attenuation-=.13*exp(-abs(p.y-5.47)*1.5);
    float contact=1.-.44*fold;
    float stain=.75+.25*smoothstep(2.341,3.575+grain*.25,p.y);
    float damp=mix(1.,stain,bevel);
    float relief=1.+.536*mottling-.064*exp(-abs(p.z-.958)*27.);
    vec3 base=COLOR.rgb;
    vec3 mineral_tint=vec3(.981,.931,.805);
    vec3 stone=base*mineral_tint*attenuation*contact*relief*damp;
    float spill=exp(-2.39*abs(1.043-p.z))*smoothstep(2.19,3.715,p.y)
        *(1.-.76*smoothstep(4.332,5.718,p.y));
    float baffle=1.-.253*exp(-21.*abs(p.y-4.91));
    float block=1.-.79*smoothstep(.845,1.037,depth);
    vec3 return_light=vec3(.433,.208,.073)*spill*baffle*block*relief;
    float step_light=exp(-1.6*abs(1.-p.z))*(.537+.463*(1.-smoothstep(.311,.536,x)));
    float sill=1.-smoothstep(.0,.139,abs(p.y-2.836));
    float brass=step(.42,COLOR.r)*step(COLOR.g,.59)*step(COLOR.b,.24);
    float pull=(1.-smoothstep(.035,.058,abs(p.x+.131)))*step(.881,p.z)*step(p.z,.966)
        *step(3.47,p.y)*step(p.y,3.897);
    float metal=max(pull,brass);
    vec3 normal_world=normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz);
    vec3 gaze=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz);
    vec3 direction=reflect(-gaze,normal_world);
    float glint=exp(-62.*pow(abs(direction.y-.193),2.));
    float lip=abs(dot(normal_world,vec3(.909492,.0,-.415722)));
    float chip=1.-.17*smoothstep(.425,.547,x);
    float dark_step=1.-.35*smoothstep(.477,.548,x);
    vec3 oak=base*(1.+.304*mottling);
    vec3 glow=vec3(.0);
    if(p.y<2.622 && x<.563){
        oak*=dark_step*chip;
        glow=vec3(.183,.091,.031)*step_light*(.363+.637*max(.0,normal_world.y));
    }else if(x>1.2){
        glow=vec3(.089,.046,.023)*sill*(.25+.75*max(.0,normal_world.y));
    }else{
        glow=vec3(.094,.042,.016)*(.54+.46*exp(-abs(p.y-3.68)*2.1));
    }
    glow+=metal*vec3(.245,.126,.048)*(.573+.632*glint+.93*lip);
    // Patinated centre of the pull. A narrow bright arris survives
    // grazing views, while the broad face silhouettes against the room.
    float arris=smoothstep(.78,.97,lip);
    glow*=1.-pull*(.84-.68*arris);
    oak*=1.-pull*(.42-.35*arris);
    ALBEDO=mix(oak,stone,vault);
    EMISSION=mix(glow,return_light,vault)*room_light*(OUTPUT_IS_SRGB?1.:.52);
    ROUGHNESS=mix(.845,.288,metal);
    METALLIC=.37*metal;
    SPECULAR=.267+.332*metal;
}
"""
var reveal_material:ShaderMaterial

# A thin dressed lining on the original limestone, up to 16 mm thick.
# The opening stays clear. Its top follows the measured .555 m semicircle.
func inner_lining():
 var profile=[Vector2(.555,.001),Vector2(.539,-.024),Vector2(.539,-.955),Vector2(.543,-1.004)]
 for i in range(1,profile.size()):
  var f=profile[i-1]
  var b=profile[i]
  var base=IVORY*(1.09 if i==1 else (1. if i==2 else .67))
  base.a=0. # Opaque shader, use the spare vertex channel for the lining.
  var origin=Vector3(DOOR_X,5.261,0.)
  for sign_x in [-1.,1.]:
   var rear=origin+Vector3(b.x*sign_x,0.,b.y)
   var front=origin+Vector3(f.x*sign_x,0.,f.y)
   var down=Vector3.DOWN*3.189
   if sign_x>0.:quad(rear+down,front+down,front,rear,base)
   else:quad(front+down,rear+down,rear,front,base)
  for k in 36:
   var a=Vector3(cos(PI*k/36.),sin(PI*k/36.),0.)
   var h=Vector3(cos(PI*(k+1)/36.),sin(PI*(k+1)/36.),0.)
   var rear=origin+Vector3.BACK*b.y
   var front=origin+Vector3.BACK*f.y
   quad(rear+b.x*a,front+f.x*a,front+f.x*h,rear+b.x*h,base)

func entrance():
 basis=SHORT
 # Four stone treads, entirely inside the original building line apart
 # from the first nosing. No new obstacle in the public walking path.
 for j in 4:
  var top=2.113+.168*j
  var nose=.074-.268*j
  var back=nose-(.391 if j==3 else .279)
  tile(DOOR_X,top-.123,1.116,.229,back,nose,.006,PLINTH*.78)
  tile(DOOR_X,top-.018,1.116,.036,back-.008,nose+.019,.006,IVORY*.77)
  for k in 2:
   tile(DOOR_X,top-.051-.044*k,1.069,.012,nose-.006,nose+.006,.003,MORTAR)
 for side in [-1.,1.]:
  tile(DOOR_X+side*.499,3.922,.097,2.637,-1.152,-.997,.013,OAK)
  tile(DOOR_X+side*.452,3.929,.015,2.592,-1.037,-.985,.004,TRIM)
  var x=DOOR_X+side*.236
  tile(x,2.988,.446,.754,-1.126,-1.012,.012,OAK)
  tile(x,2.983,.389,.639,-1.032,-.999,.015,OXIDE*.49)
  tile(x,2.983,.342,.572,-1.002,-.982,.013,OAK)
  tile(x,3.345,.455,.047,-1.039,-.981,.008,TRIM)
 tile(DOOR_X,2.695,.982,.123,-1.01,-.967,.006,MORTAR)
 tile(DOOR_X,3.93,.061,2.61,-1.091,-.995,.008,OAK)
 tile(DOOR_X,4.916,1.025,.087,-1.123,-.98,.011,OAK)
 tile(DOOR_X,4.878,1.006,.016,-1.012,-.975,.004,TRIM)
 # Bronze pull on the right-hand stile, with a pair of projecting
 # bosses and a lock below. The glazing remains visible between them.
 for y in [3.515,3.848]:
  tile(DOOR_X-.131,y,.083,.061,-1.111,-.914,.011,TRIM)
  roundel(DOOR_X-.131,y,.034,-.91,LED)
 tile(DOOR_X-.131,3.682,.041,.354,-.973,-.895,.011,TRIM)
 roundel(DOOR_X-.131,3.43,.032,-.982,TRIM)
 for x in [1.224,5.18]:
  tile(x,2.475,1.104,.724,-.265,-.04,.012,PLINTH)
  tile(x,2.475,.989,.581,-.063,-.022,.013,MORTAR)
  tile(x,2.475,.938,.537,-.026,-.011,.005,PLINTH)
  tile(x,2.814,1.14,.075,-.188,.079,.011,IVORY)
  tile(x,3.61,1.074,.042,-.16,-.075,.006,OAK)
  tile(x,3.582,1.064,.015,-.085,-.067,.003,TRIM)

# Only the shop threshold is accessible. Keep all other wall triangles
# in source order and close the recess at the inset oak and glass leaf.
const PORTAL=preload("res://k63/portals.gd")
var barrier:CollisionShape3D
var whole:ConcavePolygonShape3D
var cut:ConcavePolygonShape3D

func fit_entry_collision(world):
 barrier=world.get_node_or_null("City/District walls/CollisionShape3D")
 if not barrier or not barrier.shape is ConcavePolygonShape3D:return
 whole=barrier.shape
 var faces=whole.get_faces()
 var result=PackedVector3Array()
 var local=SHORT.affine_inverse()*barrier.global_transform
 var tr=local.affine_inverse()
 var l=DOOR_X-.54
 var r=DOOR_X+.54
 var count=0
 for k in range(0,faces.size(),3):
  var a=local*faces[k]
  var b=local*faces[k+1]
  var c=local*faces[k+2]
  if maxf(absf(a.z),maxf(absf(b.z),absf(c.z)))<.009 and minf(a.x,minf(b.x,c.x))<r and maxf(a.x,maxf(b.x,c.x))>l and minf(a.y,minf(b.y,c.y))<5.24:
   count+=1
   var poly=[a,b,c]
   PORTAL.emit(result,PORTAL.part(poly,0,l,true),tr)
   PORTAL.emit(result,PORTAL.part(poly,0,r,false),tr)
   var middle=PORTAL.part(PORTAL.part(poly,0,l,false),0,r,true)
   PORTAL.emit(result,PORTAL.part(middle,1,5.24,false),tr)
  else:
   result.append(faces[k])
   result.append(faces[k+1])
   result.append(faces[k+2])
 if count!=2:
  push_error("Unexpected Katedralna threshold, preserving original collision")
  return
 var back=-1.008
 var rear=Vector3(l,1.51,back)
 var h=Vector3.UP*3.73
 var w=Vector3.RIGHT*(r-l)
 var face=Vector3.BACK*(-back+.001)
 PORTAL.emit(result,[rear,rear+w,rear+w+h,rear+h],tr)
 PORTAL.emit(result,[rear,rear+h,rear+h+face,rear+face],tr)
 PORTAL.emit(result,[rear+w,rear+w+face,rear+w+face+h,rear+w+h],tr)
 PORTAL.emit(result,[rear+h,rear+w+h,rear+w+h+face,rear+h+face],tr)
 # Smooth, shallow collision follows the nosings for the player's
 # capsule. The lip meets the inclined paving below its surface.
 var toe=Vector3(l,1.854,.44)
 var landing=Vector3(l,2.617,-.73)
 var sill=Vector3(l,2.617,back)
 PORTAL.emit(result,[toe,toe+w,landing+w,landing],tr)
 PORTAL.emit(result,[landing,landing+w,sill+w,sill],tr)
 cut=whole.duplicate()
 cut.set_faces(result)

# The taller part of the same parcel is hidden behind the lower copper
# pitch. Surface 17, triangles 86 and 87, form its blank 11.71 m wall.
# Keep that wall as the back of the rebates, with new plaster piers and
# sashes in front. The hipped roof is surface 23 triangle 5. All points
# are in its own local frame, independent of the two lower storeys.
const ATTIC=Transform3D(Basis(Vector3(-.384312,0,-.923203),Vector3.UP,Vector3(-.923203,0,.384312)),Vector3(64.525,0,-34.578))
const ATTIC_CENTRES=[.688,2.407,4.393,6.085,7.68,9.373,10.991]
const OCHRE=Color(.86,.669,.401)
const MAHOGANY=Color(.206,.092,.057)
const TIN=Color(.215,.15,.123)

func upper_wing():
 basis=ATTIC
 var left=0.
 var i=0
 for u in ATTIC_CENTRES:
  var end=u-.428
  tile(-(left+end)*.5,14.074,end-left,2.747,-.013,.191,.003,OCHRE*(.98+.018*sin(i)))
  var x=-u
  tile(x,12.922,.858,.444,-.012,.191,.003,OCHRE)
  tile(x,15.196,.858,.504,-.012,.191,.003,OCHRE*.93)
  # Recessed paired casements. Their glass catches cool sky above the
  # eaves. They have no room IDs. Existing addressable panes stay intact.
  for side in [-1.,1.]:
   var sky=Color(.373,.432,.529)*(.918+.141*sin(i*1.72+side*.4))
   var cx=x+side*.190
   var a=Vector3(cx-.167,13.191,.023)
   var b=a+Vector3.RIGHT*.334
   quad(a,b,b+Vector3.UP*1.718,a+Vector3.UP*1.718,sky)
   tile(x+.399*side,14.044,.067,1.811,.005,.112,.006,MAHOGANY)
   tile(x+.473*side,14.046,.094,1.927,.157,.239,.01,IVORY)
  tile(x,14.044,.056,1.811,.004,.098,.005,MAHOGANY)
  for y in [13.169,14.921]:tile(x,y,.856,.068,.007,.117,.006,MAHOGANY)
  tile(x,15.011,1.075,.114,.166,.257,.01,IVORY)
  tile(x,13.116,1.113,.081,.017,.314,.009,MORTAR)
  left=u+.428
  i+=1
 tile(-(left+11.709)*.5,14.074,11.709-left,2.747,-.013,.191,.003,OCHRE)
 tile(-5.854,15.346,11.717,.151,-.025,.249,.012,IVORY*.77)
 tile(-5.854,15.459,11.767,.107,-.013,.319,.013,IVORY)
 tile(-5.854,15.55,11.772,.108,-.073,.364,.017,TIN)
 hip_details()

# Measured roof triangle, estimated folds, two prominent brick stacks
# and a smaller vent from the Hotel Gal photograph. Keep the existing
# material on the slope, including any seasonal coating.
func hip_details():
 var a=Vector3(5.312,16.236,-1.55)
 var b=Vector3(-11.657,16.296,-1.462)
 var ridge=Vector3(-2.208,21.936,-9.598)
 var up=(ridge-a).cross(b-a).normalized()
 for k in range(1,32):
  var foot=a.lerp(b,k/32.)
  var r=(foot.x-a.x)/(ridge.x-a.x) if foot.x>ridge.x else (foot.x-b.x)/(ridge.x-b.x)
  var head=foot+Vector3(0.,5.668,-8.094)*r
  head.y=15.18623-.007187*head.x-.701532*head.z
  var w=Vector3.RIGHT*.019
  quad(foot-w,foot+w+up*.041,head+w+up*.041,head-w,TIN)
  quad(foot+w+up*.041,foot+w*2.,head+w*2.,head+w+up*.041,OXIDE*.85)
 for row in [[-1.42,-7.42,22.415,1.005,.703],[-5.003,-6.021,21.387,1.067,.719],[-.478,-7.073,21.829,.442,.845]]:
  var x=row[0]
  var z=row[1]
  var top=row[2]
  var w=row[3]
  var d=row[4]
  var low=15.18623-.007187*x-.701532*z-.42
  var red=Color(.495,.19,.102)
  palace_course(x,z,w,d,low,top-.116,red)
  palace_course(x,z,w+.071,d+.061,top-.385,top-.294,red*.765)
  palace_course(x,z,w+.141,d+.123,top-.203,top-.062,red*1.15)
  palace_course(x,z,w+.172,d+.163,top-.066,top,TIN)
  palace_course(x,z,w*.74,d*.68,top,top+.036,IRON)
