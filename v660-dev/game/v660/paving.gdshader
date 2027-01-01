shader_type spatial;
render_mode cull_disabled;
uniform sampler2D stone : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D slabs : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D powder : filter_linear_mipmap_anisotropic,repeat_enable;
uniform bool winter=true;
uniform float water=.74;
varying vec2 p;
varying float grade;
void vertex(){grade=(MODEL_MATRIX*vec4(VERTEX,1.)).y;p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
// Crossing axes surveyed in OSM, see docs/v660/furniture.csv.
const vec4 zebra[39]=vec4[](
 vec4(-1851.219,-273.447,-0.065379,-0.997861),
 vec4(-1859.666,-274.523,-0.164448,0.986386),
 vec4(-596.654,83.452,-0.995592,0.093789),
 vec4(-364.39,32.36,-0.940678,0.339299),
 vec4(-342.64,25.39,-0.968215,0.250121),
 vec4(-451.6,61.,-0.9657,0.2597),
 vec4(-651.673,91.360,0.077251,-0.997012),
 vec4(-759.428,90.075,0.053007,-0.998594),
 vec4(-655.844,75.141,-0.062500,-0.998045),
 vec4(-631.153,84.435,-0.999929,0.011955),
 vec4(-176.130,60.236,-0.978803,0.204804),
 vec4(-430.143,55.442,-0.952164,0.305587),
 vec4(-443.145,51.952,0.246052,0.969257),
 vec4(-801.988,83.179,-0.999668,-0.025749),
 vec4(-1471.651,-110.431,-0.347329,0.937743),
 vec4(-1281.076,-4.627,-0.896155,-0.443741),
 vec4(-610.684,97.153,0.127302,0.991864),
 vec4(-1763.962,-228.508,0.144068,-0.989568),
 vec4(-1619.945,-167.445,-0.295215,0.955431),
 vec4(-1592.120,-161.269,-0.892142,-0.451755),
 vec4(-1432.935,-71.262,-0.171847,0.985124),
 vec4(-1303.986,-5.697,-0.018895,0.999821),
 vec4(-1654.400,-184.783,0.195405,0.980723),
 vec4(-1105.967,66.649,0.032014,0.999487),
 vec4(-957.194,74.772,-0.990494,-0.137554),
 vec4(-819.41,68.04,.059,.9983),
 vec4(-817.01,100.38,.0864,.9962),
 vec4(183.842,69.666,0.756403,0.654106),
 vec4(-352.51,36.339,-0.206820,-0.978379),
 vec4(-439.8,66.,-.261,-.9653),
 vec4(-1601.1,-255.1,-.994,.109),
 vec4(-111.294,213.489,0.336461,0.941697),
 vec4(-98.397,227.587,0.997746,-0.067100),
 vec4(226.331,48.55,0.939889,-0.341479),
 vec4(197.024,80.732,0.556715,0.830703),
 vec4(61.934,-394.233,-0.186780,0.982402),
 vec4(340.513,6.7,0.935162,-0.354220),
 vec4(53.698,-228.724,-0.048195,0.998838),
 vec4(183.306,80.796,0.655577,-0.755128));
float strip(float x,float halfwidth,float aa){
 return 1.-smoothstep(halfwidth-aa,halfwidth+aa,abs(x));
}
// Approaches are parameterised along traffic, positive transverse to the right.
float mos_arrow(vec2 a,float turn,float aa){
 float stem=strip(a.y,.098,aa)*strip(a.x+.37,1.19,aa);
 vec2 h=turn==0.?a:vec2(a.y*turn+.45,a.x-.68);
 if(turn!=0.)stem=max(stem,strip(a.x-.68,.105,aa)*strip(a.y-.29*turn,.35,aa));
 float tip=strip(h.x-1.11,.47,aa)*strip(h.y,max(.015,(1.59-h.x)*.44),aa);
 return max(tip,stem);
}
float marking(vec2 at,vec2 a,vec2 b,float width,float aa){
 vec2 v=b-a;
 float s=clamp(dot(at-a,v)/dot(v,v),0.,1.);
 return strip(length(at-a-s*v),width,aa);
}
// The continuous strip on the west side of Sowińskiego meets the
// measured end bay at the corner. No overlapping polygons or extra
// collisions. Positive curb distance means inside the vehicle surface.
float sow_curb(vec2 q,float previous){
 float facade=-214.47+(q.y-24.78)*(q.y<24.78?.208638:.227392);
 float across=q.x-facade;
 float pull=smoothstep(24.,33.,q.y);
 float west=mix(1.59,2.52,pull);
 float end_bay=q.y-37.1-.5135*(q.x+209.);
 float apron=smoothstep(.03,.93,end_bay);
 west+=apron*1.14;
 float mask=smoothstep(6.,11.,q.y)*(1.-smoothstep(40.,44.,q.y));
 mask*=1.-smoothstep(5.3,6.3,abs(across-5.5));
 return mix(previous,.976*min(across-west,9.24-across),mask);
}
float sow_side(vec2 q,vec2 a,vec2 b){
 vec2 edge_dir=normalize(b-a);
 return dot(q-a,vec2(-edge_dir.y,edge_dir.x));
}
float sow_chair(vec2 u,float aa){
 float ring=strip(length(u)-.313,.046,aa)*(1.-smoothstep(.056,.118,u.x)*smoothstep(.029,.092,u.y));
 float chair=1.-smoothstep(.101-aa,.101+aa,length(u-vec2(.014,.557)));
 chair=max(chair,marking(u,vec2(.035,.41),vec2(.063,.075),.049,aa));
 chair=max(chair,marking(u,vec2(.049,.245),vec2(.308,.245),.039,aa));
 chair=max(chair,marking(u,vec2(.063,.075),vec2(.402,.075),.047,aa));
 chair=max(chair,marking(u,vec2(.402,.075),vec2(.514,-.194),.046,aa));
 chair=max(chair,marking(u,vec2(.514,-.194),vec2(.617,-.152),.04,aa));
 return max(chair,ring);
}
uniform bool diag_grain_off=false;
void fragment(){
 vec4 grain=texture(powder,p/4.8);
 vec4 drift=texture(powder,mat2(vec2(.8,.6),vec2(-.6,.8))*p/12.6);
 // Road directions continue towards the distant scenery. The measured
 // endpoints still delimit the public traversal tests and survey network.
 float margin=UV.x;
 // Kapitulna and the turn onto plac Rybny. Continuous pavement at
 // Basztowa and concentric rounded kerbs beyond the chamfer.
 if(p.x>209. && p.x<279. && p.y> -196. && p.y< -166.){
  float north=-174.451-.136*(min(p.x,269.7)-215.);
  float south=-171.869-.172*(min(p.x,261.)-229.);
  vec2 inside=vec2(p.x-271.39,p.y-north)+1.69;
  vec2 outside=vec2(p.x-275.73,p.y-south)+5.98;
  float inner=length(max(inside,vec2(0.)))+min(max(inside.x,inside.y),0.)-1.69;
  float outer=5.98-length(max(outside,vec2(0.)))-min(max(outside.x,outside.y),0.);
  float blend=smoothstep(209.,216.,p.x)*(1.-smoothstep(276.,279.,p.x));
  blend*=smoothstep(-196.,-186.,p.y)*(1.-smoothstep(-168.,-166.,p.y));
  blend*=mix(smoothstep(north-3.,north-1.1,p.y),1.,smoothstep(265.,268.,p.x));
  margin=mix(margin,min(inner,outer),blend);
 }
 // Connections with the avenue at the head of Brodzinskiego and
 // Goldhammera. These continue across the non-colliding skyline skirt.
 if(p.y< -392. && p.x>137. && p.x<498.){
  float avenue=3.63-abs(p.y+410.26-.056*(p.x-270.));
  float gold=3.57-abs(p.x-315.622+.194*(p.y+407.628));
  float west=3.03-abs(p.x-252.868+.062*(p.y+412.019));
  float corridor=max(avenue,max(gold,west));
  float blend=smoothstep(-401.,-393.,p.y);
  margin=mix(max(margin,corridor),margin,blend);
 }
 if(p.y< -420.0 && abs(p.x-76.0)<63.0){
  float run=-421.916-p.y;
  float axis=68.757+run*.221;
  float width=3.12-abs(p.x-axis);
  margin=mix(margin,width,smoothstep(-1.0,2.1,run));
 }
 if(p.x>549.0 && abs(p.y+181.0)<86.0){
  float run=p.x-550.12;
  float axis=-153.22-run*.235;
  // Beyond the surveyed eastern cut, let the strip turn south of the
  // distant housing instead of terminating on the skyline.
  float bend=clamp((p.x-723.)/137.,0.,1.);
  axis+=46.*bend*bend;
  float width=4.13-abs(p.y-axis);
  margin=mix(margin,width,smoothstep(-1.0,2.1,run));
 }
 if(abs(p.y-320.0)<23.0 && abs(p.x-414.52)<118.0){
  float thru=3.41-abs(p.y-319.14+.16*(p.x-414.52));
  float approach=2.86-abs(p.x-414.52+.033*(p.y-312.71));
  margin=max(margin,min(approach,min(p.y-308.0,319.14-p.y)));
  margin=max(margin,min(thru,111.0-abs(p.x-414.52)));
 }
 // Connect the end of Żydowska with Lwowska on the existing terrain.
 float pilot=0.;
 float channel=0.;
 if(p.x>371. && p.x<425. && p.y> -132. && p.y< -108.){
  vec2 a=vec2(376.865,-115.501);
  vec2 b=vec2(395.4,-120.63);
  vec2 c=vec2(419.39,-124.501);
  vec2 ab=b-a, bc=c-b;
  float dist=min(length(p-a-ab*clamp(dot(p-a,ab)/dot(ab,ab),0.,1.)),
                 length(p-b-bc*clamp(dot(p-b,bc)/dot(bc,bc),0.,1.)));
  margin=max(margin,2.77-dist);
  pilot=(1.-smoothstep(2.61,2.83,dist))*smoothstep(375.,381.,p.x)*(1.-smoothstep(415.,421.,p.x));
  channel=(1.-smoothstep(.082,.154,dist))*pilot;
 }
 if(p.x> -220. && p.x< -197. && p.y>6. && p.y<44.)margin=sow_curb(p,margin);
 // Shared opening at 27 and 29. The old raster asphalt ends in the hedge.
 if(p.x> -707. && p.x< -698. && p.y>47. && p.y<76.){
  float drive29=p.x+702.315-.0691*(p.y-55.361);
  float mask29=(1.-smoothstep(.72,2.4,abs(drive29)))*smoothstep(47.,53.,p.y)*(1.-smoothstep(71.,76.,p.y));
  margin=mix(margin,min(margin,-1.06),mask29);
 }
 float lane=smoothstep(-.08,.12,margin);
 float edge=smoothstep(.02,.08,abs(margin));
 vec3 paving=texture(slabs,p/2.1).rgb;
 vec3 blocks=texture(stone,p/2.8).rgb;
 vec3 road=mix(vec3(.066,.070,.075)*(.74+.52*grain.a),blocks,smoothstep(1.25,1.75,UV.y));
 road=mix(road,blocks*vec3(1.13,1.083,1.041),pilot);
 road*=1.-.39*channel;
 float pix=clamp(max(length(dFdx(p)),length(dFdy(p))),.003,.25);
 float paint=0.;
 float ramp=0.;
 float warning=0.;
 float rib=0.;
 float seam=0.;
 vec2 bumps=vec2(0.);
 if(margin> -1.08){
  for(int i=p.x< -158. ? 0 : 27;i<zebra.length();i++){
   if(i==25 && abs(p.x+820.)<12. && abs(p.y-68.)<8.){
    vec2 delta=p-vec2(-812.24,71.79);
    vec2 q=vec2(dot(delta,vec2(-.072561,-.997364)),dot(delta,vec2(-.997364,.072561)));
    float band=strip(fract(q.y+.2)-.5,.249,pix);
    float wear=mix(.56,.94,smoothstep(6.4,7.2,q.y));
    float end=q.y>10.84?3.2:6.;
    paint=max(paint,strip(q.x-(2.+end)*.5,(end-2.)*.5,pix)*strip(q.y-7.3,4.46,pix)*band*wear);
    ramp=max(ramp,strip(q.x-4.,1.93,pix));
    continue;
   }
   if(i==25 || i==16 || i==2 || i==6 || i==9)continue; // Sikorskiego is surveyed in the corner frame below.
   vec2 offset=p-zebra[i].xy;
   if(dot(offset,offset)>(i==30?77.:(i==13?49.:31.)))continue;
   vec2 axis=zebra[i].zw;
   vec2 uv=vec2(dot(offset,axis),dot(offset,vec2(-axis.y,axis.x)));
   float extent=i==13?4.56:(i==25 || i==26?3.12:2.49);
   if(i==3 || i==4 || i==28)extent=3.12;
   if(i==30){
    // Full 14 m crossing over three lanes with refuge island.
    extent=8.12;
   }
   if(i<2){
    // Shared pedestrian and cycle crossing over the two Hodowlana arms.
    // The survey node follows the combined path, south of the stripes.
    uv.x*=i==0?-1.:1.;
    uv.x+=1.5;
    extent=i==0?2.36:3.18;
    ramp=max(ramp,strip(uv.x-1.26,3.37,pix));
    float cycle=strip(uv.x-3.32,1.19,pix)*strip(uv.y,extent,pix);
    road=mix(road,vec3(.39,.063,.045),cycle*.86);
    float edge=strip(abs(uv.x-3.32)-1.04,.15,pix);
    paint=max(paint,cycle*edge*strip(fract(uv.y+.5)-.5,.24,pix));
   }
   float band=strip(fract(uv.y+.5)-.5,.249,pix);
   // Clip in the gap between stripes, even with a wide screen footprint.
   paint=max(paint,strip(uv.x,2.,pix)*strip(uv.y,extent,pix)*band);
   if(p.x< -158.)ramp=max(ramp,strip(uv.x,1.74,pix)*smoothstep(1.3,1.9,abs(uv.y)));
   vec2 panel=vec2(uv.x,abs(uv.y)-(i<2 || i==13 || i==25 || i==26?extent+.55:3.752));
   float pad=strip(panel.x,1.8,pix)*strip(panel.y,.30,pix)*smoothstep(.15,.23,-margin);
   if(pad>.0){
    vec2 joint=abs(fract(panel/.3)-.5);
    seam=pad*strip(.5-max(joint.x,joint.y),.013,min(.41,pix/.30));
    vec2 cell=fract(panel/.06)-.5;
    float bump=strip(length(cell),.207,min(.33,pix/.06));
    float visible=1.-smoothstep(.012,.053,pix);
    warning=pad;
    rib=pad*bump*visible;
    bumps=rib*(axis*cell.x+vec2(-axis.y,axis.x)*cell.y*sign(uv.y));
   }
  }
 }
 vec2 hatch=mat2(vec2(.993,.118),vec2(-.118,.993))*(p-vec2(427.57,-36.05));
 float zone=strip(hatch.x,.89,pix)*strip(hatch.y,6.9,pix)*smoothstep(.15,.31,UV.x);
 float stroke=strip(fract(hatch.y*.793+.56*hatch.x)-.5,.117,pix);
 paint=max(paint,zone*max(stroke,smoothstep(.72,.79,abs(hatch.x))));
 // White dashes delimit the parallel strip by Sowinskiego.
 if(margin>.03 && p.x< -208. && p.x> -249. && p.y>33. && p.y<57.){
  vec2 q=p-vec2(-203.594,51.483);
  float s=dot(q,vec2(-.936526,-.350599));
  float t=dot(q,vec2(-.350599,.936526));
  t+=.01176*clamp(s,10.,42.)-.151;
  float dash=strip(fract(s+.27)-.5,.249,pix);
  paint=max(paint,strip(t-2.036,.063,pix)*strip(s-25.31,20.05,pix)*dash);
  paint=max(paint,strip(s-5.26,.072,pix)*strip(t-3.065,1.035,pix)*strip(fract(t+.23)-.5,.265,pix));
 }
 // Stop lines and gore surveyed separately from the OSM road nodes.
 if(margin>.03 && abs(p.x+354.)<4. && abs(p.y-29.)<8.){
  paint=max(paint,marking(p,vec2(-352.3,22.3),vec2(-350.9,27.3),.23,pix));
  paint=max(paint,marking(p,vec2(-356.8,31.1),vec2(-355.5,35.6),.23,pix));
 }
 if(margin>.03 && abs(p.x+442.)<5. && abs(p.y-58.)<7.){
  paint=max(paint,marking(p,vec2(-439.,52.5),vec2(-437.9,57.2),.23,pix));
  paint=max(paint,marking(p,vec2(-445.7,59.9),vec2(-444.4,64.2),.23,pix));
 }
 if(margin>.03 && p.x< -1588. && p.x> -1798. && p.y< -166. && p.y> -262.){
  if(p.x> -1621.){
   vec2 q=p-vec2(-1601.14,-254.74);
   vec2 v=vec2(dot(q,vec2(.994,-.109)),dot(q,vec2(.109,.994)));
   if(abs(v.x)>2. && v.x> -7.1){
    float width=1.27-max(0.,-v.x-6.)*.66;
    float edge=strip(abs(v.y)-width+.064,.083,pix);
    float stripe=strip(fract((v.x-v.y)*.65)-.5,.15,pix*.81);
    paint=max(paint,max(edge,stripe)*strip(v.y,width,pix));
   }
   if(v.x> -11.8 && abs(v.x)>2.23){
    float marking_line=strip(v.y+4.49,.082,pix);
    paint=max(paint,marking_line);
    if(v.x< -4.){
     paint=max(paint,mos_arrow(vec2(-v.x-8.3,-v.y-6.),0.,pix));
     paint=max(paint,mos_arrow(vec2(-v.x-8.3,-v.y-2.9),-1.,pix));
    }
   }
   paint=max(paint,marking(p,vec2(-1607.4,-248.2),vec2(-1603.45,-245.17),.18,pix));
   paint=max(paint,marking(p,vec2(-1612.2,-248.),vec2(-1607.4,-248.2),.23,pix));
   paint=max(paint,marking(p,vec2(-1617.8,-178.17),vec2(-1610.65,-174.79),.23,pix));
   if(p.y> -186. && p.y< -177.8 && p.x< -1610.){
    vec2 h=p-vec2(-1610.,-178.);
    float edge=max(length(h+vec2(6.54,6.35))-6.38,-1.1*h.x-h.y-8.9);
    float stripe=strip(fract((h.x-h.y)*.87)-.5,.128,pix*1.23);
    paint=max(paint,(1.-smoothstep(-pix,pix,edge))*max(stripe,strip(edge,.159,pix)));
   }
   float centre=p.x+1605.6-.131*(p.y+178.4);
   float solid=strip(p.y+210.5,36.,pix);
   paint=max(paint,strip(abs(centre)-.159,.062,pix)*solid);
   paint=max(paint,mos_arrow(vec2(-p.y-240.,p.x+1610.),-1.,pix));
  }
  if(p.x< -1618.4 && p.x> -1660. && p.y< -249.){
   float t=p.x+1659.2;
   float n=max(-.282*t,max(-3.3-.158*(t-11.7),-5.8+.624*(t-34.4)));
   float s=max(-.042*t,-1.2-.078*(t-28.7));
   float v=p.y+249.6;
   float inset=min(v-n,s-v);
   float stripe=strip(fract((t-v)*.58)-.5,.139,pix*.82);
   paint=max(paint,smoothstep(-pix,pix,inset)*max(stripe,strip(inset,.14,pix)));
  }
  if(p.x> -1788. && p.x< -1770. && p.y> -240.3){
   float t=p.x+1788.;
   float v=p.y+239.1;
   float gap=min(v-.133*t,.319*t-v);
   float stripe=strip(fract((t-v)*.68)-.5,.165,pix);
   paint=max(paint,smoothstep(-pix,pix,gap)*max(stripe,strip(gap,.15,pix)));
  }
  if(p.x< -1659.2 && p.x> -1795. && p.y< -238.){
   float mid=p.x> -1739.?-241.83-.097*(p.x+1739.):min(-240.6,-241.83-.075*(p.x+1739.));
   mid-=max(0.,-p.x-1764.)*.137;
   paint=max(paint,strip(abs(p.y-mid)-.17,.064,pix));
  }
 }
 if(p.x< -1797. && p.x> -1894. && p.y> -277. && p.y< -235. && margin>.2){
  vec2 q=p-vec2(-1850.508,-256.913);
  vec2 st=vec2(dot(q,vec2(.971,.239)),dot(q,vec2(-.239,.971)));
  if(st.x>6. || st.x< -19.){
   vec2 approach=st.x>0.?-st:st+vec2(13.28,0.);
   float dash=strip(mod(approach.x,5.)-2.,1.41,pix);
   float separator=strip(approach.y+1.55,.069,pix);
   paint=max(paint,max(separator,strip(approach.y-1.55,.069,pix)*dash));
   float turn=st.x>0.?1.:-1.;
   paint=max(paint,mos_arrow(approach+vec2(11.,-1.55-1.55*turn),turn,pix));
   paint=max(paint,mos_arrow(approach+vec2(11.,-1.55+1.55*turn),0.,pix));
  }
 }
 if(p.x< -1851. && p.x> -1866. && p.y> -305. && p.y< -265. && margin>.1){
  float lane=p.x+1859.666+(p.y+274.523)*(p.y< -274.523?.0916:.259);
  if(p.y< -278. || p.y> -270.)paint=max(paint,strip(lane,.072,pix));
  float dx=abs(p.x+1855.49+.12*(p.y+274.));
  float taper=(p.y+270.)*.32;
  if(p.y> -270. && dx<1.6+taper){
   paint=max(paint,strip(fract((p.y-dx)*.83)-.5,.176,pix));
  }
 }
 if(p.x> -334. && p.x< -294. && p.y>13. && p.y<41.){
  float offset=p.y-19.32-.0064*(p.x+305.)*(p.x+305.);
  float side=p.x+304.25-.163*(p.y-22.85);
  float drive=strip(side-2.27,2.38,.13)*smoothstep(1.74,2.19,offset);
  paving=mix(paving,blocks*vec3(1.13,.718,.581),drive);
  ramp=max(ramp,drive);
  float dash=strip(fract((p.x+305.)/.976)-.5,.276,pix);
  float ends=max(strip(p.x+326.12,.078,pix),strip(p.x+295.07,.078,pix));
  float bay=strip(p.x+310.61,15.51,pix);
  paint=max(paint,max(ends*strip(offset-.948,.948,pix),bay*dash*strip(offset,.083,pix)));
 }
 if(p.x> -658. && p.x< -624. && p.y>76. && p.y<99.){
  vec2 rel=p-vec2(-624.,94.21);
  float s=dot(rel,vec2(-.999706,-.024252));
  float t=dot(rel,vec2(-.024252,.999706));
  float crosswalk=strip(s-7.63+.024*(t+5.),1.99,pix);
  ramp=max(ramp,max(crosswalk,strip(t+2.17,1.63,pix)*step(23.8,s)));
  float band=t-.024*(s-7.63);
  paint=max(paint,crosswalk*strip(band+9.78,4.96,pix)*strip(fract(band+.54)-.5,.249,pix));
  float stop=strip(s-12.64+.024*(t+4.59),.247,pix)*strip(t+7.696,3.105,pix);
  paint=max(paint,stop*strip(fract(t+.32)-.5,.264,pix));
 }
 if(p.x> -628. && p.x< -568. && p.y>78. && p.y<175.){
  vec2 rel=p-vec2(-558.4,90.04);
  vec2 q=vec2(dot(rel,vec2(-.989746,.142839)),dot(rel,vec2(.142839,.989746)));
  float s=q.x;
  float t=q.y;
  if(s>28. && s<42. && t> -22. && t< -4.){
   float stripe=s-35.96-.095*(t+12.);
   float crossing=strip(t+12.22,4.52,pix);
   ramp=max(ramp,strip(stripe-.91,3.21,pix));
   paint=max(paint,crossing*strip(stripe,1.98,pix)*strip(fract(t+.72)-.5,.249,pix));
   float bike=strip(stripe-2.978,.968,pix)*crossing;
   road=mix(road,vec3(.39,.063,.045),bike*.84);
   paint=max(paint,bike*strip(abs(stripe-2.978)-.83,.148,pix)*strip(fract(t+.25)-.5,.242,pix));
  }
  if(s>40. && s<67. && t> -6.){
   float center=56.59-.037*t;
   float split=center-3.57;
   float crosswalk=strip(t+.95-.035*(s-48.),2.,pix);
   ramp=max(ramp,crosswalk);
   float band=strip(fract(s-.25)-.5,.242,pix);
   paint=max(paint,crosswalk*band*strip(s-54.25,5.86,pix));
   float stop=strip(t-4.726-.031*(s-52.6),.254,pix)*strip(s-52.83,3.378,pix);
   paint=max(paint,stop*strip(fract(s+.03)-.5,.26,pix));
   float pair=strip(abs(s-center)-.132,.061,pix)*step(-5.4,t);
   float dash=strip(fract(t*.25)-.5,.276,pix);
   float divider=strip(s-split,.063,pix)*step(4.79,t)*max(dash,1.-smoothstep(14.,15.,t));
   paint=max(paint,max(pair,divider)*(1.-crosswalk)*smoothstep(.18,.37,margin));
   float shoulder=strip(s-center-3.15,.064,pix)*smoothstep(3.,10.,t);
   paint=max(paint,shoulder);
   for(int i=0;i<2;i++){
    float a=13.+float(i)*12.-t;
    paint=max(paint,mos_arrow(vec2(a,s-split-1.79),1.,pix));
    paint=max(paint,mos_arrow(vec2(a,s-split+1.79),-1.,pix));
   }
   float grass=strip(s-47.92+.061*t,.655,pix)*smoothstep(1.,4.,t)*(1.-smoothstep(39.,40.,t));
   float track=strip(s-45.93+.061*t,1.016,pix)*smoothstep(-1.,1.,t);
   paving=mix(paving,blocks*vec3(1.1,.612,.468),track);
   paving=mix(paving,vec3(.076,.124,.038)*(.49+grain.a),grass);
  }
  float bed=min(min(s-37.1,42.71-.035*t-s),min(t-1.42,40.31-t));
  bed=min(bed,abs(t-14.48)-1.51);
  paving=mix(paving,vec3(.057,.104,.029)*(.51+grain.a),smoothstep(.0,.069,bed));
 }
 if(p.x> -810. && p.x< -764. && abs(p.y-83.)<6. && margin>.1){
  float side=p.y-83.17-(p.x+802.)*.014;
  float approaching=strip(p.x+786.,12.,pix);
  float broken=strip(fract((p.x+791.)*.25)-.5,.292,pix);
  float line=max(strip(side+1.55,.078,pix)*broken,strip(side-1.55,.073,pix));
  paint=max(paint,line*approaching);
  paint=max(paint,strip(p.x+798.8,.18,pix)*strip(side+1.55,3.05,pix));
  paint=max(paint,strip(p.x+805.1,.18,pix)*strip(side-3.1,1.5,pix));
  paint=max(paint,mos_arrow(vec2(-p.x-790.,-side),-1.,pix));
  paint=max(paint,mos_arrow(vec2(-p.x-790.,-side-3.1),0.,pix));
 }
 if((abs(p.x+891.)<27. && abs(p.y-85.)<8.) || (abs(p.x+1013.)<31. && abs(p.y-61.)<11.)){
  bool south=p.x> -950.;
  float u=south?p.x+891.23:p.x+1013.;
  float v=south?p.y-87.02-.0047*u:59.055+.123*u-p.y;
  float span=strip(u+(south?.2:2.),south?9.5:7.,.21);
  float bay=strip(v+1.35,1.36,.16)*span;
  float gap=strip(fract(u*.31)-.5,.008,pix*.31);
  road=mix(road,blocks*.73*(1.-gap*.6),bay);
  float marks=strip(v+.155,.055,pix)*strip(fract(u)-.5,.295,pix);
  paint=max(paint,span*marks);
  float pad=span*strip(v-.328,.143,pix);
  vec2 dots=fract(vec2(u,v)*16.)-.5;
  warning=max(warning,pad);
  rib=max(rib,pad*strip(length(dots),.225,pix*16.));
 }
 float wear=smoothstep(.13,.5,grain.a*.64+drift.a*.36);
 road=mix(road,vec3(.69,.67,.61),paint*wear);
 float grassland=max(smoothstep(383.,417.,p.x),smoothstep(258.,293.,p.x)*smoothstep(17.,42.,p.y));
 grassland=max(grassland,(1.0-smoothstep(-410.,-374.,p.y))*(1.0-smoothstep(82.,126.,abs(p.x-76.))));
 grassland=max(grassland,1.-smoothstep(-910.,-820.,p.x));
 float verges=smoothstep(2.2,4.9,-margin)*grassland;
 float mos_path=0.;
 if(p.x> -927. && p.x< -770. && abs(p.y-82.)<13.){
  float beds=strip(p.y-76.38,1.14,pix)*max(strip(p.x+790.,4.51,pix),strip(p.x+773.,6.2,pix));
  beds=max(beds,strip(p.y-77.,1.76,pix)*strip(p.x+857.,29.,pix));
  beds=max(beds,strip(p.y-88.43,.68,pix)*strip(p.x+782.,14.,pix));
  verges=max(verges,beds*smoothstep(.57,1.07,-margin));
 }
 if((p.x< -880. && p.y> -402. && p.y<174.) || (p.x< -770. && p.x> -881. && p.y>64. && p.y<101.)){
  mos_path=(1.-smoothstep(.48,.72,UV.y))*smoothstep(.6,1.1,-margin);
  verges*=1.-mos_path;
 }
 if(abs(p.x+891.)<23. && p.y>84. && p.y<91.7)verges=0.;
 if(abs(p.x+1013.)<24. && abs(p.y-57.5-.123*(p.x+1013.))<3.12)verges=0.;
 // Seasonal margins for the distant tree line at the end of the square.
 float north=(1.-smoothstep(-444.,-411.,p.y))*smoothstep(134.,175.,p.x)*(1.-smoothstep(441.,482.,p.x));
 verges=max(verges,north*smoothstep(2.61,7.19,-margin));
 // Utility gate to Piłsudskiego and the seven properties opposite
 // Szewska. Same pass as terrain, without a second layer of geometry.
 if(abs(p.x-61.)<12. && abs(p.y+429.)<5.){
  vec2 foot=p-vec2(54.09,-429.141);
  vec2 end=vec2(17.351,2.788);
  vec2 delta=foot-end*clamp(dot(foot,end)/dot(end,end),0.,1.);
  float path=length(delta);
  path=min(path,max(abs(foot.x)-.425,abs(foot.y+.371)-.716));
  verges*=smoothstep(.963,1.083,path);
 }
 // P6 tenements. Single-pass paving at the thresholds keeps steps
 // grounded without introducing a second coplanar surface.
 if(p.x>565. && p.x<704. && p.y< -113. && p.y> -277.){
  float axis=-153.22-(p.x-550.12)*.235;
  float offset=p.y-axis;
  float pavement=1.-smoothstep(12.1,12.37,abs(offset));
  float along=1.-smoothstep(52.,53.7,abs(p.x-633.));
  float south=abs(offset-27.);
  float north=abs(offset+25.);
  float west=abs(p.x-(596.+.09*(p.y+220.)));
  float east=abs(p.x-644.);
  float courtyard=1.-smoothstep(.0,.21,max(min(west,east)-2.51,abs(p.y+218.5)-26.21));
  float ring=1.-smoothstep(.0,.22,max(min(north,south)-5.73,abs(p.x-630.)-33.));
  float service=1.-smoothstep(.0,.19,max(abs(p.y+245.)-3.1,abs(p.x-620.)-39.));
  float outer=1.-smoothstep(.0,.21,max(abs(p.y+261.)-3.14,abs(p.x-620.)-42.8));
  float lane0=1.-smoothstep(.0,.19,max(min(abs(p.x-578.),abs(p.x-659.))-3.01,abs(p.y+218.5)-45.17));
  verges*=1.-max(max(pavement*along,ring),max(max(courtyard,service),max(outer,lane0)));
 }
 if(abs(p.x-416.)<78. && abs(p.y-333.)<24.){
  float width=100.;
  float verge=p.y-319.14+.16*(p.x-414.52);
  if(verge>0.0 && verge<23.0){
   float x=p.x-.079*(verge-18.0);
   width=min(min(abs(x-354.34),abs(x-378.61)),min(abs(x-396.98),abs(x-413.908)));
   width=min(width,min(abs(x-434.26),min(abs(x-457.56),abs(x-485.44))));
   float apron=smoothstep(12.1,14.7,verge)*(1.-smoothstep(19.2,22.95,verge));
   verges*=smoothstep(1.34,1.694,width)*(1.-apron);

  }
 }
 // East of Szeroka the grass mask previously ran through the street
 // frontage. Keep the slope between the two kerbs paved up to the walls.
 if(p.x>392. && p.x<449. && p.y> -167. && p.y< -34.){
  float tract=abs(p.x-(419.0+.138*(p.y+124.56)));
  float ends=smoothstep(-167.,-154.,p.y)*(1.-smoothstep(-52.,-34.,p.y));
  verges*=1.-ends*(1.-smoothstep(10.1,13.2,tract));
 }
 float snow_clear=0.;
 // Skwer Szczepanika, sloping east to the young lindens. The
 // perimeter, crossing paths and central stone forecourt stay flush.
 if(p.x>248.0 && p.x<313. && p.y< -349. && p.y> -412.){
  vec2 qpark=p-vec2(276.,-374.);
  float east=298.-.176*(p.y+355.)-p.x;
  float south=-355.-.104*(p.x-255.)-p.y;
  float west=p.x-256.4+.064*(p.y+351.);
  float lawn=smoothstep(.15,.43,min(min(east,south),min(west,p.y+398.)));
  float walk1=abs(qpark.x-.65*qpark.y+5.);
  float walk2=abs(qpark.x+.87*qpark.y-2.);
  float axis=abs(qpark.x-.088*qpark.y+1.6);
  float circle=length(qpark*vec2(.89,1.));
  float garden=lawn*smoothstep(1.37,1.56,min(min(walk1,walk2),axis));
  garden*=smoothstep(8.7,8.94,circle)*smoothstep(2.61,3.55,-margin);
  verges=max(verges,garden);
  float snow_walk=max(1.-smoothstep(1.09,1.64,min(min(walk1,walk2),axis)),1.-smoothstep(8.44,9.,circle));
  snow_clear=clamp(snow_walk*lawn*(.51+.45*grain.a+.24*(drift.a-.5)),0.,1.);

  paving=mix(paving,blocks*.832,(1.-smoothstep(8.49,8.78,circle)));
  paving=mix(paving,vec3(.303,.278,.234),strip(circle-7.9,.135,pix));
 }
 paving=mix(paving,vec3(.072,.112,.057)*(.35+grain.a+drift.a),verges);
 vec3 mat_pad=vec3(.632,.425,.142)*(.78+.36*grain.a+.24*rib-.5*seam);
 paving=mix(paving,mat_pad,warning);
 vec3 base=mix(paving,road,lane)*(.81+.38*drift.a);
 // Granite kerbs with worn joints and a wet gutter, evaluated in the same
 // pass as the ground to avoid coplanar markings or duplicate decals.
 if(abs(p.y+252.551)<11.){
  float track=abs(dot(p-vec2(-1831.83,-252.551),vec2(.9946,.1035)));
  ramp=max(ramp,strip(track,2.18,pix));
 }
 float curb=strip(margin+.092,.103,pix)*smoothstep(.15,.55,UV.y)*(1.-ramp);
 float gutter=strip(margin-.18,.182,pix)*step(.3,UV.y);
 float joints=strip(fract((p.x+p.y*.73)*.894)-.5,.014,pix);
 base=mix(base,vec3(.323,.325,.31)*(.71+.49*grain.a)*(1.-.56*joints),curb*.98);
 base=mix(base,blocks*.526,gutter*.89);
 // Four corners read from the orthophoto. The car hides part of A.
 if(p.x> -211. && p.x< -204. && p.y>32.8 && p.y<39.8){
  vec2 a=vec2(-209.7,33.6);
  vec2 b=vec2(-206.1,35.1);
  vec2 c=vec2(-205.3,39.);
  vec2 d=vec2(-209.,37.1);
  float inset=min(min(sow_side(p,a,b),sow_side(p,b,c)),min(sow_side(p,c,d),sow_side(p,d,a)));
  float mask=smoothstep(-.044-pix,-.044+pix,inset);
  float chalk=max(strip(inset,.064,pix),max(marking(p,a,c,.067,pix),marking(p,b,d,.067,pix)));
  vec2 chair_at=p-vec2(-206.62,36.52);
  vec2 icon=vec2(dot(chair_at,vec2(.417,-.909)),dot(chair_at,vec2(-.909,-.417)));
  chalk=max(chalk,sow_chair(icon,pix));
  float aged=.77+.24*grain.a;
  base=mix(base,vec3(.039,.133,.295)*aged,mask*.94);
  base=mix(base,vec3(.876,.858,.829)*aged,chalk*wear);
  edge=mix(edge,1.,mask);
  paint=max(paint,mask);
 }
 // Targowa. OSM 1009182540 defines the two spans of street-side parking.
 // The seven parallel spaces are an estimate within the surveyed outline.
 if(p.x>132.0 && p.x<174.0 && p.y>36.0 && p.y<69.0){
  float parking_line=0.0;
  for(int section=0;section<2;section++){
   vec2 axis_p=section==0?vec2(.82987215,.55795359):vec2(.78548091,.61888589);
   vec2 start_p=section==0?vec2(133.48,37.895):vec2(156.995,53.705);
   float pitch_p=section==0?6.28:6.05;
   float count_p=section==0?4.0:3.0;
   float u=dot(p-start_p,axis_p)-(section==0?1.16:1.12);
   float v=dot(p-start_p,vec2(-axis_p.y,axis_p.x))-.10;
   float stroke_p=strip(abs(v)-1.138,.056,pix);
   float cap_p=strip(abs(u-.5*pitch_p*count_p)-.5*pitch_p*count_p,.056,pix);
   float split_p=strip((fract(u/pitch_p+.5)-.5)*pitch_p,.056,pix);
   float arm_p=smoothstep(.48-pix,.48+pix,abs(v));
   float span_p=strip(u-.5*pitch_p*count_p,.5*pitch_p*count_p+.056,pix);
   float cross_p=max(cap_p,split_p*arm_p)*strip(v,1.194,pix);
   parking_line=max(parking_line,span_p*max(stroke_p,cross_p));
  }
  base=mix(base,vec3(.813,.784,.708)*(.85+.23*grain.a),parking_line*wear);
  paint=max(paint,parking_line);
 }

 
 float channels=1.-smoothstep(.19,.42,abs(margin-1.25));
 float cover=winter?smoothstep(.18,.67,.40+1.6*(grain.a-.5)+1.2*(drift.a-.5)+.28*(1.-lane)-.31*channels):0.;
 // The roof keeps the centre of Burek dry. Meltwater and snow remain at both ends.
 vec2 q=mat2(vec2(.904752,.425939),vec2(-.425939,.904752))*(p-vec2(182.39,116.1));
 float shelter=1.-smoothstep(-1.4,.15,max(abs(q.x)-21.,abs(q.y)-5.25));
 // Covered Basztowa footway, with two narrow melt zones at its portals.
 vec2 alley=mat2(vec2(.99608,.08847),vec2(-.08847,.99608))*(p-vec2(221.0385,-185.85));
 float dry=(1.-smoothstep(6.6,8.48,abs(alley.y)))*(1.-smoothstep(1.02,1.22,abs(alley.x)));
 cover*=(1.-shelter)*(1.-dry)*(1.-.53*curb)*(1.-.79*gutter)*(1.-.472*paint);
 cover=max(cover,winter?.32*verges:0.);
 if(p.x> -334. && p.x< -294. && p.y>13. && p.y<41.){
  cover*=1.-.84*paint;
  cover*=1.-.46*ramp;
 }
 if(p.x< -580. && p.y<166. && margin> -18.){
  float walked=max(mos_path,strip(-margin-1.42,.73,.38));
  cover*=1.-.56*walked;
  cover*=1.-.29*lane;
  cover*=1.-.55*paint;
 }
 base=mix(base,blocks*.73,dry);
 base=mix(base,mix(paving,blocks,smoothstep(1.35,1.58,abs(q.y)))*(.76+.31*drift.a),shelter);
 // The north-bank pavement distance field also spans the sloping bank.
 // Use its real 1.38 m half-width; beyond the kerb restore the floodplain
 // grass, softened where it touches stone and dry summer mud.
 float bank=smoothstep(2.42,3.8,UV.y);
 float corridor=smoothstep(251.,269.,p.x)*(1.-smoothstep(617.,633.,p.x));
 corridor*=smoothstep(94.,109.,p.y)*(1.-smoothstep(220.,239.,p.y));
 float level=-12.25+.0012*(p.x-447.)-.0006*(p.y-171.);
 float floodplain=corridor*(1.-smoothstep(2.53,3.27,grade-level));
 float shore=smoothstep(.145,.53,-UV.x+(.075*grain.a-.039));
 bank=max(bank,shore*floodplain*smoothstep(1.11,1.94,UV.y));
 base=mix(base,mix(vec3(.051,.088,.025),vec3(.112,.097,.043),smoothstep(.425,.71,drift.a))*(.24+grain.a+drift.a),bank);
 float mud=bank*(1.-smoothstep(.064,.41,grade-level+(drift.a-.5)*.24));
 base=mix(base,vec3(.113,.079,.049)*(.51+grain.a*.84),mud);
 float pavers=floodplain*smoothstep(1.7,1.94,UV.y)*(1.-smoothstep(2.05,2.4,UV.y));
 float trim=pavers*(1.-smoothstep(.067,.119,abs(UV.x-.118)));
 base=mix(base,blocks*vec3(1.02,.31,.217)*(.82+.41*grain.a),trim);
 if((abs(p.x+891.)<27. && abs(p.y-85.)<8.) || (abs(p.x+1013.)<31. && abs(p.y-61.)<11.)){
  float x=p.x+(p.x> -950.?891.23:1013.);
  float z=p.x> -950.?p.y-89.095+.0074*x:p.y-57.5-.123*x;
  float canopy=strip(x,2.06,.22)*strip(z,.781,.29);
  cover*=1.-.91*max(canopy,warning);
  cover*=1.-.61*paint;
 }
 cover*=1.-snow_clear;
 cover*=1.-bank*.67;
 cover*=1.-trim*.54;
 // Square at Bernardynska. Granite bands and the recessed 6 by 6 m basin.
 vec2 court=mat2(vec2(.943087,.332545),vec2(-.332545,.943087))*(p-vec2(352.466,-17.229));
 if(abs(court.x-2.)<16.48 && abs(court.y)<15.66){
  float border=max(abs(court.y+.386)-14.819,abs(court.x-3.68)-13.071);
  float mask_stone=1.-smoothstep(-.105,.124,border);
  float terrace=max(abs(court.x-10.711)-6.944,abs(court.y+8.968)-6.314);
  mask_stone=max(mask_stone,1.-smoothstep(-.035,.13,terrace));
  float grass=(1.-smoothstep(1.11,1.176,abs(court.x-6.391)))*(1.-smoothstep(6.191,6.249,abs(court.y-7.333)));
  grass*=smoothstep(.781,.861,abs(court.y-9.));
  grass=max(grass,(1.-smoothstep(1.,1.1,abs(court.x-11.81)))*(1.-smoothstep(8.06,8.107,abs(court.y-4.483))));
  float return_path=1.-smoothstep(1.3,1.581,abs(court.x-16.36));
  mask_stone=max(mask_stone,return_path*(1.-smoothstep(4.5,4.69,abs(court.y+10.372))));
  edge=mix(1.,edge,smoothstep(1.,2.,border));
  vec2 bed=court-vec2(-3.717,4.527);
  float mask=1.-smoothstep(2.94,3.012,max(abs(bed.x),abs(bed.y)));
  vec2 slabs_uv=court*vec2(.833333,1.666667);
  slabs_uv.x+=.5*mod(floor(slabs_uv.y),2.);
  vec2 slab_edge=abs(fract(slabs_uv)-.5);
  float grout=1.-smoothstep(.0,.014+pix,.5-max(slab_edge.x,slab_edge.y));
  float seam_band=strip(max(abs(bed.x),abs(bed.y))-3.01,.102,pix);
  float noise=fract(sin(dot(floor(slabs_uv),vec2(5.43,13.43)))*876.);
  vec3 slab=mix(vec3(.44,.411,.354),vec3(.183,.172,.158),mask);
  slab*=(.57+.56*grain.a+.23*noise)*(1.-.53*grout);
  slab=mix(slab,vec3(.07,.051,.041),max(seam_band,strip(border,.147,pix)));
  slab=mix(slab,vec3(.081,.138,.049)*(.49+grain.a),grass);
  base=mix(base,slab,mask_stone);
  cover=mix(cover*(.64-.32*mask),max(cover,.58*float(winter)),grass)*mask_stone+(1.-mask_stone)*cover;
 }
 // WSD garden. Use the same heightfield as the access road, including
 // its tapered bend past the rotunda. No second surface above the paving.
 if(p.x> -143. && p.x< -85. && p.y> -393. && p.y< -282.){
  vec2 bed=p-vec2(-115.,-337.);
  float border=max(abs(bed.x)-26.6,abs(bed.y)-52.8);
  float lawn=(1.-smoothstep(-.16,.16,border))*smoothstep(1.05,1.42,-margin);
  vec2 radius=vec2(18.,38.);
  vec2 polar=bed/radius;
  float loop_d=(length(polar)-1.)/max(.026,length(normalize(polar+vec2(.0001))/radius));
  float side_path=max(abs(bed.y)-1.17,-bed.x);
  float branch=max(abs(bed.x)-1.12,38.-abs(bed.y));
  float path_d=min(abs(loop_d)-1.28,min(side_path,branch));
  float rim=strip(path_d,.119,pix);
  float grit=1.-smoothstep(-pix,pix,path_d);
  float mowing=sin(bed.y*1.62+bed.x*.71);
  vec3 turf=mix(vec3(.048,.101,.027),vec3(.194,.241,.077),drift.a);
  turf*=.61+.74*grain.a+.051*mowing;
  float flowerbed=strip(loop_d-2.37,.68,pix)*smoothstep(2.,2.52,abs(bed.y))*smoothstep(2.,2.5,abs(bed.x));
  turf=mix(turf,vec3(.098,.056,.031)*(.53+grain.a),flowerbed);
  vec3 gravel=vec3(.356,.301,.234)*(.66+.62*grain.a);
  base=mix(base,mix(mix(turf,gravel,grit),blocks*.71,rim),lawn);
  cover=mix(cover,float(winter)*(.81+.18*drift.a-.45*grit-.26*rim),lawn);
 }
 if(abs(p.x+1831.83)<6. && abs(p.y+252.551)<46.){
  vec2 rail=p-vec2(-1831.83,-252.551);
  float cross_d=abs(dot(rail,vec2(.9946,.1035)));
  float along=dot(rail,vec2(-.1035,.9946));
  float fade=1.-smoothstep(27.,46.,abs(along));
  float paved=strip(along,8.52,pix);
  float deck=strip(cross_d,mix(1.52,2.04,paved),pix)*fade;
  float head=strip(cross_d-.7525,.035,pix)*fade;
  float channel=strip(cross_d-.712,.106,pix)*fade;
  float tie=strip(fract(along/.62)-.5,.195,pix)*strip(cross_d,1.27,pix);
  base=mix(base,mix(vec3(.114),vec3(.066,.054,.047),tie),deck);
  float joint=strip(fract(along+.5)-.5,.018,pix);
  float hole=strip(fract(along)-.5,.046,pix)*strip(min(abs(cross_d-.332),abs(cross_d-1.383)),.061,pix);
  vec3 slab=vec3(.357,.341,.315)*(.88+.24*grain.a);
  slab=mix(slab,vec3(.052,.045,.04),max(.77*joint,hole));
  base=mix(base,slab,paved*deck);
  base=mix(base,vec3(.072,.048,.032),channel);
  base=mix(base,vec3(.49,.485,.46),head);
  cover*=1.-max(channel,.67*deck);
 }
 // Ogród Jednego Drzewa. Worn square pavers inside the garden walls.
 if(p.x>375.5 && p.x<385. && p.y> -134.3 && p.y< -121.2){
  vec2 rel=p-vec2(375.6,-132.21);
  vec2 uv=vec2(dot(rel,vec2(.96215,-.27254)),dot(rel,vec2(.27254,.96215)));
  float band=min(min(uv.x-.31,5.68-uv.x),min(uv.y,10.87+.024*uv.x-uv.y));
  float garden=smoothstep(-.032,.043,band);
  vec2 cut=abs(fract(uv/.498)-.5);
  float joint=smoothstep(.48-pix,.49+pix,max(cut.x,cut.y));
  vec2 bed22=abs(uv-vec2(4.579,9.619));
  float root=1.-smoothstep(.864,.966,max(bed22.x,bed22.y)+.08*grain.a);
  float cobbles=1.-smoothstep(.86,.95,abs(uv.y-3.993)+max(0.,uv.x-2.7));
  vec3 clay=vec3(.351,.174,.133)*(.69+.57*grain.a+.17*drift.r)*(1.-joint*.55);
  clay=mix(clay,blocks*.825,cobbles);
  base=mix(base,mix(clay,vec3(.107,.073,.043)*(.76+.58*grain.a),root),garden);
  cover*=1.-garden*(.496+.348*root+.216*cobbles);
 }
 // Courtyard paving and the two public footways west and north of the Bima.
 if(p.x>308. && p.x<354. && p.y> -201. && p.y< -149.){
  vec2 rel=p-vec2(316.542,-189.447);
  float s=dot(rel,vec2(.998535,.054106));
  float t=dot(rel,vec2(.054106,-.998535));
  float walk=dot(rel,vec2(.16605,.98612));
  float away=abs(dot(rel,vec2(.98612,-.16605)));
  float fore=min(min(walk+1.12,38.85-walk),1.565-away);
  float bay=min(min(walk-24.55,30.65-walk),2.382-away);
  vec2 court_p=p-vec2(327.576,-177.61);
  vec2 podium=vec2(dot(court_p,vec2(.99715,-.07543)),dot(court_p,vec2(.07543,.99715)));
  float band131=min(min(podium.x+11.23,6.45-podium.x),1.184-abs(podium.y-7.12));
  float plaza131=min(min(podium.x+10.83,6.44-podium.x),min(podium.y+11.22,7.44-podium.y));
  fore=max(fore,max(bay,band131));
  float north=min(min(s+4.55,21.04-s),1.936-abs(t-.226));
  vec2 turn=p-vec2(339.866,-190.377);
  float along=dot(turn,vec2(.578655,-.815573));
  float side=abs(dot(turn,vec2(.815573,.578655)));
  float stair=min(min(along+2.01,6.51-along),2.064-side);
  float arch=min(min(p.y+199.458,-188.103-p.y),1.04-abs(p.x-312.342+.107*(p.y+189.269)));
  float strip131=max(max(fore,north),max(stair,arch));
  float lawn=smoothstep(-.073,.081,min(min(walk-20.4,36.73-walk),5.528-away));
  float path131=smoothstep(-.059,.063,strip131);
  float tiles131=smoothstep(-.087,.084,plaza131);
  vec2 seams=abs(fract(podium/.792)-.5);
  float joint131=smoothstep(.483-pix,.497+pix,max(seams.x,seams.y));
  base=mix(base,paving*.892*(1.-joint131*.32),tiles131);
  cover=mix(cover,float(winter)*(.301+.393*drift.a),tiles131);
  vec3 turf=vec3(.113,.17,.059)*(.57+.86*grain.a);
  base=mix(base,turf,lawn);
  cover=mix(cover,float(winter)*(.834+.16*drift.a),lawn);
  float border=1.-smoothstep(.055,.105,abs(strip131-.082));
  base=mix(base,blocks*vec3(1.37,1.31,1.21)*(.96-.32*border),path131);
  cover=mix(cover,float(winter)*(.16+.27*drift.a+.117*grain.r),path131);
  edge=mix(edge,1.,max(lawn,path131));
 }
 // DF7D raised planting beds, with a continuous drive from the
 // opening in the wall. Keep the existing wet and snow response.
 if(p.x> -523. && p.x< -479. && p.y>72. && p.y<86.){
  vec2 rel28=p-vec2(-482.18,79.22);
  vec2 q28=vec2(dot(rel28,vec2(-.97741,.21135)),dot(rel28,vec2(-.21135,-.97741)));
  float strip28=min(q28.y-3.53-.031*q28.x,5.67+.028*q28.x-q28.y);
  vec2 rel30=p-vec2(-500.71,81.53);
  vec2 q30=vec2(dot(rel30,vec2(-.98399,.17824)),dot(rel30,vec2(-.17824,-.98399)));
  float strip30=min(q30.y-2.67,5.61-q30.y);
  float verge=min(mix(strip28,strip30,smoothstep(17.62,21.32,q28.x)),min(q28.x+2.42,16.23-q30.x));
  float lawn28=smoothstep(.03,.13,verge);
  vec3 turf28=mix(vec3(.032,.068,.015),vec3(.157,.187,.052),drift.a)*(.56+.87*grain.a);
  base=mix(base,turf28,lawn28);
  base=mix(base,vec3(.348,.332,.295),1.-smoothstep(.033,.081,abs(verge)));
  cover=mix(cover,float(winter)*(.659+.198*drift.a),lawn28);
 }
 if(p.x> -523. && p.x< -498. && p.y>74. && p.y<108.){
  vec2 side30=p-vec2(-516.83,84.45);
  vec2 u30=vec2(dot(side30,vec2(.13492,.99086)),dot(side30,vec2(-.99086,.13492)));
  float garden30=min(min(u30.x-1.47,21.67-u30.x),min(u30.y-2.07,3.67-u30.y));
  float grass30=garden30;
  float mask30=smoothstep(.04,.124,grass30);
  base=mix(base,mix(vec3(.027,.059,.013),vec3(.143,.164,.057),drift.a)*(.56+.87*grain.a),mask30);
  base=mix(base,vec3(.337,.305,.278),1.-smoothstep(.032,.077,abs(grass30)));
  cover=mix(cover,float(winter)*(.661+.204*drift.a),mask30);
 }
 if(p.x> -562. && p.x< -536. && p.y>80. && p.y<108.){
  vec2 rel=p-vec2(-545.54,88.36);
  vec2 q=vec2(dot(rel,vec2(-.991575,.129537)),dot(rel,vec2(.129537,.991575)));
  float garden=min(min(q.x-.45,12.88-q.x),min(-1.92-q.y,q.y+4.32));
  float back32=min(min(q.x,13.29-q.x),min(q.y-12.25,13.6-q.y));
  float turf=max(max(garden,back32),min(1.014-abs(q.x+5.48),1.24-abs(q.y+3.16)));
  float lawn=smoothstep(.017,.072,turf);
  float mask=smoothstep(-.046,.06,min(1.87-abs(q.x+1.83),min(q.y+4.711,15.92-q.y)));
  vec2 pv=q*vec2(4.,8.);
  pv.y+=.5*mod(floor(pv.x),2.);
  vec2 brick=abs(fract(pv)-.5);
  float groove=smoothstep(.459,.496,max(brick.x,brick.y));
  vec3 block=mix(vec3(.106,.098,.092),vec3(.195,.183,.172),grain.a)*(.82+.38*drift.a)*(1.-.33*groove);
  base=mix(base,block,mask);
  base=mix(base,mix(vec3(.027,.059,.013),vec3(.143,.164,.057),drift.a)*(.56+.87*grain.a),lawn);
  base=mix(base,vec3(.287,.276,.239),1.-smoothstep(.021,.071,abs(turf)));
  edge=mix(edge,1.,max(lawn,mask));
  cover=mix(cover,float(winter)*(.661+.204*drift.a),lawn);
  cover*=1.-mask*smoothstep(-.81,.59,q.y)*(1.-smoothstep(10.47,11.86,q.y));
 }
 if(p.x> -788. && p.x< -771. && p.y>46. && p.y<75.){
  vec2 rel=p-vec2(-786.33,53.38);
  vec2 q=vec2(dot(rel,vec2(.998907,-.046733)),dot(rel,vec2(-.046733,-.998907)));
  float court=min(min(q.x+.34,13.93-q.x),min(q.y+19.69+.047*q.x,6.-q.y));
  float garden=min(q.x-3.24,-q.y-6.49);
  garden=max(garden,q.x-8.94);
  float mask=smoothstep(-.046,.031,court);
  float lawn=smoothstep(.011,.096,garden);
  vec3 block=mix(vec3(.091,.088,.083),vec3(.191,.18,.16),grain.a)*(.82+.38*drift.a);
  block=mix(block,vec3(.26,.253,.227),1.-smoothstep(.043,.079,abs(garden)));
  vec3 bed=mix(vec3(.037,.062,.015),vec3(.139,.17,.047),drift.a)*(.56+.87*grain.a);
  base=mix(base,mix(block,bed,lawn),mask);
  edge=mix(edge,1.,mask);
  gutter*=1.-mask;
  curb*=1.-mask;
  cover=mix(cover,float(winter)*(.194+.522*lawn+.176*drift.a),mask);
 }
 if(p.x> -775. && p.x< -758. && p.y>44. && p.y<75.){
  vec2 rel=p-vec2(-767.865,71.846);
  vec2 q=vec2(dot(rel,vec2(.999375,-.035358)),dot(rel,vec2(-.035358,-.999375)));
  float court=min(min(q.x+4.43,8.52-q.x),min(q.y+1.07+.0354*q.x,25.-q.y));
  float garden=max(min(-.71-q.x,q.y-1.89),min(q.x-7.31,q.y-.05));
  garden=max(garden,q.y-21.87);
  garden=max(garden,min(-.36-q.x,1.01-q.y));
  float mask=smoothstep(-.046,.031,court);
  float lawn=smoothstep(.011,.096,garden);
  vec2 pv=q*vec2(4.,8.);
  pv.x+=.5*mod(floor(pv.y),2.);
  vec2 brick=abs(fract(pv)-.5);
  float groove=smoothstep(.446,.496,max(brick.x,brick.y));
  vec3 block=mix(vec3(.146,.137,.129),vec3(.236,.214,.201),grain.a)*(.82+.38*drift.a)*(1.-.33*groove);
  vec3 bed=mix(vec3(.027,.059,.013),vec3(.143,.164,.057),drift.a)*(.56+.87*grain.a);
  base=mix(base,mix(block,bed,lawn),mask);
  edge=mix(edge,1.,mask);
  gutter*=1.-mask;
  curb*=1.-mask;
  cover=mix(cover,float(winter)*(.194+.522*lawn+.176*drift.a),mask);
 }
 if(p.x> -978. && p.x< -942. && p.y>17. && p.y<71.){
  vec2 rel=p-vec2(-968.46,60.31);
  vec2 q=vec2(dot(rel,vec2(.98519,.17148)),dot(rel,vec2(.17148,-.98519)));
  float walk=min(min(q.x+7.61,16.9-q.x),min(q.y+6.84,42.71-q.y));
  float mask=smoothstep(-.032,.042,walk);
  vec2 pv=q*vec2(4.,8.);
  pv.x+=.5*mod(floor(pv.y),2.);
  vec2 brick=abs(fract(pv)-.5);
  vec3 block=mix(vec3(.267,.254,.223),vec3(.307,.112,.063),step(.851,fract(dot(floor(pv),vec2(.284,.177))))*step(-1.41,q.y)*step(q.y,0.));
  block*=(.73+.44*grain.a)*(1.-.225*smoothstep(.425,.492,max(brick.x,brick.y)));
  base=mix(base,block,mask);
  edge=mix(edge,1.,mask);
  gutter*=1.-mask;
  curb*=1.-mask;
  cover=mix(cover,float(winter)*(.209+.172*drift.a),mask);
 }
 if(p.x> -936. && p.x< -911. && p.y>48. && p.y<77.){
  vec2 rel=p-vec2(-928.54,67.29);
  vec2 q=vec2(dot(rel,vec2(.968401,.249398)),dot(rel,vec2(.249398,-.968401)));
  float walk=min(min(q.x+5.33,16.9-q.x),min(q.y+6.85-.087*q.x,2.-q.y));
  float yard=min(min(q.x+6.52+.148*q.y,14.54-q.x),min(q.y+1.,16.8-q.y));
  float mask=smoothstep(-.032,.042,max(walk,yard));
  vec2 pv=q*vec2(4.,8.);
  pv.x+=.5*mod(floor(pv.y),2.);
  vec2 brick=abs(fract(pv)-.5);
  vec3 block=vec3(.263,.256,.238)*(.73+.44*grain.a)*(1.-.225*smoothstep(.425,.492,max(brick.x,brick.y)));
  base=mix(base,block,mask);
  edge=mix(edge,1.,mask);
  gutter*=1.-mask;
  curb*=1.-mask;
  cover=mix(cover,float(winter)*(.209+.172*drift.a),mask);
 }
 if(p.x> -915. && p.x< -881. && p.y>44. && p.y<77.){
  vec2 q=vec2(p.x+913.28,71.22-p.y);
  float walk=min(3.1-abs(q.y+1.91),12.71-abs(q.x-10.59));
  float parking=min(12.32-abs(q.y-13.52),6.87-abs(q.x-20.38));
  float apron=min(3.13-abs(q.y-.45),6.87-abs(q.x-20.38));
  float turn=min(3.27-abs(q.y-22.83),10.18-abs(q.x-20.9));
  float path=min(2.49-abs(q.y-12.31),5.58-abs(q.x-10.66));
  float pavement=max(max(walk,path),max(max(apron,parking),turn));
  float lawn=min(1.31-abs(q.y+4.25),4.89-abs(q.x-6.));
  float mask=smoothstep(-.044,.059,max(pavement,lawn));
  vec2 pv=q*vec2(4.,8.);
  pv.x+=.5*mod(floor(pv.y),2.);
  vec2 brick=abs(fract(pv)-.5);
  vec3 block=mix(vec3(.272,.265,.249),vec3(.317,.111,.068),strip(q.x-26.37,.64,pix));
  block*=(.73+.44*grain.a)*(1.-.252*smoothstep(.425,.493,max(brick.x,brick.y)));
  vec3 grass=mix(vec3(.018,.04,.011),vec3(.125,.157,.041),drift.a)*(.68+.74*grain.a);
  float green=smoothstep(-.04,.046,lawn);
  base=mix(base,mix(block,grass,green),mask);
  edge=mix(edge,1.,mask);
  gutter*=1.-mask;
  curb*=1.-mask;
  cover=mix(cover,float(winter)*(.209+.478*green+.172*drift.a),mask);
 }
 if(p.x> -917. && p.x< -866. && p.y> -27. && p.y<56.){
  vec2 rel=p-vec2(-893.17,43.60);
  vec2 q=vec2(dot(rel,vec2(-.073336,-.997307)),dot(rel,vec2(.997307,-.073336)));
  float court=min(min(q.x+2.76,67.1-q.x),min(q.y+16.9,24.3-q.y));
  float entry=min(min(abs(q.x-6.7),abs(q.x-19.5)),min(abs(q.x-32.7),min(abs(q.x-45.55),abs(q.x-58.6))));
  float path=min(abs(q.y-5.984)-1.116,max(entry-1.014,q.y-5.42));
  float lawn=smoothstep(.011,.074,min(path,min(4.99-q.y,q.x+.174)));
  float mask=smoothstep(-.032,.042,court);
  vec2 pv=q*vec2(4.,8.);
  pv.x+=.5*mod(floor(pv.y),2.);
  vec2 brick=abs(fract(pv)-.5);
  vec3 block=mix(vec3(.259,.248,.232),vec3(.31,.106,.064),strip(q.y-5.994,.809,pix));
  block*=(.73+.44*grain.a)*(1.-.255*smoothstep(.425,.492,max(brick.x,brick.y)));
  vec3 grass=mix(vec3(.017,.048,.009),vec3(.129,.156,.037),drift.a)*(.65+.78*grain.a);
  vec3 yard=mix(block,grass,lawn);
  float bay=min(15.35-q.y,q.y-10.15);
  float mark=strip(fract((q.x+.25)/2.593+.5)-.5,.024,pix)*strip(q.x-11.42,11.86,pix);
  mark=max(mark,strip(q.x-26.74,.061,pix));
  mark=max(mark,strip(abs(q.y-12.75)-2.57,.061,pix)*strip(q.x-13.25,13.55,pix));
  mark=max(mark,strip(abs(q.x-24.918)-.697*abs(q.y-12.75),.068,pix)*strip(q.x-24.918,1.843,pix));
  yard=mix(yard,vec3(.716,.707,.672),mark*smoothstep(-.1,.03,bay));
  float field=min(17.06-abs(q.x-44.81),7.08-abs(q.y-16.87));
  float chalk=max(strip(q.x-44.81,.061,pix),strip(abs(length(q-vec2(44.81,16.87))-2.3),.061,pix));
  yard=mix(yard,mix(vec3(.127,.131,.126)*(.7+.6*grain.a),vec3(.486),max(chalk,strip(field-.61,.062,pix))),smoothstep(-.035,.035,field));
  base=mix(base,yard,mask);
  edge=mix(edge,1.,mask);
  gutter*=1.-mask;
  curb*=1.-mask;
  cover=mix(cover,float(winter)*(.216+.46*lawn+.176*drift.a),mask);
 }
 if(p.x> -891. && p.x< -866. && p.y>46. && p.y<78.){
  vec2 rel=p-vec2(-880.87,71.58);
  vec2 q=vec2(dot(rel,vec2(.999942,.010814)),dot(rel,vec2(.010814,-.999942)));
  float walk=q.x+.37+.036*q.y;
  float court=min(min(walk+7.86,13.63-q.x),min(q.y+4.712,22.26-q.y));
  float path=min(walk,max(abs(q.y-11.56)-.783,q.x-4.839));
  path=min(path,max(abs(q.x-4.019)-.946,abs(q.y-10.841)-1.344));
  path=min(path,max(abs(q.x-6.627)-7.35,abs(q.y-10.38)-.743));
  path=min(path,q.y+.12);
  float mask=smoothstep(-.046,.056,court);
  float lawn=smoothstep(-.033,.036,path);
  vec3 turf=mix(vec3(.028,.052,.009),vec3(.132,.162,.042),drift.a)*(.64+.76*grain.a);
  vec2 pv=q*vec2(4.,8.);
  pv.x+=.5*mod(floor(pv.y),2.);
  vec2 brick=abs(fract(pv)-.5);
  vec3 tile=mix(vec3(.279,.273,.263),vec3(.31,.106,.064),strip(q.x+5.545+.031*q.y,.875,pix));
  tile*= (.65+.45*grain.a)*(1.-.26*smoothstep(.417,.494,max(brick.x,brick.y)));
  base=mix(base,mix(tile,turf,lawn),mask);
  edge=mix(edge,1.,mask);
  gutter*=1.-mask;
  curb*=1.-mask;
  cover=mix(cover,float(winter)*(.194+.522*lawn+.176*drift.a),mask);
 }
 if(p.x> -870. && p.x< -825. && p.y>35. && p.y<78.){
  vec2 rel=p-vec2(-866.54,69.23);
  vec2 q=vec2(dot(rel,vec2(.997609,-.069116)),dot(rel,vec2(-.069116,-.997609)));
  float court=min(min(q.x,39.4-q.x),min(q.y-12.65,26.-q.y));
  float ring=distance(p,vec2(-841.07,44.55));
  float path=min(abs(q.y-17.26)-.88,abs(ring-2.735)-.657);
  float stairs=min(min(abs(q.x-6.72),abs(q.x-19.67)),abs(q.x-32.56));
  path=min(path,max(stairs-1.071,q.y-17.65));
  path=min(path,max(abs(q.y-22.57)-.721,abs(q.x-26.91)-7.35));
  path=min(path,max(abs(q.x-19.67)-.922,17.42-q.y));
  float stripfront=min(min(q.x,39.26-q.x),min(1.-q.y,q.y+3.46+.085*q.x));
  stripfront=min(stripfront,q.y+5.73-.621*(q.x-33.));
  float mask=smoothstep(-.043,.056,max(court,stripfront));
  float lawn=smoothstep(-.046,.043,max(path,stripfront));
  vec3 turf=mix(vec3(.021,.055,.013),vec3(.132,.183,.039),drift.a)*(.63+.77*grain.a);
  vec2 pv=q*vec2(4.,8.);
  pv.x+=.5*mod(floor(pv.y),2.);
  vec2 brick=abs(fract(pv)-.5);
  vec3 tile=vec3(.276,.241,.205)*(.65+.45*grain.a)*(1.-.26*smoothstep(.417,.494,max(brick.x,brick.y)));
  base=mix(base,mix(tile,turf,lawn),mask);
  edge=mix(edge,1.,mask);
  gutter*=1.-mask;
  curb*=1.-mask;
  cover=mix(cover,float(winter)*(.194+.522*lawn+.176*drift.a),mask);
 }
 if(p.x> -760. && p.x< -735. && p.y>40. && p.y<75.){
  vec2 rel31=p-vec2(-758.33,72.90);
  vec2 q=vec2(dot(rel31,vec2(.999914,-.01313)),dot(rel31,vec2(-.01313,-.999914)));
  float yard=min(min(q.x,21.-q.x),min(q.y+.021*q.x,29.71-q.y));
  float drive=abs(q.x-18.47+.041*q.y)-1.96;
  float bed=min(yard,drive);
  bed=min(bed,max(q.x-19.,min(14.-q.x,5.08-q.y)));
  bed=min(bed,max(q.x-2.21,abs(q.y-18.34)-4.21));
  float back31=min(yard,min(15.7-q.x,q.y-21.42));
  bed=max(bed,min(back31,max(5.77-q.x,q.y-27.19)));
  float grass=smoothstep(.011,.09,bed);
  base=mix(base,mix(vec3(.026,.054,.013),vec3(.132,.169,.058),drift.a)*(.56+.87*grain.a),grass);
  base=mix(base,vec3(.29,.259,.24),1.-smoothstep(.028,.075,abs(bed)));
  cover=mix(cover,float(winter)*(.661+.204*drift.a),grass);
 }
 if(p.x> -738. && p.x< -701. && p.y>46. && p.y<80.){
  vec2 rel29=p-vec2(-724.99,71.15);
  vec2 q29=vec2(dot(rel29,vec2(.998846,-.048031)),dot(rel29,vec2(.048031,.998846)));
  float walk29=abs(q29.x-10.55-.074*q29.y)-.616;
  float bed29=min(min(q29.x+.12,19.78-q29.x),min(q29.y-.133,1.99+.041*q29.x-q29.y));
  bed29=min(bed29,walk29);
  float verge29=min(min(p.x+727.63,-704.01-p.x),min(p.y-75.32,78.91-p.y));
  float grass29=max(bed29,verge29);
  float mask29=smoothstep(.011,.09,grass29);
  base=mix(base,mix(vec3(.032,.068,.018),vec3(.143,.174,.059),drift.a)*(.56+.87*grain.a),mask29);
  base=mix(base,vec3(.27,.238,.218),1.-smoothstep(.028,.074,abs(grass29)));
  cover=mix(cover,float(winter)*(.665+.201*drift.a),mask29);
  float hedge29=min(min(p.y-55.23,70.28-p.y),.276-abs(p.x+702.315-.0691*(p.y-55.361)));
  base=mix(base,vec3(.113,.087,.048),smoothstep(.0,.052,hedge29));
  vec2 rear29=p-vec2(-716.57,55.79);
  vec2 lot29=vec2(dot(rear29,vec2(.9975,-.0705)),dot(rear29,vec2(.0705,.9975)));
  float border29=min(min(lot29.x+10.11,13.74-lot29.x),min(lot29.y+6.46,4.89-lot29.y));
  float band29=min(abs(lot29.y),abs(lot29.y+3.46));
  float lines29=min(min(band29,abs(lot29.x)-.058),abs(lot29.x-13.31));
  float brick29=(1.-smoothstep(.064,.112,lines29))*smoothstep(.02,.13,border29);
  base=mix(base,vec3(.271,.093,.057)*(.651+.582*grain.a),brick29);
 }
 if(p.x> -697. && p.x< -660. && p.y>61. && p.y<76.){
  vec2 rel27=p-vec2(-695.09,64.38);
  vec2 q27=vec2(dot(rel27,vec2(.99727,-.07387)),dot(rel27,vec2(.07387,.99727)));
  float walk27=abs(q27.x-1.79+.032*q27.y)-.94;
  float bed27=min(min(q27.x-.04,29.07-q27.x),min(q27.y-1.91,10.45-q27.y));
  bed27=min(bed27,walk27);
  float mask27=smoothstep(.022,.137,bed27);
  vec3 turf27=mix(vec3(.028,.063,.014),vec3(.132,.172,.051),drift.a)*(.56+.87*grain.a);
  base=mix(base,turf27,mask27);
  base=mix(base,vec3(.27,.238,.218),1.-smoothstep(.028,.074,abs(bed27)));
  cover=mix(cover,float(winter)*(.672+.209*drift.a),mask27);
 }
 if(p.x< -391. && p.x> -418. && p.y>50. && p.y<70.){
  vec2 garden20=p-vec2(-391.81,61.11);
  vec2 uv20=vec2(dot(garden20,vec2(-.93810,.34635)),dot(garden20,vec2(-.34635,-.93810)));
  float return20=uv20.x+.029*uv20.y;
  float area20=min(min(return20-.065,23.47+.042*uv20.y-uv20.x),min(uv20.y-.26,10.183-uv20.y));
  float path20=abs(uv20.x-11.18-.077*uv20.y)-1.21-.071*uv20.y;
  float bed20=min(min(area20,path20),uv20.y-1.42);
  vec3 turf20=mix(vec3(.032,.073,.017),vec3(.143,.184,.053),drift.a)*(.56+.87*grain.a);
  vec3 grit20=vec3(.32,.276,.218)*(.52+.681*grain.a+.24*drift.r);
  float mask20=smoothstep(-.051,.071,area20);
  float grass20=smoothstep(.03,.207,bed20);
  float border20=1.-smoothstep(.028,.077,abs(bed20-.083));
  base=mix(base,mix(grit20,turf20,grass20),mask20);
  base=mix(base,vec3(.259,.225,.191),mask20*border20);
  cover=mix(cover,float(winter)*(.24+.54*grass20+.15*drift.a),mask20);
  edge=mix(edge,1.,mask20);
 }
 // Small square setts in the covered Basztowa walk. Keep the terrain
 // elevation and blend into the exterior pavement only at the two mouths.
 if(p.x>219. && p.x<223. && p.y> -194.2 && p.y< -177.5){
  vec2 rel=p-vec2(220.313,-194.018);
  vec2 run=vec2(dot(rel,vec2(.996078,-.088474)),dot(rel,vec2(.088474,.996078)));
  if(abs(run.x)<1.03 && run.y>0. && run.y<16.4){
   vec2 squares=run/.052;
   vec2 lines=abs(fract(squares)-.5);
   float blur=min(.49,max(fwidth(squares.x),fwidth(squares.y))*.5);
   float grout=smoothstep(.429-blur,.489+blur,max(lines.x,lines.y));
   float shade=fract(sin(dot(mod(floor(squares),47.),vec2(17.23,31.76)))*93.76);
   vec3 setts=vec3(.183,.157,.128)*(.71+.36*shade+.29*grain.a)*(1.-.49*grout);
   setts=mix(setts,vec3(.155,.132,.11)*(.78+.36*grain.a),smoothstep(.16,.45,blur));
   float sheltered=smoothstep(0.,.39,min(run.y,16.4-run.y));
   base=mix(base,setts,sheltered);
   cover*=1.-sheltered;
   edge=mix(edge,1.,sheltered);
   bumps*=1.-sheltered;
  }
 }
 // Water collects first at drains and in irregular hollows between setts.
 float wet=water*(.72+.28*smoothstep(.33,.66,drift.a+gutter*.35));
 float pool=wet*smoothstep(.59,.79,drift.a+.078*grain.a+.24*gutter)*(1.-curb)*(1.-bank);
 base*=1.-wet*.177-pool*.158;
 ALBEDO=mix(base,vec3(.75,.81,.89)*(.94-.28*grain.b),cover)*mix(.5,1.,edge);
 ROUGHNESS=mix(clamp(.61+.158*drift.a-.422*wet-.163*pool-.099*gutter+.16*curb,.109,.938),.86,cover);
 ROUGHNESS=mix(ROUGHNESS,.965,bank)*(1.-mud*.38);
 SPECULAR=mix(.5,.018,bank);
 vec2 slope=((grain.rg-.5)*.49+(drift.rg-.5)*.13)*(1.-.78*pool*(1.-cover));
 slope-=bumps*1.72;
 if(diag_grain_off){slope*=1.-cover;}
 NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(-slope.x,0.,-slope.y));
}
