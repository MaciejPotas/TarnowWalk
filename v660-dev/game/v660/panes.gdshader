shader_type spatial;
render_mode cull_disabled;
uniform bool warm=false;
uniform bool shopfront=false;
uniform bool counter=false;
uniform float evening=1.;
uniform sampler2D powder:filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 seed;
varying vec2 pane_uv;
varying vec2 dimensions;
varying vec3 lateral;
varying vec3 upright;
void vertex(){
 // BoxMesh packs six faces into its UV atlas. Work in metres on the
 // actual glass plane and keep the room fixed as the viewpoint moves.
 vec3 sizes=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
 bool side=sizes.x<sizes.z;
 dimensions=max(vec2(.12),vec2(max(sizes.x,sizes.z),sizes.y));
 pane_uv=vec2(side?-VERTEX.z:VERTEX.x,VERTEX.y)+.5;
 lateral=normalize(side?-MODELVIEW_MATRIX[2].xyz:MODELVIEW_MATRIX[0].xyz);
 upright=normalize(MODELVIEW_MATRIX[1].xyz);
 seed=fract(sin(MODEL_MATRIX[3].xzy*vec3(3.127,9.12,2.38))*758.615);
}
float rect(vec2 p,vec2 size,float blur){
 vec2 q=abs(p)-size;
 return 1.-smoothstep(-blur,blur,max(q.x,q.y));
}
void fragment(){
 vec2 uv=pane_uv;
 vec3 n=normalize(NORMAL);
 float gaze=clamp(abs(dot(VIEW,n)),.055,1.);
 vec2 direction=-vec2(dot(VIEW,lateral),dot(VIEW,upright))/gaze;
 vec2 pos=(uv-.5)*dimensions;
 float pixel=clamp(length(fwidth(pos))*.47,.004,.14);
 vec2 half_room=max(vec2(1.81,1.56),dimensions*.5+vec2(.73,.374));
 float depth=2.76+1.24*seed.y;
 vec2 t=(half_room-sign(direction)*pos)/max(abs(direction),vec2(.0001));
 float hit=min(depth,min(t.x,t.y));
 vec2 wall=pos+direction*hit;
 vec2 uvw=wall/half_room;
 vec3 shade=mix(vec3(.344,.192,.088),vec3(.676,.558,.386),seed.z);
 if(!warm)shade=mix(vec3(.061,.108,.174),vec3(.185,.222,.223),seed.x);
 if(warm){
  vec3 tone=mix(vec3(1.,.616,.373),vec3(.864,.918,1.04),smoothstep(.2,.87,seed.y));
  shade*=tone;
  shade=mix(vec3(.166,.174,.183),shade,.32+.68*evening);
 }
 float glow=1.-.33*length(uvw);
 vec3 room=shade*glow;
 float trim=1.-smoothstep(.0,.052,abs(uvw.y+.861));
 room*=1.-.53*trim;
 if(seed.y<.46)wall.x=-wall.x;
 if(shopfront){
  room=vec3(.474,.396,.291);
  if(hit==t.y && wall.y<0.){
   vec2 grout=abs(fract(vec2(wall.x,hit)*2.)-.5);
   room=vec3(.67,.62,.56)*mix(1.,.51,smoothstep(.467,.5,max(grout.x,grout.y)));
  }else if(counter && hit==depth){
   vec2 board=wall-vec2(.34,.48);
   room=mix(room,vec3(.38,.022,.021),rect(board,vec2(1.38,.49),pixel));
   room+=vec3(.68,.53,.27)*rect(board,vec2(1.21,.397),pixel)*step(.81,fract(board.y*8.));
  }
  if(counter && hit>1.91){
   vec2 bar=pos+direction*1.91+vec2(.42,.646);
   room=mix(room,vec3(.52,.026,.016),rect(bar,vec2(1.374,.526),pixel));
   room=mix(room,vec3(.76,.652,.49),rect(bar-vec2(0.,.533),vec2(1.42,.041),pixel));
  }
 }else if(hit==depth){
  // Picture frames, varied bookcases and individual books on the far wall.
  vec2 art=wall-vec2(-.73+.45*seed.x,.415);
  room=mix(room,shade*.157,rect(art,vec2(.548,.426),pixel));
  room=mix(room,shade*1.142,rect(art,vec2(.496,.378),pixel));
  room=mix(room,mix(vec3(.083,.138,.136),shade*.735,smoothstep(-.06,.08,art.y+.131*sin(art.x*5.7))),rect(art,vec2(.425,.299),pixel));
  vec2 book=wall-vec2(1.03,-.31);
  float unit=rect(book,vec2(.553,1.169),pixel);
  if(seed.z>.68){
   unit=0.;
   vec2 casing=vec2(wall.x-.83,wall.y+.427);
   room=mix(room,shade*.245,rect(casing,vec2(.501,1.182),pixel));
   room=mix(room,shade*.707,rect(casing,vec2(.419,1.08),pixel));
   room=mix(room,shade*.504,rect(casing-vec2(.33,-.15),vec2(.103,.024),pixel));
  }
  vec2 cell=fract(book*vec2(11.3,2.45));
  float id=fract(sin(dot(floor(book*vec2(11.3,2.45)),vec2(4.79,11.67)))*142.34);
  vec3 spine=mix(vec3(.119,.041,.018),vec3(.206,.246,.174),id);
  float books=rect(cell-vec2(.5,.364),vec2(.43,.198+.147*id),pixel*5.);
  vec3 shelves=mix(shade*.067,spine,books);
  shelves+=shade*.32*(1.-smoothstep(.022,.095,cell.y));
  room=mix(room,shelves,unit);
 }else if(hit==t.y){
  float plank=fract((wall.x+hit*.33)*5.14);
  room*=wall.y<0.?(.236+.091*smoothstep(.03,.124,plank)):1.21;
 }else{
  room*=.63+.157*sin(hit*4.74);
  vec2 doorway=vec2(hit-depth*.63,wall.y+.486);
  room=mix(room,shade*.21,rect(doorway,vec2(.485,1.102),pixel));
 }
 // Light and furniture lie on separate planes, with correct side-wall occlusion.
 if(!shopfront && hit>1.82){
  vec2 p=pos+direction*1.82;
  vec2 lamp=p-vec2(1.34*seed.z-.63,.483+.386*seed.x);
  float wire=rect(lamp-vec2(0.,.548),vec2(.011,.458),pixel);
  room*=1.-.755*wire;
  float silk=rect(lamp,vec2(.258-lamp.y*.388,.127),pixel);
  room=mix(room,warm?vec3(1.74,1.08,.56):shade*.461,silk);
  if(warm)room+=vec3(.82,.43,.138)*.396*exp(-3.2*length(lamp));
  if(seed.z>.477)p.x=-p.x;
  float top=rect(p-vec2(-.156,-.623),vec2(.85,.052),pixel);
  float leg=rect(vec2(abs(p.x+.156)-.685,p.y+1.08),vec2(.039,.441),pixel);
  room=mix(room,shade*.14,max(top,leg));
  vec2 pot=p-vec2(.336,-.452);
  room=mix(room,vec3(.194,.089,.059),rect(pot,vec2(.109+pot.y*.22,.123),pixel));
  float leaves=length((pot-vec2(0.,.271))*vec2(1.,.844));
  room=mix(room,vec3(.046,.089,.027),1.-smoothstep(.132,.182,leaves+.029*sin(pot.x*58.)));
 }
 vec2 fold=pos+.118*direction;
 float fabric=smoothstep(.266+.069*seed.x,.29+.078*seed.x,abs(fold.x/dimensions.x)+.05*cos(fold.y*2.85));
 float weave=.64+.219*sin(fold.x*38.+seed.z*10.)+.063*sin(fold.x*109.);
 if(!shopfront)room=mix(room,shade*weave,fabric*(.47+.465*seed.x));
 if(!shopfront && seed.x<.19){
  float blind=smoothstep(.094,.108,fold.y+seed.y*1.22-.61);
  float blade=fract(12.1*fold.y);
  room=mix(room,shade*(.31+.46*blade),blind*(1.-smoothstep(.029,.086,pixel))*.8);
 }
 vec2 border=(.5-abs(uv-.5))*dimensions;
 float reveal=smoothstep(.0,.087,min(border.x,border.y));
 float fresnel=pow(1.-gaze,3.);
 vec3 ref=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,n);
 vec3 sky=mix(vec3(.075,.112,.174),vec3(.156,.229,.37),smoothstep(.03,.46,ref.y));
 vec3 snow=vec3(.148,.173,.221)*(.68+.32*smoothstep(-.16,-.024,ref.y));
 vec4 dust=texture(powder,pos*.944);
 vec3 outside=mix(snow,sky,smoothstep(-.128,.221,ref.y));
 ALBEDO=mix(vec3(.026,.043,.063),vec3(.145,.213,.292),fresnel);
 ROUGHNESS=.048+.061*seed.y+.071*dust.a;
 METALLIC=.496;
 EMISSION=room*(.37+.63*reveal)*(1.-.857*fresnel)*(warm?(.24+.87*evening)*(.68+.81*seed.y):.289)+outside*(.156+.403*fresnel);
}
