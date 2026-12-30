shader_type spatial;
render_mode cull_disabled;
uniform sampler2D pattern:filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 world_p;
varying vec3 norm;
void vertex(){
 world_p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 norm=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
uniform bool diag_normal_off=false;
void fragment(){
 vec2 uv=vec2(dot(world_p,vec3(norm.z,0.,-norm.x)),world_p.y);
 vec4 mineral=texture(pattern,uv/3.2);
 vec4 streak=texture(pattern,uv*vec2(.117,.031));
 float mold=smoothstep(.42,.718,streak.a*.629+mineral.b*.256+mineral.a*.275);
 float basal=1.-smoothstep(.6,6.53,world_p.y);
 vec3 stain=mix(vec3(.368,.299,.253),vec3(.113,.102,.091),mold*.87+.13*basal);
 ALBEDO=stain*(.618+.76*mineral.a);
 ROUGHNESS=.839+.149*mineral.a;
 if(!diag_normal_off) NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(mineral.r-.5,mineral.g-.5,0.)*.132);
}