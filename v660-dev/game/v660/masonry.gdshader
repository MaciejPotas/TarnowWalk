shader_type spatial;
render_mode cull_disabled;
uniform bool curved=false;
uniform bool bima_pier=false;
uniform bool weathered_front=false;
varying vec3 wp;
varying vec3 wn;
uniform sampler2D powder:filter_linear_mipmap_anisotropic, repeat_enable;
float random2(vec2 cell){return fract(sin(dot(mod(cell,vec2(281.,173.)),vec2(54.63,27.17)))*169.41);}
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
uniform bool diag_normal_off=false;
void fragment(){
 vec3 n=normalize(wn);
 vec2 tangent=length(n.xz)>.05?normalize(vec2(n.z,-n.x)):vec2(1.,0.);
 vec2 uv=vec2(dot(tangent,wp.xz),abs(n.y)>.9?wp.z:wp.y);
 if(curved){
  vec2 rel=wp.xz-vec2(207.932,-213.65);
  // Keep the angular seam on the rear, with 104 bricks per course.
  uv.x=atan(-rel.x,-rel.y)*(104.*.246/6.283185307);
 }
 if(bima_pier){
  vec2 rel=wp.xz-vec2(327.576,-177.61);
  mat2 inverse_frame=mat2(vec2(.997151,.075428),vec2(-.075428,.997151));
  rel=inverse_frame*rel;
  rel-=sign(rel)*1.09;
  uv.x=atan(rel.y,rel.x)*(7.*.285/6.283185307);
  uv.y=wp.y-5.335;
 }
 vec4 patina=texture(powder,uv/3.91);
 vec4 pores=texture(powder,uv/.79);
 vec2 size=curved?vec2(.246,.081):vec2(.285,.091);
 vec2 px=fwidth(uv);
 vec2 grid=(uv+(pores.xy-.5)*.004)/size;
 grid.x+=mod(floor(grid.y),2.)*.5;
 vec2 cell=floor(grid);
 vec2 edge=(.5-abs(fract(grid)-.5))*size;
 vec2 brick=smoothstep(.003-px*.5,.007+px*.5,edge);
 float body=mix(brick.x*brick.y,.859,smoothstep(.015,.083,max(px.x,px.y)));
 vec3 kiln=mix(vec3(.215,.054,.023),vec3(.454,.127,.063),random2(cell));
 kiln=mix(kiln,vec3(.329,.094,.046),smoothstep(.035,.11,max(px.x,px.y)));
 vec3 mortar=vec3(.31,.252,.208);
 ALBEDO=mix(mortar,kiln,body)*(.72+.24*pores.a+.33*patina.a);
 if(weathered_front){
  float trace=texture(powder,uv*vec2(.73,.18)).a;
  float fired=random2(cell+vec2(12.,37.));
  vec3 clay=mix(vec3(.194,.125,.082),vec3(.548,.302,.211),fired);
  vec3 soot=vec3(.253,.21,.176);
  clay=mix(clay,soot,smoothstep(.35,.76,.53*patina.b+.31*trace+.16*pores.g));
  float bloom=smoothstep(.49,.74,.43*patina.a+.39*trace+.18*pores.r);
  clay=mix(clay,vec3(.429,.359,.287),.6*bloom);
  clay=mix(clay,vec3(.368,.22,.174),smoothstep(.032,.114,max(px.x,px.y)));
  ALBEDO=mix(vec3(.182,.148,.115),clay,body)*(.58+.48*pores.a+.37*patina.a);
 }
 if(bima_pier){
  float fired=random2(cell+vec2(29.,27.));
  vec3 clay=mix(vec3(.22,.067,.042),vec3(.54,.232,.13),fired);
  vec3 lime=vec3(.48,.393,.285);
  ALBEDO=mix(lime,clay,body)*(.67+.46*pores.a+.29*patina.a);
 }
 if(curved){
  float weather=smoothstep(.31,.67,texture(powder,uv/2.1).b);
  vec3 frost=texture(powder,uv/1.49).rgb;
  float bloom=smoothstep(.35,.68,.39*pores.a+.18*frost.x+.43*patina.b);
  float worn=random2(cell+vec2(17.,62.));
  float iron=smoothstep(.28,.65,.59*weather+.41*worn);
  vec3 clay=mix(vec3(.189,.078,.051),vec3(.574,.236,.119),iron);
  float scale=smoothstep(.41,.70,.41*frost.r+.34*patina.a+.25*worn);
  clay=mix(clay,vec3(.454,.387,.321),.66*scale+.19*bloom);
  clay=mix(clay,vec3(.342,.169,.108),.53*smoothstep(.018,.1,max(px.x,px.y)));
  ALBEDO=mix(vec3(.438,.357,.283),clay,body)*(.64+.46*pores.a+.29*patina.a);
  ALBEDO*=.81+.38*texture(powder,uv/.298).a;
  // The foot of the brick drum and the strip under the eaves retain
  // more moisture. Break their edges up vertically across courses.
  float wash=texture(powder,uv*vec2(.99,.158)).a;
  float height=wp.y-5.97541;
  float foot=1.-smoothstep(1.94,3.38,height+.67*(wash-.5));
  float drip=smoothstep(7.92,9.43,height+.78*(wash-.5));
  ALBEDO*=vec3(1.09,1.084,1.07)*(1.-(.13+.21*wash)*max(foot,drip));
  ALBEDO=mix(ALBEDO,vec3(.42,.341,.242),.29*smoothstep(.49,.69,patina.b*.58+wash*.42));
 }
 ROUGHNESS=.72+.21*pores.b;
 vec2 recess=(1.-brick)*sign(.5-fract(grid))*(1.-smoothstep(.007,.045,px));
 vec2 grad=.25*recess+.32*(pores.xy-.5);
 if(curved)grad+=.19*recess+.14*(pores.xy-.5);
 if(!diag_normal_off) NORMAL=normalize(NORMAL-mat3(VIEW_MATRIX)*vec3(tangent.x*grad.x,grad.y,tangent.y*grad.x));
}
