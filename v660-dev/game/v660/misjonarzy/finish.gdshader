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
float grain(vec2 q){
 vec2 a=floor(q), b=fract(q);
 b=b*b*(3.-2.*b);
 return mix(mix(rand2(a),rand2(a+vec2(1,0)),b.x),mix(rand2(a+vec2(0,1)),rand2(a+1.),b.x),b.y);
}
float band(float x,float width,float blur){return 1.-smoothstep(width,width+blur,abs(x));}
void fragment(){
 vec3 c=paint;
 vec2 wall=vec2(abs(n.z)>abs(n.x)?p.x:p.z,p.y);
 vec2 plane=abs(n.y)>.65?p.xz:wall;
 float fleck=mix(grain(plane*83.53),.5,smoothstep(.22,1.,length(fwidth(plane))*83.53));
 float rag=grain(plane*5.)-.5;
 float cloudy=grain(plane*.86)-.5;
 float side=abs(p.x);
 // Indirect light fades under the gallery and in the deep octagon.
 float canopy=band(p.z+10.,3.2,4.2)*band(p.x,4.,5.);
 float shade=mix(1.,.51,canopy*smoothstep(3.,14.,p.y));
 shade*=1.-.26*smoothstep(12.8,14.4,p.z)*(1.-smoothstep(3.,6.,p.y));
 if(mode==0){
  vec2 tile=p.xz/.321;
  vec2 q=abs(fract(tile+.5)-.5);
  float a=q.x+q.y;
  float fade=1.-smoothstep(.2,.8,length(fwidth(tile)));
  float flower=edge(a,.154)-edge(a,.118)+edge(a,.092)-edge(min(q.x,q.y),.016)*edge(a,.09);
  c=mix(vec3(.69,.634,.53)*(.93+.09*rand2(floor(tile))),vec3(.075,.067,.067),clamp(fade*flower,0.,1.));
  c*=1.-.24*edge(min(q.x,q.y),.005)*fade;

  c*=1.-.47*smoothstep(.72,1.14,side)*(1.-smoothstep(3.,3.7,side))*step(-4.,p.z)*step(p.z,12.5);
  c*=1.-.33*edge(abs(side-.816),.014);
  c*=1.-.53*band(side-2.14,1.12,.22)*band(p.z-4.25,8.15,.16);
  c*=1.-.45*band(side-4.,.46,.37)*band(mod(p.z+5.667,5.333)-2.666,.46,.39)*step(-3.9,p.z);
  c*=1.-.5*band(side-1.66,.2,.29)*band(p.z-14.,.24,.39);
  c*=1.-.44*band(p.x+6.43,1.68,.22)*band(p.z+21.,2.1,.33);
  c*=1.-.53*band(side-7.55,.55,.49)*band(abs(p.z+10.)-4.,.55,.49);
  c*=1.-.56*band(side-6.67,.61,.41)*band(p.z-15.24,1.26,.46);
  c*=1.-.46*band(side-6.38,1.46,.38)*band(p.z+16.,.66,.35);
  c*=1.-.39*band(side-10.08,1.58,.44)*band(p.z+3.89,.57,.45);
  c*=1.-.53*band(p.x+3.23,.54,.36)*band(p.z+4.32,.52,.45);
  c*=1.-.32*band(p.x+3.23,.38,.32)*band(p.z+5.9,.94,.33);
  c*=1.-.42*band(side-8.94,.74,.46)*band(p.z-5.,1.43,.44);
  c*=1.-.53*band(side,3.98,.39)*band(p.z+16.9,.09,.43);
  float chips=rand2(floor(tile));
  c*=.856+.181*chips+.096*rag+.116*fleck;
  c*=1.-.52*band(p.x+3.23,.29,.26)*band(p.z+5.9,.881,.31);
  // Diffuse spill from the side lancets across the patterned tiles.
  float strip=mod(p.z-.47*p.x+2.99,5.335)-2.6675;
  float light=band(strip,.73,.68)*band(p.z-5.,7.1,1.3);
  c*=.85+.22*light;
  EMISSION=vec3(.11,.149,.21)*c*light*(1.-.56*band(strip,.04,.16));
  EMISSION+=vec3(.2,.24,.31)*c*band(side,.31,.74)*band(p.z+4.4,1.7,7.8);
  ROUGHNESS=.184+.139*chips+.054*rag;
  SPECULAR=.68;
 }else if(mode==1){
  vec2 uv=vec2(abs(n.z)>abs(n.x)?p.x:p.z,p.y)/vec2(.26,.084);
  uv.x+=.5*mod(floor(uv.y),2.);
  vec2 q=abs(fract(uv)-.5);
  float fade=1.-smoothstep(.18,.95,length(fwidth(uv)));
  c*=1.+.21*(rand2(floor(uv))-.5)*fade;
  c=mix(c,vec3(.6,.4,.27),.41*fade*(1.-edge(max(q.x*.97,q.y),.456)));
  c*=.92+.19*rag+.14*cloudy+.17*fleck;
  c*=1.-.23*(1.-smoothstep(0.,.31,p.y));
  ROUGHNESS=.88;
 }else if(mode==2){
  vec2 uv=p.xz/.337;
  uv.x+=.5*mod(floor(uv.y),2.);
  vec2 q=fract(uv)-.5;
  float r=length(q);
  float dice=rand2(floor(uv));
  float s=cos(atan(q.y,q.x)*(dice>.8?5.:8.));
  float ray=(.083+.042*s)*(.48+1.4*dice);
  float star=edge(r,ray);
  c=mix(c,vec3(.39,.141,.032),edge(r,ray+.016));
  c*=.94+.08*fleck+.12*cloudy+.11*rag;
  c=mix(c,vec3(.98,.625,.135),star);
  ROUGHNESS=.86;
 }else if(mode==3 || mode==4){
  if(mode==4){c=pow(COLOR.rgb,vec3(1.61));}
  vec2 wood=plane;
  float knot=grain(wood*vec2(1.7,6.));
  float wave=wood.y+.017*wood.x+.026*knot+.009*rag+.023*cloudy;
  float strand=grain(vec2(wood.x*5.,wave*163.));
  c*=.78+.29*strand+.24*rag+.12*cloudy+.06*fleck;
  c*=1.-.39*(1.-smoothstep(0.,.34,p.y));
  ROUGHNESS=.29+.12*strand+.12*rag;
  SPECULAR=.56;
 }else if(mode==5){
  vec2 plaster=mat2(vec2(.848,.53),vec2(-.53,.848))*plane;
  float aggregate=grain(plaster*28.231)+grain(plaster*15.3+rag);
  c*=.857+.071*rag+.045*cloudy+.095*aggregate+.067*grain(plaster*4.53);
  c*=.79+.21*smoothstep(.03,1.65,p.y);
  c*=mix(vec3(1.,.72,.49),vec3(1.),smoothstep(.72,.75,p.y));
  c*=1.-.2*band(p.y-7.81,.08,.23)*band(side-3.84,.22,.33);
  c*=1.-.31*band(side-6.31,1.49,.47)*band(p.z+17.,.2,.3)*band(p.y,3.35,1.74);
  ROUGHNESS=.91;
 }else if(mode==6){
  c*=.91+.24*rag+.1*fleck;
  METALLIC=.63;
  ROUGHNESS=.28+.13*rag;
  EMISSION=c*.086;
 }else{
  vec2 bed=plane*vec2(1.4,1.02);
  float patches=grain(bed*4.25+.13*rag);
  float strata=grain(plane*vec2(7.5,23.)+patches*.73);
  float grit=grain(plane*83.21);
  float flecks=pow(grit,5.)*smoothstep(.42,.79,patches);
  c*=.623+.31*patches+.29*strata+.19*grit+.29*flecks+.083*cloudy;
  c*=1.-.52*band(side-3.39,.264,.384)*band(p.z+21.74,4.421,.31);
  c*=1.-.46*band(side,1.13,.37)*band(p.z+18.47,.371,.36);
  vec2 tile=plane*vec2(1.43,2.13)+.5;
  float slab=rand2(floor(tile));
  float vein=grain(vec2(plane.x*3.,plane.y*18.+cloudy*3.5+slab*6.)+patches*.71);
  c*=.77+.39*slab+.19*vein+.17*band(vein-.68,.025,.05);
  c*=mix(vec3(.86,.95,1.),vec3(1.,.98,.93),slab);
  c*=1.-.32*edge(min(abs(fract(tile.x+.5)-.5),abs(fract(tile.y+.5)-.5)),.004);
  ROUGHNESS=.32+.09*rag;
 }
 ALBEDO=c*shade;
}
