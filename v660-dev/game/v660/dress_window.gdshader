shader_type spatial;
render_mode cull_disabled;

uniform bool glazed=false;
varying vec2 point;
varying vec3 across;
varying vec3 upright;
varying vec2 extent;

// Two planes of hanging clothes behind the glass. Local dimensions in metres.
void vertex(){
 extent=vec2(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz))*.5;
 point=VERTEX.xy*2.*extent;
 across=normalize(MODELVIEW_MATRIX[0].xyz);
 upright=normalize(MODELVIEW_MATRIX[1].xyz);
}
float inside(float distance_to_edge,float aa){
 return 1.-smoothstep(-aa,aa,distance_to_edge);
}
void fragment(){
 float cosine=max(abs(dot(NORMAL,VIEW)),.08);
 vec2 slope=-vec2(dot(VIEW,across),dot(VIEW,upright))/cosine;
 float aa=clamp(.65*length(fwidth(point)),.002,.048);
 vec2 depth=(extent+.09-sign(slope)*point)/max(abs(slope),vec2(.0001));
 float far=min(depth.x,depth.y);
 vec3 room=vec3(.043,.047,.045);
 for(int layer=0;layer<2;layer++){
  if(glazed)break;
  float z=layer==0?.79:.338;
  if(far<z)continue;
  vec2 p=point+z*slope;
  p.y+=extent.y;
  float space=layer==0?.35:.576;
  float k=floor(p.x/space+.5);
  if(extent.x>.92 && layer==1 && k==0.)continue;
  float seed=fract(.41*k+extent.x*2.7+.3*float(layer));
  float u=p.x-k*space;
  float v=1.168-p.y;
  float shade=.86+.135*cos(u*76.+sin(v*4.))-.16*max(v,0.);
  vec3 cloth=mix(vec3(.077,.129,.19),vec3(.59,.524,.445),step(.51,seed));
  if(seed<.25)cloth=vec3(.195,.064,.069);
  if(k==0. && layer==1)cloth=extent.x>.92?vec3(.147,.256,.218):vec3(.72,.659,.562);
  if(layer==1 && k!=0.){
   if(extent.x>.92)cloth=k>0.?vec3(.69,.626,.55):vec3(.091,.186,.31);
   else cloth=k>0.?vec3(.073,.057,.062):vec3(.45,.476,.488);
  }
  float shoulders=.188+.03*seed;
  float skirt=.149+.107*smoothstep(.35,1.05,v);
  float width=mix(shoulders,skirt,smoothstep(.04,.31,v));
  float hem=.727+.417*seed+.018*cos(47.*u);
  if(layer==1 && extent.x>.92 && k>0.)hem=1.114;
  float body=max(abs(u)-width,max(.32*abs(u)-v,v-hem));
  float sleeve=max(abs(abs(u)-(.179+.164*v))-.051,max(.054-v,v-.52));
  float neck=.064-length(vec2(u,v*.83));
  float edge=max(neck,min(body,sleeve));
  float hanger=max(abs(u)-.162,abs(v+.059-.56*abs(u))-.008);
  hanger=min(hanger,max(abs(u)-.008,abs(v+.11)-.056));
  room=mix(room,vec3(.39,.298,.186),inside(hanger,aa));
  room=mix(room,vec3(.22,.19,.15),inside(abs(v+.168)-.014,aa));
  room=mix(room,cloth*shade*(layer==0?.48:1.),inside(edge,aa));
  float belt=max(abs(v-.379)-.013,abs(u)-.147);
  room=mix(room,cloth*.41,inside(belt,aa));
 }
 if(extent.x>.92 && !glazed){
  vec2 low=point+.31*slope+vec2(.042,extent.y-.075);
  room=mix(room,vec3(.429,.407,.344),inside(max(abs(low.x)-.185,abs(low.y)-.059),aa));
 }
 room*=smoothstep(.0,.21,far);
 vec3 sky=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
 ALBEDO=vec3(.048,.075,.096);
 EMISSION=room*.72+vec3(.064,.101,.144)*(.46+.32*sky.y+.42*(1.-cosine));
 EMISSION+=vec3(.055,.078,.099)*smoothstep(.13,.64,sky.y+.21*cos(sky.x*8.));
 METALLIC=.46;
 ROUGHNESS=.147;
}
