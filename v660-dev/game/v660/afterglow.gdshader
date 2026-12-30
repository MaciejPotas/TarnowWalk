shader_type sky;
render_mode use_half_res_pass;
// Winter sunset. Static celestial directions keep sky reflections stable while
// walking. Profile colours below are scene-linear radiance, not screen RGB.
uniform vec3 sun_axis = vec3(-0.84,0.17,0.51);
uniform float cloudiness = 0.0;

float random_cell(vec2 p) {
 vec3 h = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
 h += dot(h,h.yzx+33.33);
 return fract((h.x+h.y)*h.z);
}
float noise2(vec2 p) {
 vec2 i=floor(p);
 vec2 f=fract(p);
 f=f*f*(3.0-2.0*f);
 return mix(mix(random_cell(i),random_cell(i+vec2(1,0)),f.x),
            mix(random_cell(i+vec2(0,1)),random_cell(i+vec2(1,1)),f.x),f.y);
}
float billows(vec2 p) {
 float n=0.0;
 float w=.52;
 for(int i=0;i<6;i++) {
  n+=noise2(p)*w;
  p=mat2(vec2(1.69,1.22),vec2(-1.22,1.69))*p+vec2(7.7,1.6);
  w*=.49;
 }
 return n;
}
vec3 sunset(vec3 direction) {
 vec3 ray=direction;
 float y=max(0.0,ray.y);
 float d=distance(ray,sun_axis);
 float glow=exp(-d*d*2.35);
 vec3 dusk=mix(vec3(1.35,.055,.024),vec3(2.07,.412,.035),smoothstep(.0,.163,y));
 dusk=mix(dusk,vec3(.66,.195,.162),smoothstep(.14,.37,y));
 dusk=mix(dusk,vec3(.094,.083,.194),smoothstep(.285,.593,y));
 dusk=mix(dusk,vec3(.022,.042,.119),smoothstep(.51,.91,y));
 dusk=mix(dusk*vec3(.57,.72,1.08),dusk,glow);
 dusk+=glow*vec3(.87,.194,.008)*exp(-abs(y-.163)*5.5);
 float disk=1.0-smoothstep(.011,.013,d);
 dusk+=vec3(1.,.44,.023)*(.91*exp(-d*13.)+4.0*exp(-d*45.));
 dusk+=disk*vec3(11.,9.5,4.7);
 // Project the cloud deck onto a shallow shell so no seam crosses north.
 vec2 p=ray.xz/(y+.18)*3.1+vec2(12.4,8.2);
 float field=billows(p*vec2(.85,1.35));
 float thickness=field-.523+cloudiness*.105;
 float density=smoothstep(-.035,.051,thickness)*smoothstep(.117,.292,y);
 float rim=1.0-smoothstep(-.017,.072,thickness);
 vec3 shade=mix(vec3(.208,.083,.126),vec3(.042,.027,.077),smoothstep(.2,.48,y)+.04);
 shade*=.64+1.6*field;
 shade+=vec3(3.43,.642,.047)*rim*(.38+.96*glow)*exp(-max(0.,y-.242)*4.3);
 vec3 result=mix(dusk,shade,density*.93);
 result=mix(result,vec3(.27,.224,.269),cloudiness*.29);
 return mix(vec3(.125,.096,.155),result,smoothstep(-.1,.035,ray.y));
}
void sky() {
 if (AT_CUBEMAP_PASS || AT_HALF_RES_PASS) {
  COLOR=sunset(EYEDIR);
 } else {
  COLOR=HALF_RES_COLOR.rgb;
 }
}
