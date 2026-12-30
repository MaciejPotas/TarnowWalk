shader_type spatial;
render_mode cull_disabled;
uniform sampler2D powder:filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint:source_color=vec3(.923,.858,.728);
uniform float sill=6.47;
uniform bool hall_finish=false;
varying vec3 wp;
varying vec3 wn;
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
uniform bool diag_normal_off=false;
void fragment(){
 vec3 n=normalize(wn);
 vec2 tangent=length(n.xz)>.05?normalize(vec2(n.z,-n.x)):vec2(1.,0.);
 vec2 uv=vec2(dot(tangent,wp.xz),abs(n.y)>.9?wp.z:wp.y);
 vec4 patina=texture(powder,uv/4.24);
 vec4 pores=texture(powder,uv/.79);
 vec4 streak=texture(powder,uv*vec2(1.46,.126));
 float damp=1.-smoothstep(.08,.98+patina.b,wp.y-sill);
 float aging=.58+.33*patina.a+.15*pores.a+.21*streak.b;
 ALBEDO=tint*aging*mix(vec3(1.),vec3(.61,.55,.49),damp*.65);
 if(hall_finish){
  float height=wp.y-sill;
  float wash=texture(powder,uv*vec2(.73,.18)).a;
  float cloud=texture(powder,uv/7.8).b;
  float edge=smoothstep(7.21,8.52,height+.42*(wash-.5));
  float drying=smoothstep(.22,.74,.46*cloud+.29*wash+.25*patina.a);
  ALBEDO*=mix(vec3(.86,.814,.768),vec3(1.09,1.083,1.077),drying);
  ALBEDO*=1.-edge*(.09+.13*wash);
 }
 ROUGHNESS=.74+.22*pores.b;
 vec2 grad=.53*(pores.xy-.5);
 if(!diag_normal_off) NORMAL=normalize(NORMAL-mat3(VIEW_MATRIX)*vec3(tangent.x*grad.x,grad.y,tangent.y*grad.x));
}
