extends RefCounted

# DC6D has a single surface for all twelve upper windows. Keep the
# reveal, original glass and UV2-addressed rooms in their source positions.
const TARGOWA=Transform3D(Basis(Vector3(.903669,0,-.428232),Vector3.UP,Vector3(-.428232,0,-.903669)),Vector3(34,0,-9.760))
const TIMBER=10
var node:MeshInstance3D
var original:Mesh
var fitted:ArrayMesh
var finish:ShaderMaterial
var previous:Material
var lintels=0
var mullions=0

const OAK="""
shader_type spatial;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    vec2 p=wp.xz-vec2(34.,-9.76);
    float s=dot(p,vec2(.903669,-.428232));
    float z=dot(p,vec2(-.428232,-.903669));
    float y=wp.y-(wp.y>11.?12.220:7.104);
    float rail=abs(y-2.288);
    float axis=min(min(abs(s-1.811),abs(s-4.537)),min(abs(s-7.35),abs(s-10.322)));
    axis=min(axis,min(abs(s-13.153),abs(s-15.808)));
    bool horizontal=rail<.069 || y<.11 || y>3.048;
    vec2 grain=horizontal?vec2(y,s):vec2(s,y);
    float pitch=grain.x*277.+sin(grain.y*5.+grain.x*3.)*1.14;
    float fine=sin(pitch)*(1.-smoothstep(.42,3.,fwidth(pitch)));
    float value=.94+.055*fine+.051*cos(s*3.1+wp.y*.75);
    float edge=1.-smoothstep(.02,.136,z+.226);
    float top=smoothstep(2.48,3.16,y);
    float lip=(1.-smoothstep(.04,.19,2.29-y))*step(y,2.244);
    float side=smoothstep(.745,.86,axis);
    // Narrow shadow inside the stone rebate and a bevel picking up sky
    // across the oak transom. Fade the bead past a one-pixel footprint.
    float aa=max(fwidth(y),.001);
    float bead=(1.-smoothstep(.006,.009+aa,abs(rail-.033)))*(1.-smoothstep(.017,.062,aa));
    float occ=clamp(.26*edge+.47*top+.31*lip+.28*side,.0,.82);
    vec3 oak=mix(vec3(.68,.468,.292),vec3(.85,.687,.467),smoothstep(.022,.056,rail)*.47);
    oak*=1.+.21*bead*sign(y-2.288);
    // A dark varnished return, with a narrow polished edge on the bead.
    vec2 beam=(vec2(s,y)-vec2(10.49,-.77))*vec2(.231,.293);
    float oil_patch=exp(-dot(beam,beam))*(1.-step(11.,wp.y));
    oak*=vec3(.684,.727,.82)*(.978-.202*oil_patch+.107*bead);
    ALBEDO=(OUTPUT_IS_SRGB?oak:pow(oak,vec3(2.2)))*value*(1.-occ);
    SPECULAR=.29;
    ROUGHNESS=.49+.18*edge+.06*fine;
    AO=1.-occ;
    AO_LIGHT_AFFECT=.7;
}
"""

func setup(world):
 node=world.get_node("City/Targowa 1 DC6D")
 original=node.mesh
 if original.get_surface_count()<=TIMBER or original.surface_get_material(TIMBER).resource_name!="ivory joinery":return
 var to_bay=TARGOWA.affine_inverse()*node.global_transform
 var from_bay=to_bay.affine_inverse()
 var mesh=ArrayMesh.new()
 for i in original.get_surface_count():
  var data=original.surface_get_arrays(i)
  if i==TIMBER:
   var vertices=data[Mesh.ARRAY_VERTEX]
   for j in vertices.size():
    var local=to_bay*vertices[j]
    var top=local.y>11.
    var rail=14.5075 if top else 9.3925
    # Lower the upper endpoint of each centre post into the underside
    # of the transom. Leave the two jambs running up to the head.
    if absf(local.y-(15.265 if top else 10.149))<.002:
     local.y=rail-.041
     mullions+=1
    elif absf(local.y-rail)<.032:
     local.y=rail+.053*signf(local.y-rail)
     lintels+=1
    else:continue
    vertices[j]=from_bay*local
   data[Mesh.ARRAY_VERTEX]=vertices
  mesh.add_surface_from_arrays(original.surface_get_primitive_type(i),data)
  mesh.surface_set_material(i,original.surface_get_material(i))
  mesh.surface_set_name(i,original.surface_get_name(i))
 if mullions!=144 or lintels!=288:return
 finish=ShaderMaterial.new()
 finish.shader=Shader.new()
 finish.shader.code=OAK
 fitted=mesh

func enable(active:bool):
 if not fitted:return
 var target=fitted if active else original
 if node.mesh==target:return
 var overrides=[]
 for i in node.mesh.get_surface_count():overrides.append(node.get_surface_override_material(i))
 if active:previous=overrides[TIMBER]
 node.mesh=target
 overrides[TIMBER]=finish if active else previous
 for i in overrides.size():
  node.set_surface_override_material(i,overrides[i])
