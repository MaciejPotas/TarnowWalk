shader_type spatial;
render_mode cull_disabled;
uniform sampler2D powder:filter_linear_mipmap_anisotropic,repeat_enable;
varying vec3 world;
varying vec3 normal_world;
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 normal_world=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
 vec2 horizontal=normal_world.xz;
 vec2 tangent=length(horizontal)>.27 ? normalize(vec2(horizontal.y,-horizontal.x)) : vec2(1.,0.);
 vec2 uv=vec2(dot(tangent,world.xz),abs(normal_world.y)>.9?world.z:world.y);
 vec4 soil=texture(powder,uv/2.8);
 vec4 pores=texture(powder,uv*.86);
 vec2 dims=vec2(.616,.302);
 vec2 scaled=(uv+(pores.xy-.5)*.0034)/dims;
 scaled.x+=mod(floor(scaled.y),2.)*.5;
 vec2 key=floor(scaled);
 float tone=fract(sin(dot(mod(key,vec2(89.,197.)),vec2(51.301,83.228)))*19817.);
 vec2 border=(.5-abs(fract(scaled)-.5))*dims;
 vec2 aa=clamp(fwidth(uv),vec2(.0001),vec2(.12));
 vec2 tile=smoothstep(vec2(.003)-aa*.5,vec2(.012)+aa*.5,border);
 float joint=mix(tile.x*tile.y,.937,smoothstep(.03,.126,max(aa.x,aa.y)));
 float mottling=mix(.88,1.08,tone);
 vec3 stone=vec3(.265,.221,.173)*mottling*(.62+.51*soil.a+.28*pores.a);
 ALBEDO=mix(vec3(.114,.098,.087),stone,joint);
 ROUGHNESS=.855+.092*pores.r;
 SPECULAR=.242;
}