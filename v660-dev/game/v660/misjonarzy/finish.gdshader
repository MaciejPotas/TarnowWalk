shader_type spatial;
render_mode cull_disabled;
uniform int mode=0;
uniform vec3 paint: source_color = vec3(1.);
varying vec3 p;
varying vec3 n;
void vertex(){
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
float rand2(vec2 v){return fract(sin(dot(mod(v,80.),vec2(12.32,36.71)))*4375.32);}
float edge(float d,float size){return 1.-smoothstep(size-fwidth(d)*.55,size+fwidth(d)*.55+.0001,d);}
void fragment(){
 vec3 c=paint;
 if(mode==0){
  vec2 tile=p.xz/.321;
  vec2 q=abs(fract(tile+.5)-.5);
  float a=q.x+q.y;
  float fade=1.-smoothstep(.2,.8,length(fwidth(tile)));
  float flower=edge(a,.154)-edge(a,.118)+edge(a,.092)-edge(min(q.x,q.y),.016)*edge(a,.09);
  c=mix(vec3(.69,.634,.53)*(.93+.09*rand2(floor(tile))),vec3(.075,.067,.067),clamp(fade*flower,0.,1.));
  c*=1.-.24*edge(min(q.x,q.y),.005)*fade;
  float side=abs(p.x);
  c*=1.-.47*smoothstep(.72,1.14,side)*(1.-smoothstep(3.,3.7,side))*step(-4.,p.z)*step(p.z,12.5);
  c*=1.-.33*edge(abs(side-.816),.014);
  ROUGHNESS=.39;
 }else if(mode==1){
  vec2 uv=vec2(abs(n.z)>abs(n.x)?p.x:p.z,p.y)/vec2(.26,.084);
  uv.x+=.5*mod(floor(uv.y),2.);
  vec2 q=abs(fract(uv)-.5);
  float fade=1.-smoothstep(.18,.95,length(fwidth(uv)));
  c*=1.+.21*(rand2(floor(uv))-.5)*fade;
  c=mix(c,vec3(.6,.4,.27),.41*fade*(1.-edge(max(q.x*.97,q.y),.456)));
  ROUGHNESS=.88;
 }else{
  vec2 uv=p.xz/.49;
  uv.x+=.5*mod(floor(uv.y),2.);
  vec2 q=fract(uv)-.5;
  float r=length(q);
  float s=cos(atan(q.y,q.x)*8.);
  float star=edge(r,.085+.039*s)*(.6+rand2(floor(uv))*.4);
  c=mix(c,vec3(.57,.31,.05),star);
  ROUGHNESS=.86;
 }
 ALBEDO=c;
}
