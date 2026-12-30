shader_type spatial;
render_mode cull_disabled;
uniform sampler2D powder:filter_linear_mipmap_anisotropic,repeat_enable;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
uniform bool diag_normal_off=false;
void fragment(){
 vec2 basis=vec2(dot(world.xz,vec2(.827,.739)),world.y);
 vec4 a=texture(powder,basis*1.93);
 vec4 b=texture(powder,vec2(world.x-world.z,world.y)*.783);
 vec3 dust=vec3(.23,.18,.118)*smoothstep(.72,.86,b.a);
 vec3 stone=COLOR.rgb*(.32+.94*a.a+.35*b.a)+dust;
 ALBEDO=stone;
 ROUGHNESS=.784+.20*b.a;
 SPECULAR=.143;
 if(!diag_normal_off) NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3((a.rg-.5)*.51,(b.b-.5)*.32));
}
