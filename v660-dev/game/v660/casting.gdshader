shader_type spatial;
uniform sampler2D powder:filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
 vec2 uv=vec2(local.x+.572*local.z,local.y+.311*local.z);
 vec4 mottle=texture(powder,uv*4.86);
 vec4 grain=texture(powder,uv*12.7);
 float oxid=smoothstep(.32,.68,.67*mottle.a+.33*grain.b);
 vec3 bronze=pow(COLOR.rgb,vec3(2.2));
 vec3 patina=vec3(.045,.109,.089)*clamp(7.5*bronze.g,0.,1.);
 ALBEDO=mix(bronze,patina,.63*oxid)*(.68+.69*grain.a);
 METALLIC=.61-.297*oxid;
 ROUGHNESS=.45+.21*oxid+.19*grain.a;
 NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*MODEL_NORMAL_MATRIX*((grain.rgb-.5)*.51+(mottle.rgb-.5)*.232));
}
