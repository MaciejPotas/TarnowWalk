shader_type spatial;
render_mode cull_disabled;

// The same local coordinate system is used on either side of Lwowska.
// The glass, merchandise, rails and back wall have independent depths.
uniform int display_type=0;
varying vec2 pane;
varying vec2 size_m;
varying vec3 across;
varying vec3 up_axis;
varying float variant;

void vertex(){
 size_m=vec2(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz));
 pane=VERTEX.xy*size_m;
 across=normalize(MODELVIEW_MATRIX[0].xyz);
 up_axis=normalize(MODELVIEW_MATRIX[1].xyz);
 variant=fract(sin(dot(MODEL_MATRIX[3].xz,vec2(1.39,3.83)))*431.752);
}
float panel(vec2 p,vec2 ext,float aa){
 vec2 d=abs(p)-ext;
 return 1.-smoothstep(-aa,aa,max(d.x,d.y));
}
float ellipse(vec2 p,vec2 radii,float aa){
 float df=(length(p/radii)-1.)*min(radii.x,radii.y);
 return 1.-smoothstep(-aa,aa,df);
}
vec3 fabric(float n){
 return mix(mix(vec3(.58,.17,.083),vec3(.11,.29,.26),step(.5,fract(n*.437))),vec3(.81,.594,.36),fract(n*.377));
}
void fragment(){
 float cos_i=max(abs(dot(NORMAL,VIEW)),.075);
 vec2 slope=-vec2(dot(VIEW,across),dot(VIEW,up_axis))/cos_i;
 float aa=clamp(.53*length(fwidth(pane)),.002,.058);
 vec2 sides=size_m*.5+vec2(.13,.185);
 vec2 travel=(sides-sign(slope)*pane)/max(abs(slope),vec2(.0001));
 float farthest=min(2.46,min(travel.x,travel.y));
 vec2 back=pane+slope*farthest;
 vec3 light=display_type==3?vec3(.32,.54,.53):vec3(.82,.513,.274);
 vec3 room=light*(.24+.12*variant)*(.71+.24*cos(3.1*back.y));
 if(farthest<2.46)room*=.36+.19*farthest;
 float y0=size_m.y*.5;
 if(display_type==3){
  // Frosted safety stripes, hanging rate board and service counter.
  vec2 p=pane+slope*.58;
  if(farthest>.58){
   vec2 card=p-vec2(0.,.122);
   room=mix(room,vec3(.041,.211,.197),panel(card,vec2(.34,.48),aa));
   for(int k=0;k<6;k++){
    float y=.214-.097*float(k);
    room=mix(room,vec3(.8,.887,.765),panel(card-vec2(-.107,y),vec2(.136,.013),aa));
    room=mix(room,vec3(.46,.742,.632),panel(card-vec2(.163,y),vec2(.079,.012),aa));
   }
   room=mix(room,vec3(.795,.682,.369),panel(card-vec2(0.,.34),vec2(.247,.043),aa));
   room=mix(room,vec3(.052,.15,.152),panel(p+vec2(0.,y0-.24),vec2(sides.x,.26),aa));
  }
  room=mix(room,vec3(.47,.661,.618),.64*panel(vec2(0.,abs(pane.y+.649)-.057),vec2(1.,.026),aa));
 }else if(display_type==7){
  vec2 p=pane+slope*.451;
  if(farthest>.451){
   vec3 violet=mix(vec3(.257,.143,.383),vec3(.541,.315,.687),variant);
   if(variant<.48){
    room=mix(room,violet*.558,panel(p-vec2(0.,.122),vec2(.324,.63),aa));
    for(int k=0;k<6;k++){
     vec2 bar=p-vec2(0.,.385-float(k)*.135);
     room=mix(room,vec3(.768,.701,.815),panel(bar,vec2(.222-.026*float(k%3),.011),aa));
    }
   }else{
   room=mix(room,violet,panel(p-vec2(0.,.122),vec2(.378,.492),aa));
   for(int k=0;k<3;k++){
    vec2 phone=p-vec2((float(k)-1.)*.214,.097+.146*float(k%2));
    room=mix(room,vec3(.024,.024,.044),panel(phone,vec2(.085,.186),aa));
    room=mix(room,mix(vec3(.77,.655,.87),violet,.43+.31*sin(phone.y*15.)),panel(phone,vec2(.072,.153),aa));
    room=mix(room,light,panel(phone+vec2(0.,.247),vec2(.076,.015),aa));
   }
   }
   room=mix(room,vec3(.788,.712,.787),panel(p+vec2(0.,y0-.28),vec2(sides.x,.058),aa));
  }
 }else if(display_type==4){
  vec2 p=pane+slope*.431;
  if(farthest>.431){
   float col=floor(p.x*7.7);
   float len=.75+.31*fract(col*.531+variant);
   vec2 bolt=vec2((fract(p.x*7.7)-.5)*.13,p.y+y0-len*.5-.273);
   room=mix(room,fabric(col+variant)*(.65+.31*cos(43.*bolt.x)),panel(bolt,vec2(.062,len*.5),aa));
   room=mix(room,light*.76,panel(bolt+vec2(0.,len*.346),vec2(.061,.026),aa));
   room=mix(room,light*.63,panel(p+vec2(0.,y0-.229),vec2(sides.x,.044),aa));
  }
 }else{
  for(int j=0;j<3;j++){
   float z=.584-.127*float(j);
   if(farthest<=z)continue;
   vec2 p=pane+slope*z;
   p.y+=y0-.282-.478*float(j);
   room=mix(room,vec3(.161,.084,.042),panel(p+vec2(0.,.048),vec2(sides.x,.052),aa));
   room=mix(room,light*.84,panel(p+vec2(0.,.013),vec2(sides.x,.012),aa));
   float item=floor(p.x/.399+.5);
   vec2 q=vec2(p.x-item*.399,p.y);
   float n=item+variant+2.7*float(j);
   if(display_type==1){
    // Shoe, leather upper, heel, sole and a pale lace.
    float direction=variant>.5?-1.:1.;
    q.x*=direction;
    vec3 leather=fabric(n)*.432;
    float boot=max(ellipse(q-vec2(.01,.058),vec2(.148,.048),aa),panel(q-vec2(-.068,.104),vec2(.067,.07+.053*fract(n)),aa));
    room=mix(room,leather,boot);
    room=mix(room,vec3(.617,.413,.225),panel(q-vec2(.008,.015),vec2(.145,.013),aa));
    room=mix(room,light,panel(q-vec2(-.018,.116),vec2(.028,.009),aa));
   }else if(display_type==2){
    vec2 loaf=q-vec2(0.,.096);
    float pastry=ellipse(loaf,vec2(.174,.089),aa);
    float score=1.-smoothstep(.059,.19,abs(sin(32.*loaf.x+7.*loaf.y)));
    vec3 crust=mix(vec3(.44,.151,.049),vec3(.988,.626,.241),smoothstep(-.075,.063,loaf.y));
    room=mix(room,crust+vec3(.39,.273,.137)*score*step(0.,loaf.y),pastry);
   }else if(display_type==5){
    float k=floor(p.x*18.);
    float h=.158+.129*fract(k*.734+n);
    room=mix(room,fabric(k*.43+variant),panel(vec2((fract(p.x*18.)-.5)/18.,p.y-h*.5),vec2(.024,h*.5),aa));
   }else if(display_type==6){
    float cup=ellipse(q-vec2(.106,.098),vec2(.054,.062),aa)-ellipse(q-vec2(.106,.098),vec2(.039,.042),aa);
    room=mix(room,vec3(.84,.72,.582),max(cup,panel(q-vec2(0.,.09),vec2(.079+.23*q.y,.087),aa)));
    room=mix(room,vec3(.063,.172,.31),panel(q-vec2(0.,.14),vec2(.108,.017),aa));
   }else{
    vec3 glass=mix(vec3(.03,.111,.063),vec3(.234,.079,.031),step(.56,fract(n)));
    float neck=panel(q-vec2(0.,.277),vec2(.027,.063),aa);
    room=mix(room,glass,max(neck,panel(q-vec2(0.,.115),vec2(.066,.113),aa)));
    room=mix(room,light,panel(q-vec2(0.,.113),vec2(.064,.061),aa));
    room=mix(room,light*.6,panel(q-vec2(0.,.349),vec2(.029,.019),aa));
   }
  }
 }
 vec2 ceiling=pane+slope*.26;
 room+=light*.241*exp(-7.*abs(ceiling.y-.557));
 float rim=pow(1.-cos_i,3.);
 vec3 sky=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
 ALBEDO=mix(vec3(.045,.065,.09),vec3(.163,.237,.261),rim);
 METALLIC=.54;
 ROUGHNESS=.115;
 EMISSION=room*(.741-.584*rim)+vec3(.05,.074,.115)*(.3+.23*sky.y+rim);
}