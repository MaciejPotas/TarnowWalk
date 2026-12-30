shader_type spatial;
// Mineral render and limestone on the surveyed market houses. The geometry
// is batched in world space. Keep the aggregate fixed across cornice joints.
uniform sampler2D powder : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float grade;
uniform bool barracks=false;
uniform bool stairs_wall=false;
uniform bool sgraffito = false;
varying vec3 wp;
varying vec3 wn;
varying vec3 pigment;
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 pigment=mix(COLOR.rgb/12.92,pow((COLOR.rgb+.055)/1.055,vec3(2.4)),step(.04045,COLOR.rgb));
}
// Painted rustication, two graphite tones and a folded lime highlight.
// The pattern belongs to the existing cut-out wall, never to window reveals.
vec3 diamond(vec2 uv) {
 vec2 q=uv/vec2(1.038,.534);
 vec2 width=clamp(fwidth(q),vec2(.002),vec2(.48));
 q.x+=.5*mod(floor(q.y),2.);
 vec2 v=fract(q)-.5;
 vec2 edge=.5-abs(v);
 vec2 fade=smoothstep(.018-width*.54,.043+width*.54,edge);
 float side=smoothstep(-width.x,width.x,abs(v.x)-abs(v.y));
 float tone=mix(mix(.218,.573,smoothstep(-width.y,width.y,v.y)),
                mix(.327,.428,smoothstep(-width.x,width.x,v.x)),side);
 float body=mix(.635,tone,fade.x*fade.y);
 return vec3(.99,.961,.891)*mix(body,.424,smoothstep(.13,.43,width.y));
}
uniform bool diag_normal_off=false;
void fragment(){
 vec3 n=normalize(wn);
 vec3 t=length(n.xz)>.08?normalize(vec3(n.z,0.,-n.x)):vec3(1.,0.,0.);
 vec3 b=normalize(cross(n,t));
 vec2 uv=vec2(dot(t,wp),dot(b,wp));
 vec4 lime=texture(powder,uv/3.71);
 vec4 grit=texture(powder,uv/.617);
 vec4 streak=texture(powder,uv*vec2(1.44,.151));
 float salts=smoothstep(.36,.67,.53*lime.a+.47*streak.b);
 float damp=1.-smoothstep(.06,1.08+lime.b,wp.y-grade);
 vec3 albedo=pigment;
 if(barracks && distance(pigment,vec3(.35153,.10702,.05781))<.021 && abs(n.y)<.3){
  vec2 q=vec2(uv.x/.277,wp.y/.083);
  vec2 fw=max(fwidth(q),vec2(.001));
  q.x+=.5*mod(floor(q.y),2.);
  vec2 delta=.5-abs(fract(q)-.5);
  vec2 brick=smoothstep(vec2(.019,.049)-fw*.5,vec2(.019,.049)+fw*.5,delta);
  float variant=fract(sin(dot(floor(q),vec2(35.128,81.887)))*24193.273);
  vec3 fired=albedo*(.75+.46*variant);
  float opacity=1.-smoothstep(.24,1.3,fw.y);
  albedo=mix(albedo*1.04,mix(vec3(.386,.287,.186),fired,brick.x*brick.y),opacity);
 }
 if(stairs_wall){
  // Independent, faded floral paint and weathering on the blind return.
  vec2 q=vec2(dot(wp.xz-vec2(212.322,-31.412),vec2(.2429,.9700)),wp.y-grade);
  q+=.062*(grit.xy-.5)+.113*(lime.rg-.5);
  float exposed=smoothstep(.57,.74,.71*lime.a+.29*grit.b);
  albedo=mix(vec3(.601,.511,.373),vec3(.332,.201,.117),exposed);
  float wash=clamp(.65+.41*grit.a-.57*lime.b,.12,.87);
  for(int j=0;j<7;j++){
   float k=float(j);
   vec2 v=q-vec2(.67+mod(k*1.17,3.45),.762+mod(k*2.319,5.697));
   float r=.391+.091*cos(k*8.)+.082*cos(5.*atan(v.y,v.x));
   vec3 tint=j%3==0?vec3(.037,.278,.383):vec3(.449,.046,.039);
   albedo=mix(albedo,tint,(1.-smoothstep(r-.104,r+.073,length(v)))*wash);
  }
  for(int j=0;j<6;j++){
   float k=float(j);
   float trail=abs(q.y-.57-.59*sin(q.x*.64+k*.37)-.24*k);
   albedo=mix(albedo,vec3(.025,.219,.415),(1.-smoothstep(.021,.079,trail))*wash*(1.-smoothstep(3.,7.,q.x)));
   float drip=abs(q.x-4.25+.146*k-.105*q.y);
   albedo=mix(albedo,vec3(.362,.041,.018),(1.-smoothstep(.007,.039,drip))*wash*smoothstep(1.7+.369*k,4.088+.341*k,q.y));
  }
  for(int j=0;j<5;j++){
   float k=float(j);
   float trail=abs(q.y-.29-.247*k-.041*q.x-.118*sin(q.x+k));
   float paint=(1.-smoothstep(.028,.114,trail))*wash*smoothstep(3.,5.,q.x)*(1.-smoothstep(9.,12.,q.x));
   albedo=mix(albedo,vec3(.69,.416,.084),paint);
   vec2 v=q-vec2(5.589+1.342*k,1.239+mod(1.727*k,4.441));
   float r=.237+.061*cos(4.*atan(v.y,v.x));
   albedo=mix(albedo,vec3(.528,.159,.059),(1.-smoothstep(r-.052,r+.132,length(v)))*wash*.714);
  }
  albedo*=mix(.48,1.,smoothstep(-.4,.61+.64*grit.b,q.y));
 }
 if(sgraffito){
  vec3 local=wp-vec3(229.087,7.361739,-115.449);
  albedo=diamond(vec2(dot(local.xz,vec2(.95402,-.29974)),local.y-5.06));
 }
 float relief=.64+.29*lime.a+.21*grit.a+.18*streak.b;
 albedo*=relief*mix(vec3(1.),vec3(.76,.715,.628),salts*.49+damp*.91);
 float snow=smoothstep(.69,.94,n.y)*smoothstep(.29,.63,lime.b+.18*grit.a);
 ALBEDO=mix(albedo,vec3(.731,.777,.824),snow*.64);
 ROUGHNESS=.72+.21*grit.b;
 vec2 slope=.44*(grit.xy-.5)+.22*(lime.xy-.5);
 if(!diag_normal_off) NORMAL=normalize(NORMAL-mat3(VIEW_MATRIX)*(t*slope.x+b*slope.y));
}
