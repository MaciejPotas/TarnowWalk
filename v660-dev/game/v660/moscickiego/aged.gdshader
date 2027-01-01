shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool rustication = false;
uniform float grade = -12.476;
uniform vec3 tint : source_color = vec3(1.);
varying vec3 world_p;
varying vec2 plane;
varying vec3 tone;

void vertex(){
 world_p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 vec3 n=MODEL_NORMAL_MATRIX*NORMAL;
 plane=vec2(dot(world_p.xz,vec2(n.z,-n.x)),world_p.y);
 tone=OUTPUT_IS_SRGB?COLOR.rgb:pow(COLOR.rgb,vec3(2.2));
}

void fragment(){
 vec4 broad=texture(grain,plane/vec2(4.6,6.1));
 vec4 detail=texture(grain,plane/1.26);
 float h=world_p.y-grade;
 float damp=1.-smoothstep(.05,.81,h+.78*(broad.a-.5)+.47*(detail.b-.5));
 float wear=.72+.27*broad.a+.11*detail.b+.13*(detail.a-.5);
 vec3 stone=mix(tint*tone,tint*tone*.46+vec3(.039,.042,.044),damp);
 if(rustication && h>1.09 && h<4.59 && abs(tone.r-(OUTPUT_IS_SRGB?.72157:.48761))<.012){
  vec2 grid=vec2(plane.x+plane.y,plane.x-plane.y)*13.4;
  vec2 cell=abs(fract(grid)-.5);
  float aa=1.-smoothstep(.19,.62,length(fwidth(grid)));
  float pit=1.-smoothstep(.11,.38,length(cell));
  wear*=1.-.39*pit*aa;
 }
 ALBEDO=stone*wear;
 ROUGHNESS=.8+.14*detail.b;
}
